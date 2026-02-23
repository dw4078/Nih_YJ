unit Th_WriteEtcF;

interface

uses
  System.Classes, System.SysUtils, System.SyncObjs, DateUtils, Math,
  CommonTypes, CommonLog, DtMdl, Winapi.Windows,
  DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider;

type
  TTh_WriteEtcF = class(TThread)
  private
    LConn: TUniConnection;
    RConn: TUniConnection;

    QClaim: TUniQuery;
    QFetch: TUniQuery;
    QMarkOk: TUniQuery;
    QMarkFail: TUniQuery;

    QCallRemote: TUniQuery;

    FLogProc: TLogProc;
    FStopEvent: TEvent;
    FWorkerId: string;

    const BATCH = 50;
    const POLL_MS = 2000;

    procedure EnsureConn;
    procedure ProcessBatch;

  protected
    procedure Execute; override;

  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

constructor TTh_WriteEtcF.Create(ALogProc: TLogProc);
begin
  inherited Create(False);
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FWorkerId := Format('WETF-%s-%d', [GetEnvironmentVariable('COMPUTERNAME'), GetCurrentThreadId]);

  // Local
  LConn := TUniConnection.Create(nil);
  with LConn do
  begin
    ProviderName := 'MySQL';
    Server := 'localhost';
    Database := 'yj2503';
    Username := 'yj2503';
    Password := '*yj2503';
    Port := MySQL_PORT;
    LoginPrompt := False;
  end;

  // Remote
  RConn := TUniConnection.Create(nil);
  with RConn do
  begin
    ProviderName := 'MySQL';
    Server := RDb_IP;
    Database := 'yj2503';
    Username := 'yj2503';
    Password := '*yj2503';
    Port := MySQL_PORT;
    LoginPrompt := False;
  end;

  QClaim := TUniQuery.Create(nil); QClaim.Connection := LConn;
  QFetch := TUniQuery.Create(nil); QFetch.Connection := LConn;
  QMarkOk := TUniQuery.Create(nil); QMarkOk.Connection := LConn;
  QMarkFail := TUniQuery.Create(nil); QMarkFail.Connection := LConn;

  QCallRemote := TUniQuery.Create(nil); QCallRemote.Connection := RConn;

  // 1) Claim: worker_id를 잡아 중복 처리 방지
  QClaim.SQL.Text :=
    'UPDATE q_flow q ' +
    'JOIN ( ' +
    '  SELECT rec FROM q_flow ' +
    '  WHERE sent_at IS NULL AND (worker_id IS NULL OR worker_id='''') ' +
    '  ORDER BY rec LIMIT ' + IntToStr(BATCH) +
    ') s ON q.rec=s.rec ' +
    'SET q.worker_id=:wid';
  QClaim.ParamByName('wid').DataType := ftString;

  // 2) Fetch
  QFetch.SQL.Text :=
    'SELECT rec, flow1,flow2,flow3,flow4,flow5, ' +
    '       aflow1,aflow2,aflow3,aflow4,aflow5, ec, ph ' +
    'FROM q_flow WHERE sent_at IS NULL AND worker_id=:wid ORDER BY rec';
  QFetch.ParamByName('wid').DataType := ftString;

  // 3) Mark OK
  QMarkOk.SQL.Text :=
    'UPDATE q_flow SET sent_at=NOW(), worker_id=NULL WHERE rec=:rec';
  QMarkOk.ParamByName('rec').DataType := ftDateTime;

  // 4) Mark Fail
  QMarkFail.SQL.Text :=
    'UPDATE q_flow SET try_remote=try_remote+1, last_err_remote=:err, worker_id=NULL WHERE rec=:rec';
  QMarkFail.ParamByName('rec').DataType := ftDateTime;
  QMarkFail.ParamByName('err').DataType := ftString;

  // Remote CALL
  QCallRemote.SQL.Text :=
    'CALL SaveFlowData(:TblName,:Rec,:FLOW1,:FLOW2,:FLOW3,:FLOW4,:FLOW5,' +
    ':AFLOW1,:AFLOW2,:AFLOW3,:AFLOW4,:AFLOW5,:EC,:PH)';
  QCallRemote.Prepare;

  QCallRemote.ParamByName('TblName').DataType := ftString;
  QCallRemote.ParamByName('Rec').DataType := ftDateTime;

  QCallRemote.ParamByName('FLOW1').DataType := ftFloat;
  QCallRemote.ParamByName('FLOW2').DataType := ftFloat;
  QCallRemote.ParamByName('FLOW3').DataType := ftFloat;
  QCallRemote.ParamByName('FLOW4').DataType := ftFloat;
  QCallRemote.ParamByName('FLOW5').DataType := ftFloat;

  QCallRemote.ParamByName('AFLOW1').DataType := ftFloat;
  QCallRemote.ParamByName('AFLOW2').DataType := ftFloat;
  QCallRemote.ParamByName('AFLOW3').DataType := ftFloat;
  QCallRemote.ParamByName('AFLOW4').DataType := ftFloat;
  QCallRemote.ParamByName('AFLOW5').DataType := ftFloat;

  QCallRemote.ParamByName('EC').DataType := ftFloat;
  QCallRemote.ParamByName('PH').DataType := ftFloat;

  EnsureConn;
end;

destructor TTh_WriteEtcF.Destroy;
begin
  FStopEvent.SetEvent;

  FreeAndNil(QCallRemote);
  FreeAndNil(QClaim);
  FreeAndNil(QFetch);
  FreeAndNil(QMarkOk);
  FreeAndNil(QMarkFail);

  FreeAndNil(RConn);
  FreeAndNil(LConn);

  FreeAndNil(FStopEvent);
  inherited;
end;

procedure TTh_WriteEtcF.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_WriteEtcF.EnsureConn;
begin
  if not LConn.Connected then
    try LConn.Connect; except end;

  if not RConn.Connected then
    try RConn.Connect; except end;
end;

procedure TTh_WriteEtcF.Execute;
begin
  while not Terminated do
  begin
    EnsureConn;
    if LConn.Connected and RConn.Connected then
      ProcessBatch;

    if FStopEvent.WaitFor(POLL_MS) = wrSignaled then
      Break;
  end;
end;

procedure TTh_WriteEtcF.ProcessBatch;
  procedure SetP(const N: string; V: Variant);
  begin
    if VarIsNull(V) then QCallRemote.ParamByName(N).Clear
    else QCallRemote.ParamByName(N).AsFloat := V;
  end;
var
  RecV: TDateTime;
  ErrMsg: string;
begin
  // claim
  QClaim.ParamByName('wid').AsString := FWorkerId;
  QClaim.ExecSQL;
  if QClaim.RowsAffected = 0 then Exit;

  // fetch claimed rows
  QFetch.Close;
  QFetch.ParamByName('wid').AsString := FWorkerId;
  QFetch.Open;

  while not QFetch.Eof do
  begin
    RecV := QFetch.FieldByName('rec').AsDateTime;
    try
      QCallRemote.ParamByName('TblName').AsString := 't0188002';
      QCallRemote.ParamByName('Rec').AsDateTime := RecV;

      SetP('FLOW1', QFetch.FieldByName('flow1').Value);
      SetP('FLOW2', QFetch.FieldByName('flow2').Value);
      SetP('FLOW3', QFetch.FieldByName('flow3').Value);
      SetP('FLOW4', QFetch.FieldByName('flow4').Value);
      SetP('FLOW5', QFetch.FieldByName('flow5').Value);

      SetP('AFLOW1', QFetch.FieldByName('aflow1').Value);
      SetP('AFLOW2', QFetch.FieldByName('aflow2').Value);
      SetP('AFLOW3', QFetch.FieldByName('aflow3').Value);
      SetP('AFLOW4', QFetch.FieldByName('aflow4').Value);
      SetP('AFLOW5', QFetch.FieldByName('aflow5').Value);

      SetP('EC', QFetch.FieldByName('ec').Value);
      SetP('PH', QFetch.FieldByName('ph').Value);

      QCallRemote.ExecSQL;

      QMarkOk.ParamByName('rec').AsDateTime := RecV;
      QMarkOk.ExecSQL;
    except
      on E: Exception do
      begin
        ErrMsg := Copy(E.Message, 1, 200);
        QMarkFail.ParamByName('rec').AsDateTime := RecV;
        QMarkFail.ParamByName('err').AsString := ErrMsg;
        QMarkFail.ExecSQL;

        SendLog(FLogProc, etError, 'WriteEtcF', 'Remote SaveFlowData 실패', ErrMsg);
      end;
    end;

    QFetch.Next;
  end;

  QFetch.Close;
end;

end.

