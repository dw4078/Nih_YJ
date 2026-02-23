unit Th_WriteFlow;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  CommonLog, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl, Math;

type
  TTh_WriteFlow = class(TThread)
  private
    WConnL: TUniConnection;
    WConnR: TUniConnection;
    FEventQry: TUniQuery;
    WQry : TUniQuery;

    FQueue: TThreadedQueue<TTPFlow>;
    FLogProc: TLogProc;
    FStopEvent: TEvent;
    FPreparedTable: string;

    procedure WriteToDatabase(const Data: TTPFlow);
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

{ TTh_WriteFlow }

constructor TTh_WriteFlow.Create(ALogProc: TLogProc);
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
        SendLog(FLogProc, etError, 'WriteFlow', 'InitConn: 로컬 DB 연결 실패', E.Message);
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
        SendLog(FLogProc, etError, 'WriteFlow', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  FEventQry := TUniQuery.Create(nil);

end;

destructor TTh_WriteFlow.Destroy;
begin
  WQry.Free;
  WConnL.Free;
  WConnR.Free;

  FEventQry.Free;
  inherited;
end;

procedure TTh_WriteFlow.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_WriteFlow.Execute;
var
  Data: TTPFlow;
begin

  try
    WQry := TUniQuery.Create(nil);
    WQry.Connection := WConnL;
  Except
    on E: Exception do
    begin
      SendLog(FLogProc, etError, 'WriteFlow', 'DB 연결 오류', E.Message);
      Exit;
    end;
  end;

  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.LQueFlow[0].QueueSize > 0) then
    begin
      if Dm.LQueFlow[0].PopItem(Data) = wrSignaled then
        try
          WriteToDatabase(Data);
        except
          on E: Exception do
            SendAndLog(FLogProc, etError, 'WriteFlow', 'Local DB 저장 오류', E.Message, FEventQry, WConnL, WConnR);
        end;
    end
    else
      Sleep(10);

    if FStopEvent.WaitFor(100) = wrSignaled then
      Break;
  end;

end;

function TTPFlowToString(const AData: TTPFlow): string;
begin
  Result := Format(
    'TblName=%s, Rec=%s, FLOW1=%.2f, FLOW2=%.2f, FLOW3=%.2f, FLOW4=%.2f, FLOW5=%.2f, ' +
    'AFLOW1=%.2f, AFLOW2=%.2f, AFLOW3=%.2f, AFLOW4=%.2f, AFLOW5=%.2f',
    [AData.TblName,
     FormatDateTime('yyyy-mm-dd hh:nn:ss', AData.Rec),
     AData.FLOW1, AData.FLOW2, AData.FLOW3, AData.FLOW4, AData.FLOW5,
     AData.AFLOW1, AData.AFLOW2, AData.AFLOW3, AData.AFLOW4, AData.AFLOW5]);
end;


procedure TTh_WriteFlow.WriteToDatabase(const Data: TTPFlow);
var
  SQL: string;
  S1: string;
begin
  if not Assigned(WConnL) or not Assigned(WQry) then
  begin
    SendLog(FLogProc, etError, 'WriteFlow', 'WriteToDatabase 실패', 'WConn 또는 WQry is nil');
    Exit;
  end;

  if not WConnL.Connected then
  begin
    try
      WConnL.Connect;
    except
      on E: Exception do
      begin
        SendLog(FLogProc, etError, 'WriteFlow', 'WConn 재연결 실패', E.Message);
        Exit;
      end;
    end;
  end;

  if Trim(Data.TblName) = '' then
  begin
    SendAndLog(FLogProc, etError, 'WriteFlow', '잘못된 테이블명', 'TblName is empty', FEventQry, WConnL, WConnR);
    Exit;
  end;


  try
    WQry.Connection := WConnL;
    PrepareQueryIfNeeded(Data.TblName);

//    WQry.Connection := WConn;

//    SQL := Format(
//      'INSERT INTO %s (Rec, Flow1, Flow2, Flow3, Flow4, Flow5, AFlow1, AFlow2, AFlow3, AFlow4, AFlow5, Ec, Ph) ' +
//      'VALUES (:Rec, :Flow1, :Flow2, :Flow3, :Flow4, :Flow5, :AFlow1, :AFlow2, :AFlow3, :AFlow4, :AFlow5, :Ec, :Ph)',
//      [Data.TblName]);

//    WQry.SQL.Text := SQL;
    //WQry.Prepared := True;

{    WQry.ParamByName('Rec').AsDateTime := Data.Rec;

    WQry.ParamByName('FLOW1').AsFloat := Data.FLOW1;
    WQry.ParamByName('FLOW2').AsFloat := Data.FLOW2;
    WQry.ParamByName('FLOW3').AsFloat := Data.FLOW3;
    WQry.ParamByName('FLOW4').AsFloat := Data.FLOW4;
    WQry.ParamByName('FLOW5').AsFloat := Data.FLOW5;
    WQry.ParamByName('AFLOW1').AsFloat:= Data.AFLOW1;
    WQry.ParamByName('AFLOW2').AsFloat:= Data.AFLOW2;
    WQry.ParamByName('AFLOW3').AsFloat:= Data.AFLOW3;
    WQry.ParamByName('AFLOW4').AsFloat:= Data.AFLOW4;
    WQry.ParamByName('AFLOW5').AsFloat:= Data.AFLOW5;
    WQry.ParamByName('EC').AsFloat := Data.EC;
    WQry.ParamByName('PH').AsFloat := Data.PH;
}

    s1 := TTPFlowToString(Data);
    SendAndLog(FLogProc, etInfo, 'WriteFlow', 'TPFlow :' + S1, '', FEventQry, WConnL, WConnR);

    with WQry do
    begin
      ParamByName('Rec').AsDateTime := Data.Rec;

      if not IsNan(Data.FLOW1) then ParamByName('FLOW1').AsFloat := Data.FLOW1
      else ParamByName('FLOW1').Clear;

      if not IsNan(Data.FLOW2) then ParamByName('FLOW2').AsFloat := Data.FLOW2
      else ParamByName('FLOW2').Clear;

      if not IsNan(Data.FLOW3) then ParamByName('FLOW3').AsFloat := Data.FLOW3
      else ParamByName('FLOW3').Clear;

      if not IsNan(Data.FLOW4) then ParamByName('FLOW4').AsFloat := Data.FLOW4
      else ParamByName('FLOW4').Clear;

      if not IsNan(Data.FLOW5) then ParamByName('FLOW5').AsFloat := Data.FLOW5
      else ParamByName('FLOW5').Clear;

      if not IsNan(Data.AFLOW1) then ParamByName('AFLOW1').AsFloat:= Data.AFLOW1
      else ParamByName('AFLOW1').Clear;

      if not IsNan(Data.AFLOW2) then ParamByName('AFLOW2').AsFloat:= Data.AFLOW2
      else ParamByName('AFLOW2').Clear;

      if not IsNan(Data.AFLOW3) then ParamByName('AFLOW3').AsFloat:= Data.AFLOW3
      else ParamByName('AFLOW3').Clear;

      if not IsNan(Data.AFLOW4) then ParamByName('AFLOW4').AsFloat:= Data.AFLOW4
      else ParamByName('AFLOW4').Clear;

      if not IsNan(Data.AFLOW5) then ParamByName('AFLOW5').AsFloat:= Data.AFLOW5
      else ParamByName('AFLOW5').Clear;

      if not IsNan(Data.EC) then ParamByName('EC').AsFloat:= Data.EC
      else ParamByName('EC').Clear;

      if not IsNan(Data.PH) then ParamByName('PH').AsFloat:= Data.PH
      else ParamByName('PH').Clear;

    end;

    WQry.Execute;
  except
    on E: Exception do
      SendAndLog(FLogProc, etError,
          'WriteFlow', 'Local Flow Data Save Error : ' + Data.TblName,
          E.Message, FEventQry, WConnL, WConnR);

  end;

  SendAndLog(FLogProc, etInfo, 'WriteFlow', 'DB 저장 성공', Data.TblName, FEventQry, WConnL, WConnR);
  SendAndLog(FLogProc, etInfo, 'WriteFlow', Format('LQueFlow size %d',[Dm.LQueFlow[0].QueueSize]), '',
      FEventQry, WConnL, WConnR);

end;

procedure TTh_WriteFlow.PrepareQueryIfNeeded(const TblName: string);
var
  SQL: string;
begin
  if FPreparedTable = TblName then Exit;

  SQL := Format(
    'INSERT INTO %s (Rec, Flow1, Flow2, Flow3, Flow4, Flow5, AFlow1, AFlow2, AFlow3, AFlow4, AFlow5, Ec, Ph) ' +
    'VALUES (:Rec, :Flow1, :Flow2, :Flow3, :Flow4, :Flow5, :AFlow1, :AFlow2, :AFlow3, :AFlow4, :AFlow5, :Ec, :Ph)',
    [TblName]);

  WQry.Close;
  WQry.SQL.Text := SQL;
  WQry.Prepare;

  FPreparedTable := TblName;
end;

{
procedure TTh_WriteFlow.SendLog(EventType: TLogEventType; const Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, 'WriteFlow', Msg, Data));
end;
}

end.


