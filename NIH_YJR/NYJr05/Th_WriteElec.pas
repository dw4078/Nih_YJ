unit Th_WriteElec;

interface

uses
  CommonTypes, DtMdl, CommonLog,
  System.Classes, System.SysUtils, SyncObjs, DBAccess, Generics.Collections,
  Math, DateUtils, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider;

type
  TTh_WriteElec = class(TThread)
  private
    WConn: TUniConnection;
    WProc: TUniStoredProc;

    FLogProc: TLogProc;
    FStopEvent: TEvent;

    procedure WriteToDatabase(const Data: TTPElec);
    procedure BindFloatOrNull(const PName: string; const V: Single);
    procedure TTPElecToString(var s1, s2, s3: string; const AData: TTPElec);
    procedure DefineParams; // 파라미터 수동 정의(1회)
  protected
    procedure Execute; override;
  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TTh_WriteElec }

constructor TTh_WriteElec.Create(ALogProc: TLogProc);
begin
  inherited Create(False); // 바로 실행
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');

  // 로컬 MySQL 연결 (필요시 Database만 다른 스키마명으로 변경)
  WConn := TUniConnection.Create(nil);
  with WConn do
  begin
    ProviderName := 'MySQL';
    Server := 'localhost';
    Database := 'yj2503';     // <- 다른 DB에서 사용 시 이 값만 바꾸면 됩니다
    Username := 'yj2503';
    Password := '*yj2503';
    Port := MySQL_PORT;
    LoginPrompt := False;
    try
      Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'WriteElec', 'InitConn: 로컬 DB 연결 실패', E.Message);
    end;
  end;

  // 저장 프로시저 호출 컴포넌트
  WProc := TUniStoredProc.Create(nil);
  WProc.Connection := WConn;
  WProc.StoredProcName := 'SaveElecData';  // ← 스키마 접두어 제거

  DefineParams;

  try
    WProc.Prepare;
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'WriteElec', 'SaveElecData Prepare 실패', E.Message);
  end;
end;

destructor TTh_WriteElec.Destroy;
begin
  FStopEvent.SetEvent;
  try
    if Assigned(WProc) and WProc.Prepared then
      WProc.UnPrepare;
  except
  end;
  FreeAndNil(WProc);
  FreeAndNil(WConn);
  inherited;
end;

procedure TTh_WriteElec.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_WriteElec.DefineParams;
  procedure AddIn(const AName: string; AType: TFieldType; ASize: Integer = 0);
  var
    P: TParam;
  begin
    P := WProc.Params.AddParameter;   // ← AddParameter 사용
    P.ParamType := ptInput;
    P.DataType  := AType;
    P.Name := AName;             // Name 대신 ParamName 권장
    if ASize > 0 then
      P.Size := ASize;                // 문자열 계열만 Size 지정
  end;
begin
 WProc.Params.Clear;

  AddIn('p_TblName', ftString, 255);  // VARCHAR(255)
  AddIn('p_Rec',     ftDateTime);

  AddIn('p_V1n', ftFloat);  AddIn('p_V2n', ftFloat);  AddIn('p_V3n', ftFloat);
  AddIn('p_I1',  ftFloat);  AddIn('p_I2',  ftFloat);  AddIn('p_I3',  ftFloat);

  AddIn('p_Act1', ftFloat); AddIn('p_Act2', ftFloat); AddIn('p_Act3', ftFloat);
  AddIn('p_Rec1', ftFloat); AddIn('p_Rec2', ftFloat); AddIn('p_Rec3', ftFloat);
  AddIn('p_App1', ftFloat); AddIn('p_App2', ftFloat); AddIn('p_App3', ftFloat);

  AddIn('p_pf1', ftFloat);  AddIn('p_pf2', ftFloat);  AddIn('p_pf3', ftFloat);
  AddIn('p_Ang1', ftFloat); AddIn('p_Ang2', ftFloat); AddIn('p_Ang3', ftFloat);

  AddIn('p_V12', ftFloat);  AddIn('p_V23', ftFloat);  AddIn('p_V31', ftFloat);

  AddIn('p_Freq',   ftFloat);
  AddIn('p_TotAct', ftFloat); AddIn('p_TotRec', ftFloat);
  AddIn('p_TotApp', ftFloat); AddIn('p_TotPF',  ftFloat); AddIn('p_TotAng', ftFloat);

  AddIn('p_SumI',   ftFloat);
  AddIn('p_AvgVLN', ftFloat); AddIn('p_AvgVLL', ftFloat);
  AddIn('p_AvgI',   ftFloat); AddIn('p_INeut',  ftFloat);

  AddIn('p_ThdV1', ftFloat); AddIn('p_ThdV2', ftFloat); AddIn('p_ThdV3', ftFloat);
  AddIn('p_ThdI1', ftFloat); AddIn('p_ThdI2', ftFloat); AddIn('p_ThdI3', ftFloat);
  AddIn('p_ThdVAvg', ftFloat); AddIn('p_ThdIAvg', ftFloat);

  AddIn('p_TotActEng', ftFloat);
  AddIn('p_TotRecEng', ftFloat);
  AddIn('p_TotAppEng', ftFloat);
end;

procedure TTh_WriteElec.BindFloatOrNull(const PName: string; const V: Single);
begin
  if IsNan(V) then
    WProc.ParamByName(PName).Clear
  else
    WProc.ParamByName(PName).AsFloat := V;
end;

procedure TTh_WriteElec.Execute;
var
  Data: TTPElec;
begin
  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.LQueElec[0].QueueSize > 0) then
    begin
      if Dm.LQueElec[0].QueueSize > 1000 then
        SendLog(FLogProc, etWarning, 'WriteElec', '큐 적재량 과다', IntToStr(Dm.LQueElec[0].QueueSize));

      if Dm.LQueElec[0].PopItem(Data) = wrSignaled then
        try
          WriteToDatabase(Data);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'WriteElec', 'Local DB 저장 오류', E.Message);
        end;
    end
    else
      Sleep(10);

    if FStopEvent.WaitFor(100) = wrSignaled then
      Break;
  end;
end;

procedure TTh_WriteElec.TTPElecToString(Var s1, s2, s3: string; const AData: TTPElec);
begin
  S1 := Format(
    '#1 TblName=%s, Rec=%s, V1n=%.2f, V2n=%.2f, V3n=%.2f, I1=%.2f, I2=%.2f, I3=%.2f,' +
    'Act1=%.2f, Act2=%.2f, Act3=%.2f, Rec1=%.2f, Rec2=%.2f, Rec3=%.2f, App1=%.2f,' +
    'App2=%.2f, App3=%.2f',
    [AData.TblName,FormatDateTime('yyyy-mm-dd hh:nn:ss', AData.Rec),
     AData.V1n, AData.V2n, AData.V3n, AData.I1, AData.I2, AData.I3, AData.Act1,
     AData.Act2, AData.Act3, AData.Rec1, AData.Rec2, AData.Rec3, AData.App1,
     AData.App2, AData.App3 ]);

  S2 := Format(
    ',pf1=%.2f, pf2=%.2f, pf3=%.2f, Ang1=%.2f, Ang2=%.2f, Ang3=%.2f, V12=%.2f, ' +
    'V23=%.2f, V31=%.2f, Freq=%.2f, TotAct=%.2f, TotRec=%.2f, TotApp=%.2f, ' +
    'TotPF=%.2f, TotAng=%.2f, SumI=%.2f',
    [AData.pf1, AData.pf2, AData.pf3, AData.Ang1, AData.Ang2, AData.Ang3, AData.V12,
     AData.V23, AData.V31, AData.Freq, AData.TotAct, AData.TotRec, AData.TotApp,
     AData.TotPF, AData.TotAng, AData.SumI]);

  S3 := Format(
    ',AvgVLN=%.2f, AvgVLL=%.2f, AvgI=%.2f, INeut=%.2f, ThdV1=%.2f, ThdV2=%.2f, ' +
    'ThdV3=%.2f, ThdI1=%.2f, ThdI2=%.2f, ThdI3=%.2f, ThdVAvg=%.2f, ThdIAvg=%.2f, ' +
    'TotActEng=%.2f TotRecEng=%.2f TotAppEng=%.2f',
    [AData.AvgVLN, AData.AvgVLL, AData.AvgI, AData.INeut, AData.ThdV1, AData.ThdV2,
     AData.ThdV3, AData.ThdI1, AData.ThdI2, AData.ThdI3, AData.ThdVAvg, AData.ThdIAvg,
     AData.TotActEng, AData.TotRecEng, AData.TotAppEng]);
end;


procedure TTh_WriteElec.WriteToDatabase(const Data: TTPElec);
var
  STime, ETime: TDateTime;
  E1, E2, E3: string;
begin
  if not Assigned(WConn) or not Assigned(WProc) then
  begin
    SendLog(FLogProc, etError, 'WriteElec', 'WriteToDatabase 실패', 'WConn 또는 WProc is nil');
    Exit;
  end;

  if not WConn.Connected then
  begin
    try
      WConn.Connect;
    except
      on E: Exception do
      begin
        SendLog(FLogProc, etError, 'WriteElec', 'WConn 재연결 실패', E.Message);
        Exit;
      end;
    end;
  end;

  STime := Now;  // [개선] DB 저장 시간 측정 시작

  try
    // (선택) 로깅
    TTPElecToString(E1, E2, E3, Data);
    SendLog(FLogProc, etReport, 'WriteElec', 'TPElec :' + E1 + E2 + E3, '');

    with WProc do
    begin
      ParamByName('p_TblName').AsString := Data.TblName;
      ParamByName('p_Rec').AsDateTime   := Data.Rec;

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

      ExecProc;
    end;


    ETime := Now;
    if MilliSecondsBetween(ETime, STime) > 3000 then
      // [개선] DB 저장 지연 경고 로그
      SendLog(FLogProc, etWarning, 'WriteFlow', 'DB 저장 지연',
        FormatFloat('0.0', MilliSecondsBetween(ETime, STime) / 1000) + '초');
  except
   on E: Exception do
      SendLog(FLogProc, etError,
        'WriteElec', 'SaveElecData 호출 오류 (Tbl=' + Data.TblName + ')', E.Message);
  end;
end;


end.



