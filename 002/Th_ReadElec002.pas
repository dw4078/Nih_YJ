unit Th_ReadElec002;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdModBusClient,
  System.Diagnostics, System.Generics.Collections, SyncObjs, CommonTypes;

type
  TThReadElec = class(TThread)
  private
    FStopEvent: TEvent;
    FPauseEvent: TEvent;
    FPaused: Boolean;
    FModBusClients: TDictionary<string, TIdModBusClient>;
    FLogProc: TLogProc;

    function GetModBusClient(const IP: string; Port: Integer): TIdModBusClient;
    procedure SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
    procedure PnNetErr;
    procedure PnDataErr;
    procedure PushToQueue(Data: TTPElec);
    function WordsToFloat(HighWord, LowWord: Word): Single;
    function GetMinuteTimestamp: TDateTime;
    function ReadHoldingRegistersWithRetry(Client: TIdModBusClient; StartReg, Count: Integer; var Data: array of Word): Boolean;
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

uses DtMdl, YJ_002u;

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

function TThReadElec.GetModBusClient(const IP: string; Port: Integer): TIdModBusClient;
var
  Key: string;
begin
  Key := IP + ':' + IntToStr(Port);
  if not FModBusClients.TryGetValue(Key, Result) then
  begin
    Result := TIdModBusClient.Create(nil);
    Result.Host := IP;
    Result.Port := Port;
    Result.ConnectTimeout := 5000;
    FModBusClients.Add(Key, Result);
  end;
end;

function TThReadElec.ReadHoldingRegistersWithRetry(Client: TIdModBusClient; StartReg, Count: Integer; var Data: array of Word): Boolean;
const
  MAX_RETRIES = 3;
  RETRY_DELAY_MS = 100;
var
  RetryCount: Integer;
  ErrMsg: string;
begin
  RetryCount := 0;
  Result := False;

  while RetryCount < MAX_RETRIES do
  begin
    try
      if Client.ReadHoldingRegisters(StartReg, Count, Data) then
      begin
        Result := True;
        Break;
      end
      else
      begin
        ErrMsg := Client.GetLastErrorMessage;
        SendLogEvent(etError, 'ReadHoldingRegisters Failed', ErrMsg);

        Inc(RetryCount);
        if RetryCount < MAX_RETRIES then
        begin
          SendLogEvent(etInfo, 'Retrying ReadHoldingRegisters', 'Attempt ' + IntToStr(RetryCount + 1));
          Sleep(RETRY_DELAY_MS);
        end;
      end;
    except
      on E: Exception do
      begin
        SendLogEvent(etError, 'ReadHoldingRegisters Exception', E.Message);

        Inc(RetryCount);
        if RetryCount < MAX_RETRIES then
        begin
          SendLogEvent(etInfo, 'Retrying ReadHoldingRegisters', 'Attempt ' + IntToStr(RetryCount + 1));
          Sleep(RETRY_DELAY_MS);
        end;
      end;
    end;
  end;

  if not Result then
    SendLogEvent(etError, 'ReadHoldingRegisters Failed After Retries', 'StartReg=' + IntToStr(StartReg));
end;

constructor TThReadElec.Create(LogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FPauseEvent := TEvent.Create(nil, True, True, '');
  FPaused := False;
  FModBusClients := TDictionary<string, TIdModBusClient>.Create;
  FLogProc := LogProc;

  INTERVAL_MS := 300000; // 5Ка
end;

destructor TThReadElec.Destroy;
var
  Pair: TPair<string, TIdModBusClient>;
begin
  for Pair in FModBusClients do
  begin
    if Pair.Value.Connected then
      Pair.Value.Disconnect;
    Pair.Value.Free;
  end;
  FModBusClients.Free;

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
    SendLogEvent(etInfo, 'Elec Thread Paused', '');
  end;
end;

procedure TThReadElec.Resume;
begin
  if FPaused then
  begin
    FPaused := False;
    FPauseEvent.SetEvent;
    SendLogEvent(etInfo, 'Elec Thread Resumed', '');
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
      SendLogEvent(etError, 'Elec Queue size limit exceeded', '');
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
  MAX_RETRIES = 3;
  DELAY_MS = 30;
var
  Data: array[0..35] of Word;
  WkTtl: string;
  i, SleepDuration: Integer;
  StartTime, EndTime, NextRunTime, CycleTimestamp: TDateTime;
  Stopwatch: TStopwatch;
  SensorData: TTPElec;
  SElec: TIdModBusClient;
begin
  NextRunTime := Now;
  SendLogEvent(etInfo, 'Elec Thread Start', '');

  while not Terminated do
  begin
    if FPaused then
    begin
      FPauseEvent.WaitFor(INFINITE);
      if Terminated then
        Break;
    end;

    try
      StartTime := Now;
      CycleTimestamp := GetMinuteTimestamp;
      NextRunTime := Now + (INTERVAL_MS / MSecsPerDay);
      Stopwatch := TStopwatch.StartNew;
      SendLogEvent(etData, '>', '');
      SendLogEvent(etInfo, 'Elec Data Read Start: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', StartTime), '');

      FillChar(SensorData, SizeOf(SensorData), 0);
      SensorData.TblName := 't0187001';
      SensorData.Rec := CycleTimestamp;

      for i := 0 to Length(Dm.Sensors) - 1 do
      begin
        if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then
          Exit;

        if Dm.Sensors[i].TAG_GROUP <> 1 then
          Continue;

        WkTtl := Dm.Sensors[i].TAG_NAME + ' (' + Dm.Sensors[i].IP_ADDR + ')';

        SElec := GetModBusClient(Dm.Sensors[i].IP_ADDR, Dm.Sensors[i].TAG_PORT);
        SElec.UnitID := Dm.Sensors[i].TAG_ID;

        if not SElec.Connected then
        begin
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
              SendLogEvent(etError, WkTtl + ' Network Error #1', '');
              Continue;
            end;
          end;
        end;

        FillChar(Data, SizeOf(Data), 0);
        if ReadHoldingRegistersWithRetry(SElec, 0, 19, Data) then
        begin
          SensorData.V1n := WordsToFloat(Data[0], Data[1]);
          SensorData.V2n := WordsToFloat(Data[2], Data[3]);
          SensorData.V3n := WordsToFloat(Data[4], Data[5]);
          SensorData.I1 := WordsToFloat(Data[6], Data[7]);
          SensorData.I2 := WordsToFloat(Data[8], Data[9]);
          SensorData.I3 := WordsToFloat(Data[10], Data[11]);
          SensorData.Act1 := WordsToFloat(Data[12], Data[13]);
          SensorData.Act2 := WordsToFloat(Data[14], Data[15]);
          SensorData.Act3 := WordsToFloat(Data[16], Data[17]);
          SensorData.TotActEng := WordsToFloat(Data[18], Data[19]);
          SensorData.TotRecEng := WordsToFloat(Data[20], Data[21]);
          SensorData.TotAppEng := WordsToFloat(Data[22], Data[23]);
          SensorData.ThdV1 := WordsToFloat(Data[24], Data[25]);
          SensorData.ThdV2 := WordsToFloat(Data[26], Data[27]);
          SensorData.ThdV3 := WordsToFloat(Data[28], Data[29]);
          SensorData.ThdI1 := WordsToFloat(Data[30], Data[31]);
          SensorData.ThdI2 := WordsToFloat(Data[32], Data[33]);
          SensorData.ThdI3 := WordsToFloat(Data[34], Data[35]);
          SendLogEvent(etData, WkTtl + ' : Data Read Success', '');
        end
        else
        begin
          Dm.DataErr := True;
          Synchronize(PnDataErr);
          SendLogEvent(etError, WkTtl + ' : Data Read Failed!!', '');
          Dm.Sensors[i].ERRCNT := Dm.Sensors[i].ERRCNT + 1;
          Continue;
        end;

        PushToQueue(SensorData);

        Dm.TcpErr_Cnt := 0;
        Dm.Sensors[i].ERRCNT := 0;

        if Dm.Sensors[i].ERRCNT >= 3 then
        begin
          Dm.Sensors[i].ERRCNT := 0;
          SendLogEvent(etError, WkTtl + ' : Skipped due to repeated errors', '');
          Continue;
        end;

        Sleep(DELAY_MS);
      end;

      MainF.RefreshData;

      Stopwatch.Stop;
      EndTime := Now;
      SendLogEvent(etInfo, 'Elec Finish Time: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', EndTime),
        'Tag Read Duration: ' + FormatFloat('0.00', Stopwatch.Elapsed.TotalSeconds) + ' Sec');
      SendLogEvent(etData, '<', '');

    except
      on E: Exception do
      begin
        Dm.TcpErr := True;
        Synchronize(PnNetErr);
        Inc(Dm.TcpErr_Cnt);
        SendLogEvent(etError, 'Elec Data Collection Error: ' + E.Message, '');
        Break;
      end;
    end;

    if Dm.TcpErr_Cnt > 0 then
    begin
      Synchronize(procedure
      begin
        MainF.Timer1.Enabled := True;
      end);
      SleepDuration := Dm.TcpErr_Hold;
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

  SendLogEvent(etInfo, 'Elec Thread Stop', '');

  TThread.Queue(nil,
    procedure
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
