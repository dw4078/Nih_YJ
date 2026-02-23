unit Th_RWriteElec;

interface

uses
  CommonTypes, DtMdl, CommonLog,
  System.Classes, System.SysUtils, System.SyncObjs, System.Generics.Collections,
  Math, DateUtils,
  DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider;

type
  // q_elec(Localhost) -> SaveElecData(Remote) 전송 스레드
  // - Localhost DB의 q_elec에서 sent_at IS NULL 레코드를 배치(LIMIT 50)로 가져와 전송
  // - Remote DB에도 동일한 SaveElecData 프로시저가 존재한다고 가정하고 CALL 수행
  // - 전송 성공 시 Localhost q_elec.sent_at = NOW() 로 마킹
  // - 전송 완료 레코드 삭제는 "DB EVENT (7일 후 삭제)"로 처리 (이 스레드는 삭제하지 않음)
  //
  // 개선 포인트(이 유닛에 반영됨)
  // 1) 폴링 주기 조정: IDLE=20000ms(20초), BUSY=5ms (사용자 합의)
  // 2) Fetch/처리 중 예외 안정성 강화(모든 Query Close 보호)
  // 3) 중복전송 리스크 완화: Mark 기준을 (tbl_name,Rec) 대신 PK(id) 사용 가능하도록 옵션 제공
  //    - 기본은 기존 호환을 위해 (tbl_name,Rec) 유지
  //    - q_elec에 id(PK)가 있다면 USE_PK_MARK를 True로 권장
  // 4) LIMIT 파라미터 이슈 회피: SQL에 상수 삽입 유지
  // 5) Remote 장애 시 Backoff 증가(기본 500ms) + Busy loop 방지
  TTh_RWriteElec = class(TThread)
  private
    // Remote DB
    WConnR: TUniConnection;
    QryR:   TUniQuery;   // CALL SaveElecData

    // Local DB (Queue)
    WConnL:    TUniConnection;
    QryLFetch: TUniQuery; // q_elec에서 sent_at IS NULL 배치 조회
    QryLMark:  TUniQuery; // 전송 성공 후 sent_at 갱신

    FLogProc: TLogProc;
    FStopEvent: TEvent;

    // settings
    const FETCH_LIMIT   = 50;

    // 데이터 수집 주기(1분) 기준, 너무 자주 polling 하지 않도록 20초 권장
    const POLL_IDLE_MS  = 20000;
    const POLL_BUSY_MS  = 5;

    // Remote 실패 시 backoff (너무 공격적 재시도 방지)
    const REMOTE_FAIL_BACKOFF_MS = 500;
    const LOCAL_FAIL_BACKOFF_MS  = 500;

    // q_elec에 id(PK)가 있으면 True 권장 (중복전송 위험 최소화)
    const USE_PK_MARK = False;

    procedure InitConnections;
    procedure FreeConnections;

    procedure PrepareRemoteCallSQL;
    procedure PrepareLocalFetchSQL;
    procedure PrepareLocalMarkSQL;

    procedure ReconnectIfNeeded;

    procedure BindFloatOrNull(const Q: TUniQuery; const PName: string; const V: Double);
    function  FieldAsFloatOrNaN(const F: TField): Double;

    function  FetchBatch(out RowsFetched: Integer): Boolean;
    function  ReadRowToElecData(const DS: TDataSet; out D: TTPElec; out QID: Int64): Boolean;

    function  SendOneToRemote(const D: TTPElec): Boolean;
    function  MarkSentLocal(const D: TTPElec; const QID: Int64): Boolean;

    function  StopRequested: Boolean;

  protected
    procedure Execute; override;

  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ helpers }

procedure SafeDisconnect(Conn: TUniConnection);
begin
  if not Assigned(Conn) then
    Exit;
  try
    if Conn.Connected then
      Conn.Disconnect;
  except
    // ignore
  end;
end;

function NowStr: string;
begin
  Result := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
end;

{ TTh_RWriteElec }

constructor TTh_RWriteElec.Create(ALogProc: TLogProc);
begin
  inherited Create(False);   // 바로 실행
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');

  InitConnections;
end;

destructor TTh_RWriteElec.Destroy;
begin
  FStopEvent.SetEvent;

  FreeConnections;

  FreeAndNil(FStopEvent);
  inherited;
end;

procedure TTh_RWriteElec.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

function TTh_RWriteElec.StopRequested: Boolean;
begin
  Result := Terminated or (Assigned(FStopEvent) and (FStopEvent.WaitFor(0) = wrSignaled));
end;

procedure TTh_RWriteElec.InitConnections;
begin
  // Local (queue DB)
  WConnL := TUniConnection.Create(nil);
  with WConnL do
  begin
    ProviderName := 'MySQL';
    Server       := 'localhost';
    Database     := 'yj2503';
    Username     := 'yj2503';
    Password     := '*yj2503';
    Port         := MySQL_PORT;
    LoginPrompt  := False;
  end;

  QryLFetch := TUniQuery.Create(nil);
  QryLFetch.Connection := WConnL;

  QryLMark := TUniQuery.Create(nil);
  QryLMark.Connection := WConnL;

  // Remote (target DB)
  WConnR := TUniConnection.Create(nil);
  with WConnR do
  begin
    ProviderName := 'MySQL';
    Server       := RDb_IP;      // DtMdl의 원격 DB IP 상수 사용
    Database     := 'yj2503';
    Username     := 'yj2503';
    Password     := '*yj2503';
    Port         := MySQL_PORT;
    LoginPrompt  := False;
  end;

  QryR := TUniQuery.Create(nil);
  QryR.Connection := WConnR;

  // Connect & Prepare
  try
    WConnL.Connect;
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'RWriteElec', 'InitConn: Local DB 연결 실패', E.Message);
  end;

  try
    WConnR.Connect;
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'RWriteElec', 'InitConn: Remote DB 연결 실패', E.Message);
  end;

  PrepareRemoteCallSQL;
  PrepareLocalFetchSQL;
  PrepareLocalMarkSQL;
end;

procedure TTh_RWriteElec.FreeConnections;
begin
  // Query Close는 안전하게 처리
  try
    if Assigned(QryLFetch) and QryLFetch.Active then QryLFetch.Close;
  except end;
  try
    if Assigned(QryR) and QryR.Active then QryR.Close;
  except end;

  FreeAndNil(QryR);
  FreeAndNil(QryLMark);
  FreeAndNil(QryLFetch);

  SafeDisconnect(WConnR);
  SafeDisconnect(WConnL);

  FreeAndNil(WConnR);
  FreeAndNil(WConnL);
end;

procedure TTh_RWriteElec.PrepareRemoteCallSQL;
begin
  // Remote DB에도 동일한 SaveElecData 프로시저가 존재한다고 가정
  // 스키마 명시는 필요 시 SaveElecData -> yj2503.SaveElecData 로 변경 가능
  QryR.SQL.Text :=
    'CALL SaveElecData(' +
    ':p_TblName, :p_Rec, ' +
    ':p_V1n, :p_V2n, :p_V3n, :p_I1, :p_I2, :p_I3, ' +
    ':p_Act1, :p_Act2, :p_Act3, :p_Rec1, :p_Rec2, :p_Rec3, ' +
    ':p_App1, :p_App2, :p_App3, :p_pf1, :p_pf2, :p_pf3, ' +
    ':p_Ang1, :p_Ang2, :p_Ang3, :p_V12, :p_V23, :p_V31, ' +
    ':p_Freq, :p_TotAct, :p_TotRec, :p_TotApp, :p_TotPF, :p_TotAng, ' +
    ':p_SumI, :p_AvgVLN, :p_AvgVLL, :p_AvgI, :p_INeut, ' +
    ':p_ThdV1, :p_ThdV2, :p_ThdV3, :p_ThdI1, :p_ThdI2, :p_ThdI3, :p_ThdVAvg, :p_ThdIAvg, ' +
    ':p_TotActEng, :p_TotRecEng, :p_TotAppEng)';

  try
    QryR.Prepare;
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'RWriteElec', 'Remote SaveElecData Prepare 실패', E.Message);
  end;
end;

procedure TTh_RWriteElec.PrepareLocalFetchSQL;
begin
  // LIMIT 파라미터 이슈 회피를 위해 SQL에 상수 삽입
  // Mark 단계에서 USE_PK_MARK=True를 쓰려면 여기서 id도 함께 읽도록 한다.
  if USE_PK_MARK then
  begin
    QryLFetch.SQL.Text :=
      'SELECT ' +
      ' id,' +
      ' tbl_name, Rec,' +
      ' V1n,V2n,V3n,I1,I2,I3,Act1,Act2,Act3,Rec1,Rec2,Rec3,App1,App2,App3,' +
      ' pf1,pf2,pf3,Ang1,Ang2,Ang3,V12,V23,V31,Freq,TotAct,TotRec,TotApp,TotPF,TotAng,' +
      ' SumI,AvgVLN,AvgVLL,AvgI,INeut,ThdV1,ThdV2,ThdV3,ThdI1,ThdI2,ThdI3,ThdVAvg,ThdIAvg,' +
      ' TotActEng,TotRecEng,TotAppEng ' +
      'FROM q_elec ' +
      'WHERE sent_at IS NULL ' +
      'ORDER BY id ' +
      'LIMIT ' + IntToStr(FETCH_LIMIT);
  end
  else
  begin
    QryLFetch.SQL.Text :=
      'SELECT ' +
      ' tbl_name, Rec,' +
      ' V1n,V2n,V3n,I1,I2,I3,Act1,Act2,Act3,Rec1,Rec2,Rec3,App1,App2,App3,' +
      ' pf1,pf2,pf3,Ang1,Ang2,Ang3,V12,V23,V31,Freq,TotAct,TotRec,TotApp,TotPF,TotAng,' +
      ' SumI,AvgVLN,AvgVLL,AvgI,INeut,ThdV1,ThdV2,ThdV3,ThdI1,ThdI2,ThdI3,ThdVAvg,ThdIAvg,' +
      ' TotActEng,TotRecEng,TotAppEng ' +
      'FROM q_elec ' +
      'WHERE sent_at IS NULL ' +
      'ORDER BY Rec, tbl_name ' +
      'LIMIT ' + IntToStr(FETCH_LIMIT);
  end;

  try
    QryLFetch.Prepare;
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'RWriteElec', 'Local q_elec Fetch Prepare 실패', E.Message);
  end;
end;

procedure TTh_RWriteElec.PrepareLocalMarkSQL;
begin
  // 전송 성공 시 sent_at=NOW() 마킹
  // (중복/경합 방지를 위해 sent_at IS NULL 조건 포함)
  if USE_PK_MARK then
  begin
    QryLMark.SQL.Text :=
      'UPDATE q_elec ' +
      'SET sent_at = NOW() ' +
      'WHERE sent_at IS NULL AND id = :id';
  end
  else
  begin
    QryLMark.SQL.Text :=
      'UPDATE q_elec ' +
      'SET sent_at = NOW() ' +
      'WHERE sent_at IS NULL AND tbl_name = :tbl_name AND Rec = :Rec';
  end;

  try
    QryLMark.Prepare;
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'RWriteElec', 'Local q_elec Mark Prepare 실패', E.Message);
  end;
end;

procedure TTh_RWriteElec.ReconnectIfNeeded;
begin
  // Local
  if Assigned(WConnL) and (not WConnL.Connected) then
  begin
    try
      WConnL.Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'RWriteElec', 'Local DB 재연결 실패', E.Message);
    end;
  end;

  // Remote
  if Assigned(WConnR) and (not WConnR.Connected) then
  begin
    try
      WConnR.Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'RWriteElec', 'Remote DB 재연결 실패', E.Message);
    end;
  end;
end;

procedure TTh_RWriteElec.BindFloatOrNull(const Q: TUniQuery; const PName: string; const V: Double);
begin
  if IsNan(V) then
    Q.ParamByName(PName).Clear
  else
    Q.ParamByName(PName).AsFloat := V;
end;

function TTh_RWriteElec.FieldAsFloatOrNaN(const F: TField): Double;
begin
  if (F = nil) or F.IsNull then
    Result := NaN
  else
    Result := F.AsFloat;
end;

function TTh_RWriteElec.ReadRowToElecData(const DS: TDataSet; out D: TTPElec; out QID: Int64): Boolean;
begin
  Result := False;
  QID := 0;

  if (DS = nil) or DS.IsEmpty then
    Exit;

  if USE_PK_MARK then
  begin
    // id가 없으면 Mark를 못 하므로 방어
    if DS.FindField('id') = nil then
      Exit(False);
    QID := DS.FieldByName('id').AsLargeInt;
  end;

  // 필수
  D.TblName := DS.FieldByName('tbl_name').AsString;
  D.Rec     := DS.FieldByName('Rec').AsDateTime;

  // 값들 (NULL -> NaN)
  D.V1n := FieldAsFloatOrNaN(DS.FieldByName('V1n'));
  D.V2n := FieldAsFloatOrNaN(DS.FieldByName('V2n'));
  D.V3n := FieldAsFloatOrNaN(DS.FieldByName('V3n'));

  D.I1  := FieldAsFloatOrNaN(DS.FieldByName('I1'));
  D.I2  := FieldAsFloatOrNaN(DS.FieldByName('I2'));
  D.I3  := FieldAsFloatOrNaN(DS.FieldByName('I3'));

  D.Act1 := FieldAsFloatOrNaN(DS.FieldByName('Act1'));
  D.Act2 := FieldAsFloatOrNaN(DS.FieldByName('Act2'));
  D.Act3 := FieldAsFloatOrNaN(DS.FieldByName('Act3'));

  D.Rec1 := FieldAsFloatOrNaN(DS.FieldByName('Rec1'));
  D.Rec2 := FieldAsFloatOrNaN(DS.FieldByName('Rec2'));
  D.Rec3 := FieldAsFloatOrNaN(DS.FieldByName('Rec3'));

  D.App1 := FieldAsFloatOrNaN(DS.FieldByName('App1'));
  D.App2 := FieldAsFloatOrNaN(DS.FieldByName('App2'));
  D.App3 := FieldAsFloatOrNaN(DS.FieldByName('App3'));

  D.pf1  := FieldAsFloatOrNaN(DS.FieldByName('pf1'));
  D.pf2  := FieldAsFloatOrNaN(DS.FieldByName('pf2'));
  D.pf3  := FieldAsFloatOrNaN(DS.FieldByName('pf3'));

  D.Ang1 := FieldAsFloatOrNaN(DS.FieldByName('Ang1'));
  D.Ang2 := FieldAsFloatOrNaN(DS.FieldByName('Ang2'));
  D.Ang3 := FieldAsFloatOrNaN(DS.FieldByName('Ang3'));

  D.V12  := FieldAsFloatOrNaN(DS.FieldByName('V12'));
  D.V23  := FieldAsFloatOrNaN(DS.FieldByName('V23'));
  D.V31  := FieldAsFloatOrNaN(DS.FieldByName('V31'));

  D.Freq   := FieldAsFloatOrNaN(DS.FieldByName('Freq'));
  D.TotAct := FieldAsFloatOrNaN(DS.FieldByName('TotAct'));
  D.TotRec := FieldAsFloatOrNaN(DS.FieldByName('TotRec'));
  D.TotApp := FieldAsFloatOrNaN(DS.FieldByName('TotApp'));
  D.TotPF  := FieldAsFloatOrNaN(DS.FieldByName('TotPF'));
  D.TotAng := FieldAsFloatOrNaN(DS.FieldByName('TotAng'));

  D.SumI   := FieldAsFloatOrNaN(DS.FieldByName('SumI'));
  D.AvgVLN := FieldAsFloatOrNaN(DS.FieldByName('AvgVLN'));
  D.AvgVLL := FieldAsFloatOrNaN(DS.FieldByName('AvgVLL'));
  D.AvgI   := FieldAsFloatOrNaN(DS.FieldByName('AvgI'));
  D.INeut  := FieldAsFloatOrNaN(DS.FieldByName('INeut'));

  D.ThdV1   := FieldAsFloatOrNaN(DS.FieldByName('ThdV1'));
  D.ThdV2   := FieldAsFloatOrNaN(DS.FieldByName('ThdV2'));
  D.ThdV3   := FieldAsFloatOrNaN(DS.FieldByName('ThdV3'));
  D.ThdI1   := FieldAsFloatOrNaN(DS.FieldByName('ThdI1'));
  D.ThdI2   := FieldAsFloatOrNaN(DS.FieldByName('ThdI2'));
  D.ThdI3   := FieldAsFloatOrNaN(DS.FieldByName('ThdI3'));
  D.ThdVAvg := FieldAsFloatOrNaN(DS.FieldByName('ThdVAvg'));
  D.ThdIAvg := FieldAsFloatOrNaN(DS.FieldByName('ThdIAvg'));

  D.TotActEng := FieldAsFloatOrNaN(DS.FieldByName('TotActEng'));
  D.TotRecEng := FieldAsFloatOrNaN(DS.FieldByName('TotRecEng'));
  D.TotAppEng := FieldAsFloatOrNaN(DS.FieldByName('TotAppEng'));

  Result := True;
end;

function TTh_RWriteElec.SendOneToRemote(const D: TTPElec): Boolean;
begin
  Result := False;

  if (WConnR = nil) or (QryR = nil) then
    Exit;

  ReconnectIfNeeded;
  if not WConnR.Connected then
    Exit;

  // 필수
  QryR.ParamByName('p_TblName').AsString := D.TblName;
  QryR.ParamByName('p_Rec').AsDateTime   := D.Rec;

  // NULL 처리
  BindFloatOrNull(QryR, 'p_V1n', D.V1n);   BindFloatOrNull(QryR, 'p_V2n', D.V2n);   BindFloatOrNull(QryR, 'p_V3n', D.V3n);
  BindFloatOrNull(QryR, 'p_I1',  D.I1);    BindFloatOrNull(QryR, 'p_I2',  D.I2);    BindFloatOrNull(QryR, 'p_I3',  D.I3);

  BindFloatOrNull(QryR, 'p_Act1', D.Act1); BindFloatOrNull(QryR, 'p_Act2', D.Act2); BindFloatOrNull(QryR, 'p_Act3', D.Act3);
  BindFloatOrNull(QryR, 'p_Rec1', D.Rec1); BindFloatOrNull(QryR, 'p_Rec2', D.Rec2); BindFloatOrNull(QryR, 'p_Rec3', D.Rec3);
  BindFloatOrNull(QryR, 'p_App1', D.App1); BindFloatOrNull(QryR, 'p_App2', D.App2); BindFloatOrNull(QryR, 'p_App3', D.App3);

  BindFloatOrNull(QryR, 'p_pf1',  D.pf1);  BindFloatOrNull(QryR, 'p_pf2',  D.pf2);  BindFloatOrNull(QryR, 'p_pf3',  D.pf3);
  BindFloatOrNull(QryR, 'p_Ang1', D.Ang1); BindFloatOrNull(QryR, 'p_Ang2', D.Ang2); BindFloatOrNull(QryR, 'p_Ang3', D.Ang3);

  BindFloatOrNull(QryR, 'p_V12', D.V12);   BindFloatOrNull(QryR, 'p_V23', D.V23);   BindFloatOrNull(QryR, 'p_V31', D.V31);

  BindFloatOrNull(QryR, 'p_Freq', D.Freq);
  BindFloatOrNull(QryR, 'p_TotAct', D.TotAct);
  BindFloatOrNull(QryR, 'p_TotRec', D.TotRec);
  BindFloatOrNull(QryR, 'p_TotApp', D.TotApp);
  BindFloatOrNull(QryR, 'p_TotPF',  D.TotPF);
  BindFloatOrNull(QryR, 'p_TotAng', D.TotAng);

  BindFloatOrNull(QryR, 'p_SumI',   D.SumI);
  BindFloatOrNull(QryR, 'p_AvgVLN', D.AvgVLN);
  BindFloatOrNull(QryR, 'p_AvgVLL', D.AvgVLL);
  BindFloatOrNull(QryR, 'p_AvgI',   D.AvgI);
  BindFloatOrNull(QryR, 'p_INeut',  D.INeut);

  BindFloatOrNull(QryR, 'p_ThdV1', D.ThdV1); BindFloatOrNull(QryR, 'p_ThdV2', D.ThdV2); BindFloatOrNull(QryR, 'p_ThdV3', D.ThdV3);
  BindFloatOrNull(QryR, 'p_ThdI1', D.ThdI1); BindFloatOrNull(QryR, 'p_ThdI2', D.ThdI2); BindFloatOrNull(QryR, 'p_ThdI3', D.ThdI3);
  BindFloatOrNull(QryR, 'p_ThdVAvg', D.ThdVAvg);
  BindFloatOrNull(QryR, 'p_ThdIAvg', D.ThdIAvg);

  BindFloatOrNull(QryR, 'p_TotActEng', D.TotActEng);
  BindFloatOrNull(QryR, 'p_TotRecEng', D.TotRecEng);
  BindFloatOrNull(QryR, 'p_TotAppEng', D.TotAppEng);

  try
    QryR.ExecSQL;
    Result := True;
  except
    on E: Exception do
    begin
      SendLog(FLogProc, etError, 'RWriteElec',
        'Remote SaveElecData 호출 오류 (Tbl=' + D.TblName + ', Rec=' + FormatDateTime('yyyy-mm-dd hh:nn:ss', D.Rec) + ')',
        E.Message);
      Result := False;
    end;
  end;
end;

function TTh_RWriteElec.MarkSentLocal(const D: TTPElec; const QID: Int64): Boolean;
begin
  Result := False;

  if (WConnL = nil) or (QryLMark = nil) then
    Exit;

  ReconnectIfNeeded;
  if not WConnL.Connected then
    Exit;

  try
    if USE_PK_MARK then
    begin
      QryLMark.ParamByName('id').AsLargeInt := QID;
    end
    else
    begin
      QryLMark.ParamByName('tbl_name').AsString := D.TblName;
      QryLMark.ParamByName('Rec').AsDateTime    := D.Rec;
    end;

    QryLMark.ExecSQL;
    Result := (QryLMark.RowsAffected > 0);
  except
    on E: Exception do
    begin
      SendLog(FLogProc, etError, 'RWriteElec',
        'Local q_elec sent_at 갱신 실패 (Tbl=' + D.TblName + ', Rec=' + FormatDateTime('yyyy-mm-dd hh:nn:ss', D.Rec) + ')',
        E.Message);
      Result := False;
    end;
  end;
end;

function TTh_RWriteElec.FetchBatch(out RowsFetched: Integer): Boolean;
begin
  RowsFetched := 0;
  Result := False;

  if (WConnL = nil) or (QryLFetch = nil) then
    Exit;

  ReconnectIfNeeded;
  if not WConnL.Connected then
    Exit;

  try
    if QryLFetch.Active then
      QryLFetch.Close;

    QryLFetch.Open;

    // UniDAC의 RecordCount는 설정/옵션에 따라 0 또는 -1이 될 수 있으므로,
    // 확실한 판단은 IsEmpty로 한다.
    if QryLFetch.IsEmpty then
      RowsFetched := 0
    else
    begin
      // 대략적인 값 (LIMIT 이므로 최대 FETCH_LIMIT)
      try
        RowsFetched := QryLFetch.RecordCount;
        if RowsFetched < 0 then RowsFetched := FETCH_LIMIT;
      except
        RowsFetched := FETCH_LIMIT;
      end;
    end;

    Result := True;
  except
    on E: Exception do
    begin
      SendLog(FLogProc, etError, 'RWriteElec', 'Local q_elec Fetch(Open) 실패', E.Message);
      Result := False;
    end;
  end;
end;

procedure TTh_RWriteElec.Execute;
var
  RowsFetched: Integer;
  D: TTPElec;
  QID: Int64;
  SentOK, MarkOK: Boolean;
  SentCount, LoopCount: Integer;
  LastStatAt: TDateTime;
  Busy: Boolean;
begin
  Dm.RDbErr := False;
  SentCount := 0;
  LoopCount := 0;
  LastStatAt := Now;

  while not Terminated do
  begin
    if StopRequested then
      Break;

    Inc(LoopCount);
    Busy := False;

    RowsFetched := 0;
    if not FetchBatch(RowsFetched) then
    begin
      Sleep(LOCAL_FAIL_BACKOFF_MS);
      Continue;
    end;

    if (RowsFetched <= 0) or QryLFetch.IsEmpty then
    begin
      Sleep(POLL_IDLE_MS);
      Continue;
    end;

    // 배치 처리
    Busy := True;
    QryLFetch.First;
    while (not QryLFetch.Eof) and (not StopRequested) do
    begin
      if not ReadRowToElecData(QryLFetch, D, QID) then
      begin
        QryLFetch.Next;
        Continue;
      end;

      // 1) Remote 전송
      SentOK := SendOneToRemote(D);
      if SentOK then
      begin
        // 2) Local 마킹
        MarkOK := MarkSentLocal(D, QID);
        if not MarkOK then
        begin
          SendLog(FLogProc, etWarning, 'RWriteElec',
            'Remote 저장 성공했지만 Local sent_at 마킹 실패 (중복 전송 가능)',
            D.TblName + ' ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', D.Rec));
        end
        else
          Inc(SentCount);
      end
      else
      begin
        // Remote 실패 → 과도 재시도 방지
        Sleep(REMOTE_FAIL_BACKOFF_MS);
        Break; // batch 중단 후 다음 loop에서 재시도
      end;

      QryLFetch.Next;
      Sleep(POLL_BUSY_MS);
    end;

    // Cursor 닫기(장시간 Active 유지 방지)
    try
      if QryLFetch.Active then
        QryLFetch.Close;
    except
      // ignore
    end;

    // 감시용 주기 로그(5분마다)
    if MinutesBetween(Now, LastStatAt) >= 5 then
    begin
      SendLog(FLogProc, etInfo, 'RWriteElec',
        Format('STAT %s Loop=%d Sent=%d Busy=%s LastBatch=%d',
          [NowStr, LoopCount, SentCount, BoolToStr(Busy, True), RowsFetched]), '');
      LastStatAt := Now;
    end;

    // Busy였던 경우(큐가 있었던 경우) 바로 다음 loop로 넘어가되,
    // 완전한 Busy loop를 피하기 위해 아주 짧게 yield
    if Busy then
      Sleep(1);
  end;
end;

end.

