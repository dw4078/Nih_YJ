unit Th_ReadTemp004;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdGlobal,
  System.Diagnostics, System.Generics.Collections, SyncObjs, CommonTypes;

type
  TThReadTemp = class(TThread)
  private
    FStopEvent: TEvent;
    FPauseEvent: TEvent;
    FPaused: Boolean;
    FLogProc: TLogProc;
    FLastNetworkCheck: TDateTime;

    procedure SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
    procedure PnNetErr;
    procedure PnDataErr;
    procedure PushToQueue(Data: TTPTemp);
    function WordsToFloat(HighWord, LowWord: Word): Single;
    function WordToFloat(Value: Word): Single;
    function GetMinuteTimestamp: TDateTime;
    function ModbusCRC16(const Data: TIdBytes): Word;
    function BuildModbusRequest(SlaveID: Byte; StartAddr, Quantity: Word): TIdBytes;
    function ReadRegistersWithRetry(Client: TIdTCPClient; SlaveID: Byte; StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
    function MapSensorData(const Data: array of Word; const TblName: string; const RecTime: TDateTime; GroupIdx, Uid: Integer): TTPTemp;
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

{ TThReadTemp }

function TThReadTemp.WordsToFloat(HighWord, LowWord: Word): Single;
var
  Combined: Cardinal;
  ResultFloat: Single absolute Combined;
begin
  Combined := (HighWord shl 16) or LowWord;
  Result := ResultFloat;
end;

function TThReadTemp.WordToFloat(Value: Word): Single;
begin
  Result := Value;
end;

function TThReadTemp.GetMinuteTimestamp: TDateTime;
begin
  Result := StrToDateTime(FormatDateTime('yyyy-mm-dd hh:nn', Now));
end;

function TThReadTemp.ModbusCRC16(const Data: TIdBytes): Word;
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

function TThReadTemp.BuildModbusRequest(SlaveID: Byte; StartAddr, Quantity: Word): TIdBytes;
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

function TThReadTemp.ReadRegistersWithRetry(Client: TIdTCPClient; SlaveID: Byte; StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
const
  MAX_RETRIES = 2;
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

      Client.IOHandler.ReadBytes(Response, 3, False);
      ByteCount := Response[2];

      Client.IOHandler.ReadBytes(Response, ByteCount + 2, True);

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

function TThReadTemp.MapSensorData(const Data: array of Word; const TblName: string;
    const RecTime: TDateTime; GroupIdx, Uid: Integer): TTPTemp;
var
  SensorData: TTPTemp;
begin
  FillChar(SensorData, SizeOf(SensorData), 0);
  SensorData.TblName := TblName;
  SensorData.Rec := RecTime;

  case Uid of
    1: // TEMP1, TEMP3, TEMP5, TEMP7, TEMP9
      case GroupIdx of
        2: SensorData.TEMP1 := WordToFloat(Data[0]);
        3: SensorData.TEMP3 := WordToFloat(Data[0]);
        4: SensorData.TEMP5 := WordToFloat(Data[0]);
        5: SensorData.TEMP7 := WordToFloat(Data[0]);
        6: SensorData.TEMP9 := WordToFloat(Data[0]);
      end;
    2: // TEMP2, TEMP4, TEMP6, TEMP8, TEMP10
      case GroupIdx of
        2: SensorData.TEMP2 := WordToFloat(Data[0]);
        3: SensorData.TEMP4 := WordToFloat(Data[0]);
        4: SensorData.TEMP6 := WordToFloat(Data[0]);
        5: SensorData.TEMP8 := WordToFloat(Data[0]);
        6: SensorData.TEMP10 := WordToFloat(Data[0]);
      end;
  end;

  Result := SensorData;
end;

function TThReadTemp.CheckNetworkRecovery(Sensor: TSensorInfo): Boolean;
var
  STemp: TIdTCPClient;
  WkTtl: string;
begin
  Result := False;
  WkTtl := Sensor.TAG_NAME + ' (' + Sensor.IP_ADDR + ')';
  STemp := TIdTCPClient.Create(nil);
  try
    STemp.Host := Sensor.IP_ADDR;
    STemp.Port := Sensor.TAG_PORT;
    STemp.ConnectTimeout := 5000;

    try
      STemp.Connect;
      SendLogEvent(etInfo, WkTtl + ' Network Recovery Check: Connected', '');
      Result := True;
    except
      on E: Exception do
      begin
        SendLogEvent(etError, WkTtl + ' Network Recovery Check Failed: ' + E.Message, '');
      end;
    end;
  finally
    if STemp.Connected then
      STemp.Disconnect;
    STemp.Free;
  end;
end;

function TThReadTemp.ProcessSensor(Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
const
  DELAY_MS = 30;
  MAX_TOTAL_RETRIES = 3;
var
  STemp: TIdTCPClient;
  WkTtl: string;
  Data: array[0..0] of Word;
  SensorData: TTPTemp;
  Success: Boolean;
  TotalRetryCount: Integer;
begin
  Result := False;
  WkTtl := Sensor.TAG_NAME + ' (' + Sensor.IP_ADDR + ')';

  if Sensor.NetError then
  begin
    SendLogEvent(etInfo, WkTtl + ' : Skipped due to network error', '');
    Exit;
  end;

  STemp := TIdTCPClient.Create(nil);
  try
    STemp.Host := Sensor.IP_ADDR;
    STemp.Port := Sensor.TAG_PORT;
    STemp.ConnectTimeout := 5000;
    STemp.ReadTimeout := 3000;

    try
      STemp.Connect;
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

    TotalRetryCount := 0;
    while (TotalRetryCount < MAX_TOTAL_RETRIES) and (not Terminated) do
    begin
      Success := ReadRegistersWithRetry(STemp, Sensor.TAG_ID, 0, 1, Data, WkTtl);

      if Success then
      begin
        SensorData := MapSensorData(Data, Sensor.TBL_NAME, CycleTimestamp, Sensor.TAG_GROUP, Sensor.TAG_ID);
        PushToQueue(SensorData);
        SendLogEvent(etData, WkTtl + ' : Temperature Read Success', '');
        Dm.DataErr := False;
        Synchronize(PnDataErr);
        Dm.TcpErr_Cnt := 0;
        Sensor.ERRCNT := 0;
        Result := True;
        Break;
      end
      else
      begin
        Inc(TotalRetryCount);
        SendLogEvent(etError, WkTtl + ' : Data Read Failed (Attempt ' + IntToStr(TotalRetryCount) + ')', '');
        if TotalRetryCount < MAX_TOTAL_RETRIES then
          Sleep(DELAY_MS);
      end;
    end;

    if not Result then
    begin
      Dm.DataErr := True;
      Synchronize(PnDataErr);
      SendLogEvent(etError, WkTtl + ' : Temperature Read Failed After Total Retries', '');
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
    if STemp.Connected then
      STemp.Disconnect;
    STemp.Free;
  end;
end;

constructor TThReadTemp.Create(LogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FStopEvent := TEvent.Create(nil, True, False, '');
  FPauseEvent := TEvent.Create(nil, True, True, '');
  FPaused := False;
  FLogProc := LogProc;
  FLastNetworkCheck := 0;
  INTERVAL_MS := 300000; // 5Ка
end;

destructor TThReadTemp.Destroy;
begin
  FPauseEvent.Free;
  FStopEvent.Free;
  inherited Destroy;
end;

procedure TThReadTemp.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TThReadTemp.Pause;
begin
  if not FPaused then
  begin
    FPaused := True;
    FPauseEvent.ResetEvent;
    SendLogEvent(etInfo, 'Temperature Thread Paused', '');
  end;
end;

procedure TThReadTemp.Resume;
begin
  if FPaused then
  begin
    FPaused := False;
    FPauseEvent.SetEvent;
    SendLogEvent(etInfo, 'Temperature Thread Resumed', '');
  end;
end;

procedure TThReadTemp.PnNetErr;
begin
  if Dm.TcpErr then
    MainF.PnNetErr(True)
  else
    MainF.PnNetErr(False);
end;

procedure TThReadTemp.PnDataErr;
begin
  if Dm.DataErr then
    MainF.PnDataErr(True)
  else
    MainF.PnDataErr(False);
end;

procedure TThReadTemp.PushToQueue(Data: TTPTemp);
begin
  if Assigned(Dm) and (Length(Dm.LocalQueTemp) > 0) then
  begin
    if Dm.LocalQueTemp[0].QueueSize < Dm.LocalQueTempCapacity then
      Dm.LocalQueTemp[0].PushItem(Data)
    else
      SendLogEvent(etError, 'Temperature Queue size limit exceeded', '');
  end;
end;

procedure TThReadTemp.SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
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

procedure TThReadTemp.Execute;
const
  RECOVER_MS = 100;
  NETWORK_CHECK_INTERVAL = 1800000; // 30Ка
var
  i, GroupIdx, SleepDuration: Integer;
  StartTime, EndTime, NextRunTime, CycleTimestamp: TDateTime;
  Stopwatch: TStopwatch;
begin
  INTERVAL_MS := 300000; // 5Ка
  SendLogEvent(etInfo, 'Temperature Thread Start : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), '');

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
      SendLogEvent(etInfo, 'Temperature Data Read Start: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', StartTime), '');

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

      for GroupIdx := 2 to 6 do
      begin
        for i := 0 to High(Dm.Sensors) do
        begin
          if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then Exit;
          if (Dm.Sensors[i].TAG_GROUP <> GroupIdx) or (Dm.Sensors[i].TAG_TYPE <> 7) then Continue;

          ProcessSensor(Dm.Sensors[i], CycleTimestamp);
        end;
      end;

      MainF.RefreshData;

      Stopwatch.Stop;
      EndTime := Now;
      SendLogEvent(etInfo, 'Temperature Thread Finish Time: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', EndTime),
        'Tag Read Duration: ' + FormatFloat('0.00', Stopwatch.Elapsed.TotalSeconds) + ' Sec');
      SendLogEvent(etData, '<', '');

    except
      on E: Exception do
      begin
        Dm.TcpErr := True;
        Synchronize(PnNetErr);
        Inc(Dm.TcpErr_Cnt);
        SendLogEvent(etError, 'Temperature Data Collection Error: ' + E.Message, '');
      end;
    end;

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

  SendLogEvent(etInfo, 'Temperature Thread Stop : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), '');
  Synchronize(procedure
  begin
    if Assigned(MainF) then
    begin
      MainF.BtnStart.Enabled := True;
      MainF.BtnPause.Enabled := False;
      MainF.BtnResume.Enabled := False;
      MainF.BtnStop.Enabled := False;
    end;
  end);
end;

end.
