unit Th_ReadFlow004;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdModBusClient,
  System.Diagnostics, System.Generics.Collections, SyncObjs, CommonTypes;

type
  TThReadFlow = class(TThread)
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
    procedure PushToQueue(Data: TTPFlow);
    function WordsToFloat(HighWord, LowWord: Word): Single;
    function WordToFloat(Value: Word): Single;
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

uses DtMdl, YJ_004u;

{ TThReadFlow }

function TThReadFlow.WordsToFloat(HighWord, LowWord: Word): Single;
var
  Combined: Cardinal;
  ResultFloat: Single absolute Combined;
begin
  Combined := (HighWord shl 16) or LowWord;
  Result := ResultFloat;
end;

function TThReadFlow.WordToFloat(Value: Word): Single;
begin
  Result := Value;
end;

function TThReadFlow.GetMinuteTimestamp: TDateTime;
begin
  Result := StrToDateTime(FormatDateTime('yyyy-mm-dd hh:nn', Now));
end;

function TThReadFlow.GetModBusClient(const IP: string; Port: Integer): TIdModBusClient;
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

function TThReadFlow.ReadHoldingRegistersWithRetry(Client: TIdModBusClient; StartReg, Count: Integer; var Data: array of Word): Boolean;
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

function TThReadFlow.ReadInputRegistersWithRetry(Client: TIdModBusClient; StartReg, Count: Integer; var Data: array of Word): Boolean;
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
        if RetryCount < MAX_RETRIES then
        begin
          SendLogEvent(etInfo, 'Retrying ReadInputRegisters', 'Attempt ' + IntToStr(RetryCount + 1));
          Sleep(RETRY_DELAY_MS);
        end;
      end;
    except
      on E: Exception do
      begin
        SendLogEvent(etError, 'ReadInputRegisters Exception', E.Message);

        Inc(RetryCount);
        if RetryCount < MAX_RETRIES then
        begin
          SendLogEvent(etInfo, 'Retrying ReadInputRegisters', 'Attempt ' + IntToStr(RetryCount + 1));
          Sleep(RETRY_DELAY_MS);
        end;
      end;
    end;
  end;

  if not Result then
    SendLogEvent(etError, 'ReadInputRegisters Failed After Retries', 'StartReg=' + IntToStr(StartReg));
end;

constructor TThReadFlow.Create(LogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FPauseEvent := TEvent.Create(nil, True, True, '');
  FPaused := False;
  FModBusClients := TDictionary<string, TIdModBusClient>.Create;
  FLogProc := LogProc;

  INTERVAL_MS := 300000; // 5분
end;

destructor TThReadFlow.Destroy;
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

procedure TThReadFlow.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TThReadFlow.Pause;
begin
  if not FPaused then
  begin
    FPaused := True;
    FPauseEvent.ResetEvent;
    SendLogEvent(etInfo, 'Flow, EC/PH Thread Paused', '');
  end;
end;

procedure TThReadFlow.Resume;
begin
  if FPaused then
  begin
    FPaused := False;
    FPauseEvent.SetEvent;
    SendLogEvent(etInfo, 'Flow, EC/PH Thread Resumed', '');
  end;
end;

procedure TThReadFlow.PnNetErr;
begin
  if Dm.TcpErr then
    MainF.PnNetErr(True)
  else
    MainF.PnNetErr(False);
end;

procedure TThReadFlow.PnDataErr;
begin
  if Dm.DataErr then
    MainF.PnDataErr(True)
  else
    MainF.PnDataErr(False);
end;

procedure TThReadFlow.PushToQueue(Data: TTPFlow);
begin
  if Assigned(Dm) and (Length(Dm.LocalQueFlow) > 0) then
  begin
    if Dm.LocalQueFlow[0].QueueSize < Dm.LocalQueFlowCapacity then
      Dm.LocalQueFlow[0].PushItem(Data)
    else
      SendLogEvent(etError, 'Flow, EC/PH Queue size limit exceeded', '');
  end;
end;

procedure TThReadFlow.SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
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

procedure TThReadFlow.Execute;
const
  MAX_RETRIES = 3;
  DELAY_MS = 30;
  FLOW_READ_REG = 34; // 0x22 (유량계 데이터 시작 주소)
var
  FlowData: array[0..1] of Word; // 2 워드 (32비트)
  EcPhData: array[0..3] of Word; // 2 워드 (EC 1 워드, PH 1 워드)
  WkTtl: string;
  i, Uid, SleepDuration: Integer;
  StartTime, EndTime, NextRunTime, CycleTimestamp: TDateTime;
  Stopwatch: TStopwatch;
  SensorData: TTPFlow;
  SFlow: TIdModBusClient;
  GroupIdx: Integer;
begin
  NextRunTime := Now;
  SendLogEvent(etInfo, 'Flow, EC/PH Thread Start', '');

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
      SendLogEvent(etInfo, 'Flow EC/PH Data Read Start: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', StartTime), '');

      FillChar(SensorData, SizeOf(SensorData), 0);
      SensorData.Rec := CycleTimestamp;

      for GroupIdx := 2 to 7 do
      begin
        for i := 0 to Length(Dm.Sensors) - 1 do
        begin
          if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then
            Exit;

          if Dm.Sensors[i].TAG_GROUP <> GroupIdx then
            Continue;

          WkTtl := Dm.Sensors[i].TAG_NAME + ' (' + Dm.Sensors[i].IP_ADDR + ')';
          Uid := Dm.Sensors[i].TAG_ID;

          SFlow := GetModBusClient(Dm.Sensors[i].IP_ADDR, Dm.Sensors[i].TAG_PORT);
          SFlow.UnitID := Uid;

          if not SFlow.Connected then
          begin
            try
              SFlow.Connect;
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

          if Dm.Sensors[i].TAG_TYPE = 4 then    // Flow
          begin
            FillChar(FlowData, SizeOf(FlowData), 0);
            SensorData.TblName := Dm.Sensors[i].TBL_NAME;
            if ReadHoldingRegistersWithRetry(SFlow, $22, 2, FlowData) then
            begin
              case Uid of
                3: // FLOW1, FLOW3, FLOW5, FLOW7, FLOW9
                  case GroupIdx of
                    2: SensorData.FLOW1 := WordsToFloat(FlowData[0], FlowData[1]);
                    3: SensorData.FLOW2 := WordsToFloat(FlowData[0], FlowData[1]);
                    4: SensorData.FLOW3 := WordsToFloat(FlowData[0], FlowData[1]);
                    5: SensorData.FLOW4 := WordsToFloat(FlowData[0], FlowData[1]);
                    6: SensorData.FLOW5 := WordsToFloat(FlowData[0], FlowData[1]);
                  end;
              end;
              SendLogEvent(etData, WkTtl + ' : Flow Read Success', '');
            end
            else
            begin
              Dm.DataErr := True;
              Synchronize(PnDataErr);
              SendLogEvent(etError, WkTtl + ' : Flow Read Failed!!', '');
              Dm.Sensors[i].ERRCNT := Dm.Sensors[i].ERRCNT + 1;
              Continue;
            end;
          end;

          if Dm.Sensors[i].TAG_TYPE = 11 then    // Flow
          begin
            FillChar(EcPhData, SizeOf(EcPhData), 0);
            SensorData.TblName := Dm.Sensors[i].TBL_NAME;
            if ReadInputRegistersWithRetry(SFlow, 1, 2, EcPhData) then
            begin
              case Uid of
                3: // EC, PH
                  case GroupIdx of
                    7: begin
                         SensorData.EC := WordsToFloat(EcPhData[0], EcPhData[1]);
                         SensorData.PH := WordsToFloat(EcPhData[2], EcPhData[3]);
                       end;
                  end;
              end;
              SendLogEvent(etData, WkTtl + ' : EC/PH Read Success', '');
            end
            else
            begin
              Dm.DataErr := True;
              Synchronize(PnDataErr);
              SendLogEvent(etError, WkTtl + ' : EC/PH Read Failed!!', '');
              Dm.Sensors[i].ERRCNT := Dm.Sensors[i].ERRCNT + 1;
              Continue;
            end;
          end;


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

        if (GroupIdx <= 7) or (SensorData.EC <> 0) or (SensorData.PH <> 0) then
        begin
          PushToQueue(SensorData);
        end;
      end;

      MainF.RefreshData;

      Stopwatch.Stop;
      EndTime := Now;
      SendLogEvent(etInfo, 'Flow EC/PH Finish Time: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', EndTime),
        'Tag Read Duration: ' + FormatFloat('0.00', Stopwatch.Elapsed.TotalSeconds) + ' Sec');
      SendLogEvent(etData, '<', '');

    except
      on E: Exception do
      begin
        Dm.TcpErr := True;
        Synchronize(PnNetErr);
        Inc(Dm.TcpErr_Cnt);
        SendLogEvent(etError, 'Flow EC/PH Data Collection Error: ' + E.Message, '');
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

  SendLogEvent(etInfo, 'Flow EC/PH Thread Stop', '');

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
