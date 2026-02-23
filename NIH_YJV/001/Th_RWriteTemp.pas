unit Th_RWriteTemp;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl;

type
  TTh_RWriteTemp = class(TThread)
  private
    WConn: TUniConnection;
    WQry : TUniQuery;

    FQueue: TThreadedQueue<TTPTemp>;
    FLogProc: TLogProc;
    FStopEvent: TEvent;

    procedure WriteToDatabase(const Data: TTPTemp);
    procedure SendLog(EventType: TLogEventType; const Msg, Data: string);
  protected
    procedure Execute; override;
  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TTh_WriteTemp }

constructor TTh_RWriteTemp.Create(ALogProc: TLogProc);
begin
  inherited Create(False); // 바로 실행
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');
end;

destructor TTh_RWriteTemp.Destroy;
begin
  WQry.Free;
  WConn.Free;
  FStopEvent.Free;
  inherited;
end;

procedure TTh_RWriteTemp.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_RWriteTemp.Execute;
var
  Data: TTPTemp;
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
      Dm.RDbErr := true;
      Exit;
    end;

  end;

  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.RQueTemp[0].QueueSize > 0) then
    begin
      if Dm.RQueTemp[0].PopItem(Data) = wrSignaled then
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

procedure TTh_RWriteTemp.WriteToDatabase(const Data: TTPTemp);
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
    'INSERT INTO %s (Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5, TEMP6, TEMP7, TEMP8, TEMP9, TEMP10) ' +
    'VALUES (:Rec, :TEMP1, :TEMP2, :TEMP3, :TEMP4, :TEMP5, :TEMP6, :TEMP7, :TEMP8, :TEMP9, :TEMP10)',[Data.TblName]);

    WQry.SQL.Text := SQL;
    WQry.Prepared := True;

    WQry.ParamByName('Rec').AsDateTime := Data.Rec;

    WQry.ParamByName('TEMP1').AsFloat := Data.TEMP1;
    WQry.ParamByName('TEMP2').AsFloat := Data.TEMP2;
    WQry.ParamByName('TEMP3').AsFloat := Data.TEMP3;
    WQry.ParamByName('TEMP4').AsFloat := Data.TEMP4;
    WQry.ParamByName('TEMP5').AsFloat := Data.TEMP5;
    WQry.ParamByName('TEMP6').AsFloat := Data.TEMP6;
    WQry.ParamByName('TEMP7').AsFloat := Data.TEMP7;
    WQry.ParamByName('TEMP8').AsFloat := Data.TEMP8;
    WQry.ParamByName('TEMP9').AsFloat := Data.TEMP9;
    WQry.ParamByName('TEMP10').AsFloat:= Data.TEMP10;

    WQry.Execute;
  except
    on E: Exception do
      SendLog(etError, 'Remote Temp Data Save Error : ' + Data.TblName, E.Message);

  end;

  SendLog(etReport, 'DB 저장 성공', Data.TblName);
  SendLog(etReport, Format('LQueTemp size %d',[Dm.LQueTemp[0].QueueSize]), '');

end;

procedure TTh_RWriteTemp.SendLog(EventType: TLogEventType; const Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, 'WriteTemp', Msg, Data));
end;

end.


