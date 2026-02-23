unit Th_WorkEcPh;

interface

uses
  Winapi.Windows,
  System.Classes, System.SysUtils, System.DateUtils, System.Generics.Collections,
  System.SyncObjs, IdTCPClient, IdGlobal, IdException, IdStack, Vcl.Forms, Math,
  Uni, Data.DB, MemDS, DBAccess, UniProvider, MySQLUniProvider, CommonTypes,
  CommonLog;

type
  TTh_EcPhWorker = class(TThread)
  private
    WConnL: TUniConnection;
    WConnR: TUniConnection;
    FEventQry: TUniQuery;

    FMainForm: TForm;
    FIP: string;
    FLogProc: TLogProc;
    FCycleTimestamp: TDateTime;

    FCompleteEvent: TEvent;
    FWorkSensors: TArray<PSensorInfo>;

    // ===== TempWorker/ElecWorker 동일 cycle control =====
    FRunEvent: TEvent;          // TriggerCycle이 깨우는 이벤트(시작)
    FStopEvent: TEvent;         // StopCycle/Terminate가 세팅하는 이벤트(정지 요청)
    FBusy: Integer;             // 0=idle, 1=running (Interlocked)

    // pending parameters (TriggerCycle -> Execute)
    FPendingCycleTime: TDateTime;
    FPendingIsRetry: Boolean;

    procedure DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);

    function ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;

    procedure MapEcPhData(Sensor: PSensorInfo; const RecTime: TDateTime; const Ec, Ph: Single);

    procedure BuildWorkSensors;
    function  ProcessEcPhSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
    function  ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;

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
  DtMdl, ModbusUtils; // SafeSetTblAndRec, GFlowData, GFlowLock, WordsToCardinal 등

{ ---------------- TTh_EcPhWorker ---------------- }

constructor TTh_EcPhWorker.Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;

  FMainForm := AMainForm;
  FIP := AIP;
  FLogProc := ALogProc;

  // Events (TempWorker와 동일 패턴)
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
        SendLog(FLogProc, etError, 'EcPhWorker', 'InitConn: 로컬 DB 연결 실패', E.Message);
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
        SendLog(FLogProc, etError, 'EcPhWorker', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  FEventQry := TUniQuery.Create(nil);
end;

destructor TTh_EcPhWorker.Destroy;
begin
  Terminate;

  // 스레드가 Wait 중이면 깨워서 종료 유도
  FStopEvent.SetEvent;
  FRunEvent.SetEvent;

  try
    WaitFor;
  except
  end;

  FreeAndNil(FEventQry);
  FreeAndNil(WConnL);
  FreeAndNil(WConnR);

  FreeAndNil(FStopEvent);
  FreeAndNil(FRunEvent);
  FreeAndNil(FCompleteEvent);

  inherited;
end;

procedure TTh_EcPhWorker.StopCycle;
begin
  FStopEvent.SetEvent;
end;

procedure TTh_EcPhWorker.TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean);
begin
  // 중복 Trigger 방지
  if TInterlocked.CompareExchange(FBusy, 1, 0) <> 0 then
  begin
    SendLog(FLogProc, etWarning, 'EcPhWorker',
      Format('TriggerCycle ignored (busy): IP=%s', [FIP]), '');
    Exit;
  end;

  FCompleteEvent.ResetEvent;
  FStopEvent.ResetEvent;

  FPendingCycleTime := ACycleTime;
  FPendingIsRetry := IsRetry;

  FRunEvent.SetEvent;
end;

procedure TTh_EcPhWorker.Execute;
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
        SendLog(FLogProc, etInfo, 'EcPhWorker',
          Format('IP=%s → 사용가능한 센서가 없음', [FIP]), '');
        Continue;
      end;

      // --- gating: IpMap 조회(락) ---
      if not TryLoadIpInfo(Info) then
      begin
        SendLog(FLogProc, etWarning, 'EcPhWorker',
          Format('IP=%s IpMap 정보 없음', [FIP]), '');
        Continue;
      end;

      // 운영 정책: IpUse=False면 즉시 스킵
      if not Info.IpUse then
      begin
        SendLog(FLogProc, etInfo, 'EcPhWorker',
          Format('IP=%s IpUse=False → 스킵', [FIP]), '');
        Continue;
      end;

      // 포트 선택
      PortToTest := PickPortToTest;
      if PortToTest = 0 then
      begin
        SendLog(FLogProc, etInfo, 'EcPhWorker',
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

        SendLog(FLogProc, etError, 'EcPhWorker',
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
        SendLog(FLogProc, etWarning, 'EcPhWorker',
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

procedure TTh_EcPhWorker.BuildWorkSensors;
var
  i: Integer;
  L: TList<PSensorInfo>;
begin
  L := TList<PSensorInfo>.Create;
  try
    for i := 0 to High(Dm.Sensors) do
      if Dm.Sensors[i].IPADDR = FIP then
        L.Add(@Dm.Sensors[i]);
    FWorkSensors := L.ToArray;
  finally
    L.Free;
  end;
end;

function TTh_EcPhWorker.PickPortToTest: Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to High(FWorkSensors) do
    if Assigned(FWorkSensors[i]) and FWorkSensors[i]^.TAG_USE then
      Exit(FWorkSensors[i]^.TAG_PORT);
end;

function TTh_EcPhWorker.TryLoadIpInfo(out Info: TIpStatusInfo): Boolean;
begin
  Result := Dm.TryGetIpInfoLocked(FIP, Info);
end;

procedure TTh_EcPhWorker.StoreIpInfo(const Info: TIpStatusInfo);
begin
  Dm.SetIpInfoLocked(FIP, Info);
end;

function TTh_EcPhWorker.TryConnectHostPort(const AIP: string; APort: Integer): Boolean;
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

procedure TTh_EcPhWorker.DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
var
  i: Integer;
  Sensor: PSensorInfo;
  Info: TIpStatusInfo;
  AnySuccess: Boolean;
  Client: TIdTCPClient;
begin
  FCycleTimestamp := ACycleTime;

  SendLog(FLogProc, etInfo, 'EcPhWorker',
    Format('DoCycle: %s Cycle started: %s',
      [FIP, FormatDateTime('hh:nn:ss', ACycleTime)]),
    '');

  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etInfo, 'EcPhWorker',
      Format('IP [%s] → 사용 가능한 센서 없음', [FIP]), '');
    Exit;
  end;

  AnySuccess := False;

  Client := TIdTCPClient.Create(nil);
  try
    for i := 0 to High(FWorkSensors) do
    begin
      if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then
      begin
        SendLog(FLogProc, etWarning, 'EcPhWorker', 'Cycle stopped by StopCycle/Terminate', '');
        Break;
      end;

      Sensor := FWorkSensors[i];
      if Sensor = nil then
        Continue;

      if not Sensor^.TAG_USE then
        Continue;

      if not ConnectSensor(Sensor, Client) then
      begin
        Sensor^.NetError := True;
        Inc(Sensor^.ERRCNT);
        SendLog(FLogProc, etError, 'EcPhWorker',
          Format('Sensor [%s] connection failed', [Sensor^.TAG_NAME]), '');
        Continue;
      end;

      Sensor^.NetError := False;

      if ProcessEcPhSensor(Sensor, Client, IsRetry) then
      begin
        Sensor^.ERRCNT := 0;
        AnySuccess := True;
      end
      else
        Inc(Sensor^.ERRCNT);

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

function TTh_EcPhWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
  RetryCount, MaxRetries: Integer;
  WkTtl: string;
begin
  Result := False;
  if Sensor = nil then Exit(False);

  WkTtl := Format('Sensor [%s]', [Sensor^.TAG_NAME]);

  Client.Host := Sensor^.IPADDR;
  Client.Port := Sensor^.TAG_PORT;

  Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
  Client.ReadTimeout    := READ_TIMEOUT_MS;
  if Assigned(Client.IOHandler) then
    Client.IOHandler.ReadTimeout := READ_TIMEOUT_MS;

  MaxRetries := MAX_CONNECT_RETRIES;

  RetryCount := 0;
  while (RetryCount < MaxRetries) and (not Terminated) and (FStopEvent.WaitFor(0) <> wrSignaled) do
  begin
    try
      if Client.Connected then
        Client.Disconnect(True);

      Client.Connect;
      Exit(True);
    except
      on E: Exception do
      begin
        Inc(RetryCount);
        SendLog(FLogProc, etWarning, 'EcPhWorker',
          Format('%s Connect failed [%d/%d]', [WkTtl, RetryCount, MaxRetries]), E.Message);

        if RetryCount >= MaxRetries then
          Exit(False);

        Sleep(RETRY_DELAY_MS);
      end;
    end;
  end;
end;

function TTh_EcPhWorker.ProcessEcPhSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
var
  Data1: array[0..1] of Word;
  Success: Boolean;
  RetryCount: Integer;
  WkTtl: string;
  Ec1, Ph1: Single;
begin
  Result := False;
  if Sensor = nil then Exit(False);

  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';
  RetryCount := 0;
  Ec1 := NaN;
  Ph1 := NaN;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (FStopEvent.WaitFor(0) <> wrSignaled) do
  begin
    Success := ReadRegisters(Client, Sensor^.TAG_ID, 1, 2, Data1, WkTtl);
    Sleep(100);

    if Success then
    begin
      Ec1 := Data1[0];
      Ph1 := Data1[1] / 100;

      if IsRetry then
        SendLog(FLogProc, etInfo, 'EcPhWorker', Format('%s Data Read Success[Retry]', [WkTtl]),
          Format('Ec: %.0f, Ph: %.2f', [Ec1, Ph1]))
      else
        SendLog(FLogProc, etReport, 'EcPhWorker', Format('%s Data Read Success', [WkTtl]),
          Format('Ec: %.0f, Ph: %.2f', [Ec1, Ph1]));

      // 성공 시에만 공유구조체 갱신(기존 정책 유지)
      MapEcPhData(Sensor, FCycleTimestamp, Ec1, Ph1);

      Exit(True);
    end
    else
      SendLog(FLogProc, etWarning, 'EcPhWorker',
        Format('%s Read Failed (Retry %d)', [WkTtl, RetryCount + 1]), '');

    Inc(RetryCount);
    Sleep(DELAY_MS);
  end;

  Result := False;
end;

procedure TTh_EcPhWorker.MapEcPhData(Sensor: PSensorInfo; const RecTime: TDateTime; const Ec, Ph: Single);
begin
  GFlowLock.Enter;
  try
    SafeSetTblAndRec(GFlowData, Sensor^.TBL_NAME, RecTime);
    GFlowData.EC := Ec;
    GFlowData.PH := Ph;
  finally
    GFlowLock.Leave;
  end;
end;

function TTh_EcPhWorker.ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
  StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
var
  Request, Response: TIdBytes;
  i, ByteCount: Integer;
  CRCReceived, CRCCalc: Word;
  RetryCount: Integer;
begin
  Result := False;
  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (FStopEvent.WaitFor(0) <> wrSignaled) do
  begin
    try
      Request := BuildModbusRequest(READ_INPUT, SlaveID, StartReg, Count);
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
        SendLog(FLogProc, etWarning, 'EcPhWorker',
          Format('%s: SocketError - %s (Retry %d/%d)', [WkTtl, E.Message, RetryCount, MAX_TOTAL_RETRIES]), '');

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
        SendLog(FLogProc, etWarning, 'EcPhWorker',
          Format('%s: Indy Exception - %s (Retry %d/%d)', [WkTtl, E.Message, RetryCount, MAX_TOTAL_RETRIES]), '');

        try
          if Client.Connected then
            Client.Disconnect(True);
        except
        end;

        if RetryCount >= MAX_TOTAL_RETRIES then
          Exit(False);

        Sleep(DELAY_MS);
      end;

      on E: Exception do
      begin
        Inc(RetryCount);
        SendLog(FLogProc, etWarning, 'EcPhWorker',
          Format('%s: ReadRegisters Exception (Retry %d/%d)', [WkTtl, RetryCount, MAX_TOTAL_RETRIES]), E.Message);

        if RetryCount >= MAX_TOTAL_RETRIES then
          Exit(False);

        Sleep(DELAY_MS);
      end;
    end;
  end;
end;

function TTh_EcPhWorker.GetCompleteEvent: TEvent;
begin
  Result := FCompleteEvent;
end;

procedure TTh_EcPhWorker.ResetCompleteEvent;
begin
  FCompleteEvent.ResetEvent;
end;

end.
