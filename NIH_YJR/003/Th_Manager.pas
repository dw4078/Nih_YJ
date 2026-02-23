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
    procedure PushToQueueElec(Data: TTPElec);

    function  GetSensorsByIP(const IP: string): TArray<PSensorInfo>;
    procedure WaitUntilRecovery;
    procedure RunNormalCycle(var RetryLevel: Integer);
    procedure EnterRecoveryMode(var RetryLevel: Integer);
    function  CheckAndUpdateIPRecovery: Boolean;
    procedure InitNaNTempData(var AData: TTPTemp);
    procedure InitNaNFlowData(var AData: TTPFlow);
    function  TTPTempToString(const AData: TTPTemp): string;
    function  TTPFlowToString(const AData: TTPFlow): string;
    function  FindTempThreadByIP(const AIP: string): TTh_TempWorker;
//    function  SensorsErrCnt: string;
    function  SensorsErrCnt(var TotalErr: Integer): string;

    function  GetErrorIPList: TList<TIpWithType>;
    procedure TriggerErroredWorkersWithWait(CycleTime: TDateTime);
    procedure UpdateElecNeedCollectFlags(ErrList: TList<TIpWithType>);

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

//  FTh_WriteCop := TTh_WriteCop.Create(Dm.QueCop, LogEvent);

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

{
procedure TTh_Manager.Execute;
var
  RetryLevel: Integer;
  WorkStart, WorkEnd, NextStartTime: TDateTime;
  DelayMs: Integer;
  DurationMin: Double;
begin
  FOfflineCycleCount := 0;
  RetryLevel := 0;

  while not Terminated and not FStopFlag do
  begin
    WorkStart := Now;
    StartTime := WorkStart; // 전역 변수 설정
    NextCycleTime := StartTime + (Dm.CycleInterval / (1000 * 60 * 60 * 24)); // 5분 후

//    LogInfo(FLogProc, 'Manager', '주기 시작', FormatDateTime('hh:nn:ss', WorkStart));

    if FOfflineCycleCount < 2 then
    begin
      TTask.Run(procedure
      begin
        RunNormalCycle(RetryLevel);
      end).Wait;
    end
    else
      EnterRecoveryMode(RetryLevel);

    WorkEnd := Now;
    DurationMin := MinuteSpan(WorkEnd, WorkStart);

    if DurationMin <= (Dm.CycleInterval / 60000) then
    begin
      NextStartTime := IncMinute(WorkStart, 2);
      while NextStartTime <= WorkEnd do
        NextStartTime := IncMinute(NextStartTime, 2);

      LogInfo(FLogProc, 'Manager', '주기완료:' +
        FormatDateTime('hh:nn:ss', WorkEnd) + ' (' + FormatFloat('0.00', DurationMin) + ' 분 소요), ' +
        '다음주기:' + FormatDateTime('hh:nn:ss', NextStartTime) + ' (대기 중...)', '');

      TThread.Queue(nil,
      procedure
      begin
        MainF.UpdateCycleSummary(0.0, WorkEnd, DurationMin, NextStartTime, '대기 중...');
      end);

      while (Now < NextStartTime) and not Terminated and not FStopFlag do
      begin
        Sleep(200); // 안정적인 대기
      end;

    end
    else
    begin
      LogWarning(FLogProc, 'Manager', '소요 시간 초과',
        FormatFloat('0.00', DurationMin) + ' 분 소요됨 → 즉시 다음 주기 시작');
    end;

    TThread.Queue(nil,
    procedure
    begin
      MainF.UpdateEventTable;
    end);

  end;
end;
}

procedure TTh_Manager.Execute;
var
  RetryLevel: Integer;
  WorkStart, WorkEnd, FirstStartTime, NextStartTime: TDateTime;
  DelayMs: Integer;
  DurationSec: Double;
begin
  FOfflineCycleCount := 0;
  RetryLevel := 0;

  // 다음 분 단위 정시 시각 계산
  StartTime := IncMinute(Now, 1); //전역변수 1분 후
  StartTime := EncodeDateTime(
    YearOf(StartTime), MonthOf(StartTime), DayOf(StartTime),
    HourOf(StartTime), MinuteOf(StartTime), 0, 0); // 초와 밀리초를 0으로 설정

  TThread.Queue(nil,
  procedure
  begin
    MainF.UpdateCycleSummary(StartTime, 0.0, 0.0, 0.0, '대기 중...');
  end);

  while (Now < StartTime) do
      Sleep(200);

  while not Terminated and not FStopFlag do
  begin
    StartTime := Now; // 전역 변수 설정
    WorkStart := StartTime;
    NextCycleTime := WorkStart + (CYCLE_INTERVAL_MS / (1000 * 60 * 60 * 24)); // 5분 후

//    LogInfo(FLogProc, 'Manager', '주기 시작', FormatDateTime('hh:nn:ss', WorkStart));

    if FOfflineCycleCount < 2 then
    begin
      TTask.Run(procedure
      begin
        RunNormalCycle(RetryLevel);
      end).Wait;
    end
    else
      EnterRecoveryMode(RetryLevel);

    WorkEnd := Now;
    DurationSec := SecondSpan(WorkEnd, WorkStart); // 또는: (WorkEnd - WorkStart) * 24 * 60 * 60;

    if DurationSec <= 60.0 then   // 수집시간이 1분 이내이면
    begin
      NextStartTime := IncMinute(WorkStart, 1);
      while NextStartTime <= WorkEnd do
        NextStartTime := IncMinute(NextStartTime, 1);

      NextStartTime := RecodeTime(NextStartTime,
      HourOf(NextStartTime),
      MinuteOf(NextStartTime), 0, 0);

      if NextStartTime <= Now then
        NextStartTime := IncMinute(NextStartTime, 1);

//      LogInfo(FLogProc, 'Manager', 'Cycle Ended: ' +
//        FormatDateTime('hh:nn:ss', WorkEnd) + ' (' + FormatFloat('0.00', DurationMin) + ' 분 소요), ' +
//        '다음주기:' + FormatDateTime('hh:nn:ss', NextStartTime) + ' (대기 중...)', '');
      LogInfo(FLogProc, 'Manager', Format('Cycle Ended: %s (%.1f초 소요), 다음주기: %s (대기 중...)',
        [FormatDateTime('hh:nn:ss', WorkEnd),
         DurationSec, FormatDateTime('hh:nn:ss', NextStartTime)]), '');

      TThread.Queue(nil,
      procedure
      begin
        MainF.UpdateCycleSummary(0.0, WorkEnd, DurationSec, NextStartTime, '대기 중...');
      end);

      while (Now < NextStartTime) and not Terminated and not FStopFlag do
      begin
        Sleep(200); // 안정적인 대기
      end;

    end
    else
    begin
       // 소요 시간이 오래 걸린 경우에도 다음 정시 시각까지 기다림
      NextStartTime := EncodeDateTime(
        YearOf(Now), MonthOf(Now), DayOf(Now),
        HourOf(Now), MinuteOf(Now) + 1, 0, 0
      );

      LogWarning(FLogProc, 'Manager', '소요 시간 초과',
        FormatFloat('0.00', DurationSec) + ' 분 소요됨 → 다음 정시(' +
        FormatDateTime('hh:nn:ss', NextStartTime) + ')까지 대기');

      TThread.Queue(nil,
      procedure
      begin
        MainF.UpdateCycleSummary(0.0, WorkEnd, DurationSec, NextStartTime, '대기 중...');
      end);

      while (Now < NextStartTime) and not Terminated and not FStopFlag do
        Sleep(200);
    end;

    TThread.Queue(nil,
    procedure
    begin
      MainF.UpdateEventTable;
    end);

  end;
end;


procedure TTh_Manager.InitNaNTempData(var AData: TTPTemp);
begin
  AData.TblName := '';
  AData.Rec := 0;
  AData.TEMP1 := NaN;  AData.TEMP2 := NaN;
  AData.TEMP3 := NaN;  AData.TEMP4 := NaN;
  AData.TEMP5 := NaN;  AData.TEMP6 := NaN;
  AData.TEMP7 := NaN;  AData.TEMP8 := NaN;
  AData.TEMP9 := NaN;  AData.TEMP10:= NaN;
end;

procedure TTh_Manager.InitNaNFlowData(var AData: TTPFlow);
begin
  AData.TblName := '';
  AData.Rec := 0;
  AData.FLOW1 := NaN;   AData.FLOW2 := NaN;   AData.FLOW3 := NaN;
  AData.FLOW4 := NaN;   AData.FLOW5 := NaN;
  AData.AFLOW1:= NaN;   AData.AFLOW2:= NaN;   AData.AFLOW3 := NaN;
  AData.AFLOW4:= NaN;   AData.AFLOW5:= NaN;

  AData.EC := NaN;
  AData.PH := NaN;
end;

function TTh_Manager.TTPTempToString(const AData: TTPTemp): string;
begin
 Result :=
    'TblName=' + AData.TblName +
    '; Rec=' + FormatDateTime('yyyy-mm-dd hh:nn:ss', AData.Rec) +
    '; TEMP1=' + FloatToStr(AData.TEMP1) +
    '; TEMP2=' + FloatToStr(AData.TEMP2) +
    '; TEMP3=' + FloatToStr(AData.TEMP3) +
    '; TEMP4=' + FloatToStr(AData.TEMP4) +
    '; TEMP5=' + FloatToStr(AData.TEMP5) +
    '; TEMP6=' + FloatToStr(AData.TEMP6) +
    '; TEMP7=' + FloatToStr(AData.TEMP7) +
    '; TEMP8=' + FloatToStr(AData.TEMP8) +
    '; TEMP9=' + FloatToStr(AData.TEMP9) +
    '; TEMP10=' + FloatToStr(AData.TEMP10);

end;

function TTh_Manager.TTPFlowToString(const AData: TTPFlow): string;
begin
  Result :=
    'TblName=' + AData.TblName +
    '; Rec=' + FormatDateTime('yyyy-mm-dd hh:nn:ss', AData.Rec) +
    '; FLOW1=' + FloatToStr(AData.FLOW1) +
    '; FLOW2=' + FloatToStr(AData.FLOW2) +
    '; FLOW3=' + FloatToStr(AData.FLOW3) +
    '; FLOW4=' + FloatToStr(AData.FLOW4) +
    '; FLOW5=' + FloatToStr(AData.FLOW5) +
    '; AFLOW1=' + FloatToStr(AData.AFLOW1) +
    '; AFLOW2=' + FloatToStr(AData.AFLOW2) +
    '; AFLOW3=' + FloatToStr(AData.AFLOW3) +
    '; AFLOW4=' + FloatToStr(AData.AFLOW4) +
    '; AFLOW5=' + FloatToStr(AData.AFLOW5) +
    '; EC=' + FloatToStr(AData.EC) +
    '; PH=' + FloatToStr(AData.PH);
end;

function TTh_Manager.SensorsErrCnt(var TotalErr: Integer): string;
var
  i, ErrE, ErrT, ErrF, ErrP: Integer;
  IP, S1: string;
begin
  S1 := '';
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

  Result := Format('Elec[%d], Temp[%d], flow[%d], EcPh[%d]',
                  [ErrE, ErrT, ErrF, ErrP]);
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
    UpdateElecNeedCollectFlags(ErrList);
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
            PowerThread.TriggerCycle(CycleTime);
            Handles := Handles + [PowerThread.CompleteEvent.Handle];
          end;

        4, 7: // TempThreads
          begin
            WorkerTemp := FindTempThreadByIP(Item.IP);
            if Assigned(WorkerTemp) then
            begin
              WorkerTemp.ResetCompleteEvent;
              WorkerTemp.TriggerCycle(CycleTime);
              Handles := Handles + [WorkerTemp.CompleteEvent.Handle];
            end;
          end;

        11: // EcPhThread
          if Assigned(EcPhThread) then
          begin
            EcPhThread.ResetCompleteEvent;
            EcPhThread.TriggerCycle(CycleTime);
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

procedure TTh_Manager.UpdateElecNeedCollectFlags(ErrList: TList<TIpWithType>);
var
  i, j: Integer;
  Sensor: PSensorInfo;
  ElecWorker: TTh_ElecWorker;
  Item: TIpWithType;
begin
  if not Assigned(PowerThread) then Exit;

  for i := 0 to High(PowerThread.FSensorStates) do
    PowerThread.FSensorStates[i].NeedCollect := False;

  for Item in ErrList do
  begin
    if Item.TagType <> 2 then Continue;

    for i := 0 to High(PowerThread.FSensorStates) do
    begin
      Sensor := PowerThread.FSensorStates[i].Sensor;
      if (Sensor^.IPADDR = Item.IP) and (Sensor^.ERRCNT > 0) then
      begin
        PowerThread.FSensorStates[i].NeedCollect := True;
      end;
    end;
  end;
end;

procedure TTh_Manager.RunNormalCycle(var RetryLevel: Integer);
var
  CycleStart: TDateTime;
  TempS, FlowS : string;
  i, ErrCnt : integer;
begin
  CycleStart := Now;

// 주기 시작 로그
  SendLog(etInfo, 'Manager', 'Cycle Started: ' +
    Format('Start: %s, Next: %s, Interval: %.0f Min', [
      FormatDateTime('yyyy-mm-dd hh:nn:ss', StartTime),
      FormatDateTime('yyyy-mm-dd hh:nn:ss', NextCycleTime),
       CYCLE_INTERVAL_MS / 60000
    ]), '');

  TThread.Queue(nil,
  procedure
  begin
    if Assigned(MainF) then
      MainF.UpdateCycleSummary(StartTime, 0.0, 0.0, NextCycleTime, '데이터 수집중..');
  end);

  InitNaNTempData(GTempData);
  InitNaNFlowData(GFlowData);

  StartAllThreads(CycleStart);
  WaitAllThreadsComplete(GetTickCount);

//  FlowS := TTPFlowToString(GFlowData);
//  SendLog(etData, 'Manager', 'FlowData :' + FlowS, '');

  TempS := SensorsErrCnt(ErrCnt);
  SendLog(etInfo, 'Manager', 'SensorErrCnt :' + TempS, '');

  if Errcnt > 0 then
    TriggerErroredWorkersWithWait(CycleStart);  // 2차 실패 수집 및 대기

  SendLog(etInfo, 'Manager', '데이터 수집 완료!!', '');

  if not AllUsableIPsAreOffline then
  begin
    FOfflineCycleCount := 0;
    RetryLevel := 0;

    for i := 0 to High(PowerThread.FSensorStates) do
    begin
      if not IsNaN(PowerThread.FSensorStates[i].Data.TotActEng) then
        PushToQueueElec(PowerThread.FSensorStates[i].Data);
    end;

    PushToQueueTemp(GTempData);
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

procedure TTh_Manager.PushToQueueElec(Data: TTPElec);
begin

  if Assigned(Dm) and (Length(Dm.LQueElec) > 0) then
  begin
    if Dm.LQueElec[0].QueueSize < Dm.LQueElecCapacity then
      Dm.LQueElec[0].PushItem(Data)
    else
      SendLog(etError, 'ElecWorker', 'Electric Queue size limit exceeded','');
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
  I: Integer;
begin
  if Assigned(PowerThread) then
  begin
    PowerThread.ResetCompleteEvent;

    for i := 0 to High(PowerThread.FSensorStates) do
      PowerThread.FSensorStates[i].NeedCollect := true;

    PowerThread.TriggerCycle(CycleTime);
  end;

  for I := 0 to High(TempThreads) do
  begin
    if Assigned(TempThreads[I]) then
    begin
      TempThreads[I].ResetCompleteEvent;
      TempThreads[I].TriggerCycle(CycleTime);
    end;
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
    if Elapsed >= CYCLE_INTERVAL_MS then
      Remaining := 0
    else
      Remaining := CYCLE_INTERVAL_MS - Elapsed;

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
          Dm.FIpMap[PowerThread.IP] := Info;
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
          Dm.FIpMap[EcPhThread.IP] := Info;
          SendLog(etWarning, 'Manager',
                  Format('IP [%s] 타임아웃으로 오프라인 처리', [TempThread.IP]), '');
        end;
      end;

    end;

    // UI 반응성을 위해 메인 스레드에서 Application.ProcessMessages 호출
    TThread.Queue(nil, procedure
    begin
      Application.ProcessMessages;
    end);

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

