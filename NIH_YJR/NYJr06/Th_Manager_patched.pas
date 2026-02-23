unit Th_Manager;

interface

uses
  System.Classes, System.SysUtils, Vcl.Forms, CommonTypes, CommonLog,
  Th_WorkElec, Th_WorkTemp, Th_WorkEcPh,
  Th_WriteElec, Th_WriteTemp, Th_WriteFlow,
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
    function  CheckAndUpdateIPRecovery: Boolean;
    function  FindTempThreadByIP(const AIP: string): TTh_TempWorker;
//    function  SensorsErrCnt: string;
    function  SensorsErrCnt(var TotalErr: Integer): string;

    function  GetErrorIPList: TList<TIpWithType>;
    procedure TriggerErroredWorkersWithWait(CycleTime: TDateTime);
//    procedure UpdateElecNeedCollectFlags(ErrList: TList<TIpWithType>);
    function  TryProbeIP(const AIP: string; APort: Integer): Boolean;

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

{ TTh_Manager }

constructor TTh_Manager.Create(AMainForm: TForm; ALogProc: TLogProc; AInterval: Integer);
var
  idx: integer;
  IP: string;
  Info: TIpStatusInfo;
begin
  inherited Create(True);   // ← 반드시 True (Suspended)
  FreeOnTerminate := True;
//  FStopFlag := False;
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
    end;

    if Dm.TempIpIndexMap.ContainsKey(IP) then
    begin
      idx := Dm.TempIpIndexMap[IP];
      TempThreads[idx] := TTh_TempWorker.Create(FMainForm, IP, FLogProc);
      TempThreads[idx].Start;
    end;

    if info.IPCLS = 'EC/PH센서' then
    begin
      EcPhThread := TTh_EcPhWorker.Create(FMainForm, IP, FLogProc);
      EcPhThread.Start;
    end;

  end;

  WriteElecThread := TTh_WriteElec.Create(FLogProc);
  WriteTempThread := TTh_WriteTemp.Create(FLogProc);
  WriteFlowThread := TTh_WriteFlow.Create(FLogProc);

  if ConnROk then
  begin
    RWriteElecThread := TTh_RWriteElec.Create(FLogProc);
    RWriteTempThread := TTh_RWriteTemp.Create(FLogProc);
    RWriteFlowThread := TTh_RWriteFlow.Create(FLogProc);
  end;

end;

function TTh_Manager.FindTempThreadByIP(const AIP: string): TTh_TempWorker;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to High(TempThreads) do
    if Assigned(TempThreads[i]) and (TempThreads[i].IP = AIP) then
    begin
      Result := TempThreads[i];
      Break;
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
  WorkStartWall, WorkEndWall, NextStartTime: TDateTime;
  DurationSec: Double;
  T0, T1: UInt64;
  CycleSlot: TDateTime;
begin
  FOfflineCycleCount := 0;
  RetryLevel := 0;

  // 다음 분 단위 정시 시각 계산
  StartTime := IncMinute(Now, 1); //전역변수 1분 후
  StartTime := EncodeDateTime(YearOf(StartTime), MonthOf(StartTime),
                              DayOf(StartTime), HourOf(StartTime),
                              MinuteOf(StartTime), 0, 0); // 초와 밀리초를 0으로 설정

  TThread.Queue(nil,
  procedure
  begin
    MainF.UpdateCycleSummary(StartTime, 0.0, 0.0, 0.0, '대기 중...');
  end);

  while (Now < StartTime) do
      Sleep(200);

  while not Terminated and not FStopFlag do
  begin
  // 1) 이번 사이클 슬롯(분 정각) 고정
//    CycleSlot := EncodeDateTime(
//                   YearOf(Now), MonthOf(Now), DayOf(Now),
//                   HourOf(Now), MinuteOf(Now), 0, 0);
    CycleSlot := RecodeTime(Now, HourOf(Now), MinuteOf(Now), 0, 0);

    if SecondOf(Now) >= 55 then
      CycleSlot := IncMinute(CycleSlot, 1);

    StartTime := Now; // 전역 변수 설정
    WorkStartWall := StartTime;
    NextCycleTime := WorkStartWall + (CYCLE_INTERVAL_MS / (1000 * 60 * 60 * 24)); // 5분 후
    T0 := GetTickCount64;     // ← 틱 측정 시작

//    LogInfo(FLogProc, 'Manager', '주기 시작', FormatDateTime('hh:nn:ss', WorkStart));

    if FOfflineCycleCount < NET_RECOVERY_THRESHOLD then
      RunNormalCycle(CycleSlot, RetryLevel)
    else
      EnterRecoveryMode(RetryLevel);

    T1 := GetTickCount64;      // ← 틱 측정 종료

    WorkEndWall := Now;
    DurationSec := (T1 - T0) / 1000.0;  // ← 틱 기반 경과시간

    if DurationSec <= 60.0 then   // 수집시간이 1분 이내이면
    begin

      NextStartTime := IncMinute(CycleSlot, 1);

      while NextStartTime <= WorkEndWall do
        NextStartTime := IncMinute(NextStartTime, 1);

      NextStartTime := RecodeTime(NextStartTime,HourOf(NextStartTime),MinuteOf(NextStartTime), 0, 0);

      if NextStartTime <= Now then
        NextStartTime := IncMinute(NextStartTime, 1);

      LogInfo(FLogProc, 'Manager', Format('Cycle Ended: %s (%.1f초 소요), 다음주기: %s (대기 중...)',
        [FormatDateTime('hh:nn:ss', WorkEndWall), DurationSec, FormatDateTime('hh:nn:ss', NextStartTime)]), '');

      TThread.Queue(nil,
      procedure
      begin
        MainF.UpdateCycleSummary(0.0, WorkEndWall, DurationSec, NextStartTime, '대기 중...');
      end);

      while (Now < NextStartTime) and not Terminated and not FStopFlag do
      begin
        Sleep(200); // 안정적인 대기
      end;

    end
    else
    begin
       // 소요 시간이 오래 걸린 경우에도 다음 정시 시각까지 기다림
      NextStartTime := EncodeDateTime(YearOf(Now), MonthOf(Now), DayOf(Now),
                                      HourOf(Now), MinuteOf(Now) + 1, 0, 0 );

      LogWarning(FLogProc, 'Manager', '소요 시간 초과',
                 FormatFloat('0.00', DurationSec) + ' 분 소요됨 → 다음 정시(' +
                 FormatDateTime('hh:nn:ss', NextStartTime) + ')까지 대기');

      TThread.Queue(nil, procedure
      begin
        MainF.UpdateCycleSummary(0.0, WorkEndWall, DurationSec, NextStartTime, '대기 중...');
      end);

      while (Now < NextStartTime) and not Terminated and not FStopFlag do
        Sleep(200);
    end;

  end;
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

procedure TTh_Manager.TriggerErroredWorkersWithWait(CycleTime: TDateTime);
var
  ErrList: TList<TIpWithType>;
  Item: TIpWithType;
  Handles: array of THandle;
  WorkerTemp: TTh_TempWorker;
  RemainingSec: Integer;
begin
  ErrList := GetErrorIPList;

  SendLog(etInfo, 'Manager', '오류데이터 재수집', 'TriggerErroredWorkersWithWait');

  try
//    UpdateElecNeedCollectFlags(ErrList);
    SetLength(Handles, 0);

    for Item in ErrList do
    begin
      RemainingSec := SecondsBetween(NextCycleTime, Now);
      if RemainingSec < 10 then
      begin
        SendLog(etWarning, 'Manager',
          Format('TriggerCycle 중단 - 남은 시간 %d초', [RemainingSec]), '재시도 생략');
        Break;
      end;

      case Item.TagType of
        2: // PowerThread
          if Assigned(PowerThread) then
          begin
            PowerThread.ResetCompleteEvent;
            PowerThread.TriggerCycle(CycleTime, True);
            Handles := Handles + [PowerThread.CompleteEvent.Handle];
          end;

        4, 7: // TempThreads
          begin
            WorkerTemp := FindTempThreadByIP(Item.IP);
            if Assigned(WorkerTemp) then
            begin
              WorkerTemp.ResetCompleteEvent;
              WorkerTemp.TriggerCycle(CycleTime, True);
              Handles := Handles + [WorkerTemp.CompleteEvent.Handle];
            end;
          end;

        11: // EcPhThread
          if Assigned(EcPhThread) then
          begin
            EcPhThread.ResetCompleteEvent;
            EcPhThread.TriggerCycle(CycleTime, True);
            Handles := Handles + [EcPhThread.CompleteEvent.Handle];
          end;
      end;

      SendLog(etReport, 'Manager', '재시도 수집 요청됨', Item.IP);
    end;

    if Length(Handles) > 0 then
    begin
      if WaitForMultipleObjects(Length(Handles), @Handles[0], True, 3000) = WAIT_TIMEOUT then
        SendLog(etWarning, 'Manager', '재시도된 수집 중 타임아웃', '');
    end;

  finally
    ErrList.Free;
  end;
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

end;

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
    IP: string;
    Info: TIpStatusInfo;
    i: Integer;
  begin
    Result := False;
    AIP := '';
    APort := 0;

    for IP in Dm.FIpMap.Keys do
    begin
      if not Dm.FIpMap.TryGetValue(IP, Info) then
        Continue;
      if Info.RetryCount = -1 then
        Continue; // 미사용 IP 제외

      // 이 IP가 현재 수집 대상인지(센서 중 하나라도 TAG_USE=True)
      if not Dm.HasAnyUsedSensor(IP) then
        Continue;

      // 해당 IP의 사용중 센서 중 첫번째 센서의 포트를 사용 (간단 구현)
      for i := 0 to High(Dm.Sensors) do
        if (Dm.Sensors[i].IPADDR = IP) and (Dm.Sensors[i].TAG_USE) then
        begin
          AIP   := IP;
          APort := Dm.Sensors[i].TAG_PORT;
          Exit(True);
        end;
    end;
  end;

var
  RetryIntervalSec: Integer;
  ProbeIP: string;
  ProbePort: Integer;
  Info: TIpStatusInfo;
begin
  while not Terminated and not FStopFlag and AllUsableIPsAreOffline do
  begin
    RetryIntervalSec := GetRecoveryRetryInterval(RetryLevel);
    LogInfo(FLogProc, 'Manager',
      Format('복구 모드: %d분 후 연결 점검', [RetryIntervalSec div 60]), '');

    SleepWithCheck(RetryIntervalSec * 1000);
    if Terminated or FStopFlag then Exit;

    // 현재 시점 기준의 "유효 대상 IP" 선택 (TAG_USE 동적 반영)
    if not SelectProbeTarget(ProbeIP, ProbePort) then
    begin
      LogWarning(FLogProc, 'Manager', '복구 점검 스킵', 'TAG_USE=True 센서가 있는 IP가 없습니다');
      Exit; // 대상이 없으면 복구모드 의미가 없음 → 정상 루프에서 다시 판단
    end;

    // 간단 접속 확인
    if TryCheckSingleIP(ProbeIP, ProbePort) then
    begin
      if Dm.FIpMap.TryGetValue(ProbeIP, Info) then
      begin
        Info.RegisterSuccess;
        Dm.FIpMap[ProbeIP] := Info;
      end;

      LogInfo(FLogProc, 'Manager',
        Format('복구 성공: [%s:%d] → 즉시 수집 재개', [ProbeIP, ProbePort]), '');

      // 정상 모드 복귀
      FOfflineCycleCount := 0;
      RetryLevel := 0;
      StartAllThreads(Now);
      Break;
    end
    else
    begin
      if Dm.FIpMap.TryGetValue(ProbeIP, Info) then
      begin
        Info.RegisterFailure;
        Dm.FIpMap[ProbeIP] := Info;
      end;

      if RetryLevel < 6 then
        Inc(RetryLevel); // 30분 상한까지 증가
    end;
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

if Assigned(Dm) and (Length(Dm.RQueElec) > 0) and (Dm.RDbErr = False) then
  begin
    if Dm.RQueElec[0].QueueSize < Dm.RQueElecCapacity then
      Dm.RQueElec[0].PushItem(Data)
    else
      SendLog(etError, 'ElecWorker', 'Electric Queue size limit exceeded','');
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

procedure TTh_Manager.StartAllThreads(CycleTime: TDateTime);
var
  I, J: Integer;
  Info: TIpStatusInfo;
  PortToProbe: Integer;
  Sensors: TArray<PSensorInfo>;
begin
  // --- 1. PowerThread (전력 센서) ---
  if Assigned(PowerThread) then
  begin
    PowerThread.ResetCompleteEvent; // ★ 무조건 리셋

    if not Dm.HasAnyUsedSensor(PowerThread.IP) then
      PowerThread.CompleteEvent.SetEvent
    else
    begin
      Sensors := GetSensorsByIP(PowerThread.IP);
      PortToProbe := 0;
      for J := 0 to High(Sensors) do
        if Sensors[J]^.TAG_USE then
        begin
          PortToProbe := Sensors[J]^.TAG_PORT;
          Break;
        end;

      // 프로빙 시도 (실패 시 상태만 변경, Trigger는 아래에서 공통 수행)
      if (PortToProbe = 0) or (not TryProbeIP(PowerThread.IP, PortToProbe)) then
      begin
        PowerThread.CompleteEvent.SetEvent;
        SendLog(etWarning, 'Manager', Format('Power IP [%s] Probe Fail', [PowerThread.IP]), '');
      end
      else
        PowerThread.TriggerCycle(CycleTime, False);
    end;

  end;

  // --- 2. TempThreads (온도 센서) ---
  for I := 0 to High(TempThreads) do
  begin
    if Assigned(TempThreads[I]) then
    begin
      TempThreads[I].ResetCompleteEvent; // ★ 무조건 리셋

      if not Dm.HasAnyUsedSensor(TempThreads[I].IP) then
        TempThreads[I].CompleteEvent.SetEvent
      else
      begin
        Sensors := GetSensorsByIP(TempThreads[I].IP);
        PortToProbe := 0;
        for J := 0 to High(Sensors) do
          if Sensors[J]^.TAG_USE then
          begin
            PortToProbe := Sensors[J]^.TAG_PORT;
            Break;
          end;

        if (PortToProbe = 0) or (not TryProbeIP(TempThreads[I].IP, PortToProbe)) then
        begin
          TempThreads[I].CompleteEvent.SetEvent;
          SendLog(etWarning, 'Manager', Format('Temp IP [%s] Probe Fail', [TempThreads[I].IP]), '');
        end
        else
          TempThreads[I].TriggerCycle(CycleTime); // ★ 무조건 호출
      end;

    end;
  end;

  // --- 3. EcPhThread (EC/PH 센서) ---
  if Assigned(EcPhThread) then
  begin
    EcPhThread.ResetCompleteEvent; // ★ 무조건 리셋

    if not Dm.HasAnyUsedSensor(EcPhThread.IP) then
      EcPhThread.CompleteEvent.SetEvent
    else
    begin
      Sensors := GetSensorsByIP(EcPhThread.IP);
      PortToProbe := 0;
      for J := 0 to High(Sensors) do
        if Sensors[J]^.TAG_USE then
        begin
          PortToProbe := Sensors[J]^.TAG_PORT;
          Break;
        end;

      if (PortToProbe = 0) or (not TryProbeIP(EcPhThread.IP, PortToProbe)) then
      begin
        EcPhThread.CompleteEvent.SetEvent;
        SendLog(etWarning, 'Manager', Format('EcPh IP [%s] Probe Fail', [EcPhThread.IP]), '');
      end
      else
        EcPhThread.TriggerCycle(CycleTime); // ★ 무조건 호출
    end;

  end;
end;

procedure TTh_Manager.WaitAllThreadsComplete(StartTick: Cardinal);
var
  Handles: array of THandle;
  I: Integer;
  Elapsed, Remaining: Cardinal;
  TempThread: TTh_TempWorker;
  Info: TIpStatusInfo;
  WaitResult: DWORD;
begin
  SetLength(Handles, 0);  // 초기화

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

  // ★★★★★ 가장 중요한 부분 ★★★★★
  WaitResult := WaitForMultipleObjects(Length(Handles), @Handles[0], True, Remaining);

  if WaitResult = WAIT_TIMEOUT then
  begin
    SendLog(etError, 'Manager', '스레드 완료 시간 초과 - 강제 종료 조치 실행', '');

// 1. PowerThread 강제 종료
    if Assigned(PowerThread) then
    begin
      if not PowerThread.Finished then   // ← 여기만 Finished로 변경!
      begin
        PowerThread.Terminate;
        PowerThread.StopCycle;  // 있으면 호출
      end;
      // 상태 업데이트
      if Dm.FIpMap.TryGetValue(PowerThread.IP, Info) then
      begin
        Info.IsAvailable := False;
        Inc(Info.RetryCount);
        Info.LastFailedTime := Now;
        Dm.FIpMap[PowerThread.IP] := Info;
      end;
    end;

// 2. TempThreads 모두 강제 종료
    for I := 0 to High(TempThreads) do
    begin
      if Assigned(TempThreads[I]) and not TempThreads[I].Finished then  // ← 여기만 변경!
      begin
        TempThreads[I].Terminate;
        TempThreads[I].StopCycle;

        if Dm.FIpMap.TryGetValue(TempThreads[I].IP, Info) then
        begin
          Info.IsAvailable := False;
          Inc(Info.RetryCount);
          Info.LastFailedTime := Now;
          Dm.FIpMap[TempThreads[I].IP] := Info;
        end;
      end;
    end;

// 3. EcPhThread도 동일
    if Assigned(EcPhThread) and not EcPhThread.Finished then  // ← 여기만 변경!
    begin
      EcPhThread.Terminate;
      EcPhThread.StopCycle;
      // 상태 업데이트...
    end;

    Exit; // 강제 탈출
  end;

// 정상 완료 시에도 UI 반응성 유지
  TThread.Queue(nil, procedure begin Application.ProcessMessages; end);
end;

procedure TTh_Manager.SleepWithCheck(TotalMSec: Integer);
const
  SLICE = 250; // ms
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

    if not Dm.HasAnyUsedSensor(IP) then
      Continue;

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

procedure TTh_Manager.SendLog(EventType: TLogEventType;
    const Source, Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, Source, Msg, Data));
end;


function TTh_Manager.TryProbeIP(const AIP: string; APort: Integer): Boolean;
var
  Client: TIdTCPClient;
begin
  Result := False;
  Client := TIdTCPClient.Create(nil);
  try
    Client.Host := AIP;
    Client.Port := APort;
    if (AIP = '172.30.1.86') then Client.ConnectTimeout := 3000  // 전력센서만
    else Client.ConnectTimeout := 2000;
    Client.ReadTimeout    := 2000;     // 2초 (기존 12초 → 더 줄임)
    if Assigned(Client.IOHandler) then
      Client.IOHandler.ReadTimeout := 1000;  // 1초 (기존 5초 → 더 줄임)
    try
      if Client.Connected then Client.Disconnect;
      Client.Connect;
      Result := Client.Connected;
    except
      on E: Exception do
      begin
//        SendLog(etWarning, 'Manager', Format('IP [%s] Probe failed', [AIP]), E.Message);
      end;
    end;
  finally
    if Client.Connected then Client.Disconnect;
    Client.Free;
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
}
initialization
  Lock := TCriticalSection.Create;

finalization
  Lock.Free;


end.

