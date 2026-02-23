unit Th_WriteFlow;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  CommonLog, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl, Math, DateUtils;

type
  TTh_WriteFlow = class(TThread)
  private
    WConn: TUniConnection;
    WQry : TUniQuery;

    FLogProc: TLogProc;
    FStopEvent: TEvent;

    procedure WriteToDatabase(const Data: TTPFlow);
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

  WConn := TUniConnection.Create(nil);
  with WConn do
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

  WQry := TUniQuery.Create(nil);
  WQry.Connection := WConn;

  WQry.SQL.Text :=
    'CALL SaveFlowData(' +
    ':TblName,:Rec,' +
    ':FLOW1,:FLOW2,:FLOW3,:FLOW4,:FLOW5,' +
    ':AFLOW1,:AFLOW2,:AFLOW3,:AFLOW4,:AFLOW5,' +
    ':EC,:PH)';
  WQry.Prepare;

  // 파라미터 타입 1회 지정
  WQry.ParamByName('TblName').DataType := ftString;
  WQry.ParamByName('Rec').DataType     := ftDateTime;

  WQry.ParamByName('FLOW1').DataType   := ftFloat;
  WQry.ParamByName('FLOW2').DataType   := ftFloat;
  WQry.ParamByName('FLOW3').DataType   := ftFloat;
  WQry.ParamByName('FLOW4').DataType   := ftFloat;
  WQry.ParamByName('FLOW5').DataType   := ftFloat;

  WQry.ParamByName('AFLOW1').DataType  := ftFloat;
  WQry.ParamByName('AFLOW2').DataType  := ftFloat;
  WQry.ParamByName('AFLOW3').DataType  := ftFloat;
  WQry.ParamByName('AFLOW4').DataType  := ftFloat;
  WQry.ParamByName('AFLOW5').DataType  := ftFloat;

  WQry.ParamByName('EC').DataType      := ftFloat;
  WQry.ParamByName('PH').DataType      := ftFloat;
end;

destructor TTh_WriteFlow.Destroy;
begin
  FStopEvent.SetEvent;  // [개선] 종료 명령 알림

  FreeAndNil(WQry);     // [개선] 안전한 순서로 해제
  FreeAndNil(WConn);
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

  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.LQueFlow[0].QueueSize > 0) then
    begin
      // [개선] 큐 적재량 과다 감시
      if Dm.LQueFlow[0].QueueSize > 1000 then
        SendLog(FLogProc, etWarning, 'WriteFlow', '큐 적재량 과다', IntToStr(Dm.LQueFlow[0].QueueSize));

      if Dm.LQueFlow[0].PopItem(Data) = wrSignaled then
        try
          WriteToDatabase(Data);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'WriteFlow', 'Local DB 저장 오류', E.Message);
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
  STime, ETime: TDateTime;
  F1: string;
begin
  if not Assigned(WConn) or not Assigned(WQry) then
  begin
    SendLog(FLogProc, etError, 'WriteFlow', 'WriteToDatabase 실패', 'WConn 또는 WQry is nil');
    Exit;
  end;

  if not WConn.Connected then
  begin
    try
      WConn.Connect;
    except
      on E: Exception do
      begin
        SendLog(FLogProc, etError, 'WriteFlow', 'WConn 재연결 실패', E.Message);
        Exit;
      end;
    end;
  end;

  STime := Now;  // [개선] DB 저장 시간 측정 시작

  try
    WQry.Connection := WConn;

    F1 := TTPFlowToString(Data);
    SendLog(FLogProc, etReport, 'WriteFlow', 'TPFlow :' + F1, '');

    with WQry do
    begin
  // Close;  // Prepared 호출이라 생략 가능

      ParamByName('TblName').AsString   := Data.TblName;
      ParamByName('Rec').AsDateTime     := Data.Rec;

      if not IsNan(Data.FLOW1)  then ParamByName('FLOW1').AsFloat  := Data.FLOW1  else ParamByName('FLOW1').Clear;
      if not IsNan(Data.FLOW2)  then ParamByName('FLOW2').AsFloat  := Data.FLOW2  else ParamByName('FLOW2').Clear;
      if not IsNan(Data.FLOW3)  then ParamByName('FLOW3').AsFloat  := Data.FLOW3  else ParamByName('FLOW3').Clear;
      if not IsNan(Data.FLOW4)  then ParamByName('FLOW4').AsFloat  := Data.FLOW4  else ParamByName('FLOW4').Clear;
      if not IsNan(Data.FLOW5)  then ParamByName('FLOW5').AsFloat  := Data.FLOW5  else ParamByName('FLOW5').Clear;

      if not IsNan(Data.AFLOW1) then ParamByName('AFLOW1').AsFloat := Data.AFLOW1 else ParamByName('AFLOW1').Clear;
      if not IsNan(Data.AFLOW2) then ParamByName('AFLOW2').AsFloat := Data.AFLOW2 else ParamByName('AFLOW2').Clear;
      if not IsNan(Data.AFLOW3) then ParamByName('AFLOW3').AsFloat := Data.AFLOW3 else ParamByName('AFLOW3').Clear;
      if not IsNan(Data.AFLOW4) then ParamByName('AFLOW4').AsFloat := Data.AFLOW4 else ParamByName('AFLOW4').Clear;
      if not IsNan(Data.AFLOW5) then ParamByName('AFLOW5').AsFloat := Data.AFLOW5 else ParamByName('AFLOW5').Clear;

      if not IsNan(Data.EC)     then ParamByName('EC').AsFloat     := Data.EC     else ParamByName('EC').Clear;
      if not IsNan(Data.PH)     then ParamByName('PH').AsFloat     := Data.PH     else ParamByName('PH').Clear;

      ExecSQL;
    end;

    ETime := Now;
    if MilliSecondsBetween(ETime, STime) > 3000 then
      SendLog(FLogProc, etWarning, 'WriteFlow', 'DB 저장 지연',
        FormatFloat('0.0', MilliSecondsBetween(ETime, STime) / 1000) + '초');
  except
    on E: Exception do
      SendLog(FLogProc, etError,
          'WriteFlow', 'Local Flow Data Save Error : ' + Data.TblName, E.Message);

  end;

//  SendAndLog(FLogProc, etInfo, 'WriteFlow', 'DB 저장 성공', Data.TblName, FEventQry, WConn, WConnR);
//  SendAndLog(FLogProc, etInfo, 'WriteFlow', Format('LQueFlow size %d',[Dm.LQueFlow[0].QueueSize]), '',
//      FEventQry, WConn, WConnR);

end;

end.



