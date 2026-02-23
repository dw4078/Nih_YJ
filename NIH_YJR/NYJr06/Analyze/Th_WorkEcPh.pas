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
  CaptureTime: TDateTime;
  IpSem: TSemaphore;
begin
  // 권장 A: Manager IP-Probe 제거에 따른 Worker 단일 connect

  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etInfo, 'EcPhWorker',
      Format('IP [%s] → 사용 가능한 센서 없음', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  if Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    if Info.RetryCount < 0 then
    begin
      SendLog(FLogProc, etWarning, 'EcPhWorker',
        Format('수집 스킵됨: IP=%s, RetryCount=%d', [FIP, Info.RetryCount]), '');
      FCompleteEvent.SetEvent;
      Exit;
    end;
  end;

  FStopCycle := False;
  FCompleteEvent.ResetEvent;
  CaptureTime := ACycleTime;

  // IP별 세마포어(동시 접속 제한) 유지
  IpSem := GetIpSemaphore(FIP);
  if IpSem.WaitFor(15000) <> wrSignaled then
  begin
    SendLog(FLogProc, etWarning, 'EcPhWorker',
      Format('IP [%s] 동시접속 대기 타임아웃', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  TTask.Run(
    procedure
    begin
      try
        try
          if not Terminated then
            DoCycle(CaptureTime, IsRetry);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'EcPhWorker', 'DoCycle 예외', E.Message);
        end;
      finally
        FCompleteEvent.SetEvent;
        IpSem.Release;
      end;
    end);
end;

procedure TTh_EcPhWorker.DoCycleprocedure TTh_EcPhWorker.DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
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

  // 1차 수집 시작 시: 이번 주기 ErrCnt 초기화(사용 센서만)
  if not IsRetry then
    for i := 0 to High(FWorkSensors) do
      if FWorkSensors[i]^.TAG_USE then
      begin
        FWorkSensors[i]^.ERRCNT := 0;
        FWorkSensors[i]^.NetError := False;
      end;

  Client := TIdTCPClient.Create(nil);
  try
    // IP 단위 connect 1회
    Client.Host := FIP;
    Client.Port := 0;
    for i := 0 to High(FWorkSensors) do
      if FWorkSensors[i]^.TAG_USE then
      begin
        Client.Port := FWorkSensors[i]^.TAG_PORT;
        Break;
      end;

    Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
    Client.ReadTimeout    := READ_TIMEOUT_MS;
    if Assigned(Client.IOHandler) then
      Client.IOHandler.ReadTimeout := READ_TIMEOUT_MS;

    try
      if Client.Connected then Client.Disconnect(True);
      Client.Connect;
    except
      on E: Exception do
      begin
        // IP 접속 실패: 이 IP 소속 사용 센서 전체를 실패로 마킹
        for i := 0 to High(FWorkSensors) do
          if FWorkSensors[i]^.TAG_USE then
          begin
            Inc(FWorkSensors[i]^.ERRCNT);
            FWorkSensors[i]^.NetError := True;
          end;

        SendLog(FLogProc, etError, 'EcPhWorker',
          Format('IP [%s] 접속 실패 → 센서 전체 ErrCnt 마킹 후 종료', [FIP]),
          E.Message);
        Exit;
      end;
    end;

    for i := 0 to High(FWorkSensors) do
    begin
      if Terminated or FStopCycle then
      begin
        SendLog(FLogProc, etWarning, 'EcPhWorker', 'Cycle stopped by termination or timeout', '');
        Break;
      end;

      Sensor := FWorkSensors[i];

      if not Sensor^.TAG_USE then
        Continue;

      // 2차 수집: 1차에서 실패한 센서만 재시도
      if IsRetry and (Sensor^.ERRCNT = 0) then
        Continue;

      if ProcessEcPhSensor(Sensor, Client, IsRetry) then
      begin
        Sensor^.ERRCNT := 0;
        Sensor^.NetError := False;
        AnySuccess := True;
      end
      else
      begin
        Inc(Sensor^.ERRCNT);
        Sensor^.NetError := True;
      end;
    end;

  finally
    try
      if Client.Connected then
        Client.Disconnect;
    except
    end;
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

