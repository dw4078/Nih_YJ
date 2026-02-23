unit Th_ReadElec004;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdGlobal,
  System.Diagnostics, System.Generics.Collections, SyncObjs, CommonTypes;

type
  TThReadElec = class(TThread)
  private
    FStopEvent: TEvent;
    FPauseEvent: TEvent;
    FPaused: Boolean;
    FLogProc: TLogProc;
    FLastNetworkCheck: TDateTime;

    procedure SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
    procedure PnNetErr;
    procedure PnDataErr;
    procedure PushToQueue(Data: TTPElec);
    function WordsToFloat(HighWord, LowWord: Word): Single;
    function GetMinuteTimestamp: TDateTime;
    function ModbusCRC16(const Data: TIdBytes): Word;
    function BuildModbusRequest(SlaveID: Byte; StartAddr, Quantity: Word): TIdBytes;
    function ReadRegistersWithRetry(Client: TIdTCPClient; SlaveID: Byte; StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
    function MapSensorData(const Data1, Data2, Data3: array of Word; const TblName: string; const RecTime: TDateTime): TTPElec;
    function ProcessSensor(Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
    function CheckNetworkRecovery(Sensor: TSensorInfo): Boolean;
  protected
    procedure Execute; override;
  public
    INTERVAL_MS: Integer;
    constructor Create(LogProc: TLogProc); reintroduce;
    destructor Destroy; override;
    procedure TerminateThread;
    procedure Pause;
    procedure Resume;
    property Paused: Boolean read FPaused;
  end;

implementation

uses DtMdl, YJ_004u;

{ TThReadElec }

function TThReadElec.WordsToFloat(HighWord, LowWord: Word): Single;
var
  Combined: Cardinal;
  ResultFloat: Single absolute Combined;
begin
  Combined := (HighWord shl 16) or LowWord;
  Result := ResultFloat;
end;

function TThReadElec.GetMinuteTimestamp: TDateTime;
begin
  Result := StrToDateTime(FormatDateTime('yyyy-mm-dd hh:nn', Now));
end;

function TThReadElec.ModbusCRC16(const Data: TIdBytes): Word;
var
  CRC: Word;
  i, j: Integer;
begin
  CRC := $FFFF;
  for i := 0 to Length(Data) - 1 do
  begin
    CRC := CRC xor Data[i];
    for j := 0 to 7 do
    begin
      if (CRC and 1) <> 0 then
        CRC := (CRC shr 1) xor $A001
      else
        CRC := CRC shr 1;
    end;
  end;
  Result := CRC;
end;

function TThReadElec.BuildModbusRequest(SlaveID: Byte; StartAddr, Quantity: Word): TIdBytes;
var
  Payload: TIdBytes;
  CRC: Word;
begin
  SetLength(Payload, 6);
  Payload[0] := SlaveID;
  Payload[1] := $04; // Function: Read Input Registers
  Payload[2] := Hi(StartAddr);
  Payload[3] := Lo(StartAddr);
  Payload[4] := Hi(Quantity);
  Payload[5] := Lo(Quantity);

  CRC := ModbusCRC16(Payload);

  SetLength(Result, 8);
  Move(Payload[0], Result[0], 6);
  Result[6] := CRC and $FF;         // CRC Low
  Result[7] := (CRC shr 8) and $FF; // CRC High
end;

function TThReadElec.ReadRegistersWithRetry(Client: TIdTCPClient; SlaveID: Byte; StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
const
  MAX_RETRIES = 2; // 각 블록별 최대 2회 재시도
  RETRY_DELAY_MS = 100;
var
  RetryCount: Integer;
  Request, Response: TIdBytes;
  ByteCount, i: Integer;
  CRCReceived, CRCCalculated: Word;
begin
  RetryCount := 0;
  Result := False;

  while (RetryCount < MAX_RETRIES) and (not Terminated) do
  begin
    try
      if not Client.Connected then
      begin
        Client.Connect;
        SendLogEvent(etInfo, WkTtl + ' Connected to ' + Client.Host + ':' + IntToStr(Client.Port), '');
      end;

      Request := BuildModbusRequest(SlaveID, StartReg, Count);
      Client.IOHandler.Write(Request);

      // 헤더(3바이트: SlaveID, Function, ByteCount)
      Client.IOHandler.ReadBytes(Response, 3, False);
      ByteCount := Response[2];

      // 나머지 데이터 + CRC
      Client.IOHandler.ReadBytes(Response, ByteCount + 2, True);

      // CRC 검사
      CRCCalculated := ModbusCRC16(Copy(Response, 0, Length(Response) - 2));
      CRCReceived := Response[Length(Response) - 2] + (Response[Length(Response) - 1] shl 8);

      if CRCCalculated <> CRCReceived then
      begin
        SendLogEvent(etError, WkTtl + ' CRC mismatch for StartReg=' + IntToStr(StartReg), '');
        Inc(RetryCount);
        if RetryCount < MAX_RETRIES then
        begin
          SendLogEvent(etInfo, WkTtl + ' Retrying ReadRegisters', 'Attempt ' + IntToStr(RetryCount + 1));
          Sleep(RETRY_DELAY_MS);
        end;
        Continue;
      end;

      // 데이터 변환
      if Length(Data) < Count then
      begin
        SendLogEvent(etError, WkTtl + ' Data array too small for StartReg=' + IntToStr(StartReg), 'Expected ' + IntToStr(Count) + ', Got ' + IntToStr(Length(Data)));
        Inc(RetryCount);
        Continue;
      end;

      if ByteCount div 2 > Count then
      begin
        SendLogEvent(etError, WkTtl + ' Response data exceeds expected count for StartReg=' + IntToStr(StartReg), '');
        Inc(RetryCount);
        Continue;
      end;

      for i := 0 to (ByteCount div 2) - 1 do
      begin
        if (3 + i * 2 + 1) < Length(Response) then
          Data[i] := (Response[3 + i * 2] shl 8) or Response[3 + i * 2 + 1]
        else
        begin
          SendLogEvent(etError, WkTtl + ' Invalid response length for StartReg=' + IntToStr(StartReg), '');
          Break;
        end;
      end;

      Result := True;
      Break;

    except
      on E: Exception do
      begin
        SendLogEvent(etError, WkTtl + ' ReadRegisters Exception for StartReg=' + IntToStr(StartReg), E.Message);
        Inc(RetryCount);
        if RetryCount < MAX_RETRIES then
        begin
          SendLogEvent(etInfo, WkTtl + ' Retrying ReadRegisters', 'Attempt ' + IntToStr(RetryCount + 1));
          Sleep(RETRY_DELAY_MS);
        end;
        if Client.Connected then
          Client.Disconnect;
      end;
    end;
  end;

  if not Result and (not Terminated) then
    SendLogEvent(etError, WkTtl + ' ReadRegisters Failed After Retries', 'StartReg=' + IntToStr(StartReg));
end;

function TThReadElec.MapSensorData(const Data1, Data2, Data3: array of Word; const TblName: string; const RecTime: TDateTime): TTPElec;
var
  SensorData: TTPElec;
begin
  FillChar(SensorData, SizeOf(SensorData), 0);
  SensorData.TblName := TblName;
  SensorData.Rec := RecTime;

  // Data1 매핑
  SensorData.V1n    := WordsToFloat(Data1[0], Data1[1]);
  SensorData.V2n    := WordsToFloat(Data1[2], Data1[3]);
  SensorData.V3n    := WordsToFloat(Data1[4], Data1[5]);
  SensorData.I1     := WordsToFloat(Data1[6], Data1[7]);
  SensorData.I2     := WordsToFloat(Data1[8], Data1[9]);
  SensorData.I3     := WordsToFloat(Data1[10], Data1[11]);
  SensorData.Act1   := WordsToFloat(Data1[12], Data1[13]);
  SensorData.Act2   := WordsToFloat(Data1[14], Data1[15]);
  SensorData.Act3   := WordsToFloat(Data1[16], Data1[17]);
  SensorData.Rec1   := WordsToFloat(Data1[18], Data1[19]);
  SensorData.Rec2   := WordsToFloat(Data1[20], Data1[21]);
  SensorData.Rec3   := WordsToFloat(Data1[22], Data1[23]);
  SensorData.App1   := WordsToFloat(Data1[24], Data1[25]);
  SensorData.App2   := WordsToFloat(Data1[26], Data1[27]);
  SensorData.App3   := WordsToFloat(Data1[28], Data1[29]);
  SensorData.pf1    := WordsToFloat(Data1[30], Data1[31]);
  SensorData.pf2    := WordsToFloat(Data1[32], Data1[33]);
  SensorData.pf3    := WordsToFloat(Data1[34], Data1[35]);
  SensorData.Ang1   := WordsToFloat(Data1[36], Data1[37]);
  SensorData.Ang2   := WordsToFloat(Data1[38], Data1[39]);
  SensorData.Ang3   := WordsToFloat(Data1[40], Data1[41]);
  SensorData.V12    := WordsToFloat(Data1[42], Data1[43]);
  SensorData.V23    := WordsToFloat(Data1[44], Data1[45]);
  SensorData.V31    := WordsToFloat(Data1[46], Data1[47]);
  SensorData.Freq   := WordsToFloat(Data1[48], Data1[49]);
  SensorData.TotAct := WordsToFloat(Data1[50], Data1[51]);
  SensorData.TotRec := WordsToFloat(Data1[52], Data1[53]);
  SensorData.TotApp := WordsToFloat(Data1[54], Data1[55]);
  SensorData.TotPF  := WordsToFloat(Data1[56], Data1[57]);
  SensorData.TotAng := WordsToFloat(Data1[58], Data1[59]);
  SensorData.SumI   := WordsToFloat(Data1[60], Data1[61]);
  SensorData.AvgVLN := WordsToFloat(Data1[62], Data1[63]);
  SensorData.AvgVLL := WordsToFloat(Data1[64], Data1[65]);
  SensorData.AvgI   := WordsToFloat(Data1[66], Data1[67]);
  SensorData.INeut  := WordsToFloat(Data1[68], Data1[69]);

  // Data2 매핑
  SensorData.ThdV1 := WordsToFloat(Data2[0], Data2[1]);
  SensorData.ThdV2 := WordsToFloat(Data2[2], Data2[3]);
  SensorData.ThdV3 := WordsToFloat(Data2[4], Data2[5]);
  SensorData.ThdI1 := WordsToFloat(Data2[6], Data2[7]);
  SensorData.ThdI2 := WordsToFloat(Data2[8], Data2[9]);
  SensorData.ThdI3 := WordsToFloat(Data2[10], Data2[11]);
  SensorData.ThdVAvg := WordsToFloat(Data2[12], Data2[13]);
  SensorData.ThdIAvg := WordsToFloat(Data2[14], Data2[15]);

  // Data3 매핑
  SensorData.TotActEng := WordsToFloat(Data3[0], Data3[1]);
  SensorData.TotRecEng := WordsToFloat(Data3[6], Data3[7]);
  SensorData.TotAppEng := WordsToFloat(Data3[8], Data3[9]);

  Result := SensorData;
end;

function TThReadElec.CheckNetworkRecovery(Sensor: TSensorInfo): Boolean;
var
  SElec: TIdTCPClient;
  WkTtl: string;
begin
  Result := False;
  WkTtl := Sensor.TAG_NAME + ' (' + Sensor.IP_ADDR + ')';
  SElec := TIdTCPClient.Create(nil);
  try
    SElec.Host := Sensor.IP_ADDR;
    SElec.Port := Sensor.TAG_PORT;
    SElec.ConnectTimeout := 5000;

    try
      SElec.Connect;
      SendLogEvent(etInfo, WkTtl + ' Network Recovery Check: Connected', '');
      Result := True;
    except
      on E: Exception do
      begin
        SendLogEvent(etError, WkTtl + ' Network Recovery Check Failed: ' + E.Message, '');
      end;
    end;
  finally
    if SElec.Connected then
      SElec.Disconnect;
    SElec.Free;
  end;
end;

function TThReadElec.ProcessSensor(Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
const
  DELAY_MS = 30;
  MAX_TOTAL_RETRIES = 3; // 전체 재시도 최대 3회
var
  SElec: TIdTCPClient;
  WkTtl: string;
  Data1: array[0..69] of Word;
  Data2: array[0..15] of Word;
  Data3: array[0..9] of Word;
  SensorData: TTPElec;
  Success1, Success2, Success3: Boolean;
  TotalRetryCount: Integer;
begin
  Result := False;
  WkTtl := Sensor.TAG_NAME + ' (' + Sensor.IP_ADDR + ')';

  // 네트워크 오류 상태 확인
  if Sensor.NetError then
  begin
    SendLogEvent(etInfo, WkTtl + ' : Skipped due to network error', '');
    Exit;
  end;

  SElec := TIdTCPClient.Create(nil);
  try
    SElec.Host := Sensor.IP_ADDR;
    SElec.Port := Sensor.TAG_PORT;
    SElec.ConnectTimeout := 5000;
    SElec.ReadTimeout := 3000;

    try
      SElec.Connect;
      SendLogEvent(etInfo, WkTtl + ' Connect Ok!', '');
      Dm.TcpErr := False;
      Synchronize(PnNetErr);
      Dm.TcpErr_Cnt := 0;
    except
      on E: Exception do
      begin
        SendLogEvent(etError, WkTtl + ' Connect Failed: ' + E.Message, '');
        Dm.TcpErr := True;
        Synchronize(PnNetErr);
        Inc(Dm.TcpErr_Cnt);
        Inc(Sensor.ERRCNT);
        if Sensor.ERRCNT >= 3 then
        begin
          Sensor.NetError := True;
          SendLogEvent(etError, WkTtl + ' : Marked as network error due to repeated failures', '');
          Sensor.ERRCNT := 0;
        end;
        Exit;
      end;
    end;

    // 전체 재시도 루프
    TotalRetryCount := 0;
    while (TotalRetryCount < MAX_TOTAL_RETRIES) and (not Terminated) do
    begin
      Success1 := ReadRegistersWithRetry(SElec, Sensor.TAG_ID, $0000, 70, Data1, WkTtl);
      Success2 := ReadRegistersWithRetry(SElec, Sensor.TAG_ID, $007C, 16, Data2, WkTtl);
      Success3 := ReadRegistersWithRetry(SElec, Sensor.TAG_ID, $0504, 10, Data3, WkTtl);

      if Success1 and Success2 and Success3 then
      begin
        // 모든 블록 성공 시 데이터 매핑 및 큐 푸시
        SensorData := MapSensorData(Data1, Data2, Data3, Sensor.TBL_NAME, CycleTimestamp);
        PushToQueue(SensorData);
        SendLogEvent(etData, WkTtl + ' : Data Read Success', '');
        Dm.DataErr := False;
        Synchronize(PnDataErr);
        Dm.TcpErr_Cnt := 0;
        Sensor.ERRCNT := 0;
        Result := True;
        Break;
      end
      else
      begin
        // 일부 블록 실패 시 재시도
        Inc(TotalRetryCount);
        SendLogEvent(etError, WkTtl + ' : Partial Data Read Failed (Attempt ' + IntToStr(TotalRetryCount) + ')',
          Format('Data1=%s, Data2=%s, Data3=%s', [BoolToStr(Success1, True), BoolToStr(Success2, True), BoolToStr(Success3, True)]));
        if TotalRetryCount < MAX_TOTAL_RETRIES then
          Sleep(DELAY_MS);
      end;
    end;

    // 전체 재시도 실패 시
    if not Result then
    begin
      Dm.DataErr := True;
      Synchronize(PnDataErr);
      SendLogEvent(etError, WkTtl + ' : Data Read Failed After Total Retries', '');
      Inc(Sensor.ERRCNT);
      if Sensor.ERRCNT >= 3 then
      begin
        Sensor.NetError := True;
        SendLogEvent(etError, WkTtl + ' : Marked as network error due to repeated failures', '');
        Sensor.ERRCNT := 0;
      end;
    end;

    Sleep(DELAY_MS);
  finally
    if SElec.Connected then
      SElec.Disconnect;
    SElec.Free;
  end;
end;

constructor TThReadElec.Create(LogProc: TLogProc);
begin
  inherited Create(True);
  FStopEvent := TEvent.Create(nil, True, False, '');
  FPauseEvent := TEvent.Create(nil, True, True, '');
  FPaused := False;
  FLogProc := LogProc;
  FLastNetworkCheck := 0;
  INTERVAL_MS := 300000; // 5분
end;

destructor TThReadElec.Destroy;
begin
  FPauseEvent.Free;
  FStopEvent.Free;
  inherited Destroy;
end;

procedure TThReadElec.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TThReadElec.Pause;
begin
  if not FPaused then
  begin
    FPaused := True;
    FPauseEvent.ResetEvent;
    SendLogEvent(etInfo, 'Electric Thread Paused', '');
  end;
end;

procedure TThReadElec.Resume;
begin
  if FPaused then
  begin
    FPaused := False;
    FPauseEvent.SetEvent;
    SendLogEvent(etInfo, 'Electric Thread Resumed', '');
  end;
end;

procedure TThReadElec.PnNetErr;
begin
  if Dm.TcpErr then
    MainF.PnNetErr(True)
  else
    MainF.PnNetErr(False);
end;

procedure TThReadElec.PnDataErr;
begin
  if Dm.DataErr then
    MainF.PnDataErr(True)
  else
    MainF.PnDataErr(False);
end;

procedure TThReadElec.PushToQueue(Data: TTPElec);
begin
  if Assigned(Dm) and (Length(Dm.LocalQueElec) > 0) then
  begin
    if Dm.LocalQueElec[0].QueueSize < Dm.LocalQueElecCapacity then
      Dm.LocalQueElec[0].PushItem(Data)
    else
      SendLogEvent(etError, 'Electric Queue size limit exceeded', '');
  end;
end;

procedure TThReadElec.SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
var
  LogEvent: TLogEvent;
begin
  if Assigned(FLogProc) then
  begin
    LogEvent.EventType := EventType;
    LogEvent.Message := Msg;
    LogEvent.Data := Data;
    LogEvent.Timestamp := Now;
    Synchronize(procedure
    begin
      FLogProc(LogEvent);
    end);
  end;
end;

procedure TThReadElec.Execute;
const
  RECOVER_MS = 100; // 네트워크 에러 시 빠른 polling
  NETWORK_CHECK_INTERVAL = 1800000; // 네트워크 복구 확인 주기 (30분)
var
  i, SleepDuration: Integer;
  StartTime, EndTime, NextRunTime, CycleTimestamp: TDateTime;
  Stopwatch: TStopwatch;
begin
  INTERVAL_MS := 300000; // 5분
  SendLogEvent(etInfo, 'Electric Thread Start : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), '');

  while not Terminated do
  begin
    if FPaused then
    begin
      FPauseEvent.WaitFor(INFINITE);
      if Terminated then Break;
    end;

    try
      StartTime := Now;
      CycleTimestamp := GetMinuteTimestamp;
      NextRunTime := Now + (INTERVAL_MS / MSecsPerDay);
      Stopwatch := TStopwatch.StartNew;
      SendLogEvent(etData, '>', '');
      SendLogEvent(etInfo, 'Electric Data Read Start: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', StartTime), '');

      // 네트워크 복구 확인
      if (FLastNetworkCheck = 0) or (Now - FLastNetworkCheck >= NETWORK_CHECK_INTERVAL / MSecsPerDay) then
      begin
        for i := 0 to High(Dm.Sensors) do
        begin
          if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then Exit;
          if Dm.Sensors[i].NetError then
          begin
            if CheckNetworkRecovery(Dm.Sensors[i]) then
            begin
              Dm.Sensors[i].NetError := False;
              SendLogEvent(etInfo, Dm.Sensors[i].TAG_NAME + ' (' + Dm.Sensors[i].IP_ADDR + ') : Network Recovered', '');
            end;
          end;
        end;
        FLastNetworkCheck := Now;
      end;

      // 센서 데이터 읽기
      for i := 0 to High(Dm.Sensors) do
      begin
        if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then Exit;
        if Dm.Sensors[i].TAG_GROUP <> 1 then Continue;

        ProcessSensor(Dm.Sensors[i], CycleTimestamp);
      end;

      MainF.RefreshData;

      Stopwatch.Stop;
      EndTime := Now;
      SendLogEvent(etInfo, 'Electric Thread Finish Time: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', EndTime),
        'Tag Read Duration: ' + FormatFloat('0.00', Stopwatch.Elapsed.TotalSeconds) + ' Sec');
      SendLogEvent(etData, '<', '');

    except
      on E: Exception do
      begin
        Dm.TcpErr := True;
        Synchronize(PnNetErr);
        Inc(Dm.TcpErr_Cnt);
        SendLogEvent(etError, 'Electric Data Collection Error: ' + E.Message, '');
      end;
    end;

    // 네트워크 에러 시 빠른 polling, 정상 시 정규 주기
    if Dm.TcpErr_Cnt > 0 then
    begin
      Synchronize(procedure
      begin
        MainF.Timer1.Enabled := True;
      end);
      SleepDuration := RECOVER_MS;
    end
    else
      SleepDuration := Round((NextRunTime - Now) * MSecsPerDay);

    FStopEvent.ResetEvent;
    if SleepDuration > 0 then
    begin
      if FStopEvent.WaitFor(SleepDuration) = wrSignaled then
        Break;
    end
    else
      Continue;
  end;

  // Cleanup
  SendLogEvent(etInfo, 'Electric Thread Stop : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), '');
  Synchronize(procedure
  begin
    if Dm.TcpErr_Cnt > 0 then
      MainF.Timer1.Enabled := True;
  end);
end;

end.
