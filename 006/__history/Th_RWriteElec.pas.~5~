unit Th_RWriteElec;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl;

type
  TTh_RWriteElec = class(TThread)
  private
    WConn: TUniConnection;
    WQry : TUniQuery;

    FQueue: TThreadedQueue<TTPElec>;
    FLogProc: TLogProc;
    FStopEvent: TEvent;

    procedure WriteToDatabase(const Data: TTPElec);
    procedure SendLog(EventType: TLogEventType; const Msg, Data: string);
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
end;

destructor TTh_RWriteElec.Destroy;
begin
  WQry.Free;
  WConn.Free;
  FStopEvent.Free;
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
    WConn := TUniConnection.Create(nil);
    WConn.ProviderName := 'MySQL';
    WConn.Server := '14.42.209.171';
    WConn.Database := 'yj2503';
    WConn.Username := 'yj2503';
    WConn.Password := '*yj2503';
    WConn.Port := 3306;
    WConn.LoginPrompt := False;
    WConn.Connect;

    WQry := TUniQuery.Create(nil);
    WQry.Connection := WConn;

  Except
    on E: Exception do
    begin
      SendLog(etError, 'DB 연결 오류', E.Message);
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
            SendLog(etError, 'Remote DB 저장 오류', E.Message);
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
  try
   WQry.Connection := WConn;

    SendLog(etReport, 'Target Table : ' + Data.TblName, '');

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
    ':ThdVAvg, :ThdIAvg, :TotActEng, :TotRecEng, :TotAppEng)',[Data.TblName]);

    WQry.SQL.Text := SQL;
    WQry.Prepared := True;

    WQry.ParamByName('Rec').AsDateTime := Data.Rec;

    WQry.ParamByName('V1n').AsFloat := Data.V1n;
    WQry.ParamByName('V2n').AsFloat := Data.V2n;
    WQry.ParamByName('V3n').AsFloat := Data.V3n;
    WQry.ParamByName('I1').AsFloat  := Data.I1;
    WQry.ParamByName('I2').AsFloat  := Data.I2;
    WQry.ParamByName('I3').AsFloat  := Data.I3;
    WQry.ParamByName('Act1').AsFloat := Data.Act1;
    WQry.ParamByName('Act2').AsFloat := Data.Act2;
    WQry.ParamByName('Act3').AsFloat := Data.Act3;
    WQry.ParamByName('Rec1').AsFloat := Data.Rec1;
    WQry.ParamByName('Rec2').AsFloat := Data.Rec2;
    WQry.ParamByName('Rec3').AsFloat := Data.Rec3;
    WQry.ParamByName('App1').AsFloat := Data.App1;
    WQry.ParamByName('App2').AsFloat := Data.App2;
    WQry.ParamByName('App3').AsFloat := Data.App3;
    WQry.ParamByName('pf1').AsFloat  := Data.pf1;
    WQry.ParamByName('pf2').AsFloat  := Data.pf2;
    WQry.ParamByName('pf3').AsFloat  := Data.pf3;
    WQry.ParamByName('Ang1').AsFloat := Data.Ang1;
    WQry.ParamByName('Ang2').AsFloat := Data.Ang2;
    WQry.ParamByName('Ang3').AsFloat := Data.Ang3;
    WQry.ParamByName('V12').AsFloat  := Data.V12;
    WQry.ParamByName('V23').AsFloat  := Data.V23;
    WQry.ParamByName('V31').AsFloat  := Data.V31;
    WQry.ParamByName('Freq').AsFloat := Data.Freq;
    WQry.ParamByName('TotAct').AsFloat := Data.TotAct;
    WQry.ParamByName('TotRec').AsFloat := Data.TotRec;
    WQry.ParamByName('TotApp').AsFloat := Data.TotApp;
    WQry.ParamByName('TotPF').AsFloat  := Data.TotPF;
    WQry.ParamByName('TotAng').AsFloat := Data.TotAng;
    WQry.ParamByName('SumI').AsFloat   := Data.SumI;
    WQry.ParamByName('AvgVLN').AsFloat := Data.AvgVLN;
    WQry.ParamByName('AvgVLL').AsFloat := Data.AvgVLL;
    WQry.ParamByName('AvgI').AsFloat  := Data.AvgI;
    WQry.ParamByName('INeut').AsFloat := Data.INeut;
    WQry.ParamByName('ThdV1').AsFloat := Data.ThdV1;
    WQry.ParamByName('ThdV2').AsFloat := Data.ThdV2;
    WQry.ParamByName('ThdV3').AsFloat := Data.ThdV3;
    WQry.ParamByName('ThdI1').AsFloat := Data.ThdI1;
    WQry.ParamByName('ThdI2').AsFloat := Data.ThdI2;
    WQry.ParamByName('ThdI3').AsFloat := Data.ThdI3;
    WQry.ParamByName('ThdVAvg').AsFloat  := Data.ThdVAvg;
    WQry.ParamByName('ThdIAvg').AsFloat  := Data.ThdIAvg;
    WQry.ParamByName('TotActEng').AsFloat:= Data.TotActEng;
    WQry.ParamByName('TotRecEng').AsFloat:= Data.TotRecEng;
    WQry.ParamByName('TotAppEng').AsFloat:= Data.TotAppEng;

    WQry.Execute;
  except
    on E: Exception do
      SendLog(etError, 'Remote Electric Data Save Error : ' + Data.TblName, E.Message);

  end;

  SendLog(etReport, 'DB 저장 성공', Data.TblName);
  SendLog(etReport, Format('LQueElec size %d',[Dm.LQueElec[0].QueueSize]), '');
end;

procedure TTh_RWriteElec.SendLog(EventType: TLogEventType; const Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, 'WriteElec', Msg, Data));
end;

end.

