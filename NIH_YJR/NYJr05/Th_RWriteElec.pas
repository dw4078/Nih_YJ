unit Th_RWriteElec;

interface

uses
  CommonTypes, DtMdl, CommonLog,
  System.Classes, System.SysUtils, System.SyncObjs, System.Generics.Collections,
  Math, DateUtils,
  DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider;

type
  TTh_RWriteElec = class(TThread)
  private
    WConn: TUniConnection;
    WQry:  TUniQuery;         // StoredProc 대신 CALL 쿼리 사용
    FLogProc: TLogProc;
    FStopEvent: TEvent;

    procedure PrepareCallSQL;     // 48개 파라미터가 모두 명시된 CALL 문 준비
    procedure ReconnectIfNeeded;
    procedure WriteToDatabase(const Data: TTPElec);
    procedure BindFloatOrNull(const PName: string; const V: Single);
  protected
    procedure Execute; override;
  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TTh_RWriteElec }

constructor TTh_RWriteElec.Create(ALogProc: TLogProc);
begin
  inherited Create(False);   // 바로 실행
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');

  WConn := TUniConnection.Create(nil);
  with WConn do
  begin
    ProviderName := 'MySQL';
    Server       := RDb_IP;         // DtMdl에 정의된 원격 DB IP
    Database     := 'yj2503';
    Username     := 'yj2503';
    Password     := '*yj2503';
    Port         := MySQL_PORT;
    LoginPrompt  := False;
    try
      Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'RWriteElec', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  WQry := TUniQuery.Create(nil);
  WQry.Connection := WConn;
  PrepareCallSQL;     // SQL.Text 설정 및 Prepare
end;

destructor TTh_RWriteElec.Destroy;
begin
  FStopEvent.SetEvent;
  FreeAndNil(WQry);
  FreeAndNil(WConn);
  FreeAndNil(FStopEvent);
  inherited;
end;

procedure TTh_RWriteElec.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_RWriteElec.PrepareCallSQL;
begin
  // 48개 파라미터를 모두 명시한 CALL 문 (순서 반드시 SP 정의와 동일)
  WQry.SQL.Text :=
    'CALL yj2503.SaveElecData(' +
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
    WQry.Prepare;
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'RWriteElec', 'SaveElecData Prepare 실패', E.Message);
  end;
end;

procedure TTh_RWriteElec.ReconnectIfNeeded;
begin
  if not Assigned(WConn) then
    Exit;
  if not WConn.Connected then
  begin
    try
      WConn.Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'RWriteElec', 'WConn 재연결 실패', E.Message);
    end;
  end;
end;

procedure TTh_RWriteElec.BindFloatOrNull(const PName: string; const V: Single);
begin
  if IsNan(V) then
    WQry.ParamByName(PName).Clear
  else
    WQry.ParamByName(PName).AsFloat := V;
end;

procedure TTh_RWriteElec.Execute;
var
  Data: TTPElec;
begin
  Dm.RDbErr := False;

  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.RQueElec[0].QueueSize > 0) then
    begin
      if Dm.RQueElec[0].QueueSize > 1000 then
        SendLog(FLogProc, etWarning, 'RWriteElec', '큐 적재량 과다', IntToStr(Dm.RQueElec[0].QueueSize));

      if Dm.RQueElec[0].PopItem(Data) = wrSignaled then
      begin
        try
          WriteToDatabase(Data);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'RWriteElec', 'Remote DB 저장 오류', E.Message);
        end;
      end;
    end
    else
      Sleep(10);

    if FStopEvent.WaitFor(100) = wrSignaled then
      Break;
  end;
end;

procedure TTh_RWriteElec.WriteToDatabase(const Data: TTPElec);
var
  STime, ETime: TDateTime;
begin
  if (WConn = nil) or (WQry = nil) then
  begin
    SendLog(FLogProc, etError, 'RWriteElec', 'WriteToDatabase 실패', 'WConn 또는 WQry is nil');
    Exit;
  end;

  ReconnectIfNeeded;
  if not WConn.Connected then Exit;

  STime := Now; // 성능 측정용 시작 시간

  try
    // 이름 그대로 바인딩
    WQry.ParamByName('p_TblName').AsString := Data.TblName;
    WQry.ParamByName('p_Rec').AsDateTime   := Data.Rec;

    BindFloatOrNull('p_V1n', Data.V1n);   BindFloatOrNull('p_V2n', Data.V2n);   BindFloatOrNull('p_V3n', Data.V3n);
    BindFloatOrNull('p_I1',  Data.I1);    BindFloatOrNull('p_I2',  Data.I2);    BindFloatOrNull('p_I3',  Data.I3);

    BindFloatOrNull('p_Act1', Data.Act1); BindFloatOrNull('p_Act2', Data.Act2); BindFloatOrNull('p_Act3', Data.Act3);
    BindFloatOrNull('p_Rec1', Data.Rec1); BindFloatOrNull('p_Rec2', Data.Rec2); BindFloatOrNull('p_Rec3', Data.Rec3);
    BindFloatOrNull('p_App1', Data.App1); BindFloatOrNull('p_App2', Data.App2); BindFloatOrNull('p_App3', Data.App3);

    BindFloatOrNull('p_pf1', Data.pf1);   BindFloatOrNull('p_pf2', Data.pf2);   BindFloatOrNull('p_pf3', Data.pf3);
    BindFloatOrNull('p_Ang1', Data.Ang1); BindFloatOrNull('p_Ang2', Data.Ang2); BindFloatOrNull('p_Ang3', Data.Ang3);

    BindFloatOrNull('p_V12', Data.V12);   BindFloatOrNull('p_V23', Data.V23);   BindFloatOrNull('p_V31', Data.V31);

    BindFloatOrNull('p_Freq', Data.Freq);
    BindFloatOrNull('p_TotAct', Data.TotAct); BindFloatOrNull('p_TotRec', Data.TotRec);
    BindFloatOrNull('p_TotApp', Data.TotApp); BindFloatOrNull('p_TotPF', Data.TotPF); BindFloatOrNull('p_TotAng', Data.TotAng);

    BindFloatOrNull('p_SumI', Data.SumI);
    BindFloatOrNull('p_AvgVLN', Data.AvgVLN); BindFloatOrNull('p_AvgVLL', Data.AvgVLL);
    BindFloatOrNull('p_AvgI', Data.AvgI);     BindFloatOrNull('p_INeut', Data.INeut);

    BindFloatOrNull('p_ThdV1', Data.ThdV1); BindFloatOrNull('p_ThdV2', Data.ThdV2); BindFloatOrNull('p_ThdV3', Data.ThdV3);
    BindFloatOrNull('p_ThdI1', Data.ThdI1); BindFloatOrNull('p_ThdI2', Data.ThdI2); BindFloatOrNull('p_ThdI3', Data.ThdI3);
    BindFloatOrNull('p_ThdVAvg', Data.ThdVAvg); BindFloatOrNull('p_ThdIAvg', Data.ThdIAvg);

    BindFloatOrNull('p_TotActEng', Data.TotActEng);
    BindFloatOrNull('p_TotRecEng', Data.TotRecEng);
    BindFloatOrNull('p_TotAppEng', Data.TotAppEng);

    WQry.ExecSQL;

    ETime := Now;
    if MilliSecondsBetween(ETime, STime) > 3000 then
      SendLog(FLogProc, etWarning, 'RWriteElec', 'DB 저장 지연',
        FormatFloat('0.0', MilliSecondsBetween(ETime, STime) / 1000) + '초');
  except
    on E: Exception do
      SendLog(FLogProc, etError,
        'RWriteElec', 'SaveElecData 호출 오류 (Tbl=' + Data.TblName + ')', E.Message);
  end;
end;

end.

