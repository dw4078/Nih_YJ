unit Th_Manager;

interface

uses
  System.Classes, System.SysUtils, Vcl.Forms, CommonTypes, CommonLog,
  Th_ElecWorker, Th_TempWorker, Th_EcPhWorker, Th_WriteElec, Th_WriteTemp, Th_WriteFlow,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdGlobal,
  DateUtils, SyncObjs, Windows, System.Generics.Collections;

const
  CYCLE_INTERVAL = 60000;

type
  TTh_Manager = class(TThread)
  private
    FStopFlag: Boolean;
    FCycleIntervalSec: Integer;
    FMainForm: TForm;
    FLogProc: TLogProc;
    FOfflineCycleCount: Integer; // 연속 Offline 판별 카운터

    PowerThread: TTh_ElecWorker;
    TempThreads: array[0..4] of TTh_TempWorker;
    EcPhThread: TTh_EcPhWorker;

    WreteElecThread: TTh_WriteElec;
    WreteTempThread: TTh_WriteTemp;
    WreteFlowThread: TTh_WriteFlow;

    procedure StartAllThreads(CycleTime: TDateTime);
    function AllUsableIPsAreOffline: Boolean;
    function GetRecoveryRetryInterval(Level: Integer): Integer;
    function TryCheckSingleIP(const AIP: string; APort: Integer): Boolean;
    procedure SleepWithCheck(TotalMSec: Integer);
    procedure WaitAllThreadsComplete(StartTick: Cardinal);
    procedure PushToQueueTemp(Data: TTPTemp);
    procedure PushToQueueFlow(Data: TTPFlow);

    function GetSensorsByIP(const IP: string): TArray<PSensorInfo>;
    procedure WaitUntilRecovery;

  protected
    procedure Execute; override;
  public

    constructor Create(AMainForm: TForm; ALogProc: TLogProc; AInterval: Integer); reintroduce;
    destructor Destroy; override;
    procedure Stop;

    procedure MarkIpFailed(const AIP: string);
    procedure MarkIpRecovered(const AIP: string);
    function  IsIpUsable(const AIP: string): Boolean;

  end;

implementation

uses
  DtMdl, YJ_005u;

{ TTh_Manager }

constructor TTh_Manager.Create(AMainForm: TForm; ALogProc: TLogProc; AInterval: Integer);
begin
  inherited Create(True);   // ← 반드시 True (Suspended)
  FreeOnTerminate := True;
  FStopFlag := False;
  FMainForm := AMainForm;
  FLogProc := ALogProc;
  FCycleIntervalSec := AInterval div 1000 ; // milliseconds to seconds

//  PowerThread := TTh_ElecWorker.Create(FLogProc);
  PowerThread := TTh_ElecWorker.Create(MainF, '192.168.0.157', FLogProc);
  PowerThread.Start;

  TempThreads[0] := TTh_TempWorker.Create(MainF, '192.168.0.152', FLogProc);
  TempThreads[0].Start;

  TempThreads[1] := TTh_TempWorker.Create(MainF, '192.168.0.153', FLogProc);
  TempThreads[1].Start;

  EcPhThread := TTh_EcPhWorker.Create(MainF, '192.168.0.156', FLogProc);
  EcPhThread.Start;

  WreteElecThread := TTh_WriteElec.Create(FLogProc);
  WreteTempThread := TTh_WriteTemp.Create(FLogProc);
  WreteFlowThread := TTh_WriteFlow.Create(FLogProc);

end;

destructor TTh_Manager.Destroy;
begin
  PowerThread.Terminate;  // 스레드 종료 요청
  PowerThread.WaitFor;    // 스레드 종료 대기
  FreeAndNil(PowerThread);

  TempThreads[0].Terminate;
  TempThreads[0].WaitFor;
  TempThreads[0].Free;

  TempThreads[0].Terminate;
  TempThreads[0].WaitFor;
  TempThreads[0].Free;

  EcPhThread.Terminate;
  EcPhThread.WaitFor;
  EcPhThread.Free;

  WreteElecThread.Terminate;
  WreteElecThread.WaitFor;
  WreteElecThread.Free;

  WreteTempThread.Terminate;
  WreteTempThread.WaitFor;
  WreteTempThread.Free;

  WreteFlowThread.Terminate;
  WreteFlowThread.WaitFor;
  WreteFlowThread.Free;

  inherited;
end;


procedure TTh_Manager.Stop;
begin
  FStopFlag := True;
end;

procedure TTh_Manager.Execute;
var
  i, RetryLevel, RetryIntervalSec: Integer;
  Info: TIpStatusInfo;
  CycleStart : TDateTime;
  StartTick: Cardinal;
begin
  FOfflineCycleCount := 0;
  RetryLevel := 0;

  while not Terminated and not FStopFlag do
  begin
    StartTick := GetTickCount;
    CycleStart := Now;

    if FOfflineCycleCount < 3 then
    begin

      StartAllThreads(CycleStart);
      WaitAllThreadsComplete(StartTick);

      if not AllUsableIPsAreOffline then
      begin
        FOfflineCycleCount := 0;
        RetryLevel := 0;
      end
      else
      begin
        Inc(FOfflineCycleCount);
        SendLog(FLogProc, etWarning, 'Manager', '일시적 네트워크 오류: 수집 재시도 중',
                Format('연속 실패 %d 회', [FOfflineCycleCount]));

        if FOfflineCycleCount = 3 then
          SendLog(FLogProc, etWarning, 'Manager', '네트워크 복구 모드 진입', '센서 수집 중단 후 연결 확인 모드');
      end;
    end
    else
    begin
      // 복구 모드
      while not Terminated and not FStopFlag and AllUsableIPsAreOffline do
      begin
        RetryIntervalSec := GetRecoveryRetryInterval(RetryLevel);
        SendLog(FLogProc, etInfo, 'Manager', '복구 재시도 대기 중',
                Format('%d분 후 연결 확인 시도 (단일 IP)', [RetryIntervalSec div 60]));

        SleepWithCheck(RetryIntervalSec * (1000 div 5)); // 중단 가능한 sleep
        if Terminated or FStopFlag then Exit;

        if TryCheckSingleIP(Dm.Sensors[0].IP_ADDR, Dm.Sensors[0].TAG_PORT) then
        begin
          SendLog(FLogProc, etInfo, 'Manager', '네트워크 복구됨', '정상 모드 복귀 및 즉시 수집');

          if Dm.FIpMap.TryGetValue(Dm.Sensors[0].IP_ADDR, Info) then
          begin
            Info.RetryCount := 0;
//            Info.LastFailedTime := Now;
            Info.LastChecked := Now;
            Info.IsAvailable := True;
            Dm.FIpMap[Dm.Sensors[0].IP_ADDR] := Info;
          end;

          FOfflineCycleCount := 0;
          RetryLevel := 0;

          // ✅ 복구 즉시 수집 재개
          CycleStart := Now;
          StartAllThreads(CycleStart);

          Break;
        end;

        if RetryLevel < 6 then
          Inc(RetryLevel);
      end;
    end;

    PushToQueueTemp(GTempData);
    PushToQueueFlow(GFlowData);

    GTempData := Default(TTPTemp);
    GFlowData := Default(TTPFlow);

//    Sleep(3000);

    // 정확히 1분 간격 유지
    while GetTickCount - StartTick < CYCLE_INTERVAL do
    begin
      if Terminated or FStopFlag then Exit;
      Sleep(100);
    end;

  end;
end;

procedure TTh_Manager.PushToQueueTemp(Data: TTPTemp);
begin

  if Assigned(Dm) and (Length(Dm.LocalQueTemp) > 0) then
  begin

    if Dm.LocalQueTemp[0].QueueSize < Dm.LocalQueTempCapacity then
      Dm.LocalQueTemp[0].PushItem(Data)
    else
      SendLog(FLogProc, etError, 'Th_Manager', 'Temp Queue size limit exceeded', '');

  end;

end;

procedure TTh_Manager.PushToQueueFlow(Data: TTPFlow);
begin

  if Assigned(Dm) and (Length(Dm.LocalQueFlow) > 0) then
  begin

    if Dm.LocalQueFlow[0].QueueSize < Dm.LocalQueFlowCapacity then
      Dm.LocalQueFlow[0].PushItem(Data)
    else
      SendLog(FLogProc, etError, 'Th_Manager', 'Temp Queue size limit exceeded', '');

  end;

end;

procedure TTh_Manager.StartAllThreads(CycleTime: TDateTime);
var
  I: Integer;
begin
  if Assigned(PowerThread) then
  begin
    PowerThread.ResetCompleteEvent;
    PowerThread.TriggerCycle(CycleTime);
  end;

  for I := 0 to High(TempThreads) do
    if Assigned(TempThreads[I]) then
    begin
      TempThreads[I].ResetCompleteEvent;
      TempThreads[I].TriggerCycle(CycleTime);
    end;

  if Assigned(EcPhThread) then
  begin
    EcPhThread.ResetCompleteEvent;
    EcPhThread.TriggerCycle(CycleTime);
  end;
end;

procedure TTh_Manager.WaitAllThreadsComplete(StartTick: Cardinal);
var
  Handles: array of THandle;
  I: Integer;
  Elapsed, Remaining: Cardinal;
begin
  SetLength(Handles, 0);  // 초기화

  if Assigned(PowerThread) then
    Handles := Handles + [PowerThread.CompleteEvent.Handle];

  for I := 0 to High(TempThreads) do
    if Assigned(TempThreads[I]) then
      Handles := Handles + [TempThreads[I].CompleteEvent.Handle];

  if Assigned(EcPhThread) then
    Handles := Handles + [EcPhThread.CompleteEvent.Handle];

  if Length(Handles) > 0 then
  begin
    Elapsed := GetTickCount - StartTick;
    if Elapsed >= CYCLE_INTERVAL then
      Remaining := 0
    else
      Remaining := CYCLE_INTERVAL - Elapsed;

    if WaitForMultipleObjects(Length(Handles), @Handles[0], True, Remaining) = WAIT_TIMEOUT then
      SendLog(FLogProc, etError, 'Manager', '스레드 완료 시간 초과', '');
  end;
end;


procedure TTh_Manager.SleepWithCheck(TotalMSec: Integer);
var
  i: Integer;
begin
  for i := 1 to TotalMSec div 1000 do
  begin
    if Terminated or FStopFlag then Exit;
    Sleep(1000);
  end;
end;


function TTh_Manager.TryCheckSingleIP(const AIP: string; APort: Integer): Boolean;
var
  Client: TIdTCPClient;
begin
  Result := False;
  Client := TIdTCPClient.Create(nil);
  try
    Client.Host := AIP;
    Client.Port := APort; // Modbus TCP 포트
    Client.ConnectTimeout := 3000;
    try
      Client.Connect;
      Result := Client.Connected;
    except
      // 연결 실패
    end;
  finally
    Client.Free;
  end;
end;

function TTh_Manager.GetRecoveryRetryInterval(Level: Integer): Integer;
begin
  case Level of
    0: Result := 180;   // 3분
    1: Result := 300;   // 5분
    2: Result := 600;   // 10분
    3: Result := 900;   // 15분
    4: Result := 1200;  // 20분
  else
    Result := 1800;     // 30분 (이후 고정)
  end;
end;

function TTh_Manager.AllUsableIPsAreOffline: Boolean;
var
  IP: string;
  Info: TIpStatusInfo;
  HasUsableIP, HasOnlineIP: Boolean;
begin
  HasUsableIP := False;
  HasOnlineIP := False;

  for IP in Dm.FIpMap.Keys do
  begin
    if not Dm.FIpMap.TryGetValue(IP, Info) then
      Continue;

    if Info.RetryCount = -1 then
      Continue; // Unuse

    HasUsableIP := True;

    if Info.IsAvailable then
    begin
      HasOnlineIP := True;
      Break; // 하나라도 Online이면 전체 Offline은 아님
    end;
  end;

  Result := HasUsableIP and (not HasOnlineIP);
end;


procedure TTh_Manager.MarkIpFailed(const AIP: string);
var
  Info: TIpStatusInfo;
begin
  if Dm.FIpMap.TryGetValue(AIP, Info) then
  begin
    Info.IsAvailable := False;
    Info.LastFailedTime := Now;
    Inc(Info.RetryCount);
    Info.LastChecked := Now;
    Dm.FIpMap[AIP] := Info;
  end;
end;

procedure TTh_Manager.MarkIpRecovered(const AIP: string);
var
  Info: TIpStatusInfo;
begin
  Info.IsAvailable := True;
  Info.RetryCount := 0;
  Info.LastChecked := Now;
  Dm.FIpMap[AIP] := Info;
end;

function TTh_Manager.IsIpUsable(const AIP: string): Boolean;
var
  Info: TIpStatusInfo;
begin
  if not Dm.FIpMap.TryGetValue(AIP, Info) then Exit(True); // 등록되지 않았으면 사용
  if not Info.IsAvailable then
    Result := MinutesBetween(Now, Info.LastFailedTime) > 1 // 1분 후 재시도
  else
    Result := True;
end;


function TTh_Manager.GetSensorsByIP(const IP: string): TArray<PSensorInfo>;
var
  List: TList<PSensorInfo>;
  i: Integer;
begin
  List := TList<PSensorInfo>.Create;
  try
    for i := 0 to High(Dm.FSensors) do
      if Dm.FSensors[i].IP_ADDR = IP then
        List.Add(@Dm.FSensors[i]);
    Result := List.ToArray;
  finally
    List.Free;
  end;
end;

procedure TTh_Manager.WaitUntilRecovery;
var
  Ip: string;
  Info: TIpStatusInfo;
  SensorPtrs: TArray<PSensorInfo>;
  Client: TIdTCPClient;
begin
  SendLog(FLogProc, etWarning, 'Manager', '전체 네트워크 장애 감지됨 - 복구 대기 진입', '');
  while not Terminated do
  begin
    for Ip in Dm.FIpMap.Keys do
    begin
      Info := Dm.FIpMap[Ip];
      if not Info.InRecoveryMode then
        Continue;

      if SecondsBetween(Now, Info.LastChecked) >= Info.RecoveryWaitSec then
      begin
        // 복구 시도
        SensorPtrs := GetSensorsByIP(Ip);
        if Length(SensorPtrs) = 0 then
          Continue;

        Client := TIdTCPClient.Create(nil);
        try
          Client.Host := Ip;
          Client.Port := SensorPtrs[0]^.TAG_PORT;
          try
            Client.ConnectTimeout := 2000;
            Client.Connect;
            Client.Disconnect;
            Info.RegisterSuccess;
            Dm.FIpMap[Ip] := Info;
            SendLog(FLogProc, etInfo, 'Manager', 'IP 복구됨: ' + Ip, '');
            Exit; // 복구 성공 시 주기 루프로 복귀
          except
            on E: Exception do
            begin
              Info.RegisterFailure;
              Dm.FIpMap[Ip] := Info;
            end;
          end;
        finally
          Client.Free;
        end;
      end;
    end;
    Sleep(10000); // 10초 간격으로 재시도
  end;
end;

end.
