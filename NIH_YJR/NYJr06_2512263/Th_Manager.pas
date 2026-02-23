unit Th_Manager;

interface

uses
  System.Classes, System.SysUtils, Vcl.Forms, CommonTypes, CommonLog,
  Th_WorkElec, Th_WorkTemp, Th_WorkEcPh,
  Th_WriteTemp, Th_WriteFlow,
  Th_RWriteElec, Th_RWriteTemp, Th_RWriteFlow,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdGlobal,
  DateUtils, SyncObjs, Windows, System.Generics.Collections, Math,
  System.Threading;

type
  TIpWithType = record
    IP: string;
    TagType: Integer;
  end;

  TTh_Manager = class(TThread)
  private
    FStopFlag: Boolean;
    FCycleIntervalSec: Integer;
    FMainForm: TForm;
    FLogProc: TLogProc;
    FOfflineCycleCount: Integer;

    PowerThread: TTh_ElecWorker;
    TempThreads: array[0..4] of TTh_TempWorker;
    EcPhThread: TTh_EcPhWorker;

    WriteTempThread: TTh_WriteTemp;
    WriteFlowThread: TTh_WriteFlow;

    RWriteElecThread: TTh_RWriteElec;
    RWriteTempThread: TTh_RWriteTemp;
    RWriteFlowThread: TTh_RWriteFlow;

    FRecoveryOkCount: Integer;
    FRecoveryProbeIndex: Integer;

    // ====== Dynamic policy helpers (thread-safe FIpMap access) ======
    function  TryGetIpInfoLocked(const AIP: string; out Info: TIpStatusInfo): Boolean;
    procedure SetIpInfoLocked(const AIP: string; const Info: TIpStatusInfo);
    function  IsIpUseOnLocked(const AIP: string; out Info: TIpStatusInfo): Boolean;

    procedure StartAllThreads(CycleTime: TDateTime);
    procedure SendLog(EventType: TLogEventType; const Source, Msg, Data: string);
    function  AllUsableIPsAreOffline: Boolean;
    function  GetRecoveryRetryInterval(Level: Integer): Integer;
    function  TryCheckSingleIP(const AIP: string; APort: Integer): Boolean;
    procedure SleepWithCheck(TotalMSec: Integer);
    procedure WaitAllThreadsComplete(StartTick: Cardinal);
    procedure PushToQueueTemp(Data: TTPTemp);
    procedure PushToQueueFlow(Data: TTPFlow);

    function  GetSensorsByIP(const IP: string): TArray<PSensorInfo>;
    procedure RunNormalCycle(const CycleTime: TDateTime; var RetryLevel: Integer);
    procedure EnterRecoveryMode(var RetryLevel: Integer);
    function  FindTempThreadByIP(const AIP: string): TTh_TempWorker;
    function  SensorsErrCnt(var TotalErr: Integer): string;

    function  GetErrorIPList: TList<TIpWithType>;
    procedure TriggerErroredWorkersWithWait(CycleTime: TDateTime);
    function FindTempWorkerByIP(const AIP: string): TTh_TempWorker;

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
  DtMdl, YjMain;

{ ===== Thread-safe FIpMap access ===== }

function TTh_Manager.TryGetIpInfoLocked(const AIP: string; out Info: TIpStatusInfo): Boolean;
begin
  Lock.Enter;
  try
    Result := Dm.FIpMap.TryGetValue(AIP, Info);
  finally
    Lock.Leave;
  end;
end;

procedure TTh_Manager.SetIpInfoLocked(const AIP: string; const Info: TIpStatusInfo);
begin
  Lock.Enter;
  try
    if Dm.FIpMap.ContainsKey(AIP) then
      Dm.FIpMap[AIP] := Info;
  finally
    Lock.Leave;
  end;
end;

function TTh_Manager.IsIpUseOnLocked(const AIP: string; out Info: TIpStatusInfo): Boolean;
begin
  // Result=True means "Ip exists AND IpUse=True"
  Result := TryGetIpInfoLocked(AIP, Info) and Info.IpUse;
end;

{ ===== TTh_Manager ===== }

constructor TTh_Manager.Create(AMainForm: TForm; ALogProc: TLogProc; AInterval: Integer);
var
  idx: Integer;
  IP: string;
  Info: TIpStatusInfo;
begin
  inherited Create(True);
  FreeOnTerminate := True;

  FMainForm := AMainForm;
  FLogProc := ALogProc;
  FCycleIntervalSec := AInterval div 1000;

  // ===== Dynamic policy: IpUse로 스레드 생성 여부를 결정하지 않는다 =====
  // RetryCount=-1(영구 미사용)만 제외하고, 역할(IPCLS/TempIpIndexMap) 기반으로 워커 생성
  for IP in Dm.FIpMap.Keys do
  begin
    if not TryGetIpInfoLocked(IP, Info) then
      Continue;

    if Info.RetryCount = -1 then
      Continue; // 영구 미사용(구성상 제외)

    if (Info.IPCLS = '전력센서') then
    begin
      if not Assigned(PowerThread) then
      begin
        PowerThread := TTh_ElecWorker.Create(FMainForm, IP, FLogProc);
        PowerThread.Start;
      end;
    end;

    if Dm.TempIpIndexMap.ContainsKey(IP) then
    begin
      idx := Dm.TempIpIndexMap[IP];
      if (idx >= Low(TempThreads)) and (idx <= High(TempThreads)) then
      begin
        if not Assigned(TempThreads[idx]) then
        begin
          TempThreads[idx] := TTh_TempWorker.Create(FMainForm, IP, FLogProc);
          TempThreads[idx].Start;
        end;
      end;
    end;

    if (Info.IPCLS = 'EC/PH센서') then
    begin
      if not Assigned(EcPhThread) then
      begin
        EcPhThread := TTh_EcPhWorker.Create(FMainForm, IP, FLogProc);
        EcPhThread.Start;
      end;
    end;
  end;

  WriteTempThread := TTh_WriteTemp.Create(FLogProc);
  WriteFlowThread := TTh_WriteFlow.Create(FLogProc);

  if ConnROk then
  begin
    RWriteElecThread := TTh_RWriteElec.Create(FLogProc);
    RWriteTempThread := TTh_RWriteTemp.Create(FLogProc);
    RWriteFlowThread := TTh_RWriteFlow.Create(FLogProc);
  end;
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

function TTh_Manager.FindTempThreadByIP(const AIP: string): TTh_TempWorker;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to High(TempThreads) do
    if Assigned(TempThreads[i]) and (TempThreads[i].IP = AIP) then
      Exit(TempThreads[i]);
end;

procedure TTh_Manager.Execute;
var
  RetryLevel: Integer;
  WorkStartWall, WorkEndWall, NextStartTime: TDateTime;
  DurationSec: Double;
  T0, T1: UInt64;
  CycleSlot: TDateTime;
begin
  FOfflineCycleCount := 0;
  RetryLevel := 0;

  StartTime := IncMinute(Now, 1);
  StartTime := EncodeDateTime(YearOf(StartTime), MonthOf(StartTime),
                              DayOf(StartTime), HourOf(StartTime),
                              MinuteOf(StartTime), 0, 0);

  TThread.Queue(nil,
    procedure
    begin
      MainF.UpdateCycleSummary(StartTime, 0.0, 0.0, 0.0, '대기 중...');
    end);

  while (Now < StartTime) do
    Sleep(200);

  while not Terminated and not FStopFlag do
  begin
    CycleSlot := RecodeTime(Now, HourOf(Now), MinuteOf(Now), 0, 0);
    if SecondOf(Now) >= 55 then
      CycleSlot := IncMinute(CycleSlot, 1);

    StartTime := Now;
    WorkStartWall := StartTime;
    NextCycleTime := WorkStartWall + (CYCLE_INTERVAL_MS / (1000 * 60 * 60 * 24));
    T0 := GetTickCount64;

    if FOfflineCycleCount < NET_RECOVERY_THRESHOLD then
      RunNormalCycle(CycleSlot, RetryLevel)
    else
      EnterRecoveryMode(RetryLevel);

    T1 := GetTickCount64;
    WorkEndWall := Now;
    DurationSec := (T1 - T0) / 1000.0;

    if DurationSec <= 60.0 then
    begin
      NextStartTime := IncMinute(CycleSlot, 1);
      while NextStartTime <= WorkEndWall do
        NextStartTime := IncMinute(NextStartTime, 1);

      NextStartTime := RecodeTime(NextStartTime, HourOf(NextStartTime), MinuteOf(NextStartTime), 0, 0);
      if NextStartTime <= Now then
        NextStartTime := IncMinute(NextStartTime, 1);

      LogInfo(FLogProc, 'Manager',
        Format('Cycle Ended: %s (%.1f초 소요), 다음주기: %s (대기 중...)',
        [FormatDateTime('hh:nn:ss', WorkEndWall), DurationSec, FormatDateTime('hh:nn:ss', NextStartTime)]), '');

      TThread.Queue(nil,
        procedure
        begin
          MainF.UpdateCycleSummary(0.0, WorkEndWall, DurationSec, NextStartTime, '대기 중...');
        end);

      while (Now < NextStartTime) and not Terminated and not FStopFlag do
        Sleep(200);
    end
    else
    begin
      NextStartTime := EncodeDateTime(YearOf(Now), MonthOf(Now), DayOf(Now),
                                      HourOf(Now), MinuteOf(Now) + 1, 0, 0);

      LogWarning(FLogProc, 'Manager', '소요 시간 초과',
                 FormatFloat('0.00', DurationSec) + ' 분 소요됨 → 다음 정시(' +
                 FormatDateTime('hh:nn:ss', NextStartTime) + ')까지 대기');

      TThread.Queue(nil,
        procedure
        begin
          MainF.UpdateCycleSummary(0.0, WorkEndWall, DurationSec, NextStartTime, '대기 중...');
        end);

      while (Now < NextStartTime) and not Terminated and not FStopFlag do
        Sleep(200);
    end;
  end;
end;

procedure TTh_Manager.StartAllThreads(CycleTime: TDateTime);
var
  I: Integer;
  Info: TIpStatusInfo;
begin
  // --- 1) PowerThread ---
  if Assigned(PowerThread) then
  begin
    // 동적 정책: IpUse가 False면 "수집 스킵" + 이벤트 Set
    if not IsIpUseOnLocked(PowerThread.IP, Info) then
    begin
      PowerThread.CompleteEvent.SetEvent;
    end
    else if not Dm.HasAnyUsedSensor(PowerThread.IP) then
    begin
      PowerThread.CompleteEvent.SetEvent;
    end
    else
      // IP/Port Probe는 Worker에서 수행한다.
      PowerThread.TriggerCycle(CycleTime, False);
  end;

  // --- 2) TempThreads ---
  for I := 0 to High(TempThreads) do
  begin
    if not Assigned(TempThreads[I]) then
      Continue;

    if not IsIpUseOnLocked(TempThreads[I].IP, Info) then
    begin
      TempThreads[I].CompleteEvent.SetEvent;
      Continue;
    end;

    if not Dm.HasAnyUsedSensor(TempThreads[I].IP) then
    begin
      TempThreads[I].CompleteEvent.SetEvent;
      Continue;
    end;

    // IP/Port Probe는 Worker에서 수행한다.
    TempThreads[I].TriggerCycle(CycleTime, False);
  end;


  // --- 3) EcPhThread ---
  if Assigned(EcPhThread) then
  begin
    if not IsIpUseOnLocked(EcPhThread.IP, Info) then
    begin
      EcPhThread.CompleteEvent.SetEvent;
    end
    else if not Dm.HasAnyUsedSensor(EcPhThread.IP) then
    begin
      EcPhThread.CompleteEvent.SetEvent;
    end
    else
    begin
      // IP/Port Probe는 Worker에서 수행한다.
      EcPhThread.TriggerCycle(CycleTime, False);
    end;
  end;

end;

procedure TTh_Manager.TriggerErroredWorkersWithWait(CycleTime: TDateTime);
var
  ErrList: TList<TIpWithType>;
  Item: TIpWithType;
  Handles: array of THandle;
  WorkerTemp: TTh_TempWorker;
  RemainingMs: Integer;
  Info: TIpStatusInfo;

  procedure AddHandle(AHandle: THandle);
  var
    L: Integer;
  begin
    L := Length(Handles);
    SetLength(Handles, L + 1);
    Handles[L] := AHandle;
  end;

begin
  ErrList := GetErrorIPList;
  SendLog(etInfo, 'Manager', '오류데이터 재수집', 'TriggerErroredWorkersWithWait');

  try
    SetLength(Handles, 0);

    for Item in ErrList do
    begin
      RemainingMs := MilliSecondsBetween(NextCycleTime, Now);
      if RemainingMs < 10 * 1000 then
      begin
        SendLog(etWarning, 'Manager',
          Format('TriggerCycle 중단 - 남은 시간 %d초', [RemainingMs div 1000]), '재시도 생략');
        Break;
      end;

      // 동적 정책: 현재 시점 IpUse가 OFF면 재시도도 하지 않는다.
      if not IsIpUseOnLocked(Item.IP, Info) then
        Continue;

      case Item.TagType of
        2: // 전력(추정): PowerThread
          begin
            if Assigned(PowerThread) and SameText(PowerThread.IP, Item.IP) then
            begin
              PowerThread.TriggerCycle(CycleTime, True);
              AddHandle(PowerThread.CompleteEvent.Handle);
            end;
          end;

        4, 7: // 온도/유량(추정): TempThreads 내 해당 IP
          begin
            WorkerTemp := FindTempWorkerByIP(Item.IP);
            if Assigned(WorkerTemp) then
            begin
              WorkerTemp.TriggerCycle(CycleTime, True);
              AddHandle(WorkerTemp.CompleteEvent.Handle);
            end;
          end;

        11: // EC/PH: EcPhThread
          begin
            if Assigned(EcPhThread) and SameText(EcPhThread.IP, Item.IP) then
            begin
              EcPhThread.TriggerCycle(CycleTime, True);
              AddHandle(EcPhThread.CompleteEvent.Handle);
            end;
          end;
      else
        // 기타는 무시
      end;
    end;

    // 이번 재시도 대상이 없다면 바로 종료
    if Length(Handles) = 0 then
      Exit;

    // NextCycleTime까지 남은 시간 내에서만 기다린다.
    RemainingMs := MilliSecondsBetween(NextCycleTime, Now);
    if RemainingMs < 0 then RemainingMs := 0;

    case WaitForMultipleObjects(Length(Handles), @Handles[0], True, RemainingMs) of
      WAIT_OBJECT_0:
        begin
          // all signaled
        end;
      WAIT_TIMEOUT:
        begin
          SendLog(etWarning, 'Manager', '재시도 대기 타임아웃', '');
        end;
    else
      SendLog(etWarning, 'Manager', '재시도 대기 오류', SysErrorMessage(GetLastError));
    end;

  finally
    ErrList.Free;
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
    if not TryGetIpInfoLocked(IP, Info) then
      Continue;

    // 동적 정책: IpUse=True 이면서 수집 대상 센서(TAG_USE) 있는 IP만 "usable"로 본다.
    if not Info.IpUse then
      Continue;

    if Info.RetryCount = -1 then
      Continue;

    if not Dm.HasAnyUsedSensor(IP) then
      Continue;

    HasUsableIP := True;

    if Info.IsAvailable then
    begin
      HasOnlineIP := True;
      Break;
    end;
  end;

  Result := HasUsableIP and (not HasOnlineIP);
end;

procedure TTh_Manager.WaitAllThreadsComplete(StartTick: Cardinal);
var
  Handles: array of THandle;
  I: Integer;
  Elapsed, Remaining: Cardinal;
  Info: TIpStatusInfo;
  WaitResult: DWORD;
begin
  SetLength(Handles, 0);

  if Assigned(PowerThread) then
    Handles := Handles + [PowerThread.CompleteEvent.Handle];

  for I := 0 to High(TempThreads) do
    if Assigned(TempThreads[I]) then
      Handles := Handles + [TempThreads[I].CompleteEvent.Handle];

  if Assigned(EcPhThread) then
    Handles := Handles + [EcPhThread.CompleteEvent.Handle];

  if Length(Handles) = 0 then
    Exit;

  Elapsed := GetTickCount - StartTick;
  Remaining := IfThen(Elapsed >= CYCLE_INTERVAL_MS, 0, CYCLE_INTERVAL_MS - Elapsed);

  WaitResult := WaitForMultipleObjects(Length(Handles), @Handles[0], True, Remaining);

  if WaitResult = WAIT_TIMEOUT then
  begin
    SendLog(etError, 'Manager', '스레드 완료 시간 초과 - 강제 종료 조치 실행', '');

    // 주의: 정책 OFF(IpUse=False)인 IP는 네트워크 장애로 마킹하지 않는다.
    if Assigned(PowerThread) then
    begin
      if not PowerThread.Finished then
      begin
        PowerThread.Terminate;
        PowerThread.StopCycle;
      end;

      if TryGetIpInfoLocked(PowerThread.IP, Info) and Info.IpUse then
      begin
        Info.IsAvailable := False;
        Inc(Info.RetryCount);
        Info.LastFailedTime := Now;
        SetIpInfoLocked(PowerThread.IP, Info);
      end;
    end;

    for I := 0 to High(TempThreads) do
    begin
      if Assigned(TempThreads[I]) and not TempThreads[I].Finished then
      begin
        TempThreads[I].Terminate;
        TempThreads[I].StopCycle;

        if TryGetIpInfoLocked(TempThreads[I].IP, Info) and Info.IpUse then
        begin
          Info.IsAvailable := False;
          Inc(Info.RetryCount);
          Info.LastFailedTime := Now;
          SetIpInfoLocked(TempThreads[I].IP, Info);
        end;
      end;
    end;

    if Assigned(EcPhThread) and not EcPhThread.Finished then
    begin
      EcPhThread.Terminate;
      EcPhThread.StopCycle;

      if TryGetIpInfoLocked(EcPhThread.IP, Info) and Info.IpUse then
      begin
        Info.IsAvailable := False;
        Inc(Info.RetryCount);
        Info.LastFailedTime := Now;
        SetIpInfoLocked(EcPhThread.IP, Info);
      end;
    end;

    Exit;
  end;

  TThread.Queue(nil, procedure begin Application.ProcessMessages; end);
end;

procedure TTh_Manager.SleepWithCheck(TotalMSec: Integer);
const
  SLICE = 250;
var
  Remain: Integer;
begin
  Remain := TotalMSec;
  while (Remain > 0) and (not Terminated) and (not FStopFlag) do
  begin
    Sleep(Min(SLICE, Remain));
    Dec(Remain, SLICE);
  end;
end;

procedure TTh_Manager.SendLog(EventType: TLogEventType; const Source, Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, Source, Msg, Data));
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

procedure TTh_Manager.MarkIpFailed(const AIP: string);
var
  Info: TIpStatusInfo;
begin
  if TryGetIpInfoLocked(AIP, Info) then
  begin
    // 정책 OFF면 실패 마킹하지 않음(원하면 이 정책은 변경 가능)
    if not Info.IpUse then Exit;

    Info.IsAvailable := False;
    Info.LastFailedTime := Now;
    Inc(Info.RetryCount);
    Info.LastChecked := Now;
    SetIpInfoLocked(AIP, Info);
  end;
end;

procedure TTh_Manager.MarkIpRecovered(const AIP: string);
var
  Info: TIpStatusInfo;
begin
  if TryGetIpInfoLocked(AIP, Info) then
  begin
    // 정책 OFF면 굳이 상태를 건드리지 않음(원하면 변경 가능)
    if not Info.IpUse then Exit;

    Info.IsAvailable := True;
    Info.RetryCount := 0;
    Info.LastChecked := Now;
    SetIpInfoLocked(AIP, Info);
  end;
end;

function TTh_Manager.IsIpUsable(const AIP: string): Boolean;
var
  Info: TIpStatusInfo;
begin
  if not TryGetIpInfoLocked(AIP, Info) then
    Exit(True);

  // 정책 OFF면 "사용 안 함"이므로, Usable=False로 보는 쪽이 더 일관적
  if not Info.IpUse then
    Exit(False);

  if not Info.IsAvailable then
    Result := MinutesBetween(Now, Info.LastFailedTime) > 1
  else
    Result := True;
end;

function TTh_Manager.SensorsErrCnt(var TotalErr: Integer): string;
var
  i, ErrE, ErrT, ErrF, ErrP: Integer;
begin
  ErrE := 0; ErrT := 0; ErrF := 0; ErrP := 0;
  TotalErr := 0;

  for i := 0 to High(Dm.FSensors) do
  begin
    if (Dm.FSensors[i].ERRCNT > 0) then
    begin
      case Dm.FSensors[i].TAG_TYPE of
        2: Inc(ErrE);
        4: Inc(ErrF);
        7: Inc(ErrT);
        11: Inc(ErrP);
      end;
      Inc(TotalErr); // 합계 증가
    end;
  end;

  Result := Format('Elec[%d], Temp[%d], flow[%d], EcPh[%d]', [ErrE, ErrT, ErrF, ErrP]);
end;

function TTh_Manager.GetErrorIPList: TList<TIpWithType>;
var
  i: Integer;
  IP: string;
  IpSet: TDictionary<string, Integer>; // IP => TAG_TYPE
  Rec: TIpWithType;
begin
  Result := TList<TIpWithType>.Create;
  IpSet := TDictionary<string, Integer>.Create;

  try
    for i := 0 to High(Dm.FSensors) do
    begin
      with Dm.FSensors[i] do
      begin
        if (ERRCNT > 0) and (TAG_TYPE in [2, 4, 7, 11]) then
        begin
          IP := IPADDR;
          if not IpSet.ContainsKey(IP) then
          begin
            IpSet.Add(IP, TAG_TYPE);
            Rec.IP := IP;
            Rec.TagType := TAG_TYPE;
            Result.Add(Rec);
          end;
        end;
      end;
    end;
  finally
    IpSet.Free;
  end;
end;

procedure TTh_Manager.RunNormalCycle(const CycleTime: TDateTime; var RetryLevel: Integer);
var
  CycleStart: TDateTime;
  TempS : string;
  i, ErrCnt : integer;
  Slot: TDateTime;
begin
  CycleStart := Now;

// 주기 시작 로그
  SendLog(etInfo, 'Manager', 'Cycle Started: ' +
    Format('Start: %s, Next: %s, Interval: %.0f Min', [
      FormatDateTime('yyyy-mm-dd hh:nn:ss', StartTime),
      FormatDateTime('yyyy-mm-dd hh:nn:ss', NextCycleTime),
       CYCLE_INTERVAL_MS / 60000
    ]), '');

  TThread.Synchronize(nil,
  procedure
  begin
    if Assigned(MainF) then
      MainF.UpdateCycleSummary(StartTime, 0.0, 0.0, NextCycleTime, '데이터 수집중..');
  end);

  InitNaNTempData(GTempData);
  InitNaNFlowData(GFlowData);

  Slot := RecodeTime(CycleTime, HourOf(CycleTime), MinuteOf(CycleTime), 0, 0);
  StartAllThreads(Slot);
  WaitAllThreadsComplete(GetTickCount);
  SendLog(etInfo, 'Manager', 'WaitAllThreadsComplete!!', '');

  TempS := SensorsErrCnt(ErrCnt);
  if Errcnt = 0 then
     SendLog(etInfo, 'Manager', 'SensorErrCnt :' + TempS, '')
  else
     SendLog(etWarning, 'Manager', 'SensorErrCnt :' + TempS, '');

  if Errcnt > 0 then
  begin
    // ★ 2차 수집 수행
    TriggerErroredWorkersWithWait(Slot);  // 2차 실패 수집 및 대기

    // ★ 2차 수집 후 최종 에러 상태를 다시 계산해서 로그
    TempS := SensorsErrCnt(ErrCnt);
    if ErrCnt = 0  then
      SendLog(etWarning, 'Manager', 'SensorErrCnt (after retry):' + TempS, '')
    else
      SendLog(etError, 'Manager', 'SensorErrCnt (after retry):' + TempS, '');
  end;

  SendLog(etInfo, 'Manager', '데이터 수집 완료!!', '');

  if not AllUsableIPsAreOffline then
  begin
    FOfflineCycleCount := 0;
    RetryLevel := 0;
    // ElecWorker(Th_WorkElec)가 Local DB 저장 + q_elec enqueue 까지 수행하므로
    // Manager에서 별도의 메모리 큐 푸시는 수행하지 않습니다.

    // 변경: 실제 데이터 있을 때만 푸시
    if HasAnyTempData(GTempData) then
      PushToQueueTemp(GTempData);

    if HasAnyFlowData(GFlowData) then
      PushToQueueFlow(GFlowData);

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

  // 현재 TAG_USE=True 센서를 가진 IP 중 하나를 골라 프로빙 대상 반환
  function SelectProbeTarget(out AIP: string; out APort: Integer): Boolean;
  var
    Keys: TArray<string>;
    Info: TIpStatusInfo;
    i, s: Integer;
    StartIdx, Idx: Integer;
  begin
    Result := False;
    AIP := '';
    APort := 0;

    Keys := Dm.FIpMap.Keys.ToArray;
    if Length(Keys) = 0 then Exit;

    StartIdx := FRecoveryProbeIndex mod Length(Keys);

    for i := 0 to High(Keys) do
    begin
      Idx := (StartIdx + i) mod Length(Keys);

      if not Dm.FIpMap.TryGetValue(Keys[Idx], Info) then
        Continue;

      if Info.RetryCount = -1 then Continue;
      if not Info.IpUse then Continue;
      if not Dm.HasAnyUsedSensor(Keys[Idx]) then Continue;

      // 해당 IP의 TAG_USE=True 센서 중 첫 포트 선택
      for s := 0 to High(Dm.Sensors) do
      begin
        if (Dm.Sensors[s].IPADDR = Keys[Idx]) and
           (Dm.Sensors[s].TAG_USE) then
        begin
          AIP   := Keys[Idx];
          APort := Dm.Sensors[s].TAG_PORT;
          FRecoveryProbeIndex := Idx + 1;
          Exit(True);
        end;
      end;
    end;
  end;

var
  RetryIntervalSec: Integer;
  ProbeIP: string;
  ProbePort: Integer;
  Info: TIpStatusInfo;
begin
  FRecoveryOkCount := 0;

  while not Terminated and not FStopFlag and AllUsableIPsAreOffline do
  begin
    RetryIntervalSec := GetRecoveryRetryInterval(RetryLevel);
    LogInfo(FLogProc, 'Manager',
      Format('복구 모드: %d분 후 연결 점검', [RetryIntervalSec div 60]), '');

    SleepWithCheck(RetryIntervalSec * 1000);
    if Terminated or FStopFlag then Exit;

    if not SelectProbeTarget(ProbeIP, ProbePort) then
    begin
      LogWarning(FLogProc, 'Manager',
        '복구 점검 스킵', '유효한 TAG_USE IP 없음');
      Exit;
    end;

    if TryCheckSingleIP(ProbeIP, ProbePort) then
    begin
      Inc(FRecoveryOkCount);

      if Dm.FIpMap.TryGetValue(ProbeIP, Info) then
      begin
        Info.RegisterSuccess;
        Dm.FIpMap[ProbeIP] := Info;
      end;

      LogInfo(FLogProc, 'Manager',
        Format('복구 신호 감지 (%d/2): %s:%d',
          [FRecoveryOkCount, ProbeIP, ProbePort]), '');

      // ★ 연속 2회 성공 시에만 정상 복귀
      if FRecoveryOkCount >= 2 then
      begin
        LogInfo(FLogProc, 'Manager',
          '복구 확정 → 정상 수집 재개', '');

        FOfflineCycleCount := 0;
        RetryLevel := 0;

        StartAllThreads(Now);
        Break;
      end;
    end
    else
    begin
      FRecoveryOkCount := 0;

      if Dm.FIpMap.TryGetValue(ProbeIP, Info) then
      begin
        Info.RegisterFailure;
        Dm.FIpMap[ProbeIP] := Info;
      end;

      if RetryLevel < 6 then
        Inc(RetryLevel);
    end;
  end;
end;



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

function TTh_Manager.FindTempWorkerByIP(const AIP: string): TTh_TempWorker;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to High(TempThreads) do
  begin
    if Assigned(TempThreads[i]) and SameText(TempThreads[i].IP, AIP) then
      Exit(TempThreads[i]);
  end;
end;


{
procedure TTh_Manager.UpdateElecNeedCollectFlags(ErrList: TList<TIpWithType>);
var
  i: Integer;
  Sensor: PSensorInfo;
  Item: TIpWithType;
begin
  if not Assigned(PowerThread) then Exit;

  for i := 0 to High(PowerThread.FSensorStates) do
    PowerThread.FSensorStates[i].NeedCollect := False;

  for Item in ErrList do
  begin
    if Item.TagType <> 2 then Continue;
    // ElecWorker(Th_WorkElec)가 Local DB 저장 + q_elec enqueue 까지 수행하므로
    // Manager에서 별도의 메모리 큐 푸시는 수행하지 않습니다.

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
      if (Info.RetryCount <> -1) and Info.IpUse then // 사용 가능한 IP (RetryCount가 -1이 아닌 경우)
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
}
initialization
  Lock := TCriticalSection.Create;

finalization
  Lock.Free;


end.

