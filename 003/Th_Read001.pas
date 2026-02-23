unit Th_Read001;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdModBusClient,
  System.Diagnostics, System.Generics.Collections, SyncObjs, CommonTypes;

type
  TDataReadThreadElec = class(TThread)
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

  TDataReadThreadEtc = class(TThread)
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
    procedure PushToQueue(Data: TTPEtc);
    function WordsToFloat(HighWord, LowWord: Word): Single;
    function GetMinuteTimestamp: TDateTime;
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

{ TDataReadThreadElec }

function TDataReadThreadElec.WordsToFloat(HighWord, LowWord: Word): Single;
var
  Combined: Cardinal;
  ResultFloat: Single absolute Combined;
begin
  Combined := (HighWord shl 16) or LowWord;
  Result := ResultFloat;
end;

function TDataReadThreadElec.GetMinuteTimestamp: TDateTime;
begin
  Result := StrToDateTime(FormatDateTime('yyyy-mm-dd hh:nn', Now));
end;

function TDataReadThreadElec.GetModBusClient(const IP: string; Port: Integer): TIdModBusClient;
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

constructor TDataReadThreadElec.Create(LogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FPauseEvent := TEvent.Create(nil, True, True, '');
  FPaused := False;
  FModBusClients := TDictionary<string, TIdModBusClient>.Create;
  FLogProc := LogProc;

  INTERVAL_MS := 300000; // 5분
  Start;
end;

destructor TDataReadThreadElec.Destroy;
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

procedure TDataReadThreadElec.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TDataReadThreadElec.Pause;
begin
  if not FPaused then
  begin
    FPaused := True;
    FPauseEvent.ResetEvent;
    SendLogEvent(etInfo, 'Elec Thread Paused', '');
  end;
end;

procedure TDataReadThreadElec.Resume;
begin
  if FPaused then
  begin
    FPaused := False;
    FPauseEvent.SetEvent;
    SendLogEvent(etInfo, 'Elec Thread Resumed', '');
  end;
end;

procedure TDataReadThreadElec.PnNetErr;
begin
  if Dm.TcpErr then
    MainF.PnNetErr(True)
  else
    MainF.PnNetErr(False);
end;

procedure TDataReadThreadElec.PnDataErr;
begin
  if Dm.DataErr then
    MainF.PnDataErr(True)
  else
    MainF.PnDataErr(False);
end;

procedure TDataReadThreadElec.PushToQueue(Data: TTPElec);
begin
  if Assigned(Dm) and (Length(Dm.LocalQueElec) > 0) then
  begin
    if Dm.LocalQueElec[0].QueueSize < Dm.LocalQueElecCapacity then
      Dm.LocalQueElec[0].PushItem(Data)
    else
      SendLogEvent(etError, 'Elec Queue size limit exceeded', '');
  end;
end;

procedure TDataReadThreadElec.SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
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

procedure TDataReadThreadElec.Execute;
const
  MAX_RETRIES = 3;
  DELAY_MS = 30;
  FIRST_READ_REG = 0; // 0x0000 (V1n 시작)
  FIRST_READ_COUNT = 70; // 35 변수 * 2 워드
  THD_READ_REG = 124; // 0x007C (ThdV1 시작)
  THD_READ_COUNT = 16; // 8 변수 * 2 워드
  SECOND_READ_REG = 1280; // 0x0500 (TotActEng 시작)
  SECOND_READ_COUNT = 54; // 27 변수 * 2 워드
var
  FirstData: array[0..69] of Word;
  ThdData: array[0..15] of Word;
  SecondData: array[0..53] of Word;
  WkTtl, ErrMsg: string;
  i, RetryCount, Uid, SleepDuration: Integer;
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

      for i := 0 to Length(Dm.Sensors) - 1 do
      begin
        if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then
          Exit;

        if Dm.Sensors[i].TAG_TYPE <> 2 then // 전력 센서
          Continue;

        WkTtl := Dm.Sensors[i].TBL_NAME; // 예: t0102001
        Uid := Dm.Sensors[i].TAG_ID;

        if (Uid < 1) or (Uid > 3) then
          Continue;

        SElec := GetModBusClient(Dm.Sensors[i].IP_ADDR, Dm.Sensors[i].TAG_PORT);
        SElec.UnitID := Uid;

        if not SElec.Connected then
        begin
          try
            SElec.Connect;
            SendLogEvent(etInfo, Dm.Sensors[i].TAG_NAME + ' Connect Ok! (' + Dm.Sensors[i].IP_ADDR + ')', '');
            Dm.TcpErr := False;
            Synchronize(PnNetErr);
            Dm.TcpErr_Cnt := 0;
          except
            on E: Exception do
            begin
              SendLogEvent(etError, Dm.Sensors[i].TAG_NAME + ' Connect Failed: ' + E.Message, '');
              Dm.TcpErr := True;
              Synchronize(PnNetErr);
              Inc(Dm.TcpErr_Cnt);
              SendLogEvent(etError, Dm.Sensors[i].TAG_NAME + ' Network Error #1', '');
              Continue;
            end;
          end;
        end;

        FillChar(SensorData, SizeOf(SensorData), 0);
        SensorData.TblName := WkTtl;
        SensorData.Rec := CycleTimestamp;

        // 1차 읽기: V1n~INeut
        FillChar(FirstData, SizeOf(FirstData), 0);
        if SElec.ReadInputRegisters(FIRST_READ_REG, FIRST_READ_COUNT, FirstData) then
        begin
          SensorData.V1n := WordsToFloat(FirstData[0], FirstData[1]);
          SensorData.V2n := WordsToFloat(FirstData[2], FirstData[3]);
          SensorData.V3n := WordsToFloat(FirstData[4], FirstData[5]);
          SensorData.I1 := WordsToFloat(FirstData[6], FirstData[7]);
          SensorData.I2 := WordsToFloat(FirstData[8], FirstData[9]);
          SensorData.I3 := WordsToFloat(FirstData[10], FirstData[11]);
          SensorData.Act1 := WordsToFloat(FirstData[12], FirstData[13]);
          SensorData.Act2 := WordsToFloat(FirstData[14], FirstData[15]);
          SensorData.Act3 := WordsToFloat(FirstData[16], FirstData[17]);
          SensorData.Rec1 := WordsToFloat(FirstData[18], FirstData[19]);
          SensorData.Rec2 := WordsToFloat(FirstData[20], FirstData[21]);
          SensorData.Rec3 := WordsToFloat(FirstData[22], FirstData[23]);
          SensorData.App1 := WordsToFloat(FirstData[24], FirstData[25]);
          SensorData.App2 := WordsToFloat(FirstData[26], FirstData[27]);
          SensorData.App3 := WordsToFloat(FirstData[28], FirstData[29]);
          SensorData.pf1 := WordsToFloat(FirstData[30], FirstData[31]);
          SensorData.pf2 := WordsToFloat(FirstData[32], FirstData[33]);
          SensorData.pf3 := WordsToFloat(FirstData[34], FirstData[35]);
          SensorData.Ang1 := WordsToFloat(FirstData[36], FirstData[37]);
          SensorData.Ang2 := WordsToFloat(FirstData[38], FirstData[39]);
          SensorData.Ang3 := WordsToFloat(FirstData[40], FirstData[41]);
          SensorData.V12 := WordsToFloat(FirstData[42], FirstData[43]);
          SensorData.V23 := WordsToFloat(FirstData[44], FirstData[45]);
          SensorData.V31 := WordsToFloat(FirstData[46], FirstData[47]);
          SensorData.Freq := WordsToFloat(FirstData[48], FirstData[49]);
          SensorData.TotAct := WordsToFloat(FirstData[50], FirstData[51]);
          SensorData.TotRec := WordsToFloat(FirstData[52], FirstData[53]);
          SensorData.TotApp := WordsToFloat(FirstData[54], FirstData[55]);
          SensorData.TotPF := WordsToFloat(FirstData[56], FirstData[57]);
          SensorData.TotAng := WordsToFloat(FirstData[58], FirstData[59]);
          SensorData.SumI := WordsToFloat(FirstData[60], FirstData[61]);
          SensorData.AvgVLN := WordsToFloat(FirstData[62], FirstData[63]);
          SensorData.AvgVLL := WordsToFloat(FirstData[64], FirstData[65]);
          SensorData.AvgI := WordsToFloat(FirstData[66], FirstData[67]);
          SensorData.INeut := WordsToFloat(FirstData[68], FirstData[69]);
        end
        else
        begin
          Dm.DataErr := True;
          Synchronize(PnDataErr);
          ErrMsg := SElec.GetLastErrorMessage;
          SendLogEvent(etError, Dm.Sensors[i].TAG_NAME + ' : First Read Failed!! - ' + ErrMsg, '');
          Dm.Sensors[i].ERRCNT := Dm.Sensors[i].ERRCNT + 1;
          Continue;
        end;

        // 2차 읽기: ThdV1~ThdIAvg
        FillChar(ThdData, SizeOf(ThdData), 0);
        if SElec.ReadInputRegisters(THD_READ_REG, THD_READ_COUNT, ThdData) then
        begin
          SensorData.ThdV1 := WordsToFloat(ThdData[0], ThdData[1]);
          SensorData.ThdV2 := WordsToFloat(ThdData[2], ThdData[3]);
          SensorData.ThdV3 := WordsToFloat(ThdData[4], ThdData[5]);
          SensorData.ThdI1 := WordsToFloat(ThdData[6], ThdData[7]);
          SensorData.ThdI2 := WordsToFloat(ThdData[8], ThdData[9]);
          SensorData.ThdI3 := WordsToFloat(ThdData[10], ThdData[11]);
          SensorData.ThdVAvg := WordsToFloat(ThdData[12], ThdData[13]);
          SensorData.ThdIAvg := WordsToFloat(ThdData[14], ThdData[15]);
        end
        else
        begin
          Dm.DataErr := True;
          Synchronize(PnDataErr);
          ErrMsg := SElec.GetLastErrorMessage;
          SendLogEvent(etError, Dm.Sensors[i].TAG_NAME + ' : THD Read Failed!! - ' + ErrMsg, '');
          Dm.Sensors[i].ERRCNT := Dm.Sensors[i].ERRCNT + 1;
          Continue;
        end;

        // 3차 읽기: TotActEng~L3 total reactive energy
        FillChar(SecondData, SizeOf(SecondData), 0);
        if SElec.ReadInputRegisters(SECOND_READ_REG, SECOND_READ_COUNT, SecondData) then
        begin
          SensorData.TotActEng := WordsToFloat(SecondData[8], SecondData[9]);
          SensorData.TotRecEng := WordsToFloat(SecondData[14], SecondData[15]);
          SensorData.TotAppEng := WordsToFloat(SecondData[18], SecondData[19]);
        end
        else
        begin
          Dm.DataErr := True;
          Synchronize(PnDataErr);
          ErrMsg := SElec.GetLastErrorMessage;
          SendLogEvent(etError, Dm.Sensors[i].TAG_NAME + ' : Second Read Failed!! - ' + ErrMsg, '');
          Dm.Sensors[i].ERRCNT := Dm.Sensors[i].ERRCNT + 1;
          Continue;
        end;

        // 데이터 유효성 검사
        if (SensorData.TotActEng < Dm.Min3Pow) or (SensorData.TotActEng > Dm.Max3Pow) or
           (SensorData.TotRecEng < Dm.Min3Pow) or (SensorData.TotRecEng > Dm.Max3Pow) or
           (SensorData.TotAppEng < Dm.Min3Pow) or (SensorData.TotAppEng > Dm.Max3Pow) then
        begin
          SendLogEvent(etError, 'Data Error(' + WkTtl + ')',
            'TotActEng=' + CurrToStrF(SensorData.TotActEng, ffNumber, 0) +
            ', TotRecEng=' + CurrToStrF(SensorData.TotRecEng, ffNumber, 0) +
            ', TotAppEng=' + CurrToStrF(SensorData.TotAppEng, ffNumber, 0));
          Continue;
        end;

        Dm.TcpErr_Cnt := 0;
        Dm.Sensors[i].ERRCNT := 0;
        SendLogEvent(etData, Dm.Sensors[i].TAG_NAME + ' : Read Success', '');

        PushToQueue(SensorData);

        if Dm.Sensors[i].ERRCNT >= 3 then
        begin
          Dm.Sensors[i].ERRCNT := 0;
          SendLogEvent(etError, Dm.Sensors[i].TAG_NAME + ' : Skipped due to repeated errors', '');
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

    if Dm.TcpErr_Cnt = 0 then
      SleepDuration := Round((NextRunTime - Now) * MSecsPerDay)
    else
      SleepDuration := Dm.TcpErr_Hold;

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
      if Dm.TcpErr_Cnt > 0 then
        MainF.Timer1.Enabled := True;
    end);
end;

{ TDataReadThreadEtc }

function TDataReadThreadEtc.WordsToFloat(HighWord, LowWord: Word): Single;
var
  Combined: Cardinal;
  ResultFloat: Single absolute Combined;
begin
  Combined := (HighWord shl 16) or LowWord;
  Result := ResultFloat;
end;

function TDataReadThreadEtc.GetMinuteTimestamp: TDateTime;
begin
  Result := StrToDateTime(FormatDateTime('yyyy-mm-dd hh:nn', Now));
end;

function TDataReadThreadEtc.GetModBusClient(const IP: string; Port: Integer): TIdModBusClient;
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

constructor TDataReadThreadEtc.Create(LogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FPauseEvent := TEvent.Create(nil, True, True, '');
  FPaused := False;
  FModBusClients := TDictionary<string, TIdModBusClient>.Create;
  FLogProc := LogProc;

  INTERVAL_MS := 300000; // 5분
  Start;
end;

destructor TDataReadThreadEtc.Destroy;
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

procedure TDataReadThreadEtc.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TDataReadThreadEtc.Pause;
begin
  if not FPaused then
  begin
    FPaused := True;
    FPauseEvent.ResetEvent;
    SendLogEvent(etInfo, 'Etc Thread Paused', '');
  end;
end;

procedure TDataReadThreadEtc.Resume;
begin
  if FPaused then
  begin
    FPaused := False;
    FPauseEvent.SetEvent;
    SendLogEvent(etInfo, 'Etc Thread Resumed', '');
  end;
end;

procedure TDataReadThreadEtc.PnNetErr;
begin
  if Dm.TcpErr then
    MainF.PnNetErr(True)
  else
    MainF.PnNetErr(False);
end;

procedure TDataReadThreadEtc.PnDataErr;
begin
  if Dm.DataErr then
    MainF.PnDataErr(True)
  else
    MainF.PnDataErr(False);
end;

procedure TDataReadThreadEtc.PushToQueue(Data: TTPEtc);
begin
  if Assigned(Dm) and (Length(Dm.LocalQueEtc) > 0) then
  begin
    if Dm.LocalQueEtc[0].QueueSize < Dm.LocalQueEtcCapacity then
      Dm.LocalQueEtc[0].PushItem(Data)
    else
      SendLogEvent(etError, 'Etc Queue size limit exceeded', '');
  end;
end;

procedure TDataReadThreadEtc.SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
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

procedure TDataReadThreadEtc.Execute;
const
  MAX_RETRIES = 3;
  DELAY_MS = 30;
var
  TempData: array[0..1] of Word;
  FlowData: array[0..1] of Word;
  EcPhData: array[0..3] of Word;
  WkTtl, ErrMsg: string;
  i, RetryCount, Uid, SleepDuration: Integer;
  StartTime, EndTime, NextRunTime, CycleTimestamp: TDateTime;
  Stopwatch: TStopwatch;
  SensorData: TTPEtc;
  SElec: TIdModBusClient;
  GroupIdx: Integer;
begin
  NextRunTime := Now;
  SendLogEvent(etInfo, 'Etc Thread Start', '');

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
      SendLogEvent(etInfo, 'Etc Data Read Start: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', StartTime), '');

      FillChar(SensorData, SizeOf(SensorData), 0);
      SensorData.TblName := 't0188001';
      SensorData.Rec := CycleTimestamp;

      // 그룹별 처리 (TAG_GROUP 2~5: 온도/유량, TAG_GROUP 6: EC/PH)
      for GroupIdx := 2 to 6 do
      begin
        for i := 0 to Length(Dm.Sensors) - 1 do
        begin
          if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then
            Exit;

          if Dm.Sensors[i].TAG_GROUP <> GroupIdx then
            Continue;

          WkTtl := Dm.Sensors[i].TAG_NAME + ' (' + Dm.Sensors[i].IP_ADDR + ')';
          Uid := Dm.Sensors[i].TAG_ID;

          SElec := GetModBusClient(Dm.Sensors[i].IP_ADDR, Dm.Sensors[i].TAG_PORT);
          SElec.UnitID := Uid;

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

          // 온도 센서 (TAG_TYPE=7)
          if Dm.Sensors[i].TAG_TYPE = 7 then
          begin
            FillChar(TempData, SizeOf(TempData), 0);
            if SElec.ReadInputRegisters(0, 2, TempData) then
            begin
              case Uid of
                1: // TEMP1, TEMP3, TEMP5, TEMP7
                  case GroupIdx of
                    2: SensorData.TEMP1 := WordsToFloat(TempData[0], TempData[1]);
                    3: SensorData.TEMP3 := WordsToFloat(TempData[0], TempData[1]);
                    4: SensorData.TEMP5 := WordsToFloat(TempData[0], TempData[1]);
                    5: SensorData.TEMP7 := WordsToFloat(TempData[0], TempData[1]);
                  end;
                2: // TEMP2, TEMP4, TEMP6, TEMP8
                  case GroupIdx of
                    2: SensorData.TEMP2 := WordsToFloat(TempData[0], TempData[1]);
                    3: SensorData.TEMP4 := WordsToFloat(TempData[0], TempData[1]);
                    4: SensorData.TEMP6 := WordsToFloat(TempData[0], TempData[1]);
                    5: SensorData.TEMP8 := WordsToFloat(TempData[0], TempData[1]);
                  end;
              end;
              SendLogEvent(etData, WkTtl + ' : Temp Read Success', '');
            end
            else
            begin
              Dm.DataErr := True;
              Synchronize(PnDataErr);
              ErrMsg := SElec.GetLastErrorMessage;
              SendLogEvent(etError, WkTtl + ' : Temp Read Failed!! - ' + ErrMsg, '');
              Dm.Sensors[i].ERRCNT := Dm.Sensors[i].ERRCNT + 1;
              Continue;
            end;
          end
          // 유량 센서 (TAG_TYPE=4)
          else if Dm.Sensors[i].TAG_TYPE = 4 then
          begin
            FillChar(FlowData, SizeOf(FlowData), 0);
            if SElec.ReadInputRegisters(0, 2, FlowData) then
            begin
              case Uid of
                3: // FLOW1, FLOW2, FLOW3, FLOW4
                  case GroupIdx of
                    2: SensorData.FLOW1 := WordsToFloat(FlowData[0], FlowData[1]);
                    3: SensorData.FLOW2 := WordsToFloat(FlowData[0], FlowData[1]);
                    4: SensorData.FLOW3 := WordsToFloat(FlowData[0], FlowData[1]);
                    5: SensorData.FLOW4 := WordsToFloat(FlowData[0], FlowData[1]);
                  end;
              end;
              SendLogEvent(etData, WkTtl + ' : Flow Read Success', '');
            end
            else
            begin
              Dm.DataErr := True;
              Synchronize(PnDataErr);
              ErrMsg := SElec.GetLastErrorMessage;
              SendLogEvent(etError, WkTtl + ' : Flow Read Failed!! - ' + ErrMsg, '');
              Dm.Sensors[i].ERRCNT := Dm.Sensors[i].ERRCNT + 1;
              Continue;
            end;
          end
          // EC/PH (TAG_TYPE=11)
          else if Dm.Sensors[i].TAG_TYPE = 11 then
          begin
            FillChar(EcPhData, SizeOf(EcPhData), 0);
            if SElec.ReadInputRegisters(0, 4, EcPhData) then
            begin
              SensorData.EC := WordsToFloat(EcPhData[0], EcPhData[1]);
              SensorData.PH := WordsToFloat(EcPhData[2], EcPhData[3]);
              SendLogEvent(etData, WkTtl + ' : EC/PH Read Success', '');
            end
            else
            begin
              Dm.DataErr := True;
              Synchronize(PnDataErr);
              ErrMsg := SElec.GetLastErrorMessage;
              SendLogEvent(etError, WkTtl + ' : EC/PH Read Failed!! - ' + ErrMsg, '');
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

        if (GroupIdx <= 5) or (SensorData.EC <> 0) or (SensorData.PH <> 0) then
        begin
          PushToQueue(SensorData);
        end;
      end;

      MainF.RefreshData;

      Stopwatch.Stop;
      EndTime := Now;
      SendLogEvent(etInfo, 'Etc Finish Time: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', EndTime),
        'Tag Read Duration: ' + FormatFloat('0.00', Stopwatch.Elapsed.TotalSeconds) + ' Sec');
      SendLogEvent(etData, '<', '');

    except
      on E: Exception do
      begin
        Dm.TcpErr := True;
        Synchronize(PnNetErr);
        Inc(Dm.TcpErr_Cnt);
        SendLogEvent(etError, 'Etc Data Collection Error: ' + E.Message, '');
        Break;
      end;
    end;

    if Dm.TcpErr_Cnt = 0 then
      SleepDuration := Round((NextRunTime - Now) * MSecsPerDay)
    else
      SleepDuration := Dm.TcpErr_Hold;

    FStopEvent.ResetEvent;
    if SleepDuration > 0 then
    begin
      if FStopEvent.WaitFor(SleepDuration) = wrSignaled then
        Break;
    end
    else
      Continue;
  end;

  SendLogEvent(etInfo, 'Etc Thread Stop', '');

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
      if Dm.TcpErr_Cnt > 0 then
        MainF.Timer1.Enabled := True;
    end);
end;

end.
