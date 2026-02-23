unit Th_WorkEtc;

interface

uses
  System.Classes, System.SysUtils, System.SyncObjs, System.DateUtils, Math,
  CommonTypes, CommonLog, Winapi.Windows,
  DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider;

type
  TTh_WorkEtc = class(TThread)
  private
    FLogProc: TLogProc;
    FCompleteEvent: TEvent;
    FStopCycle: Boolean;

    // local DB (queue)
    LConn: TUniConnection;
    QEnqTemp: TUniQuery;
    QEnqFlow: TUniQuery;

    // simulate
    FSimulate: Boolean;
    FWorkerId: string;

    procedure DoCycle(const ARec: TDateTime; IsRetry: Boolean);

    procedure EnsureLocalConn;
    procedure PrepareQueries;

    procedure SimulateBuildData(const ARec: TDateTime; out T: TTPTemp; out F: TTPFlow);
    procedure EnqueueTemp(const T: TTPTemp);
    procedure EnqueueFlow(const F: TTPFlow);

  protected
    procedure Execute; override;

  public
    constructor Create(ALogProc: TLogProc; ASimulate: Boolean = True);
    destructor Destroy; override;

    function  GetCompleteEvent: TEvent;
    procedure ResetCompleteEvent;
    procedure TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
    procedure StopCycle;
  end;

implementation

uses
  DtMdl;

{ TTh_WorkEtc }

constructor TTh_WorkEtc.Create(ALogProc: TLogProc; ASimulate: Boolean);
begin
  inherited Create(True);
  FreeOnTerminate := False;

  FLogProc := ALogProc;
  FSimulate := ASimulate;
  FStopCycle := False;

  FWorkerId := Format('ETC-%s-%d', [GetEnvironmentVariable('COMPUTERNAME'), GetCurrentThreadId]);

  FCompleteEvent := TEvent.Create(nil, True, False, '');

  // Local DB connection (queue DB)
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

  QEnqTemp := TUniQuery.Create(nil);
  QEnqTemp.Connection := LConn;

  QEnqFlow := TUniQuery.Create(nil);
  QEnqFlow.Connection := LConn;

  EnsureLocalConn;
  PrepareQueries;
end;

destructor TTh_WorkEtc.Destroy;
begin
  FCompleteEvent.SetEvent;

  FreeAndNil(QEnqTemp);
  FreeAndNil(QEnqFlow);
  FreeAndNil(LConn);

  FreeAndNil(FCompleteEvent);
  inherited;
end;

procedure TTh_WorkEtc.EnsureLocalConn;
begin
  if not LConn.Connected then
  begin
    try
      LConn.Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'WorkEtc', '로컬 DB 연결 실패', E.Message);
    end;
  end;
end;

procedure TTh_WorkEtc.PrepareQueries;
begin
  // EnqueueTempQ(rec, temp1..temp10, src_ip, worker_id)
  QEnqTemp.SQL.Text :=
    'CALL EnqueueTempQ(' +
    ':rec,:t1,:t2,:t3,:t4,:t5,:t6,:t7,:t8,:t9,:t10,' +
    ':src_ip,:worker_id)';
  QEnqTemp.Prepare;

  QEnqTemp.ParamByName('rec').DataType := ftDateTime;
  QEnqTemp.ParamByName('t1').DataType := ftFloat;
  QEnqTemp.ParamByName('t2').DataType := ftFloat;
  QEnqTemp.ParamByName('t3').DataType := ftFloat;
  QEnqTemp.ParamByName('t4').DataType := ftFloat;
  QEnqTemp.ParamByName('t5').DataType := ftFloat;
  QEnqTemp.ParamByName('t6').DataType := ftFloat;
  QEnqTemp.ParamByName('t7').DataType := ftFloat;
  QEnqTemp.ParamByName('t8').DataType := ftFloat;
  QEnqTemp.ParamByName('t9').DataType := ftFloat;
  QEnqTemp.ParamByName('t10').DataType := ftFloat;
  QEnqTemp.ParamByName('src_ip').DataType := ftString;
  QEnqTemp.ParamByName('worker_id').DataType := ftString;

  // EnqueueFlowQ(rec, flow1..5, aflow1..5, ec, ph, src_ip, worker_id)
  QEnqFlow.SQL.Text :=
    'CALL EnqueueFlowQ(' +
    ':rec,' +
    ':f1,:f2,:f3,:f4,:f5,' +
    ':a1,:a2,:a3,:a4,:a5,' +
    ':ec,:ph,' +
    ':src_ip,:worker_id)';
  QEnqFlow.Prepare;

  QEnqFlow.ParamByName('rec').DataType := ftDateTime;

  QEnqFlow.ParamByName('f1').DataType := ftFloat;
  QEnqFlow.ParamByName('f2').DataType := ftFloat;
  QEnqFlow.ParamByName('f3').DataType := ftFloat;
  QEnqFlow.ParamByName('f4').DataType := ftFloat;
  QEnqFlow.ParamByName('f5').DataType := ftFloat;

  QEnqFlow.ParamByName('a1').DataType := ftFloat;
  QEnqFlow.ParamByName('a2').DataType := ftFloat;
  QEnqFlow.ParamByName('a3').DataType := ftFloat;
  QEnqFlow.ParamByName('a4').DataType := ftFloat;
  QEnqFlow.ParamByName('a5').DataType := ftFloat;

  QEnqFlow.ParamByName('ec').DataType := ftFloat;
  QEnqFlow.ParamByName('ph').DataType := ftFloat;

  QEnqFlow.ParamByName('src_ip').DataType := ftString;
  QEnqFlow.ParamByName('worker_id').DataType := ftString;
end;

procedure TTh_WorkEtc.Execute;
begin
  while not Terminated do
    Sleep(1000);
end;

function TTh_WorkEtc.GetCompleteEvent: TEvent;
begin
  Result := FCompleteEvent;
end;

procedure TTh_WorkEtc.ResetCompleteEvent;
begin
  FCompleteEvent.ResetEvent;
end;

procedure TTh_WorkEtc.StopCycle;
begin
  FStopCycle := True;
end;

procedure TTh_WorkEtc.TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean);
begin
  FStopCycle := False;
  FCompleteEvent.ResetEvent;

  // 통합 워커는 “한 번의 Trigger = 한 Rec 생성/적재”
  try
    DoCycle(ACycleTime, IsRetry);
  finally
    FCompleteEvent.SetEvent;
  end;
end;

procedure TTh_WorkEtc.DoCycle(const ARec: TDateTime; IsRetry: Boolean);
var
  T: TTPTemp;
  F: TTPFlow;
begin
  if FStopCycle or Terminated then Exit;

  EnsureLocalConn;
  if not LConn.Connected then Exit;

  if not FSimulate then
  begin
    // 실장비 수집으로 전환 시점에는 여기에 “IP별 실제 수집 로직”을 넣고,
    // 결과를 T/F에 채운 뒤 EnqueueTemp/EnqueueFlow만 호출하면 됩니다.
    SendLog(FLogProc, etWarning, 'WorkEtc', 'SIMULATE=False인데 실수집 로직이 아직 없음', '');
    Exit;
  end;

  SimulateBuildData(ARec, T, F);

  EnqueueFlow(F); // COP 계산 순서를 고려하면, flow를 먼저 적재하는 편이 안전합니다.
  EnqueueTemp(T);

  SendLog(FLogProc, etInfo, 'WorkEtc',
    Format('Simulated enqueue done. Rec=%s', [FormatDateTime('yyyy-mm-dd hh:nn:ss', ARec)]), '');
end;

procedure TTh_WorkEtc.SimulateBuildData(const ARec: TDateTime; out T: TTPTemp; out F: TTPFlow);
  function RndFloat(const AMin, AMax: Double): Single;
  begin
    Result := Single(AMin + (AMax - AMin) * Random);
  end;
var
  i: Integer;
  baseA: array[1..5] of Double;
begin
  Randomize;

  T.TblName := 't0188001';
  T.Rec := ARec;
  T.TEMP1 := NaN; T.TEMP2 := NaN; T.TEMP3 := NaN; T.TEMP4 := NaN; T.TEMP5 := NaN;
  T.TEMP6 := NaN; T.TEMP7 := NaN; T.TEMP8 := NaN; T.TEMP9 := NaN; T.TEMP10 := NaN;

  F.TblName := 't0188002';
  F.Rec := ARec;
  F.FLOW1 := NaN; F.FLOW2 := NaN; F.FLOW3 := NaN; F.FLOW4 := NaN; F.FLOW5 := NaN;
  F.AFLOW1 := NaN; F.AFLOW2 := NaN; F.AFLOW3 := NaN; F.AFLOW4 := NaN; F.AFLOW5 := NaN;
  F.EC := NaN; F.PH := NaN;

  // temp: 5 IP(그룹2..6) → (1,2),(3,4),(5,6),(7,8),(9,10)
  T.TEMP1 := RndFloat(10, 35);
  T.TEMP2 := RndFloat(10, 35);
  T.TEMP3 := RndFloat(10, 35);
  T.TEMP4 := RndFloat(10, 35);
  T.TEMP5 := RndFloat(10, 35);
  T.TEMP6 := RndFloat(10, 35);
  T.TEMP7 := RndFloat(10, 35);
  T.TEMP8 := RndFloat(10, 35);
  T.TEMP9 := RndFloat(10, 35);
  T.TEMP10 := RndFloat(10, 35);

  // flow/aflow: 5채널
  for i := 1 to 5 do
    baseA[i] := 10000 + Random(1000); // 누적 기본값

  F.FLOW1 := RndFloat(0.0, 30.0);
  F.FLOW2 := RndFloat(0.0, 30.0);
  F.FLOW3 := RndFloat(0.0, 30.0);
  F.FLOW4 := RndFloat(0.0, 30.0);
  F.FLOW5 := RndFloat(0.0, 30.0);

  // 누적은 증가하는 것처럼(가끔 리셋도 넣어 SaveFlowData 규칙 검증)
  F.AFLOW1 := Single(baseA[1] + Random(50));
  F.AFLOW2 := Single(baseA[2] + Random(50));
  F.AFLOW3 := Single(baseA[3] + Random(50));
  F.AFLOW4 := Single(baseA[4] + Random(50));
  F.AFLOW5 := Single(baseA[5] + Random(50));

  if Random(20) = 0 then // 1/20 확률로 리셋(감소) 케이스
    F.AFLOW3 := Single(baseA[3] - Random(200));

  // EC/PH (별도 IP 192.168.0.121 값이라고 가정)
  F.EC := RndFloat(0.8, 2.5);
  F.PH := RndFloat(5.5, 7.5);

  // 일부 NULL(=NaN) 유도하여 직전값 대체/보정 로직 검증
  if Random(10) = 0 then T.TEMP4 := NaN;
  if Random(10) = 0 then F.FLOW2 := NaN;
end;

procedure TTh_WorkEtc.EnqueueTemp(const T: TTPTemp);
  procedure SetP(const N: string; V: Single);
  begin
    if IsNan(V) then QEnqTemp.ParamByName(N).Clear
    else QEnqTemp.ParamByName(N).AsFloat := V;
  end;
begin
  QEnqTemp.ParamByName('rec').AsDateTime := T.Rec;
  SetP('t1', T.TEMP1);
  SetP('t2', T.TEMP2);
  SetP('t3', T.TEMP3);
  SetP('t4', T.TEMP4);
  SetP('t5', T.TEMP5);
  SetP('t6', T.TEMP6);
  SetP('t7', T.TEMP7);
  SetP('t8', T.TEMP8);
  SetP('t9', T.TEMP9);
  SetP('t10', T.TEMP10);

  QEnqTemp.ParamByName('src_ip').AsString := 'MULTI'; // 통합 워커: 다수 IP 결합
  QEnqTemp.ParamByName('worker_id').AsString := FWorkerId;

  QEnqTemp.ExecSQL;
end;

procedure TTh_WorkEtc.EnqueueFlow(const F: TTPFlow);
  procedure SetP(const N: string; V: Single);
  begin
    if IsNan(V) then QEnqFlow.ParamByName(N).Clear
    else QEnqFlow.ParamByName(N).AsFloat := V;
  end;
begin
  QEnqFlow.ParamByName('rec').AsDateTime := F.Rec;

  SetP('f1', F.FLOW1);  SetP('f2', F.FLOW2);  SetP('f3', F.FLOW3);  SetP('f4', F.FLOW4);  SetP('f5', F.FLOW5);
  SetP('a1', F.AFLOW1); SetP('a2', F.AFLOW2); SetP('a3', F.AFLOW3); SetP('a4', F.AFLOW4); SetP('a5', F.AFLOW5);
  SetP('ec', F.EC);
  SetP('ph', F.PH);

  QEnqFlow.ParamByName('src_ip').AsString := 'MULTI';
  QEnqFlow.ParamByName('worker_id').AsString := FWorkerId;

  QEnqFlow.ExecSQL;
end;

end.

