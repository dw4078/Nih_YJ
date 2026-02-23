unit Th_WriteEtcT;

interface

uses
  System.Classes, System.SysUtils, System.SyncObjs, DateUtils, Math,
  CommonTypes, CommonLog, DtMdl,
  DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider;

type
  TTh_WriteEtcT = class(TThread)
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

constructor TTh_WriteEtcT.Create(ALogProc: TLogProc);
begin
  inherited Create(False);
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FWorkerId := Format('WETT-%s-%d', [GetEnvironmentVariable('COMPUTERNAME'), GetCurrentThreadId]);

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

  // Claim with dependency: flow must be sent for same rec
  QClaim.SQL.Text :=
    'UPDATE q_temp q ' +
    'JOIN ( ' +
    '  SELECT t.rec FROM q_temp t ' +
    '  WHERE t.sent_at IS NULL AND (t.worker_id IS NULL OR t.worker_id='''') ' +
    '    AND EXISTS (SELECT 1 FROM q_flow f WHERE f.rec=t.rec AND f.sent_at IS NOT NULL) ' +
    '  ORDER BY t.rec LIMIT ' + IntToStr(BATCH) +
    ') s ON q.rec=s.rec ' +
    'SET q.worker_id=:wid';
  QClaim.ParamByName('wid').DataType := ftString;

  QFetch.SQL.Text :=
    'SELECT rec, temp1,temp2,temp3,temp4,temp5,temp6,temp7,temp8,temp9,temp10 ' +
    'FROM q_temp WHERE sent_at IS NULL AND worker_id=:wid ORDER BY rec';
  QFetch.ParamByName('wid').DataType := ftString;

  QMarkOk.SQL.Text :=
    'UPDATE q_temp SET sent_at=NOW(), worker_id=NULL WHERE rec=:rec';
  QMarkOk.ParamByName('rec').DataType := ftDateTime;

  QMarkFail.SQL.Text :=
    'UPDATE q_temp SET try_remote=try_remote+1, last_err_remote=:err, worker_id=NULL WHERE rec=:rec';
  QMarkFail.ParamByName('rec').DataType := ftDateTime;
  QMarkFail.ParamByName('err').DataType := ftString;

  QCallRemote.SQL.Text :=
    'CALL SaveTempAndCalcCOP(:TblName,:Rec,:TEMP1,:TEMP2,:TEMP3,:TEMP4,:TEMP5,:TEMP6,:TEMP7,:TEMP8,:TEMP9,:TEMP10)';
  QCallRemote.Prepare;

  QCallRemote.ParamByName('TblName').DataType := ftString;
  QCallRemote.ParamByName('Rec').DataType := ftDateTime;

  QCallRemote.ParamByName('TEMP1').DataType := ftFloat;
  QCallRemote.ParamByName('TEMP2').DataType := ftFloat;
  QCallRemote.ParamByName('TEMP3').DataType := ftFloat;
  QCallRemote.ParamByName('TEMP4').DataType := ftFloat;
  QCallRemote.ParamByName('TEMP5').DataType := ftFloat;
  QCallRemote.ParamByName('TEMP6').DataType := ftFloat;
  QCallRemote.ParamByName('TEMP7').DataType := ftFloat;
  QCallRemote.ParamByName('TEMP8').DataType := ftFloat;
  QCallRemote.ParamByName('TEMP9').DataType := ftFloat;
  QCallRemote.ParamByName('TEMP10').DataType := ftFloat;

  EnsureConn;
end;

destructor TTh_WriteEtcT.Destroy;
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

procedure TTh_WriteEtcT.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_WriteEtcT.EnsureConn;
begin
  if not LConn.Connected then
    try LConn.Connect; except end;

  if not RConn.Connected then
    try RConn.Connect; except end;
end;

procedure TTh_WriteEtcT.Execute;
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

procedure TTh_WriteEtcT.ProcessBatch;
  procedure SetP(const N: string; V: Variant);
  begin
    if VarIsNull(V) then QCallRemote.ParamByName(N).Clear
    else QCallRemote.ParamByName(N).AsFloat := V;
  end;
var
  RecV: TDateTime;
  ErrMsg: string;
begin
  QClaim.ParamByName('wid').AsString := FWorkerId;
  QClaim.ExecSQL;
  if QClaim.RowsAffected = 0 then Exit;

  QFetch.Close;
  QFetch.ParamByName('wid').AsString := FWorkerId;
  QFetch.Open;

  while not QFetch.Eof do
  begin
    RecV := QFetch.FieldByName('rec').AsDateTime;
    try
      QCallRemote.ParamByName('TblName').AsString := 't0188001';
      QCallRemote.ParamByName('Rec').AsDateTime := RecV;

      SetP('TEMP1', QFetch.FieldByName('temp1').Value);
      SetP('TEMP2', QFetch.FieldByName('temp2').Value);
      SetP('TEMP3', QFetch.FieldByName('temp3').Value);
      SetP('TEMP4', QFetch.FieldByName('temp4').Value);
      SetP('TEMP5', QFetch.FieldByName('temp5').Value);
      SetP('TEMP6', QFetch.FieldByName('temp6').Value);
      SetP('TEMP7', QFetch.FieldByName('temp7').Value);
      SetP('TEMP8', QFetch.FieldByName('temp8').Value);
      SetP('TEMP9', QFetch.FieldByName('temp9').Value);
      SetP('TEMP10', QFetch.FieldByName('temp10').Value);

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

        SendLog(FLogProc, etError, 'WriteEtcT', 'Remote SaveTempAndCalcCOP ½ÇÆÐ', ErrMsg);
      end;
    end;

    QFetch.Next;
  end;

  QFetch.Close;
end;

end.

