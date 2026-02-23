unit Th_WorkEcPh;

interface

uses
  System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes, CommonLog,
  System.Generics.Collections, Vcl.Forms, SyncObjs, IdException, IdStack, Math,
  Uni, Data.DB, MemDS, DBAccess, UniProvider, MySQLUniProvider, System.Threading;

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
    FStopCycle: Boolean;

    procedure DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
//    procedure SendLog(EventType: TLogEventType; const Source, Msg, Data: string);
    function ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
    procedure MapEcPhData(Sensor: PSensorInfo; const RecTime: TDateTime; const Ec, Ph: Single);

    procedure BuildWorkSensors;
    function  ProcessEcPhSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
    function  ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;

  protected
    procedure Execute; override;
  public
    constructor Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);reintroduce;
    destructor Destroy; override;
    property IP: string read FIP; // FIP에 대한 읽기 전용 속성 추가

    function  GetCompleteEvent: TEvent;
    procedure ResetCompleteEvent;
    procedure TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
    property  CompleteEvent: TEvent read FCompleteEvent;
    procedure StopCycle;
  end;

implementation

uses
  DtMdl, YjMain, ModbusUtils, Th_Manager;

constructor TTh_EcPhWorker.Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FCompleteEvent := TEvent.Create(nil, True, False, ''); // 수동 리셋, 비신호 상태
  FMainForm := AMainForm;
  FStopCycle := False;

  FIP := AIP;
  FLogProc := ALogProc;

  FCompleteEvent := TEvent.Create(nil, True, False, '');
  BuildWorkSensors;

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
    Server := RDb_IP; // ← 외부에서 주입하거나 상수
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
  FEventQry.Free;
  WConnL.Free;
  WConnR.Free;

  FCompleteEvent.Free;
  inherited;
end;

procedure TTh_EcPhWorker.StopCycle;
begin
  FStopCycle := True;
end;

procedure TTh_EcPhWorker.BuildWorkSensors;
var
  i: Integer;
  EcPhList: TList<PSensorInfo>;
begin
  EcPhList := TList<PSensorInfo>.Create;
  try
    for i := 0 to High(Dm.Sensors) do
      if Dm.Sensors[i].IPADDR = FIP then
        EcPhList.Add(@Dm.Sensors[i]);
    FWorkSensors := EcPhList.ToArray;
  finally
    EcPhList.Free;
  end;
end;

procedure TTh_EcPhWorker.Execute;
begin
  while not Terminated do
    Sleep(1000);
end;

procedure TTh_EcPhWorker.TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
var
  Info: TIpStatusInfo;
  PortToTest: Integer;
  i: Integer;
  CaptureTime: TDateTime;
  IpSem: TSemaphore;
begin

  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etInfo, 'EcPhWorker',
      Format('IP [%s] → 사용 가능한 센서 없음', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  if not Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    FCompleteEvent.SetEvent;
    Exit;
  end;

  if not (Info.IsAvailable or (Info.RetryCount > 0)) then
  begin
    SendLog(FLogProc, etWarning, 'EcPhWorker',
      Format('수집 스킵됨: IP=%s, IsAvailable=False, RetryCount=%d', [FIP, Info.RetryCount]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  PortToTest := 0;
  for i := 0 to High(FWorkSensors) do
    if FWorkSensors[i]^.TAG_USE then
    begin
      PortToTest := FWorkSensors[i]^.TAG_PORT;
      Break;
    end;

  if PortToTest = 0 then
  begin
    // 모든 센서가 현재 비활성인 경우
    SendLog(FLogProc, etInfo, 'EcPhWorker',
      Format('IP [%s] → 현재 TAG_USE=True 센서 없음(비활성)', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  // 성공 → 상태 갱신
  Info.RegisterSuccess;
  Dm.FIpMap[FIP] := Info;

  // 4) 본 수집 수행
  FStopCycle := False;
  FCompleteEvent.ResetEvent;

  CaptureTime := ACycleTime;  // 클로저 캡처 방지 (필수!)

// IP별 세마포어 획득 (대기 최대 15초)
  IpSem := GetIpSemaphore(FIP);
  if IpSem.WaitFor(15000) <> wrSignaled then
  begin
    // 15초 동안 다른 작업이 안 끝나면 포기 (과부하 방지)
    SendLog(FLogProc, etWarning, 'Worker', Format('IP [%s] 동시접속 대기 타임아웃', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  TTask.Run(
    procedure
    var
      LocalSem: TSemaphore;
    begin
      LocalSem := IpSem;  // 캡처
      try
        try
          if not Terminated then
            DoCycle(CaptureTime, IsRetry);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'Worker', 'DoCycle 예외', E.Message);
        end;
      finally
        TThread.Synchronize(nil,
          procedure
          begin
            FCompleteEvent.SetEvent;
            LocalSem.Release;  // ★★★★★ 여기서 반납 ★★★★★
          end);
      end;
    end);
end;


procedure TTh_EcPhWorker.DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
var
  i: Integer;
  Sensor: PSensorInfo;
  Info: TIpStatusInfo;
  AnySuccess: Boolean;
  Client: TIdTCPClient;
//  SuccessNet, SuccessData: Boolean;
begin
  FCycleTimestamp := ACycleTime;

  // ★ DoCycle 시작 로그 (Temp+EcPh 표기, DB에 남기기 위해 etInfo 사용)
  SendLog(FLogProc, etInfo, 'EcPhWorker',
    Format('DoCycle: Temp+EcPh %s Cycle started: %s',
      [FIP, FormatDateTime('hh:nn:ss', ACycleTime)]),
    '');

  // 안전망(이중 체크)
  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etInfo, 'EcPhWorker',
      Format('IP [%s] → 사용 가능한 센서 없음', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;


//  SendAndLog(FLogProc, etInfo, 'EcPhWorker', 'Cycle started : ' + FormatDateTime('hh:nn:ss', ACycleTime),
//    '', FEventQry, WConnL, WConnR);
//  if Dm.FIpMap.TryGetValue(FIP, Info) then
//    Info.IsAvailable := False;

  AnySuccess := False;
  Client := TIdTCPClient.Create(nil);

  try
    for i := 0 to High(FWorkSensors) do
    begin
      if Terminated or FStopCycle then
      begin
        SendLog(FLogProc, etWarning, 'EcPhWorker', 'Cycle stopped by termination or timeout', '');
        Break;
      end;

      Sensor := FWorkSensors[i];

      // 런타임 TAG_USE=False 는 스킵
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
      // 연결 성공 → 읽기
      Sensor^.NetError := False;
//      SendAndLog(FLogProc, etInfo, 'EcPhWorker', Format('Sensor [%s] connected', [Sensor^.TAG_NAME]), '',
//        FEventQry, WConnL, WConnR);

      if ProcessEcPhSensor(Sensor, Client, IsRetry) then
      begin
        Sensor^.ERRCNT := 0;
        AnySuccess := True;
      end
      else
        Inc(Sensor^.ERRCNT);

//      SendLog(FLogProc, etReport, 'EcPhWorker',
//        Format('After processing [%s][ID=%d][ErrCnt=%d]', [Sensor^.IPADDR, Sensor^.TAG_ID, Sensor^.ERRCNT]), '');

      if Client.Connected then
        Client.Disconnect;
    end;
  finally
    Client.Free;
  end;

  // IP 상태 갱신
  if Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    if AnySuccess then Info.RegisterSuccess else Info.RegisterFailure;
    Dm.FIpMap[FIP] := Info;
  end;

  FCompleteEvent.SetEvent;
end;

function TTh_EcPhWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
//const
//  MAX_CONNECT_RETRIES = 2;
//  CONNECT_TIMEOUT_MS = 3000;
//  RETRY_DELAY_MS = 500;
var
  RetryCount: Integer;
  WkTtl: string;
begin
  Result := False;
  WkTtl := Format('Sensor [%s]', [Sensor^.TAG_NAME]);

  Client.Host := Sensor^.IPADDR;
  Client.Port := Sensor^.TAG_PORT;
  Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
  Client.ReadTimeout    := READ_TIMEOUT_MS;

  RetryCount := 0;
  while (RetryCount < MAX_CONNECT_RETRIES) and (not FStopCycle) and (not Terminated) do
  begin
    try
      if Client.Connected then
        Client.Disconnect(True);

      Client.Connect;
      Result := True;
      Exit;
    except
      on E: Exception do
      begin
        Inc(RetryCount);
        SendLog(FLogProc, etWarning, 'EcPhWorker',
          Format('%s Connect failed [%d/%d]', [WkTtl, RetryCount, MAX_CONNECT_RETRIES]), E.Message);

        if RetryCount >= MAX_CONNECT_RETRIES then
        begin
          SendLog(FLogProc, etError, 'EcPhWorker',
            Format('%s connection failed after %d retries', [WkTtl, MAX_CONNECT_RETRIES]), '');
          Exit(False);
        end;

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
  Ec1, Ph1 : Single;
begin
  Result := False;
  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';

  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (not FStopCycle) do
  begin

    Success := ReadRegisters(Client, Sensor^.TAG_ID, 1, 2, Data1, WkTtl);
    sleep(100);

    if Success then
    begin
      Ec1 := Data1[0];
      Ph1 := Data1[1] / 100;

//      if (Ec1 > MeaRange.EcMin) or (Ec1 < MeaRange.EcMax) then
//        Ec1 := MeaRange.EcMin;

//      if (Ph1 > MeaRange.PhMin) or (Ph1 < MeaRange.PhMax) then
//        Ph1 := MeaRange.PhMin;

//      Sensor^.ERRCNT := 0;

      if IsRetry then
        SendLog(FLogProc, etInfo, 'EcPhWorker', Format('%s Data Read Success[Retry]', [WkTtl]),
            Format('Ec: %.0f, Ph :%.2f ',[Ec1, Ph1]))
      else
        SendLog(FLogProc, etReport, 'EcPhWorker', Format('%s Data Read Success', [WkTtl]),
            Format('Ec: %.0f, Ph :%.2f ',[Ec1, Ph1]));

      // ★ 큐 푸시 금지, 공유구조체만 갱신
      MapEcPhData(Sensor, FCycleTimestamp, Ec1, Ph1);

      Exit(True);
    end
    else
    begin
      SendLog(FLogProc, etWarning, 'TempWorker', Format('%s  Read Failed (Retry %d)', [WkTtl, RetryCount + 1]), '');
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;

  // 실패: 행 생성 안 함
  Result := False;
end;

procedure TTh_EcPhWorker.MapEcPhData(Sensor: PSensorInfo; const RecTime: TDateTime; const Ec, Ph: Single);
begin
  GFlowLock.Enter;
  try
    // 이 주기의 대표 테이블/타임스탬프를 최초 1회만 고정
    SafeSetTblAndRec(GFlowData, Sensor^.TBL_NAME, RecTime);
    // 책임 필드만 기록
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

  while (RetryCount < MAX_TOTAL_RETRIES) and (not FStopCycle) and (not Terminated) do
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
        Exit;

      for i := 0 to Count - 1 do
        Data[i] := (Response[3 + i * 2] shl 8) + Response[4 + i * 2];

      Result := True;
      Exit;
    except
      on E: EIdSocketError do
      begin
        Inc(RetryCount);
        SendLog(FLogProc, etError, 'ElecWorker',
          Format('%s: SocketError - %s (Retry %d)', [WkTtl, E.Message, RetryCount + 1]), '');

        try
          if Client.Connected then
            Client.Disconnect;
        except
          on E2: Exception do
            SendLog(FLogProc, etWarning, 'TempWorker', WkTtl + ' Disconnect Error', E2.Message);
        end;
      end;

      on E: EIdException do
      begin
        Inc(RetryCount);
        SendLog(FLogProc, etError, 'ElecWorker', WkTtl + ' Indy Exception: ', E.Message);
        Sleep(DELAY_MS);
      end;

      on E: Exception do
      begin
        Inc(RetryCount);
//        SendAndLog(etError, 'ElecWorker', Format('ReadRegisters Exception %s: %s (Retry %d)', [WkTtl, E.Message, RetryCount]),'');
        SendLog(FLogProc, etError, 'ElecWorker',
                Format('%s: ReadRegisters(Sensor) Exception (Retry %d)', [WkTtl, RetryCount]), E.Message);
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

