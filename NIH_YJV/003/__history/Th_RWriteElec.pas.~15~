unit Th_RWriteElec;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  CommonLog, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl, Math;

type
  TTh_RWriteElec = class(TThread)
  private
    WConnL: TUniConnection;
    WConnR: TUniConnection;
    FEventQry: TUniQuery;
    WQry : TUniQuery;

    FQueue: TThreadedQueue<TTPElec>;
    FLogProc: TLogProc;
    FStopEvent: TEvent;
    FPreparedTable: string;

    procedure WriteToDatabase(const Data: TTPElec);
//    procedure SendLog(EventType: TLogEventType; const Msg, Data: string);
    procedure PrepareQueryIfNeeded(const TblName: string);
  protected
    procedure Execute; override;
  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TTh_WriteElec }

constructor TTh_RWriteElec.Create(ALogProc: TLogProc);
begin
  inherited Create(False); // 바로 실행
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FPreparedTable := ''; // 반드시 초기화

  WConnL := TUniConnection.Create(nil);
  with WConnL do
  begin
    ProviderName := 'MySQL';
    Server := 'localhost';
    Database := 'yj2503';
    Username := 'yj2503';
    Password := '*yj2503';
    Port := MySQL_PORT;
    LoginPrompt := False;
    try
      Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'RWriteElec', 'InitConn: 로컬 DB 연결 실패', E.Message);
    end;
  end;

  WConnR := TUniConnection.Create(nil);
  with WConnR do
  begin
    ProviderName := 'MySQL';
    Server := RDb_IP; // ← 외부에서 주입하거나 상수
    Database := 'yj2503';
    Username := 'yj2503';
    Password := '*yj2503';
    Port := MySQL_PORT;
    LoginPrompt := False;
    try
      Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'RWriteElec', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  FEventQry := TUniQuery.Create(nil);

end;

destructor TTh_RWriteElec.Destroy;
begin
  WQry.Free;
  WConnL.Free;
  WConnR.Free;

  FEventQry.Free;
  inherited;
end;

procedure TTh_RWriteElec.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_RWriteElec.Execute;
var
  Data: TTPElec;
begin
  Dm.RDbErr := False;

  try
    WQry := TUniQuery.Create(nil);
    WQry.Connection := WConnR;
  Except
    on E: Exception do
    begin
      SendLog(FLogProc, etError, 'RWriteElec', 'DB 연결 오류', E.Message);
      Dm.RDbErr := True;
      Exit;
    end;
  end;

  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.RQueElec[0].QueueSize > 0) then
    begin
      if Dm.RQueElec[0].PopItem(Data) = wrSignaled then
        try
          WriteToDatabase(Data);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'RWriteElec', 'Remote DB 저장 오류', E.Message);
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
  SQL: string;
begin
  if not Assigned(WConnR) or not Assigned(WQry) then
  begin
    SendLog(FLogProc, etError, 'RWriteElec', 'WriteToDatabase 실패', 'WConnR 또는 WQry is nil');
    Exit;
  end;

  if not WConnR.Connected then
  begin
    try
      WConnR.Connect;
    except
      on E: Exception do
      begin
        SendLog(FLogProc, etError, 'RWriteElec', 'WConnR 재연결 실패', E.Message);
        Exit;
      end;
    end;
  end;

  if Trim(Data.TblName) = '' then
  begin
    SendAndLog(FLogProc, etError, 'RWriteElec', '잘못된 테이블명', 'TblName is empty', FEventQry, WConnL, WConnR);
    Exit;
  end;


  try
    WQry.Connection := WConnR;
    PrepareQueryIfNeeded(Data.TblName);

//    WQry.Connection := WConnR;
//    SendAndLog(FLogProc, etReport, 'Target Table : ' + Data.TblName, '');

//    SQL := Format(
//      'INSERT INTO %s (Rec, V1n, V2n, V3n, I1, I2, I3, Act1, Act2, Act3, Rec1, Rec2, Rec3, ' +
//      'App1, App2, App3, pf1, pf2, pf3, Ang1, Ang2, Ang3, V12, V23, V31,  ' +
//      'Freq, TotAct, TotRec, TotApp, TotPF, TotAng, SumI, AvgVLN, AvgVLL,  ' +
//      'AvgI, INeut, ThdV1, ThdV2, ThdV3, ThdI1, ThdI2, ThdI3,  ' +
//      'ThdVAvg, ThdIAvg, TotActEng, TotRecEng, TotAppEng) ' +

//      'VALUES (:Rec, :V1n, :V2n, :V3n, :I1, :I2, :I3, :Act1, :Act2, :Act3, :Rec1, :Rec2, :Rec3, ' +
//      ':App1, :App2, :App3, :pf1, :pf2, :pf3, :Ang1, :Ang2, :Ang3, :V12, :V23, :V31, ' +
//      ':Freq, :TotAct, :TotRec, :TotApp, :TotPF, :TotAng, :SumI, :AvgVLN, :AvgVLL,   ' +
//      ':AvgI, :INeut, :ThdV1, :ThdV2, :ThdV3, :ThdI1, :ThdI2, :ThdI3,  ' +
//      ':ThdVAvg, :ThdIAvg, :TotActEng, :TotRecEng, :TotAppEng)',[Data.TblName]);

//    WQry.SQL.Text := SQL;
    //WQry.Prepared := True;

   with WQry do
    begin
      ParamByName('Rec').AsDateTime := Data.Rec;

      if IsNan(Data.V1n) then ParamByName('V1n').Clear
      else ParamByName('V1n').AsFloat := Data.V1n;

      if IsNan(Data.V2n) then ParamByName('V2n').Clear
      else ParamByName('V2n').AsFloat := Data.V2n;

      if IsNan(Data.V3n) then ParamByName('V3n').Clear
      else ParamByName('V3n').AsFloat := Data.V3n;

      if IsNan(Data.I1) then ParamByName('I1').Clear
      else ParamByName('I1').AsFloat  := Data.I1;

      if IsNan(Data.I2) then ParamByName('I2').Clear
      else ParamByName('I2').AsFloat  := Data.I2;

      if IsNan(Data.I3) then ParamByName('I3').Clear
      else ParamByName('I3').AsFloat  := Data.I3;

      if IsNan(Data.Act1) then ParamByName('Act1').Clear
      else ParamByName('Act1').AsFloat := Data.Act1;

      if IsNan(Data.Act2) then ParamByName('Act2').Clear
      else ParamByName('Act2').AsFloat := Data.Act2;

      if IsNan(Data.Act3) then ParamByName('Act3').Clear
      else ParamByName('Act3').AsFloat := Data.Act3;

      if IsNan(Data.Rec1) then ParamByName('Rec1').Clear
      else ParamByName('Rec1').AsFloat := Data.Rec1;

      if IsNan(Data.Rec2) then ParamByName('Rec2').Clear
      else ParamByName('Rec2').AsFloat := Data.Rec2;

      if IsNan(Data.Rec3) then ParamByName('Rec3').Clear
      else ParamByName('Rec3').AsFloat := Data.Rec3;

      if IsNan(Data.App1) then ParamByName('App1').Clear
      else ParamByName('App1').AsFloat := Data.App1;

      if IsNan(Data.App2) then ParamByName('App2').Clear
      else ParamByName('App2').AsFloat := Data.App2;

      if IsNan(Data.App3) then ParamByName('App3').Clear
      else ParamByName('App3').AsFloat := Data.App3;

      if IsNan(Data.pf1) then ParamByName('pf1').Clear
      else ParamByName('pf1').AsFloat  := Data.pf1;

      if IsNan(Data.pf2) then ParamByName('pf2').Clear
      else ParamByName('pf2').AsFloat  := Data.pf2;

      if IsNan(Data.pf3) then ParamByName('pf3').Clear
      else ParamByName('pf3').AsFloat  := Data.pf3;

      if IsNan(Data.Ang1) then ParamByName('Ang1').Clear
      else ParamByName('Ang1').AsFloat := Data.Ang1;

      if IsNan(Data.Ang2) then ParamByName('Ang2').Clear
      else ParamByName('Ang2').AsFloat := Data.Ang2;

      if IsNan(Data.Ang3) then ParamByName('Ang3').Clear
      else ParamByName('Ang3').AsFloat := Data.Ang3;

      if IsNan(Data.V12) then ParamByName('V12').Clear
      else ParamByName('V12').AsFloat  := Data.V12;

      if IsNan(Data.V23) then ParamByName('V23').Clear
      else ParamByName('V23').AsFloat  := Data.V23;

      if IsNan(Data.V31) then ParamByName('V31').Clear
      else ParamByName('V31').AsFloat  := Data.V31;

      if IsNan(Data.Freq) then ParamByName('Freq').Clear
      else ParamByName('Freq').AsFloat := Data.Freq;

      if IsNan(Data.TotAct) then ParamByName('TotAct').Clear
      else ParamByName('TotAct').AsFloat := Data.TotAct;

      if IsNan(Data.TotRec) then ParamByName('TotRec').Clear
      else ParamByName('TotRec').AsFloat := Data.TotRec;

      if IsNan(Data.TotApp) then ParamByName('TotApp').Clear
      else ParamByName('TotApp').AsFloat := Data.TotApp;

      if IsNan(Data.TotPF) then ParamByName('TotPF').Clear
      else ParamByName('TotPF').AsFloat  := Data.TotPF;

      if IsNan(Data.TotAng) then ParamByName('TotAng').Clear
      else ParamByName('TotAng').AsFloat := Data.TotAng;

      if IsNan(Data.SumI) then ParamByName('SumI').Clear
      else ParamByName('SumI').AsFloat   := Data.SumI;

      if IsNan(Data.AvgVLN) then ParamByName('AvgVLN').Clear
      else ParamByName('AvgVLN').AsFloat := Data.AvgVLN;

      if IsNan(Data.AvgVLL) then ParamByName('AvgVLL').Clear
      else ParamByName('AvgVLL').AsFloat := Data.AvgVLL;

      if IsNan(Data.AvgI) then ParamByName('AvgI').Clear
      else ParamByName('AvgI').AsFloat  := Data.AvgI;

      if IsNan(Data.INeut) then ParamByName('INeut').Clear
      else ParamByName('INeut').AsFloat := Data.INeut;

      if IsNan(Data.ThdV1) then ParamByName('ThdV1').Clear
      else ParamByName('ThdV1').AsFloat := Data.ThdV1;

      if IsNan(Data.ThdV2) then ParamByName('ThdV2').Clear
      else ParamByName('ThdV2').AsFloat := Data.ThdV2;

      if IsNan(Data.ThdV3) then ParamByName('ThdV3').Clear
      else ParamByName('ThdV3').AsFloat := Data.ThdV3;

      if IsNan(Data.ThdI1) then ParamByName('ThdI1').Clear
      else ParamByName('ThdI1').AsFloat := Data.ThdI1;

      if IsNan(Data.ThdI2) then ParamByName('ThdI2').Clear
      else ParamByName('ThdI2').AsFloat := Data.ThdI2;

      if IsNan(Data.ThdI3) then ParamByName('ThdI3').Clear
      else ParamByName('ThdI3').AsFloat := Data.ThdI3;

      if IsNan(Data.ThdVAvg) then ParamByName('ThdVAvg').Clear
      else ParamByName('ThdVAvg').AsFloat  := Data.ThdVAvg;

      if IsNan(Data.ThdIAvg) then ParamByName('ThdIAvg').Clear
      else ParamByName('ThdIAvg').AsFloat  := Data.ThdIAvg;

      if IsNan(Data.TotActEng) then ParamByName('TotActEng').Clear
      else ParamByName('TotActEng').AsFloat:= Data.TotActEng;

      if IsNan(Data.TotRecEng) then ParamByName('TotRecEng').Clear
      else ParamByName('TotRecEng').AsFloat:= Data.TotRecEng;

      if IsNan(Data.TotAppEng) then ParamByName('TotAppEng').Clear
      else ParamByName('TotAppEng').AsFloat:= Data.TotAppEng;

    end;

    WQry.Execute;
  except
    on E: Exception do
      SendAndLog(FLogProc, etError, 'RWriteElec', 'Remote Electric Data Save Error : ' + Data.TblName, E.Message, FEventQry, WConnL, WConnR);

  end;

  SendAndLog(FLogProc, etInfo, 'RWriteElec', 'R-DB 저장 성공', Data.TblName, FEventQry, WConnL, WConnR);
  SendAndLog(FLogProc, etInfo, 'RWriteElec', Format('LQueElec size %d',[Dm.LQueElec[0].QueueSize]), '', FEventQry, WConnL, WConnR);
end;

procedure TTh_RWriteElec.PrepareQueryIfNeeded(const TblName: string);
var
  SQL: string;
begin
  if FPreparedTable = TblName then Exit;

  SQL := Format(
    'INSERT INTO %s (Rec, V1n, V2n, V3n, I1, I2, I3, Act1, Act2, Act3, Rec1, Rec2, Rec3, ' +
    'App1, App2, App3, pf1, pf2, pf3, Ang1, Ang2, Ang3, V12, V23, V31,  ' +
    'Freq, TotAct, TotRec, TotApp, TotPF, TotAng, SumI, AvgVLN, AvgVLL,  ' +
    'AvgI, INeut, ThdV1, ThdV2, ThdV3, ThdI1, ThdI2, ThdI3,  ' +
    'ThdVAvg, ThdIAvg, TotActEng, TotRecEng, TotAppEng) ' +

    'VALUES (:Rec, :V1n, :V2n, :V3n, :I1, :I2, :I3, :Act1, :Act2, :Act3, :Rec1, :Rec2, :Rec3, ' +
    ':App1, :App2, :App3, :pf1, :pf2, :pf3, :Ang1, :Ang2, :Ang3, :V12, :V23, :V31, ' +
    ':Freq, :TotAct, :TotRec, :TotApp, :TotPF, :TotAng, :SumI, :AvgVLN, :AvgVLL,   ' +
    ':AvgI, :INeut, :ThdV1, :ThdV2, :ThdV3, :ThdI1, :ThdI2, :ThdI3,  ' +
    ':ThdVAvg, :ThdIAvg, :TotActEng, :TotRecEng, :TotAppEng)',[TblName]);

  WQry.Close;
  WQry.SQL.Text := SQL;
  WQry.Prepare;

  FPreparedTable := TblName;
end;

{
procedure TTh_RWriteElec.SendLog(EventType: TLogEventType; const Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, 'WriteElec', Msg, Data));
end;
}

end.

