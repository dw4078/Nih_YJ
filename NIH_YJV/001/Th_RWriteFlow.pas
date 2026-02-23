unit Th_RWriteFlow;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl;

type
  TTh_RWriteFlow = class(TThread)
  private
    WConn: TUniConnection;
    WQry : TUniQuery;

    FQueue: TThreadedQueue<TTPFlow>;
    FLogProc: TLogProc;
    FStopEvent: TEvent;

    procedure WriteToDatabase(const Data: TTPFlow);
    procedure SendLog(EventType: TLogEventType; const Msg, Data: string);
  protected
    procedure Execute; override;
  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TTh_WriteFlow }

constructor TTh_RWriteFlow.Create(ALogProc: TLogProc);
begin
  inherited Create(False); // 바로 실행
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');
end;

destructor TTh_RWriteFlow.Destroy;
begin
  WQry.Free;
  WConn.Free;
  FStopEvent.Free;
  inherited;
end;

procedure TTh_RWriteFlow.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_RWriteFlow.Execute;
var
  Data: TTPFlow;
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
      SendLog(etError, 'Remote DB 연결 오류', E.Message);
      Dm.RDbErr := True;
      Exit;
    end;

  end;

  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.RQueFlow[0].QueueSize > 0) then
    begin
      if Dm.RQueFlow[0].PopItem(Data) = wrSignaled then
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

procedure TTh_RWriteFlow.WriteToDatabase(const Data: TTPFlow);
var
  SQL: string;
begin
  try
    WQry.Connection := WConn;
  
    SendLog(etReport, 'Target Table : ' + Data.TblName, '');
    if (Data.TblName = '') then
    begin
      SendLog(etError, 'Data Tablename is blank, Data saving process fault!!', '');
      Exit;
    end;
  
    SQL := Format(
    'INSERT INTO %s (Rec, Flow1, Flow2, Flow3, Flow4, Flow5, Ec, Ph) ' +
    'VALUES (:Rec, :Flow1, :Flow2, :Flow3, :Flow4, :Flow5, :Ec, :Ph)',[Data.TblName]);
  
    WQry.SQL.Text := SQL;
    WQry.Prepared := True;
  
    WQry.ParamByName('Rec').AsDateTime := Data.Rec;
  
    WQry.ParamByName('FLOW1').AsFloat := Data.FLOW1;
    WQry.ParamByName('FLOW2').AsFloat := Data.FLOW2;
    WQry.ParamByName('FLOW3').AsFloat := Data.FLOW3;
    WQry.ParamByName('FLOW4').AsFloat := Data.FLOW4;
    WQry.ParamByName('FLOW5').AsFloat := Data.FLOW5;
    WQry.ParamByName('EC').AsFloat := Data.EC;
    WQry.ParamByName('PH').AsFloat := Data.PH;
  
    WQry.Execute;
  except
    on E: Exception do
      SendLog(etError, 'Remote Flow Data Save Error : ' + Data.TblName, E.Message);

  end;

  SendLog(etReport, 'DB 저장 성공', Data.TblName);
  SendLog(etReport, Format('LQueFlow size %d',[Dm.LQueFlow[0].QueueSize]), '');

end;

procedure TTh_RWriteFlow.SendLog(EventType: TLogEventType; const Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, 'WriteFlow', Msg, Data));
end;

end.


