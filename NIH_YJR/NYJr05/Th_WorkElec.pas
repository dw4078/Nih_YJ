unit Th_WorkElec;

interface

uses
  System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes,
  CommonLog, System.Generics.Collections, Vcl.Forms, SyncObjs,
  IdIOHandler, IdIOHandlerStack, IdTCPConnection, IdException, IdStack,
  Math, uni, Data.DB, MemDS, DBAccess, UniProvider, MySQLUniProvider,
  System.Threading;

type
  TElecSensorState = record
    Sensor: PSensorInfo;
    Data: TTPElec;
    NeedCollect: Boolean;
  end;

  TElecSensorStateArray = array of TElecSensorState;

  TTh_ElecWorker = class(TThread)
  private
    WConnL: TUniConnection;
    WConnR: TUniConnection;
    FEventQry: TUniQuery;

    FMainForm: TForm;
    FIP: string;
    FLogProc: TLogProc;
    FCycleTimestamp: TDateTime;
    FWorkSensors: TArray<PSensorInfo>;
    FCompleteEvent: TEvent;
    FStopCycle: Boolean;

    procedure DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
    function  ProcessOneSensor(Sensor: PSensorInfo; Client: TIdTCPClient;
      out OutData: TTPElec; IsRetry: Boolean): Boolean;

    function ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word;
      const WkTtl: string): Boolean;

    procedure BuildWorkSensors;
    function  ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
    procedure InitNaNElecData(var AData: TTPElec);
    procedure MapElecData1(const Data1: array of Word; var AData: TTPElec);
    procedure MapElecData2(const Data2: array of Word; var AData: TTPElec);
    procedure MapElecData3(const Data3: array of Word; var AData: TTPElec);

    function  TryConnectHostPort(const AIP: string; APort: Integer; const Info: TIpStatusInfo): Boolean;
  public
    GElecData: TTPElec;
    FSensorStates: TElecSensorStateArray;

    constructor Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);
      reintroduce;
    destructor Destroy;
    property IP: string read FIP; // FIP에 대한 읽기 전용 속성 추가

    // constructor Create(const AIP: string; ALogProc: TLogProc);
    procedure TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
    property  CompleteEvent: TEvent read FCompleteEvent;
    procedure Execute; override;
    function  GetCompleteEvent: TEvent;
    procedure ResetCompleteEvent;
    procedure StopCycle;
  protected

  end;

implementation

uses
  DtMdl, YjMain, ModbusUtils;

{ TTh_ElecWorker }

constructor TTh_ElecWorker.Create(AMainForm: TForm; const AIP: string;
  ALogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FCompleteEvent := TEvent.Create(nil, True, False, ''); // 수동 리셋, 비신호 상태
  FMainForm := AMainForm;
  FStopCycle := False;

  FIP := AIP;
  FLogProc := ALogProc;
  BuildWorkSensors;

  FCompleteEvent := TEvent.Create(nil, True, False, '');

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
        SendLog(FLogProc, etError, 'ElecWorker', 'InitConn: 로컬 DB 연결 실패', E.Message);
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
        SendLog(FLogProc, etError, 'ElecWorker', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  FEventQry := TUniQuery.Create(nil);
end;

destructor TTh_ElecWorker.Destroy;
begin
  FCompleteEvent.Free;
  inherited;
end;

procedure TTh_ElecWorker.StopCycle;
begin
  FStopCycle := True;
end;

procedure TTh_ElecWorker.BuildWorkSensors;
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

  SetLength(FSensorStates, Length(FWorkSensors));
  for i := 0 to High(FWorkSensors) do
  begin
    FSensorStates[i].Sensor := FWorkSensors[i];
    InitNaNElecData(FSensorStates[i].Data);
    FSensorStates[i].NeedCollect := True;
  end;
end;

procedure TTh_ElecWorker.Execute;
begin
  while not Terminated do
    Sleep(1000);
end;

procedure TTh_ElecWorker.TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
var
  Info: TIpStatusInfo;
  PortToTest: Integer;
  i: Integer;
  CaptureTime: TDateTime;
  IpSem: TSemaphore;
begin
  // 이 IP에 사용 센서가 없으면 바로 완료 처리
  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etWarning, 'ElecWorker', Format('IP=%s 에서 사용가능한 센서가 없음',[FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  if not Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    FCompleteEvent.SetEvent;
    Exit;
  end;

  if not(Info.IsAvailable or (Info.RetryCount > 0)) then
  begin
    SendLog(FLogProc, etWarning, 'ElecWorker',
      Format('수집 스킵됨: IP=%s, IsAvailable=False, RetryCount=%d',[FIP, Info.RetryCount]), '');

    FCompleteEvent.SetEvent;
    Exit;
  end;

// 2) 테스트할 포트 하나 선택 (이 워커의 타입에 맞는 센서 중 아무거나)
//    * BuildWorkSensors에 TAG_USE 필터를 안 넣은 경우라도, 여기서 TAG_USE=True인 센서 중 첫 번째를 찾는 걸 권장
  PortToTest := 0;
  for i := 0 to High(FWorkSensors) do
    if (FWorkSensors[i]^.TAG_USE) then
    begin
      PortToTest := FWorkSensors[i]^.TAG_PORT;
      Break;
    end;

  if PortToTest = 0 then
  begin
    // 후보 센서는 있지만 현재는 전부 비활성(TAG_USE=False)일 수 있음
    FCompleteEvent.SetEvent;
    Exit;
  end;

  // 3) IP/Port 접속성 사전 점검 (재시도: IsAvailable=True → 2회, False → 1회)
  if not TryConnectHostPort(FIP, PortToTest, Info) then
  begin
    // 실패 → 상태 반영 후 이 사이클 스킵
    Info.RegisterFailure;
    Dm.FIpMap[FIP] := Info;
    SendLog(FLogProc, etError, 'ElecWorker',
      Format('IP [%s:%d] 접속 실패 → 이 사이클 수집 스킵', [FIP, PortToTest]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  // 성공 → 상태 갱신
  Info.RegisterSuccess;
  Dm.FIpMap[FIP] := Info;

  // 4) 본 수집 수행
  FStopCycle := False;
  FCompleteEvent.ResetEvent;

// 반드시 메인 스레드나 별도 스레드에서 실행
{  TThread.Queue(nil,
    procedure
    begin
      try
        if not Terminated then
          DoCycle(ACycleTime, IsRetry);
      finally
        FCompleteEvent.SetEvent;  // 반드시 보장!
      end;
    end);
}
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

function TTh_ElecWorker.TryConnectHostPort(const AIP: string; APort: Integer;
  const Info: TIpStatusInfo): Boolean;
var
  Client: TIdTCPClient;
  Retry, MaxRetries: Integer;
begin
  Result := False;
  MaxRetries := 1;
  if Info.IsAvailable then
    MaxRetries := 3;

  Client := TIdTCPClient.Create(nil);
  try
    Client.Host := AIP;
    Client.Port := APort;
    Client.ConnectTimeout := CONNECT_TIMEOUT_MS;  // DtMdl의 상수 사용
    Client.ReadTimeout    := READ_TIMEOUT_MS;

    Retry := 0;
    while Retry < MaxRetries do
    begin
      try
        if Client.Connected then Client.Disconnect(True);
        Client.Connect;
        Result := Client.Connected;
        Exit;
      except
        on E: Exception do
        begin
          Inc(Retry);
          if Retry >= MaxRetries then
            Exit(False);
          Sleep(RETRY_DELAY_MS); // DtMdl의 상수 사용
        end;
      end;
    end;
  finally
    try
      if Client.Connected then Client.Disconnect;
    except end;
    Client.Free;
  end;
end;

procedure TTh_ElecWorker.DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
var
  i: Integer;
  Sensor: PSensorInfo;
  Info: TIpStatusInfo;
  AnySuccess: Boolean;
  Client: TIdTCPClient;
  CycleType: string;
begin
// 사이클 타임스탬프 저장
  FCycleTimestamp := ACycleTime;
  SendLog(FLogProc, etInfo, 'ElecWorker', Format('DoCycle: %s %s Cycle started', [CycleType, FIP]),
          FormatDateTime('hh:nn:ss', ACycleTime));

  // 사용중 센서가 하나도 없으면 즉시 종료 (안전망)
  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etInfo, 'ElecWorker',
        Format('IP [%s] → 사용 가능한 센서 없음', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  AnySuccess := False;

  // 센서별 처리
  for i := 0 to High(FWorkSensors) do
  begin
    if Terminated or FStopCycle then
    begin
      SendLog(FLogProc, etWarning, 'ElecWorker', 'Cycle stopped by termination or timeout', '');
      Break;
    end;

    if not FSensorStates[i].NeedCollect then
      Continue;

    Sensor := FWorkSensors[i];

    // 런타임에 TAG_USE가 꺼졌다면 이 센서는 건너뜀
    if not Sensor^.TAG_USE then
      Continue;

    Client := TIdTCPClient.Create(nil);
    try
      // 센서별 연결 시도 (IsAvailable에 따라 2회/1회)
      if not ConnectSensor(Sensor, Client) then
      begin
        Inc(Sensor^.ERRCNT);
        Sensor^.NetError := True;
        Continue;
      end;

      // 연결 성공 → 데이터 수집
      Sensor^.NetError := False;
      Sensor^.ERRCNT := 0;
//    SendLog(FLogProc, etInfo, 'ElecWorker', Format('Sensor [%s] Connected', [Sensor^.TAG_NAME]),'');

      if ProcessOneSensor(Sensor, Client, FSensorStates[i].Data, IsRetry) then
      begin
        FSensorStates[i].NeedCollect := False;
        AnySuccess := True;
      end
      else
      begin
        Inc(Sensor^.ERRCNT);
      end;

    finally
      try
        if Client.Connected then Client.Disconnect;
      except
        // 무시(로그를 남기고 싶으면 SendLog 사용)
      end;
      Client.Free;
    end;
  end;

  // IP 상태 갱신
  if Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    if AnySuccess then
      Info.RegisterSuccess
    else
      Info.RegisterFailure;

    Dm.FIpMap[FIP] := Info;
  end;

  // 사이클 완료 신호
  FCompleteEvent.SetEvent;
end;

function TTh_ElecWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
  RetryCount, MaxRetries: Integer;
  Info: TIpStatusInfo;
  WkTtl: string;
begin
  Result := False;

  // 로그 타이틀
  if Assigned(Sensor) then
    WkTtl := Format('Sensor [%s]', [Sensor^.TAG_NAME])
  else
    WkTtl := Format('Host [%s]', [FIP]);

 // 대상 설정
  if Assigned(Sensor) then
  begin
    Client.Host := Sensor^.IPADDR;
    Client.Port := Sensor^.TAG_PORT;
  end
  else
  begin
    // (TriggerCycle에서 포트 프로빙용으로 호출하는 경우를 지원)
    Client.Host := FIP;
    Client.Port := 0; // 호출측에서 Port를 미리 넣어주어야 함
  end;

  Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
  Client.ReadTimeout    := READ_TIMEOUT_MS;

  // IsAvailable=True → 2회, False → 1회
  MaxRetries := 1;
  if Dm.FIpMap.TryGetValue(FIP, Info) and Info.IsAvailable then
    MaxRetries := 2;

  RetryCount := 0;
  while (RetryCount < MAX_CONNECT_RETRIES) and (not FStopCycle) and (not Terminated) do
  begin
    try
      if Client.Connected then
        Client.Disconnect(True); // 기존 연결 안전 해제
    
      Client.Connect;
      Exit(True);

    except

      on E: Exception do
      begin
        Inc(RetryCount);
        SendLog(FLogProc, etError, 'ElecWorker',
          Format('%s Connect failed [%d/%d]', [WkTtl, RetryCount, MAX_CONNECT_RETRIES]), E.Message);

        if RetryCount >= MAX_CONNECT_RETRIES then
        begin
          SendLog(FLogProc, etError, 'ElecWorker',
            Format('%s connection failed after %d retries', [WkTtl, MAX_CONNECT_RETRIES]), '');
          Exit(False);
        end;

        Sleep(RETRY_DELAY_MS);
      end;

    end;
  end;
end;

procedure TTh_ElecWorker.InitNaNElecData(var AData: TTPElec);
begin
  AData.TblName := '';
  AData.Rec     := 0;

  AData.V1n    := NaN;   AData.V2n    := NaN;   AData.V3n   := NaN;
  AData.I1     := NaN;   AData.I2     := NaN;   AData.I3    := NaN;

  AData.Act1   := NaN;   AData.Act2   := NaN;   AData.Act3  := NaN;
  AData.Rec1   := NaN;   AData.Rec2   := NaN;   AData.Rec3  := NaN;
  AData.App1   := NaN;   AData.App2   := NaN;   AData.App3  := NaN;

  AData.pf1    := NaN;   AData.pf2    := NaN;   AData.pf3   := NaN;
  AData.Ang1   := NaN;   AData.Ang2   := NaN;   AData.Ang3  := NaN;

  AData.V12    := NaN;   AData.V23    := NaN;   AData.V31   := NaN;

  AData.Freq   := NaN;
  AData.TotAct := NaN;   AData.TotRec := NaN;   AData.TotApp:= NaN;
  AData.TotPF  := NaN;   AData.TotAng := NaN;

  AData.SumI   := NaN;
  AData.AvgVLN := NaN;   AData.AvgVLL := NaN;   AData.AvgI  := NaN;

  AData.INeut  := NaN;

  AData.ThdV1  := NaN;   AData.ThdV2  := NaN;   AData.ThdV3 := NaN;
  AData.ThdI1  := NaN;   AData.ThdI2  := NaN;   AData.ThdI3 := NaN;

  AData.ThdVAvg:= NaN;   AData.ThdIAvg:= NaN;

  AData.TotActEng := NaN;
  AData.TotRecEng := NaN;
  AData.TotAppEng := NaN;
end;

function TTh_ElecWorker.ProcessOneSensor(Sensor: PSensorInfo; Client: TIdTCPClient;
  out OutData: TTPElec; IsRetry: Boolean): Boolean;
var
  Data1: array [0 .. 69] of Word;
  Data2: array [0 .. 15] of Word;
  Data3: array [0 .. 17] of Word;
  Success1, Success2, Success3: Boolean;
  RetryCount: Integer;
  WkTtl: string;
begin
  Result := False;
  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';
  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (not FStopCycle) do
  begin
    try
      Success1 := ReadRegisters(Client, Sensor^.TAG_ID, $0000, 70, Data1, WkTtl);
      if not Success1 then
        raise Exception.Create('Data1 Read Failed');

      Sleep(100);

      Success2 := ReadRegisters(Client, Sensor^.TAG_ID, $007C, 16, Data2, WkTtl);
      if not Success2 then
        raise Exception.Create('Data2 Read Failed');

      Sleep(100);

      Success3 := ReadRegisters(Client, Sensor^.TAG_ID, $0500, 18, Data3, WkTtl);
      if not Success3 then
        raise Exception.Create('Data3 Read Failed');

      Sleep(100);

    except
      on E: Exception do
      begin
        SendLog(FLogProc, etError, 'ElecWorker', '예외 발생: ', E.Message);

        Inc(RetryCount);
        Sleep(DELAY_MS);
        Continue;  // 다음 Retry 시도
      end;
    end;

    // 세 개 모두 성공
    InitNaNElecData(OutData);
    OutData.TblName := Sensor^.TBL_NAME;
    OutData.Rec := FCycleTimestamp;

    MapElecData1(Data1, OutData);
    MapElecData2(Data2, OutData);
    MapElecData3(Data3, OutData);

    Sensor^.ERRCNT := 0;

    if IsRetry then
      SendLog(FLogProc, etInfo, 'ElecWorker', Format('%s  Data Read Success[Retry]',[WkTtl]), '')
    else
      SendLog(FLogProc, etReport, 'ElecWorker', Format('%s  Data Read Success',[WkTtl]), '');

    Result := True;
    Break;
  end;

  if not Result then
  begin
    Inc(Sensor^.ERRCNT);
    SendLog(FLogProc, etError, 'ElecWorker', WkTtl + ' Data Read Error', '');
  end;
end;

function TTh_ElecWorker.ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
StartReg, Count: Integer; var Data: array of Word; const WkTtl: string)
  : Boolean;
var
  Request, Response: TIdBytes;
  ByteCount, i: Integer;
  CRCReceived, CRCCalculated: Word;
begin
  Result := False;

  try
    Request := BuildModbusRequest(READ_INPUT, SlaveID, StartReg, Count);
    Client.IOHandler.InputBuffer.Clear;
    Client.IOHandler.Write(Request);

    SetLength(Response, 3);
    Client.IOHandler.ReadBytes(Response, 3, False);
    ByteCount := Response[2];
    Client.IOHandler.ReadBytes(Response, ByteCount + 2, True);

    CRCCalculated := ModbusCRC16(Copy(Response, 0, Length(Response) - 2));
    CRCReceived := Response[Length(Response) - 2] +
      (Response[Length(Response) - 1] shl 8);

    if CRCCalculated <> CRCReceived then
      Exit;

    for i := 0 to (ByteCount div 2) - 1 do
    begin
      Data[i] := (Response[3 + i * 2] shl 8) or Response[3 + i * 2 + 1];
//      if SlaveID = 31 then
//        SendLog(FLogProc, etReport, 'Modbus', Format('Data[%d] = $%04X', [i, Data[i]]), '');
    end;

    Result := True;
  except
    on E: EIdSocketError do
    begin
      SendLog(FLogProc, etError, 'ElecWorker',
        Format('%s: SocketError - %s ', [WkTtl, E.Message]), '');

      try
        if Client.Connected then
          Client.Disconnect;
      except
        on E2: Exception do
          SendLog(FLogProc, etWarning, 'TempWorker', WkTtl + ' Disconnect Error', E2.Message);
      end;
    end;

    on E: EIdException do
      SendLog(FLogProc, etError, 'ElecWorker', WkTtl + ' Indy Exception: ', E.Message);

    on E: Exception do
      SendLog(FLogProc, etError, 'ElecWorker',
        WkTtl + ' ReadRegisters(Sensor) Exception', E.Message);
  end;
end;

procedure TTh_ElecWorker.MapElecData1(const Data1: array of Word; var AData: TTPElec);
begin
  AData.V1n    := WordsToFloat(Data1[0],  Data1[1]);
  AData.V2n    := WordsToFloat(Data1[2],  Data1[3]);
  AData.V3n    := WordsToFloat(Data1[4],  Data1[5]);
  AData.I1     := WordsToFloat(Data1[6],  Data1[7]);
  AData.I2     := WordsToFloat(Data1[8],  Data1[9]);
  AData.I3     := WordsToFloat(Data1[10], Data1[11]);
  AData.Act1   := WordsToFloat(Data1[12], Data1[13]);
  AData.Act2   := WordsToFloat(Data1[14], Data1[15]);
  AData.Act3   := WordsToFloat(Data1[16], Data1[17]);
  AData.Rec1   := WordsToFloat(Data1[18], Data1[19]);
  AData.Rec2   := WordsToFloat(Data1[20], Data1[21]);
  AData.Rec3   := WordsToFloat(Data1[22], Data1[23]);
  AData.App1   := WordsToFloat(Data1[24], Data1[25]);
  AData.App2   := WordsToFloat(Data1[26], Data1[27]);
  AData.App3   := WordsToFloat(Data1[28], Data1[29]);
  AData.pf1    := WordsToFloat(Data1[30], Data1[31]);
  AData.pf2    := WordsToFloat(Data1[32], Data1[33]);
  AData.pf3    := WordsToFloat(Data1[34], Data1[35]);
  AData.Ang1   := WordsToFloat(Data1[36], Data1[37]);
  AData.Ang2   := WordsToFloat(Data1[38], Data1[39]);
  AData.Ang3   := WordsToFloat(Data1[40], Data1[41]);
  AData.V12    := WordsToFloat(Data1[42], Data1[43]);
  AData.V23    := WordsToFloat(Data1[44], Data1[45]);
  AData.V31    := WordsToFloat(Data1[46], Data1[47]);
  AData.Freq   := WordsToFloat(Data1[48], Data1[49]);
  AData.TotAct := WordsToFloat(Data1[50], Data1[51]);
  AData.TotRec := WordsToFloat(Data1[52], Data1[53]);
  AData.TotApp := WordsToFloat(Data1[54], Data1[55]);

//  HiWord := Data1[54];
//  LoWord := Data1[55];
//  FloatValue := WordsToFloat(HiWord, LoWord);
//  AData.TotApp := FloatValue;

//  SendLog(FLogProc, etInfo, 'Sensor', Format('Data1[54]=%s, Data1[55]=%s', [
//    IntToHex(HiWord, 4),
//    IntToHex(LoWord, 4)]), '');
//  SendLog(FLogProc, etInfo, 'Sensor', Format('TotApp = %.4f', [AData.TotApp]), '');

  AData.TotPF  := WordsToFloat(Data1[56], Data1[57]);
  AData.TotAng := WordsToFloat(Data1[58], Data1[59]);
  AData.SumI   := WordsToFloat(Data1[60], Data1[61]);
  AData.AvgVLN := WordsToFloat(Data1[62], Data1[63]);
  AData.AvgVLL := WordsToFloat(Data1[64], Data1[65]);
  AData.AvgI   := WordsToFloat(Data1[66], Data1[67]);
  AData.INeut  := WordsToFloat(Data1[68], Data1[69]);
end;

procedure TTh_ElecWorker.MapElecData2(const Data2: array of Word; var AData: TTPElec);
begin
  AData.ThdV1   := WordsToFloat(Data2[0],  Data2[1]);
  AData.ThdV2   := WordsToFloat(Data2[2],  Data2[3]);
  AData.ThdV3   := WordsToFloat(Data2[4],  Data2[5]);
  AData.ThdI1   := WordsToFloat(Data2[6],  Data2[7]);
  AData.ThdI2   := WordsToFloat(Data2[8],  Data2[9]);
  AData.ThdI3   := WordsToFloat(Data2[10], Data2[11]);
  AData.ThdVAvg := WordsToFloat(Data2[12], Data2[13]);
  AData.ThdIAvg := WordsToFloat(Data2[14], Data2[15]);
end;

procedure TTh_ElecWorker.MapElecData3(const Data3: array of Word; var AData: TTPElec);
begin
//  AData.TotActEng := WordsToFloat(Data3[0], Data3[1]);
//  AData.TotRecEng := WordsToFloat(Data3[6], Data3[7]);
//  AData.TotAppEng := WordsToFloat(Data3[8], Data3[9]);

  AData.TotActEng := WordsToFloat(Data3[4], Data3[5]);
  AData.TotRecEng := WordsToFloat(Data3[12], Data3[13]);
  AData.TotAppEng := WordsToFloat(Data3[16], Data3[17]);
end;

function TTh_ElecWorker.GetCompleteEvent: TEvent;
begin
  Result := FCompleteEvent;
end;

procedure TTh_ElecWorker.ResetCompleteEvent;
begin
  FCompleteEvent.ResetEvent;
end;

end.
