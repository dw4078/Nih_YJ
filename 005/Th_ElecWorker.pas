unit Th_ElecWorker;

interface

uses
  System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes,
  System.Generics.Collections, Vcl.Forms, SyncObjs,
  IdIOHandler, IdIOHandlerStack, IdTCPConnection, IdException;

type
  PSensorInfo = ^TSensorInfo;

  TTh_ElecWorker = class(TThread)
  private
    FMainForm: TForm;
    FIP: string;
    FLogProc: TLogProc;
    FCycleTimestamp: TDateTime;
    FWorkSensors: TArray<PSensorInfo>;
    FCompleteEvent: TEvent;
    FStopCycle: Boolean;

    procedure DoCycle(ACycleTime: TDateTime);
    procedure SendLog(EventType: TLogEventType; const Source, Msg, Data: string);
//    function ProcessOneSensor(Sensor: PSensorInfo): Boolean;
    function ProcessOneSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
    function ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
    function MapElecData(const Data1, Data2, Data3: array of Word;
      const TblName: string; const RecTime: TDateTime): TTPElec;
    procedure PushToQueue(Data: TTPElec);
    procedure BuildWorkSensors;
    procedure OutputElecDataToMemo(const ElecData: TTPElec);
    function ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;

  public
    constructor Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc); reintroduce;
    destructor Destroy;
    property IP: string read FIP; // FIP에 대한 읽기 전용 속성 추가

//    constructor Create(const AIP: string; ALogProc: TLogProc);
    procedure TriggerCycle(ACycleTime: TDateTime);
    property CompleteEvent: TEvent read FCompleteEvent;
    procedure Execute; override;
    function GetCompleteEvent: TEvent;
    procedure ResetCompleteEvent;
    procedure StopCycle;
  protected

  end;

implementation

uses
  DtMdl, Yj_005u, ModbusUtils;

{TTh_ElecWorker}

constructor TTh_ElecWorker.Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FCompleteEvent := TEvent.Create(nil, True, False, ''); // 수동 리셋, 비신호 상태
  FMainForm := AMainForm;
  FStopCycle := False;

  FIP := AIP;
  FLogProc := ALogProc;
  BuildWorkSensors;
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
      if Dm.Sensors[i].IP_ADDR = FIP then
        TempList.Add(@Dm.Sensors[i]);
    FWorkSensors := TempList.ToArray;
  finally
    TempList.Free;
  end;
end;

procedure TTh_ElecWorker.Execute;
begin
  while not Terminated do
    Sleep(1000);
end;

procedure TTh_ElecWorker.TriggerCycle(ACycleTime: TDateTime);
var
  Info: TIpStatusInfo;
begin
  if not Dm.FIpMap.TryGetValue(FIP, Info) then Exit;

  if not (Info.IsAvailable or (Info.RetryCount > 0)) then
  begin
    SendLog(etWarning, 'ElecWorker',
      Format('수집 스킵됨: IP=%s, IsAvailable=False, RetryCount=%d', [FIP, Info.RetryCount]), '');
    Exit;
  end;

  FStopCycle := False;
  FCompleteEvent.ResetEvent;

  TThread.Queue(nil,
    procedure
    begin
      if not Terminated then
        DoCycle(ACycleTime);
    end);
end;

procedure TTh_ElecWorker.DoCycle(ACycleTime: TDateTime);
var
  i: Integer;
  Sensor: PSensorInfo;
  SuccessNet, Success: Boolean;
  Info: TIpStatusInfo;
  AnySuccess: Boolean;
  Client: TIdTCPClient;

begin
  FCycleTimestamp := ACycleTime;
  SendLog(etInfo, 'ElecWorker', 'Cycle started', FormatDateTime('hh:nn:ss', ACycleTime));

// 시간 초과 대비
  if Dm.FIpMap.TryGetValue(FIP, Info) then
    Info.IsAvailable := False;

  Client := TIdTCPClient.Create(nil);

  try
    for i := 0 to High(FWorkSensors) do
    begin
      if FStopCycle or Terminated then // 중지 플래그 확인
      begin
        SendLog(etWarning, 'ElecWorker', 'Cycle stopped due to timeout or termination', '');
        Break;
      end;

      Sensor := FWorkSensors[i];
      SuccessNet := ConnectSensor(Sensor, Client);

      if SuccessNet then
      begin
        Sensor^.NetError := False;
//        SendLog(FLogProc, etInfo, 'ElecWorker',
//                Format('Sensor [%s] connected successfully', [Sensor^.TAG_NAME]), '');
        // 추가 작업 (예: 데이터 읽기)
      end
      else
      begin
       Sensor^.NetError := True;
//        Inc(Sensor^.ERRCNT);
        SendLog(etError, 'ElecWorker',
                Format('Sensor [%s] connection failed after retries', [Sensor^.TAG_NAME]), '');
        Continue;
      end;

      SendLog(etInfo, 'ElecWorker',
              Format('Before [%s][ID=%d][ErrCnt=%d]', [Sensor^.IP_ADDR, Sensor^.TAG_ID, Sensor^.ERRCNT]), '');

      if Sensor^.ERRCNT >= 2 then
      begin
        if Dm.FIpMap.TryGetValue(Sensor^.IP_ADDR, Info) and Info.IsAvailable then
        begin
          // 네트워크는 복구된 상태이므로 ERRCNT 초기화하고 재시도 허용
          Sensor^.NetError := False;
          Sensor^.ERRCNT := 0;
          SendLog(etInfo, 'ElecWorker',
                  Format('[%s][ID=%d] 네트워크 복구됨, 데이터 수집 재시도 시작', [Sensor^.IP_ADDR, Sensor^.TAG_ID]), '');
        end
        else
        begin
          SendLog(etWarning, 'ElecWorker',
                  Format('[%s][ID=%d] Skipped due to errors', [Sensor^.IP_ADDR, Sensor^.TAG_ID]), '');
          Continue;
        end;
      end;

//    SendLog(etInfo, 'ElecWorker',
//            Format('After [%s][ID=%d][ErrCnt=%d]', [Sensor^.IP_ADDR, Sensor^.TAG_ID, Sensor^.ERRCNT]), '');

//    Success := ProcessOneSensor(Sensor);
      Success := ProcessOneSensor(Sensor, Client);

      if Success then begin
        Sensor^.ERRCNT := 0;
        Sensor^.NetError := False;
      end
      else
        Inc(Sensor^.ERRCNT);

      if Client.Connected then
        Client.Disconnect;
    end;

  finally
    Client.Free;
  end;


  //IP정보 갱신
  AnySuccess := False;

  for i := 0 to High(FWorkSensors) do
  begin
    Sensor := FWorkSensors[i];
    if Sensor^.ERRCNT = 0 then
    begin
      AnySuccess := True;
      Break; // 하나라도 성공하면 루프 종료
    end;
//    else
//      Inc(Sensor^.ERRCNT);
  end;

  // 단일 IP 상태 갱신
  if Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    if AnySuccess then
    begin
      Info.IsAvailable := True;
      Info.RetryCount := 0;
      Info.LastChecked := Now;
      SendLog(etInfo, 'ElecWorker',
              Format('[%s][ID=%d] Info.IsAvailable := True', [Sensor^.IP_ADDR, Sensor^.TAG_ID]), '');
    end
    else
    begin
      Inc(Info.RetryCount);
      Info.LastChecked := Now;
      Info.LastFailedTime := Now;
      Info.IsAvailable := False;
      SendLog(etInfo, 'ElecWorker',
              Format('[%s][ID=%d] Info.IsAvailable := False', [Sensor^.IP_ADDR, Sensor^.TAG_ID]), '');
    end;
    Dm.FIpMap[FIP] := Info;
  end;

  // 완료 신호
  FCompleteEvent.SetEvent;
end;

function TTh_ElecWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
  ConnectErr: Integer;
  WkTtl: string;
begin
  Result := False;
  ConnectErr := 0;
  WkTtl := Format('Sensor [%s]', [Sensor^.TAG_NAME]);

  Client.Host := Sensor^.IP_ADDR;
  Client.Port := Sensor^.TAG_PORT;
  Client.ConnectTimeout := 2000;
  Client.ReadTimeout := 2000;

  while (ConnectErr < 2) and (not Client.Connected) and (not FStopCycle) and (not Terminated) do
  begin
    try
      Client.Connect;
      Result := True;
      Exit;
    except
      on E: Exception do
      begin
        Inc(ConnectErr);
        SendLog(etError, 'ElecWorker',
                Format(WkTtl + ' Connect failed [%d/%d]', [ConnectErr, 2]), E.Message);
        if ConnectErr >= 2 then
          Exit(False);
        Sleep(500);
      end;
    end;
  end;
end;


function TTh_ElecWorker.ProcessOneSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
//  Client: TIdTCPClient;
  Data1: array[0..69] of Word;
  Data2: array[0..15] of Word;
  Data3: array[0..9] of Word;
  Success1, Success2, Success3: Boolean;
  RetryCount, ConnectErr: Integer;
  Info: TIpStatusInfo;
  ElecData: TTPElec;
  WkTtl: string;
begin
  Result := False;
  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IP_ADDR + ')';

  Result := False;
  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IP_ADDR + ')';

  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (not FStopCycle) do
  begin
    Success1 := ReadRegisters(Client, Sensor^.TAG_ID, $0000, 70, Data1, WkTtl);
    Success2 := ReadRegisters(Client, Sensor^.TAG_ID, $007C, 16, Data2, WkTtl);
    Success3 := ReadRegisters(Client, Sensor^.TAG_ID, $0504, 10, Data3, WkTtl);

    if Success1 and Success2 and Success3 then
    begin
      Sensor^.ERRCNT := 0;
      ElecData := MapElecData(Data1, Data2, Data3, Sensor^.TBL_NAME, FCycleTimestamp);
      PushToQueue(ElecData);     // 초기화 필요없음(local var)
      SendLog(etData, 'ElecWorker', WkTtl + ' Data Read Success', '');

      Result := True;
      Break;
    end
    else
    begin
      inc(Sensor^.ERRCNT);
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;
end;

function TTh_ElecWorker.ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
  StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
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

    Client.IOHandler.ReadBytes(Response, 3, False);
    ByteCount := Response[2];
    Client.IOHandler.ReadBytes(Response, ByteCount + 2, True);

    CRCCalculated := ModbusCRC16(Copy(Response, 0, Length(Response) - 2));
    CRCReceived := Response[Length(Response) - 2] + (Response[Length(Response) - 1] shl 8);

    if CRCCalculated <> CRCReceived then Exit;

    for i := 0 to (ByteCount div 2) - 1 do
      Data[i] := (Response[3 + i * 2] shl 8) or Response[3 + i * 2 + 1];

    Result := True;
  except
    on E: Exception do
      SendLog(etError, 'ElecWorker', WkTtl + ' ReadRegisters Exception', E.Message);
  end;
end;

function TTh_ElecWorker.MapElecData(const Data1, Data2, Data3: array of Word;
  const TblName: string; const RecTime: TDateTime): TTPElec;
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

  OutputElecDataToMemo(SensorData);

  Result := SensorData;
end;


procedure TTh_ElecWorker.OutputElecDataToMemo(const ElecData: TTPElec);
var
  Output: TStringList;
  FieldStrs: TStringList;
  i, TotalFields: Integer;
  Line: string;
begin
  Output := TStringList.Create;
  FieldStrs := TStringList.Create;
  try
    Output.Add('--- TTPElec Data ---');
    Output.Add('Time : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', ElecData.Rec) +
               ' | TblName: ' + ElecData.TblName);

    // 필드 문자열 추가
    with FieldStrs do
    begin
      Add(Format('V1n=%.2f', [ElecData.V1n]));
      Add(Format('V2n=%.2f', [ElecData.V2n]));
      Add(Format('V3n=%.2f', [ElecData.V3n]));
      Add(Format('I1=%.2f', [ElecData.I1]));
      Add(Format('I2=%.2f', [ElecData.I2]));
      Add(Format('I3=%.2f', [ElecData.I3]));
      Add(Format('Act1=%.2f', [ElecData.Act1]));
      Add(Format('Act2=%.2f', [ElecData.Act2]));
      Add(Format('Act3=%.2f', [ElecData.Act3]));
      Add(Format('Rec1=%.2f', [ElecData.Rec1]));
      Add(Format('Rec2=%.2f', [ElecData.Rec2]));
      Add(Format('Rec3=%.2f', [ElecData.Rec3]));
      Add(Format('App1=%.2f', [ElecData.App1]));
      Add(Format('App2=%.2f', [ElecData.App2]));
      Add(Format('App3=%.2f', [ElecData.App3]));
      Add(Format('pf1=%.2f', [ElecData.pf1]));
      Add(Format('pf2=%.2f', [ElecData.pf2]));
      Add(Format('pf3=%.2f', [ElecData.pf3]));
      Add(Format('Ang1=%.2f', [ElecData.Ang1]));
      Add(Format('Ang2=%.2f', [ElecData.Ang2]));
      Add(Format('Ang3=%.2f', [ElecData.Ang3]));
      Add(Format('V12=%.2f', [ElecData.V12]));
      Add(Format('V23=%.2f', [ElecData.V23]));
      Add(Format('V31=%.2f', [ElecData.V31]));
      Add(Format('Freq=%.2f', [ElecData.Freq]));
      Add(Format('TotAct=%.2f', [ElecData.TotAct]));
      Add(Format('TotRec=%.2f', [ElecData.TotRec]));
      Add(Format('TotApp=%.2f', [ElecData.TotApp]));
      Add(Format('TotPF=%.2f', [ElecData.TotPF]));
      Add(Format('TotAng=%.2f', [ElecData.TotAng]));
      Add(Format('SumI=%.2f', [ElecData.SumI]));
      Add(Format('AvgVLN=%.2f', [ElecData.AvgVLN]));
      Add(Format('AvgVLL=%.2f', [ElecData.AvgVLL]));
      Add(Format('AvgI=%.2f', [ElecData.AvgI]));
      Add(Format('INeut=%.2f', [ElecData.INeut]));
      Add(Format('ThdV1=%.2f', [ElecData.ThdV1]));
      Add(Format('ThdV2=%.2f', [ElecData.ThdV2]));
      Add(Format('ThdV3=%.2f', [ElecData.ThdV3]));
      Add(Format('ThdI1=%.2f', [ElecData.ThdI1]));
      Add(Format('ThdI2=%.2f', [ElecData.ThdI2]));
      Add(Format('ThdI3=%.2f', [ElecData.ThdI3]));
      Add(Format('ThdVAvg=%.2f', [ElecData.ThdVAvg]));
      Add(Format('ThdIAvg=%.2f', [ElecData.ThdIAvg]));
      Add(Format('TotActEng=%.2f', [ElecData.TotActEng]));
      Add(Format('TotRecEng=%.2f', [ElecData.TotRecEng]));
      Add(Format('TotAppEng=%.2f', [ElecData.TotAppEng]));
    end;

    // 9개씩 끊어서 출력, 각 필드마다 탭 추가
    Line := '';
    TotalFields := FieldStrs.Count;
    for i := 0 to TotalFields - 1 do
    begin
      Line := Line + FieldStrs[i] + #9;

      if ((i + 1) mod 9 = 0) or (i = TotalFields - 1) then
      begin
        Output.Add(Line.TrimRight);
        Line := '';
      end;
    end;

    Output.Add('----------------------');

    // Memo 출력
    Synchronize(
      procedure
      begin
        if Assigned(FMainForm) and (FMainForm is TMainF) then
          (FMainForm as TMainF).MemoLog.Lines.AddStrings(Output);
      end);

  finally
    Output.Free;
    FieldStrs.Free;
  end;
end;

procedure TTh_ElecWorker.PushToQueue(Data: TTPElec);
begin

  if Assigned(Dm) and (Length(Dm.LQueElec) > 0) then
  begin
    if Dm.LQueElec[0].QueueSize < Dm.LQueElecCapacity then
      Dm.LQueElec[0].PushItem(Data)
    else
      SendLog(etError, 'ElecWorker', 'Electric Queue size limit exceeded', '');
  end;

  if Assigned(Dm) and (Length(Dm.RQueElec) > 0) and (Dm.RDbErr = False) then
  begin
    if Dm.RQueElec[0].QueueSize < Dm.RQueElecCapacity then
      Dm.RQueElec[0].PushItem(Data)
    else
      SendLog(etError, 'ElecWorker', 'Electric Queue size limit exceeded', '');
  end;

end;


procedure TTh_ElecWorker.SendLog(EventType: TLogEventType; const Source, Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, Source, Msg, Data));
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
