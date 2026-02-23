unit Th_ReadElec003;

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
    FLogProc: TLogProc;

    procedure SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
    procedure PnNetErr;
    procedure PnDataErr;
    procedure PushToQueue(Data: TTPElec);
    function WordsToFloat(HighWord, LowWord: Word): Single;
    function GetMinuteTimestamp: TDateTime;
    function ReadHoldingRegistersWithRetry(Client: TIdModBusClient; StartReg, Count: Integer; var Data: array of Word): Boolean;
    function ReadInputRegistersWithRetry(Client: TIdModBusClient; StartReg, Count: Integer; var Data: array of Word): Boolean;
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

uses DtMdl, YJ_003u;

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

function TThReadElec.ReadInputRegistersWithRetry(Client: TIdModBusClient; StartReg, Count: Integer; var Data: array of Word): Boolean;
const
  MAX_RETRIES = 3;
  RETRY_DELAY_MS = 100;
var
  RetryCount: Integer;
  ErrMsg: string;
begin
  RetryCount := 0;
  Result := False;

  while (RetryCount < MAX_RETRIES) and (not Terminated) do
  begin
    try
      if Client.ReadInputRegisters(StartReg, Count, Data) then
      begin
        Result := True;
        Break;
      end
      else
      begin
        ErrMsg := Client.GetLastErrorMessage;
        SendLogEvent(etError, 'ReadInputRegisters Failed', ErrMsg);
        Inc(RetryCount);
        // Terminated 체크 후 Sleep
        if not Terminated then
          Sleep(RETRY_DELAY_MS)
        else
          Break;
      end;
    except
      on E: Exception do
      begin
        SendLogEvent(etError, 'ReadInputRegisters Exception', E.Message);
        Inc(RetryCount);
        if not Terminated then
          Sleep(RETRY_DELAY_MS)
        else
          Break;
      end;
    end;
  end;

  if not Result and (not Terminated) then
    SendLogEvent(etError, 'ReadInputRegisters Failed After Retries', 'StartReg=' + IntToStr(StartReg));
end;

constructor TThReadElec.Create(LogProc: TLogProc);
begin
  inherited Create(True);
//  FreeOnTerminate := False;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FPauseEvent := TEvent.Create(nil, True, True, '');
  FPaused := False;
  FLogProc := LogProc;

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
label
  SensorReadFail;

const
  DELAY_MS = 30;

var
  Data1: array[0..69] of Word;
  Data2: array[0..15] of Word;
  Data3: array[0..9] of Word;
  i, SleepDuration: Integer;
  StartTime, EndTime, NextRunTime, CycleTimestamp: TDateTime;
  Stopwatch: TStopwatch;
  SensorData: TTPElec;
  SElec: TIdModBusClient;
  WkTtl: string;
begin
  NextRunTime := Now;
  SendLogEvent(etInfo, 'Electric Thread Start', '');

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

      for i := 0 to High(Dm.Sensors) do
      begin
        if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then Exit;
        if Dm.Sensors[i].TAG_GROUP <> 1 then Continue;

        WkTtl := Dm.Sensors[i].TAG_NAME + ' (' + Dm.Sensors[i].IP_ADDR + ')';
        SElec := TIdModBusClient.Create(nil);
        try
          SElec.Host := Dm.Sensors[i].IP_ADDR;
          SElec.Port := Dm.Sensors[i].TAG_PORT;
          SElec.UnitID := Dm.Sensors[i].TAG_ID;
          SElec.ConnectTimeout := 5000;

          try
            SElec.Connect;
            SendLogEvent(etInfo, WkTtl + ' Connect Ok!', '');
            Dm.TcpErr := False;
            Synchronize(PnNetErr);
          except
            on E: Exception do
            begin
              SendLogEvent(etError, WkTtl + ' Connect Failed: ' + E.Message, '');
              Dm.TcpErr := True;
              Synchronize(PnNetErr);
              Inc(Dm.TcpErr_Cnt);
              Continue;
            end;
          end;

          FillChar(SensorData, SizeOf(SensorData), 0);
          SensorData.TblName := Dm.Sensors[i].TBL_NAME;
          SensorData.Rec := CycleTimestamp;

          if not ReadInputRegistersWithRetry(SElec, $0000, 70, Data1) then
            goto SensorReadFail;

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

          if not ReadInputRegistersWithRetry(SElec, $007C, 16, Data2) then
            goto SensorReadFail;

          SensorData.ThdV1 := WordsToFloat(Data2[0], Data2[1]);
          SensorData.ThdV2 := WordsToFloat(Data2[2], Data2[3]);
          SensorData.ThdV3 := WordsToFloat(Data2[4], Data2[5]);
          SensorData.ThdI1 := WordsToFloat(Data2[6], Data2[7]);
          SensorData.ThdI2 := WordsToFloat(Data2[8], Data2[9]);
          SensorData.ThdI3 := WordsToFloat(Data2[10], Data2[11]);
          SensorData.ThdVAvg := WordsToFloat(Data2[12], Data2[13]);
          SensorData.ThdIAvg := WordsToFloat(Data2[14], Data2[15]);

          if not ReadInputRegistersWithRetry(SElec, $0504, 10, Data3) then
            goto SensorReadFail;

          SensorData.TotActEng := WordsToFloat(Data3[0], Data3[1]);
          SensorData.TotRecEng := WordsToFloat(Data3[6], Data3[7]);
          SensorData.TotAppEng := WordsToFloat(Data3[8], Data3[9]);

          PushToQueue(SensorData);
          SendLogEvent(etData, WkTtl + ' : Data Read Success', '');
          Dm.DataErr := False;
          Synchronize(PnDataErr);
          Dm.TcpErr_Cnt := 0;
          Dm.Sensors[i].ERRCNT := 0;

          Sleep(DELAY_MS);
          Continue;

          SensorReadFail:
            Dm.DataErr := True;
            Synchronize(PnDataErr);
            SendLogEvent(etError, WkTtl + ' : Data Read Failed!!', '');
            Dm.Sensors[i].ERRCNT := Dm.Sensors[i].ERRCNT + 1;

            if Dm.Sensors[i].ERRCNT >= 3 then
            begin
              SendLogEvent(etError, WkTtl + ' : Skipped due to repeated errors', '');
              Dm.Sensors[i].ERRCNT := 0;
            end;
        finally
          if SElec.Connected then
            SElec.Disconnect;
          SElec.Free;
        end;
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
    end;
  end;

  SendLogEvent(etInfo, 'Electric Thread Stop', '');
end;

end.
