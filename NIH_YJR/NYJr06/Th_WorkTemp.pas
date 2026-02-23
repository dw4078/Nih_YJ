unit Th_WorkTemp;

interface

uses
  Winapi.Windows,
  System.Classes, System.SysUtils, System.DateUtils,System.Generics.Collections,
  System.SyncObjs, IdTCPClient, IdGlobal, IdException, IdStack, Vcl.Forms, Math,
  Uni, Data.DB, MemDS, DBAccess, UniProvider, MySQLUniProvider, CommonTypes,
  CommonLog;

type
  TTh_TempWorker = class(TThread)
  private
    // (기존 유지) DB 연결/쿼리 객체 - 현재 코드에서 직접 쓰는 구간이 적어도, 큰 수정 없이 유지
    WConnL: TUniConnection;
    WConnR: TUniConnection;
    FEventQry: TUniQuery;

    FMainForm: TForm;
    FIP: string;
    FLogProc: TLogProc;

    FCycleTimestamp: TDateTime;
    FCompleteEvent: TEvent;

    FWorkSensors: TArray<PSensorInfo>;

    // ===== ElecWorker 스타일 cycle control =====
    FRunEvent: TEvent;          // TriggerCycle이 깨우는 이벤트(시작)
    FStopEvent: TEvent;         // StopCycle/Terminate가 세팅하는 이벤트(정지 요청)
    FBusy: Integer;             // 0=idle, 1=running (Interlocked)

    // pending parameters (TriggerCycle -> Execute)
    FPendingCycleTime: TDateTime;
    FPendingIsRetry: Boolean;

    // core
    procedure DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);

    function  ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;

    function  ProcessTempSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
    function  ProcessFlowSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;

    function  ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;

    procedure MapTempData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: Single);
    procedure MapFlowData(Sensor: PSensorInfo; const RecTime: TDateTime; const DataA, DataS: Single);

    procedure BuildWorkSensors;

    // gating helpers
    function  PickPortToTest: Integer;

    function  TryConnectHostPort(const AIP: string; APort: Integer): Boolean;

    function  TryLoadIpInfo(out Info: TIpStatusInfo): Boolean;
    procedure StoreIpInfo(const Info: TIpStatusInfo);

  protected
    procedure Execute; override;

  public
    constructor Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc); reintroduce;
    destructor Destroy; override;

    property IP: string read FIP;
    property CompleteEvent: TEvent read FCompleteEvent;

    function  GetCompleteEvent: TEvent;
    procedure ResetCompleteEvent;

    procedure TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
    procedure StopCycle;
  end;

implementation

uses
  DtMdl, ModbusUtils; // SafeSetTblAndRec, GTempData/GFlowData, MeaRange, WordsToCardinal 등 기존 사용 전제

{ ---------------- TTh_TempWorker ---------------- }

constructor TTh_TempWorker.Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;

  FMainForm := AMainForm;
  FIP := AIP;
  FLogProc := ALogProc;

  // Events (ElecWorker와 동일 패턴)
  FCompleteEvent := TEvent.Create(nil, True,  False, ''); // ManualReset
  FRunEvent      := TEvent.Create(nil, False, False, ''); // AutoReset
  FStopEvent     := TEvent.Create(nil, True,  False, ''); // ManualReset

  FBusy := 0;
  FPendingCycleTime := 0;
  FPendingIsRetry := False;

  BuildWorkSensors;

  // (기존 유지) DB 객체 생성/연결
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
        SendLog(FLogProc, etError, 'TempWorker', 'InitConn: 로컬 DB 연결 실패', E.Message);
    end;
  end;

  WConnR := TUniConnection.Create(nil);
  with WConnR do
  begin
    ProviderName := 'MySQL';
    Server := RDb_IP;
    Database := 'yj2503';
    Username := 'yj2503';
    Password := '*yj2503';
    Port := MySQL_PORT;
    LoginPrompt := False;
    try
      Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'TempWorker', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  FEventQry := TUniQuery.Create(nil);
end;

destructor TTh_TempWorker.Destroy;
begin
  Terminate;

  // 스레드가 Wait 중이면 깨워서 종료 유도
  FStopEvent.SetEvent;
  FRunEvent.SetEvent;

  try
    WaitFor;
  except
    // ignore
  end;

  FreeAndNil(FEventQry);
  FreeAndNil(WConnL);
  FreeAndNil(WConnR);

  FreeAndNil(FStopEvent);
  FreeAndNil(FRunEvent);
  FreeAndNil(FCompleteEvent);

  inherited;
end;

procedure TTh_TempWorker.StopCycle;
begin
  FStopEvent.SetEvent;
end;

procedure TTh_TempWorker.TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean);
begin
  // 중복 Trigger 방지
  if TInterlocked.CompareExchange(FBusy, 1, 0) <> 0 then
  begin
    SendLog(FLogProc, etWarning, 'TempWorker',
      Format('TriggerCycle ignored (busy): IP=%s', [FIP]), '');
    Exit;
  end;

  FCompleteEvent.ResetEvent;
  FStopEvent.ResetEvent;

  FPendingCycleTime := ACycleTime;
  FPendingIsRetry := IsRetry;

  FRunEvent.SetEvent;
end;

procedure TTh_TempWorker.Execute;
var
  Info: TIpStatusInfo;
  PortToTest: Integer;
  IpSem: TSemaphore;
  WaitRes: TWaitResult;
  AnyRan: Boolean;
begin
  // 종료 시에도 Manager가 Wait에서 풀릴 수 있게
  FCompleteEvent.SetEvent;

  while not Terminated do
  begin
    WaitRes := FRunEvent.WaitFor(1000);
    if Terminated then Break;
    if WaitRes <> wrSignaled then Continue;

    AnyRan := False;
    try
      // --- gating: 사용가능 센서 존재 ---
      if not Dm.HasAnyUsedSensor(FIP) then
      begin
        SendLog(FLogProc, etInfo, 'TempWorker',
          Format('IP=%s → 사용가능한 센서가 없음', [FIP]), '');
        Continue;
      end;

      // --- gating: IpMap 조회(락) ---
      if not TryLoadIpInfo(Info) then
      begin
        SendLog(FLogProc, etWarning, 'TempWorker',
          Format('IP=%s IpMap 정보 없음', [FIP]), '');
        Continue;
      end;

      // 운영 정책: IpUse=False면 즉시 스킵
      if not Info.IpUse then
      begin
        SendLog(FLogProc, etInfo, 'TempWorker',
          Format('IP=%s IpUse=False → 스킵', [FIP]), '');
        Continue;
      end;

      // 포트 선택
      PortToTest := PickPortToTest;
      if PortToTest = 0 then
      begin
        SendLog(FLogProc, etInfo, 'TempWorker',
          Format('IP=%s TAG_USE 센서 없음 → 스킵', [FIP]), '');
        Continue;
      end;

      // --- probe ---
      if not TryConnectHostPort(FIP, PortToTest) then
      begin
        if TryLoadIpInfo(Info) then
        begin
          Info.RegisterFailure;
          StoreIpInfo(Info);
        end;

        SendLog(FLogProc, etError, 'TempWorker',
          Format('IP [%s:%d] 접속 실패 → 이 사이클 수집 스킵', [FIP, PortToTest]), '');
        Continue;
      end
      else
      begin
        if TryLoadIpInfo(Info) then
        begin
          Info.RegisterSuccess;
          StoreIpInfo(Info);
        end;
      end;

      // IP별 동시 1개만 허용
      IpSem := GetIpSemaphore(FIP);
      if IpSem.WaitFor(15000) <> wrSignaled then
      begin
        SendLog(FLogProc, etWarning, 'TempWorker',
          Format('IP [%s] 동시접속 대기 타임아웃', [FIP]), '');
        Continue;
      end;

      try
        AnyRan := True;
        DoCycle(FPendingCycleTime, FPendingIsRetry);
      finally
        IpSem.Release;
      end;

    finally
      // 완료 알림
      FCompleteEvent.SetEvent;

      // busy 해제
      TInterlocked.Exchange(FBusy, 0);

      // 정상 수행했을 때만 StopEvent를 리셋(다음 사이클 영향 제거)
      if AnyRan then
        FStopEvent.ResetEvent;
    end;
  end;

  FCompleteEvent.SetEvent;
end;

procedure TTh_TempWorker.BuildWorkSensors;
var
  i: Integer;
  TempList: TList<PSensorInfo>;
begin
  TempList := TList<PSensorInfo>.Create;
  try
    for i := 0 to High(Dm.Sensors) do
      if Dm.Sensors[i].IPADDR = FIP then
        TempList.Add(@Dm.Sensors[i]);
    FWorkSensors := TempList.ToArray;
  finally
    TempList.Free;
  end;
end;

function TTh_TempWorker.PickPortToTest: Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to High(FWorkSensors) do
    if Assigned(FWorkSensors[i]) and FWorkSensors[i]^.TAG_USE then
      Exit(FWorkSensors[i]^.TAG_PORT);
end;

function TTh_TempWorker.TryLoadIpInfo(out Info: TIpStatusInfo): Boolean;
begin
  Result := Dm.TryGetIpInfoLocked(FIP, Info);
end;

procedure TTh_TempWorker.StoreIpInfo(const Info: TIpStatusInfo);
begin
  Dm.SetIpInfoLocked(FIP, Info);
end;

function TTh_TempWorker.TryConnectHostPort(const AIP: string; APort: Integer): Boolean;
var
  Client: TIdTCPClient;
  Retry, MaxRetries: Integer;
begin
  Result := False;
  MaxRetries := MAX_CONNECT_RETRIES;

  Client := TIdTCPClient.Create(nil);
  try
    Client.Host := AIP;
    Client.Port := APort;

    Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
    Client.ReadTimeout    := READ_TIMEOUT_MS;
    if Assigned(Client.IOHandler) then
      Client.IOHandler.ReadTimeout := READ_TIMEOUT_MS;

    Retry := 0;
    while (Retry < MaxRetries) and (not Terminated) and (FStopEvent.WaitFor(0) <> wrSignaled) do
    begin
      try
        if Client.Connected then
          Client.Disconnect(True);

        Client.Connect;
        Result := Client.Connected;
        Exit;
      except
        on E: Exception do
        begin
          Inc(Retry);
          if Retry >= MaxRetries then
            Exit(False);
          Sleep(RETRY_DELAY_MS);
        end;
      end;
    end;
  finally
    try
      if Client.Connected then
        Client.Disconnect(True);
    except
    end;
    Client.Free;
  end;
end;

procedure TTh_TempWorker.DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
var
  i: Integer;
  Sensor: PSensorInfo;
  Info: TIpStatusInfo;
  AnySuccess: Boolean;
  Client: TIdTCPClient;
  StopThisCycle: Boolean;
begin
  FCycleTimestamp := ACycleTime;

  SendLog(FLogProc, etInfo, 'TempWorker',
    Format('DoCycle: %s Cycle started: %s',
      [FIP, FormatDateTime('hh:nn:ss', ACycleTime)]),
    '');

  // 런타임에 전부 비활성화 되었으면 즉시 종료
  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etInfo, 'TempWorker',
      Format('IP [%s] → 사용 가능한 센서 없음', [FIP]), '');
    Exit;
  end;

  AnySuccess := False;
  StopThisCycle := False;

  Client := TIdTCPClient.Create(nil);
  try
    for i := 0 to High(FWorkSensors) do
    begin
      if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then
      begin
        SendLog(FLogProc, etWarning, 'TempWorker', 'Cycle stopped by StopCycle/Terminate', '');
        Break;
      end;

      if StopThisCycle then
        Break;

      Sensor := FWorkSensors[i];
      if (Sensor = nil) then
        Continue;

      // 런타임 TAG_USE=False → 스킵
      if not Sensor^.TAG_USE then
        Continue;

      if not ConnectSensor(Sensor, Client) then
      begin
        Sensor^.NetError := True;
        Inc(Sensor^.ERRCNT);
        SendLog(FLogProc, etError, 'TempWorker',
          Format('Sensor [%s] connection failed', [Sensor^.TAG_NAME]), '');
        Continue;
      end;

      Sensor^.NetError := False;

      // TAG_TYPE 분기: 7=Temp, 4=Flow
      if Sensor^.TAG_TYPE = 7 then
      begin
        if ProcessTempSensor(Sensor, Client, IsRetry) then
        begin
          Sensor^.ERRCNT := 0;
          AnySuccess := True;
        end
        else
          Inc(Sensor^.ERRCNT);
      end
      else if Sensor^.TAG_TYPE = 4 then
      begin
        if ProcessFlowSensor(Sensor, Client, IsRetry) then
        begin
          Sensor^.ERRCNT := 0;
          AnySuccess := True;
        end
        else
        begin
          Inc(Sensor^.ERRCNT);

          // 기존 정책 유지: Flow가 최종 실패하면 같은 IP의 나머지 처리 중단
          StopThisCycle := True;
          SendLog(FLogProc, etWarning, 'TempWorker',
            Format('%s Cycle interrupted due to Flow failure', [FIP]), '');
          Break;
        end;
      end;

      try
        if Client.Connected then
          Client.Disconnect(True);
      except
      end;
    end;

  finally
    Client.Free;
  end;

  // IP 상태 갱신(락)
  if TryLoadIpInfo(Info) then
  begin
    if AnySuccess then
      Info.RegisterSuccess
    else
      Info.RegisterFailure;

    StoreIpInfo(Info);
  end;
end;

function TTh_TempWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
begin
  Result := False;
  if Sensor = nil then Exit(False);

  Client.Host := Sensor^.IPADDR;
  Client.Port := Sensor^.TAG_PORT;

  Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
  Client.ReadTimeout    := READ_TIMEOUT_MS;
  if Assigned(Client.IOHandler) then
    Client.IOHandler.ReadTimeout := READ_TIMEOUT_MS;

  try
    if Client.Connected then
      Client.Disconnect(True);
    Client.Connect;
    Result := Client.Connected;
  except
    Result := False;
  end;
end;

function TTh_TempWorker.ProcessTempSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
var
  Data1: array[0..1] of Word;
  Success: Boolean;
  RetryCount: Integer;
  WkTtl: string;
  Temp1: Single;
begin
  Result := False;
  if Sensor = nil then Exit(False);

  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';
  RetryCount := 0;
  Temp1 := NaN;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (FStopEvent.WaitFor(0) <> wrSignaled) do
  begin
    Success := ReadRegisters(Client, Sensor^.TAG_ID, 1, 1, Data1, WkTtl);
    Sleep(100);

    if Success then
    begin
      Temp1 := Data1[0] / 10;

      if (Temp1 > MeaRange.TmpMax) then
        Temp1 := NaN;

      if IsRetry then
        SendLog(FLogProc, etInfo, 'TempWorker', Format('%s Data Read Success[Retry]', [WkTtl]),
          Format('%.2f', [Temp1]))
      else
        SendLog(FLogProc, etReport, 'TempWorker', Format('%s Data Read Success', [WkTtl]),
          Format('%.2f', [Temp1]));

      Result := True;
      Break;
    end
    else
    begin
      Temp1 := NaN;
      SendLog(FLogProc, etWarning, 'TempWorker',
        Format('%s Read Failed (Retry %d)', [WkTtl, RetryCount + 1]), '');
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);
  end;

  // 성공/실패와 무관하게 누적
  MapTempData(Sensor, FCycleTimestamp, Temp1);
end;

function TTh_TempWorker.ProcessFlowSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
var
  Data1: array[0..3] of Word;
  Success: Boolean;
  RetryCount: Integer;
  WkTtl: string;
  SFlow, AFlow: Single;
  IntVal: Cardinal;
begin
  Result := False;
  if Sensor = nil then Exit(False);

  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';
  RetryCount := 0;
  AFlow := NaN;
  SFlow := NaN;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (FStopEvent.WaitFor(0) <> wrSignaled) do
  begin
    Success := ReadRegisters(Client, Sensor^.TAG_ID, $20, 4, Data1, WkTtl);
    Sleep(100);

    if Success then
    begin
      IntVal := WordsToCardinal(Data1[3], Data1[2]);
      AFlow := IntVal / 100;

      IntVal := WordsToCardinal(Data1[1], Data1[0]);
      SFlow := IntVal / 10;

      if IsRetry then
        SendLog(FLogProc, etInfo, 'TempWorker', Format('%s Data Read Success[Retry]', [WkTtl]),
          Format('%.2f', [SFlow]))
      else
        SendLog(FLogProc, etReport, 'TempWorker', Format('%s Data Read Success', [WkTtl]),
          Format('%.2f', [SFlow]));

      Result := True;
      Break;
    end
    else
      SendLog(FLogProc, etWarning, 'TempWorker',
        Format('%s Read Failed (Retry %d)', [WkTtl, RetryCount + 1]), '');

    Inc(RetryCount);
    Sleep(DELAY_MS);
  end;

  // 성공/실패와 무관하게 누적
  MapFlowData(Sensor, FCycleTimestamp, AFlow, SFlow);
end;

procedure TTh_TempWorker.MapTempData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: Single);
begin
  // 기존 로직 유지
  if GTempData.TblName = '' then GTempData.TblName := Sensor^.TBL_NAME;
  if GTempData.Rec = 0 then GTempData.Rec := RecTime;

  case Sensor^.TAG_ID of
    1:
      case Sensor^.TAG_GROUP of
        2: Dm.SetTempValue(1, Data1);
        3: Dm.SetTempValue(3, Data1);
        4: Dm.SetTempValue(5, Data1);
        5: Dm.SetTempValue(7, Data1);
        6: Dm.SetTempValue(9, Data1);
      end;
    2:
      case Sensor^.TAG_GROUP of
        2: Dm.SetTempValue(2, Data1);
        3: Dm.SetTempValue(4, Data1);
        4: Dm.SetTempValue(6, Data1);
        5: Dm.SetTempValue(8, Data1);
        6: Dm.SetTempValue(10, Data1);
      end;
  end;
end;

procedure TTh_TempWorker.MapFlowData(Sensor: PSensorInfo; const RecTime: TDateTime; const DataA, DataS: Single);
begin
  // 기존 로직 유지
  SafeSetTblAndRec(GFlowData, Sensor^.TBL_NAME, RecTime);

  case Sensor^.TAG_GROUP of
    2: Dm.SetFlowValue(1, DataA, DataS);
    3: Dm.SetFlowValue(2, DataA, DataS);
    4: Dm.SetFlowValue(3, DataA, DataS);
    5: Dm.SetFlowValue(4, DataA, DataS);
    6: Dm.SetFlowValue(5, DataA, DataS);
  end;
end;

function TTh_TempWorker.ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
  StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
var
  Request, Response: TIdBytes;
  i, ByteCount: Integer;
  CRCReceived, CRCCalc: Word;
  RetryCount: Integer;
  Level: TLogEventType;
  StartTime: UInt64;
const
  ABSOLUTE_TIMEOUT_MS = 8000;  // 절대 8초 넘으면 포기
begin
  Result := False;
  StartTime := Winapi.Windows.GetTickCount64;
  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (FStopEvent.WaitFor(0) <> wrSignaled) do
  begin
    if (Winapi.Windows.GetTickCount64 - StartTime) > ABSOLUTE_TIMEOUT_MS then
    begin
      SendLog(FLogProc, etError, 'TempWorker',
        Format('%s: 절대 타임아웃 %dms 초과 → 강제 종료', [WkTtl, ABSOLUTE_TIMEOUT_MS]), '');
      Exit(False);
    end;

    try
      Request := BuildModbusRequest(READ_HOLDING, SlaveID, StartReg, Count);
      Client.IOHandler.InputBuffer.Clear;
      Client.IOHandler.Write(Request);

      SetLength(Response, 3);
      Client.IOHandler.ReadBytes(Response, 3, False);

      ByteCount := Response[2];
      Client.IOHandler.ReadBytes(Response, ByteCount + 2, True);

      CRCCalc := ModbusCRC16(Copy(Response, 0, Length(Response) - 2));
      CRCReceived := Response[Length(Response) - 2] + (Response[Length(Response) - 1] shl 8);

      if CRCCalc <> CRCReceived then
        Exit(False);

      for i := 0 to Count - 1 do
        Data[i] := (Response[3 + i * 2] shl 8) + Response[4 + i * 2];

      Result := True;
      Exit;

    except
      on E: EIdSocketError do
      begin
        Inc(RetryCount);

        if RetryCount >= MAX_TOTAL_RETRIES then
          Level := etError
        else
          Level := etWarning;

        SendLog(FLogProc, Level, 'TempWorker',
          Format('%s: SocketError - %s (Retry %d/%d)',
            [WkTtl, E.Message, RetryCount, MAX_TOTAL_RETRIES]),
          '');

        try
          if Client.Connected then
            Client.Disconnect(True);
        except
        end;

        if RetryCount >= MAX_TOTAL_RETRIES then
          Exit(False);

        Sleep(DELAY_MS);
      end;

      on E: EIdException do
      begin
        Inc(RetryCount);

        if Pos('Read timed out', E.Message) > 0 then
          Level := etWarning
        else
          Level := etError;

        SendLog(FLogProc, Level, 'TempWorker',
          Format('%s Indy Exception: %s (Retry %d/%d)',
           [WkTtl, E.Message, RetryCount, MAX_TOTAL_RETRIES]),
          '');

        try
          if Client.Connected then
            Client.Disconnect(True);
        except
        end;

        if RetryCount >= MAX_TOTAL_RETRIES then
        begin
          SendLog(FLogProc, etError, 'TempWorker',
            Format('%s: giving up after %d Indy exceptions', [WkTtl, MAX_TOTAL_RETRIES]),
            '');
          Exit(False);
        end;

        Sleep(DELAY_MS);
      end;

      on E: Exception do
      begin
        Inc(RetryCount);
        SendLog(FLogProc, etError, 'TempWorker',
          Format('%s: ReadRegisters Exception (Retry %d)', [WkTtl, RetryCount]),
          E.Message);

        if RetryCount >= MAX_TOTAL_RETRIES then
          Exit(False);

        Sleep(DELAY_MS);
      end;
    end;
  end;
end;

function TTh_TempWorker.GetCompleteEvent: TEvent;
begin
  Result := FCompleteEvent;
end;

procedure TTh_TempWorker.ResetCompleteEvent;
begin
  FCompleteEvent.ResetEvent;
end;

end.
