unit Th_Manager;

interface

uses
  System.Classes, System.SysUtils, Vcl.Forms, CommonTypes, CommonLog,
  Th_WorkElec, Th_WorkTemp, Th_WorkEcPh,
  Th_WriteElec, Th_WriteTemp, Th_WriteFlow,
  Th_RWriteElec, Th_RWriteTemp, Th_RWriteFlow,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdGlobal,
  DateUtils, SyncObjs, Windows, System.Generics.Collections;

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

    WriteElecThread: TTh_WriteElec;
    WriteTempThread: TTh_WriteTemp;
    WriteFlowThread: TTh_WriteFlow;

    RWriteElecThread: TTh_RWriteElec;
    RWriteTempThread: TTh_RWriteTemp;
    RWriteFlowThread: TTh_RWriteFlow;

    procedure StartAllThreads(CycleTime: TDateTime);
    procedure SendLog(EventType: TLogEventType; const Source, Msg, Data: string);
    function AllUsableIPsAreOffline: Boolean;
    function GetRecoveryRetryInterval(Level: Integer): Integer;
    function TryCheckSingleIP(const AIP: string; APort: Integer): Boolean;
    procedure SleepWithCheck(TotalMSec: Integer);
    procedure WaitAllThreadsComplete(StartTick: Cardinal);
    procedure PushToQueueTemp(Data: TTPTemp);
    procedure PushToQueueFlow(Data: TTPFlow);

    function GetSensorsByIP(const IP: string): TArray<PSensorInfo>;
    procedure WaitUntilRecovery;
    procedure RunNormalCycle(var RetryLevel: Integer);
    procedure EnterRecoveryMode(var RetryLevel: Integer);
    function CheckAndUpdateIPRecovery: Boolean;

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

var
  Lock: TCriticalSection;

implementation

uses
  DtMdl, YJ_006u;

{ TTh_Manager }

constructor TTh_Manager.Create(AMainForm: TForm; ALogProc: TLogProc; AInterval: Integer);
var
  idx: integer;
  IP: string;
  Info: TIpStatusInfo;
  TempIndex: Integer;
begin
  inherited Create(True);   // ← 반드시 True (Suspended)
  FreeOnTerminate := True;
  FStopFlag := False;
  FMainForm := AMainForm;
  FLogProc := ALogProc;
  FCycleIntervalSec := AInterval div 1000 ; // milliseconds to seconds

  for IP in Dm.FIpMap.Keys do
  begin
    if not Dm.FIpMap.TryGetValue(IP, Info) then
      Continue;

    if Info.RetryCount = -1 then
      Continue; // 미사용

    if not Info.IsAvailable then
      Continue;

    if info.IPCLS = '전력센서' then
    begin
      PowerThread := TTh_ElecWorker.Create(FMainForm, IP, FLogProc);
      PowerThread.Start;
    end
    else if info.IPCLS = 'EC/PH센서' then
    begin
      EcPhThread := TTh_EcPhWorker.Create(FMainForm, IP, FLogProc);
      EcPhThread.Start;
    end
    else if Dm.TempIpIndexMap.ContainsKey(IP) then
    begin
      idx := Dm.TempIpIndexMap[IP];
      TempThreads[idx] := TTh_TempWorker.Create(FMainForm, IP, FLogProc);
      TempThreads[idx].Start;
    end;

  end;

  WriteElecThread := TTh_WriteElec.Create(FLogProc);
  WriteTempThread := TTh_WriteTemp.Create(FLogProc);
  WriteFlowThread := TTh_WriteFlow.Create(FLogProc);

  RWriteElecThread := TTh_RWriteElec.Create(FLogProc);
  RWriteTempThread := TTh_RWriteTemp.Create(FLogProc);
  RWriteFlowThread := TTh_RWriteFlow.Create(FLogProc);

end;

destructor TTh_Manager.Destroy;
var
  I: Integer;
begin
  if Assigned(PowerThread) then
  begin
    PowerThread.Terminate;
    PowerThread.WaitFor;
    FreeAndNil(PowerThread);
  end;

  for I := 0 to High(TempThreads) do
  begin
    if Assigned(TempThreads[I]) then
    begin
      TempThreads[I].Terminate;
      TempThreads[I].WaitFor;
      FreeAndNil(TempThreads[I]);
    end;
  end;

  if Assigned(EcPhThread) then
  begin
    EcPhThread.Terminate;
    EcPhThread.WaitFor;
    FreeAndNil(EcPhThread);
  end;

  if Assigned(WriteElecThread) then
  begin
    WriteElecThread.Terminate;
    WriteElecThread.WaitFor;
    FreeAndNil(WriteElecThread);
  end;

  if Assigned(WriteTempThread) then
  begin
    WriteTempThread.Terminate;
    WriteTempThread.WaitFor;
    FreeAndNil(WriteTempThread);
  end;

  if Assigned(WriteFlowThread) then
  begin
    WriteFlowThread.Terminate;
    WriteFlowThread.WaitFor;
    FreeAndNil(WriteFlowThread);
  end;

  inherited;
end;


procedure TTh_Manager.Stop;
begin
  FStopFlag := True;
end;

procedure TTh_Manager.Execute;
var
  RetryLevel: Integer;
  StartTick: Cardinal;
begin
  FOfflineCycleCount := 0;
  RetryLevel := 0;

  while not Terminated and not FStopFlag do
  begin
    StartTick := GetTickCount;

    if FOfflineCycleCount < 2 then
      RunNormalCycle(RetryLevel)
    else
      EnterRecoveryMode(RetryLevel);

    TThread.Queue(nil,
      procedure
      begin
        Application.ProcessMessages;
      end);

    while GetTickCount - StartTick < Dm.CycleInterval do
    begin
      if Terminated or FStopFlag then Exit;
      Sleep(100);
    end;

  end;
end;

procedure TTh_Manager.RunNormalCycle(var RetryLevel: Integer);
var
  CycleStart: TDateTime;
begin
  CycleStart := Now;
  StartAllThreads(CycleStart);
  WaitAllThreadsComplete(GetTickCount);

  if not AllUsableIPsAreOffline then
  begin
    FOfflineCycleCount := 0;
    RetryLevel := 0;

    PushToQueueTemp(GTempData);
    PushToQueueFlow(GFlowData);

    GTempData := Default(TTPTemp);
    GFlowData := Default(TTPFlow);

  end
  else
  begin
    Inc(FOFFlineCycleCount);
    SendLog(etWarning, 'Manager', '일시적 네트워크 오류: 수집 재시도 중',
            Format('연속 실패 %d 회', [FOFFlineCycleCount]));

    if FOfflineCycleCount = 2 then
      SendLog(etWarning, 'Manager', '네트워크 복구 모드 진입', '센서 수집 중단 후 연결 확인 모드');
  end;
end;

procedure TTh_Manager.EnterRecoveryMode(var RetryLevel: Integer);
var
  RetryIntervalSec: Integer;
begin
  while not Terminated and not FStopFlag and AllUsableIPsAreOffline do
  begin
    RetryIntervalSec := GetRecoveryRetryInterval(RetryLevel);
    SendLog(etInfo, 'Manager', '복구 재시도 대기 중',
            Format('%d분 후 연결 확인 시도 (단일 IP)', [RetryIntervalSec div 60]));

    SleepWithCheck(RetryIntervalSec * 1000);
    if Terminated or FStopFlag then Exit;

    if CheckAndUpdateIPRecovery then
    begin
      FOfflineCycleCount := 0;
      RetryLevel := 0;
      StartAllThreads(Now);
      Break;
    end;

    if RetryLevel < 6 then
      Inc(RetryLevel);
  end;
end;


function TTh_Manager.CheckAndUpdateIPRecovery: Boolean;
var
  IP: string;
  Info: TIpStatusInfo;
  Sensor: PSensorInfo;
  I: Integer;
  Found: Boolean;
  SelectedIP: string;
  SelectedPort: Integer;
begin
  Result := False;
  SelectedIP := '';
  SelectedPort := 0;
  Found := False;

  // Dm.FIpMap에서 사용 가능한 IP 선택
  for IP in Dm.FIpMap.Keys do
  begin
    if Dm.FIpMap.TryGetValue(IP, Info) then
    begin
      if Info.RetryCount <> -1 then // 사용 가능한 IP (RetryCount가 -1이 아닌 경우)
      begin
        // Dm.Sensors에서 해당 IP를 사용하는 설치된 센서 확인
        for I := 0 to High(Dm.Sensors) do
        begin
          Sensor := @Dm.Sensors[I];
          if (Sensor^.IPADDR = IP) and (Sensor^.TAG_PORT > 0) then // 설치된 센서 확인
          begin
            SelectedIP := IP;
            SelectedPort := Sensor^.TAG_PORT;
            Found := True;
            Break;
          end;
        end;
        if Found then Break; // 설치된 센서의 IP를 찾으면 루프 종료
      end;
    end;
  end;

  // 사용 가능한 IP가 없는 경우
  if not Found then
  begin
    SendLog(etWarning, 'Manager', '복구 점검 실패', '사용 가능한 설치된 IP를 찾을 수 없음');
    Exit;
  end;

  // 선택된 IP로 네트워크 점검
  if TryCheckSingleIP(SelectedIP, SelectedPort) then
  begin
    SendLog(etInfo, 'Manager', '네트워크 복구됨',
            Format('IP [%s] 정상 모드 복귀 및 즉시 수집', [SelectedIP]));

    if Dm.FIpMap.TryGetValue(SelectedIP, Info) then
    begin
      Info.RegisterSuccess;
      Dm.FIpMap[SelectedIP] := Info;
    end;

    Result := True;
  end
  else
  begin
    if Dm.FIpMap.TryGetValue(SelectedIP, Info) then
    begin
      Info.RegisterFailure;
      Dm.FIpMap[SelectedIP] := Info;
    end;
  end;
end;

{
function TTh_Manager.CheckAndUpdateIPRecovery: Boolean;
var
  IP: string;
  Info: TIpStatusInfo;
begin
  Result := False;

  IP := Dm.Sensors[0].IPADDR; // TODO: 필요 시 동적으로 선택
  if TryCheckSingleIP(IP, Dm.Sensors[0].TAG_PORT) then
  begin
    SendLog(etInfo, 'Manager', '네트워크 복구됨', '정상 모드 복귀 및 즉시 수집');

    if Dm.FIpMap.TryGetValue(IP, Info) then
    begin
      Info.RegisterSuccess;
      Dm.FIpMap[IP] := Info;
    end;

    Result := True;
  end
  else
  begin
    if Dm.FIpMap.TryGetValue(IP, Info) then
    begin
      Info.RegisterFailure;
      Dm.FIpMap[IP] := Info;
    end;
  end;
end;
}

procedure TTh_Manager.PushToQueueTemp(Data: TTPTemp);
begin

  if Assigned(Dm) and (Length(Dm.LQueTemp) > 0) then
  begin
    if Dm.LQueTemp[0].QueueSize < Dm.LQueTempCapacity then
      Dm.LQueTemp[0].PushItem(Data)
    else
      SendLog(etError, 'Th_Manager', 'Temp Queue size limit exceeded', '');
  end;

  if Assigned(Dm) and (Length(Dm.RQueTemp) > 0) and (Dm.RDbErr = False) then
  begin
    if Dm.RQueTemp[0].QueueSize < Dm.RQueTempCapacity then
      Dm.RQueTemp[0].PushItem(Data)
    else
      SendLog(etError, 'Th_Manager', 'Temp Queue size limit exceeded', '');
  end;

end;

procedure TTh_Manager.PushToQueueFlow(Data: TTPFlow);
begin

  if Assigned(Dm) and (Length(Dm.LQueFlow) > 0) then
  begin
    if Dm.LQueFlow[0].QueueSize < Dm.LQueFlowCapacity then
      Dm.LQueFlow[0].PushItem(Data)
    else
      SendLog(etError, 'Th_Manager', 'Temp Queue size limit exceeded', '');
  end;

  if Assigned(Dm) and (Length(Dm.RQueFlow) > 0) and (Dm.RDbErr = False) then
  begin
    if Dm.RQueFlow[0].QueueSize < Dm.RQueFlowCapacity then
      Dm.RQueFlow[0].PushItem(Data)
    else
      SendLog(etError, 'Th_Manager', 'Temp Queue size limit exceeded', '');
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
  TempThread: TTh_TempWorker;
  Info: TIpStatusInfo;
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
    if Elapsed >= Dm.CycleInterval then
      Remaining := 0
    else
      Remaining := Dm.CycleInterval - Elapsed;

    if WaitForMultipleObjects(Length(Handles), @Handles[0], True, Remaining) = WAIT_TIMEOUT then
    begin
      SendLog(etError, 'Manager', '스레드 완료 시간 초과', '');
      // 타임아웃 발생 시 TempThreads의 작업 중지 및 IP 상태 갱신

      if Assigned(PowerThread) then
      begin
        if Dm.FIpMap.TryGetValue(PowerThread.IP, Info) then
        begin
          Inc(Info.RetryCount);
          Info.LastChecked := Now;
          Info.LastFailedTime := Now;
          Info.IsAvailable := False;
          Dm.FIpMap[TempThread.IP] := Info;
          SendLog(etWarning, 'Manager',
                  Format('IP [%s] 타임아웃으로 오프라인 처리', [TempThread.IP]), '');
        end;
      end;


      for I := 0 to High(TempThreads) do
      begin
        if Assigned(TempThreads[I]) then
        begin
          TempThread := TempThreads[I];
          TempThread.StopCycle; // 작업 중지 요청
          if Dm.FIpMap.TryGetValue(TempThread.IP, Info) then
          begin
            Inc(Info.RetryCount);
            Info.LastChecked := Now;
            Info.LastFailedTime := Now;
            Info.IsAvailable := False;
            Dm.FIpMap[TempThread.IP] := Info;
            SendLog(etWarning, 'Manager',
                    Format('IP [%s] 타임아웃으로 오프라인 처리', [TempThread.IP]), '');
          end;
        end;

      end;

      if Assigned(EcPhThread) then
      begin
        if Dm.FIpMap.TryGetValue(EcPhThread.IP, Info) then
        begin
          Inc(Info.RetryCount);
          Info.LastChecked := Now;
          Info.LastFailedTime := Now;
          Info.IsAvailable := False;
          Dm.FIpMap[TempThread.IP] := Info;
          SendLog(etWarning, 'Manager',
                  Format('IP [%s] 타임아웃으로 오프라인 처리', [TempThread.IP]), '');
        end;
      end;


    end;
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
      on E: Exception do
      begin
        SendLog(etError, 'Manager',
          Format('(Recovery Attemp) IP Connect failed [%s]', [AIP]), E.Message);
      end;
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
      if Dm.FSensors[i].IPADDR = IP then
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
  SendLog(etWarning, 'Manager', '전체 네트워크 장애 감지됨 - 복구 대기 진입', '');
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
            SendLog(etInfo, 'Manager', 'IP 복구됨: ' + Ip, '');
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

procedure TTh_Manager.SendLog(EventType: TLogEventType;
    const Source, Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, Source, Msg, Data));
end;



initialization
  Lock := TCriticalSection.Create;

finalization
  Lock.Free;


end.

