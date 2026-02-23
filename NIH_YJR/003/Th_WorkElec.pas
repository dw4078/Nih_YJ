unit Th_WorkElec;

interface

uses
  System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes,
  CommonLog, System.Generics.Collections, Vcl.Forms, SyncObjs,
  IdIOHandler, IdIOHandlerStack, IdTCPConnection, IdException, IdStack,
  Math, uni, Data.DB, MemDS, DBAccess, UniProvider, MySQLUniProvider;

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

    procedure DoCycle(ACycleTime: TDateTime);
    function  ProcessOneSensor(Sensor: PSensorInfo; Client: TIdTCPClient;
      out OutData: TTPElec): Boolean;

    function ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word;
      const WkTtl: string): Boolean;
    function MapElecData(const Data1, Data2, Data3: array of Word;
      const TblName: string; const RecTime: TDateTime): TTPElec;

    procedure BuildWorkSensors;
    procedure OutputElecDataToMemo(const ElecData: TTPElec);
    function  ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
    procedure InitNaNElecData(var AData: TTPElec);
    procedure MapElecData1(const Data1: array of Word; var AData: TTPElec);
    procedure MapElecData2(const Data2: array of Word; var AData: TTPElec);
    procedure MapElecData3(const Data3: array of Word; var AData: TTPElec);

  public
    GElecData: TTPElec;
    FSensorStates: TElecSensorStateArray;

    constructor Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);
      reintroduce;
    destructor Destroy;
    property IP: string read FIP; // FIP에 대한 읽기 전용 속성 추가

    // constructor Create(const AIP: string; ALogProc: TLogProc);
    procedure TriggerCycle(ACycleTime: TDateTime);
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
//  BuildWorkSensors;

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

procedure TTh_ElecWorker.TriggerCycle(ACycleTime: TDateTime);
var
  Info: TIpStatusInfo;
begin
  if not Dm.FIpMap.TryGetValue(FIP, Info) then
    Exit;

  if not(Info.IsAvailable or (Info.RetryCount > 0)) then
  begin
    SendLog(FLogProc, etWarning, 'ElecWorker',
      Format('수집 스킵됨: IP=%s, IsAvailable=False, RetryCount=%d',[FIP, Info.RetryCount]), '');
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
  SuccessNet, SuccessData: Boolean;
  Info: TIpStatusInfo;
  AnySuccess: Boolean;
  Client: TIdTCPClient;
begin
  try
    try
      FCycleTimestamp := ACycleTime;
//      SendAndLog(FLogProc, etInfo, 'ElecWorker', 'Cycle started : ' + FormatDateTime('hh:nn:ss', ACycleTime),
//        '', FEventQry, WConnL, WConnR);

      // 수집 시작 전 IP 사용 가능 여부 초기화
      if Dm.FIpMap.TryGetValue(FIP, Info) then
        Info.IsAvailable := False;

      Client := TIdTCPClient.Create(nil);
      try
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

           // 연결 및 수집
          if ConnectSensor(Sensor, Client) then
          begin
            Sensor^.NetError := False;
            Sensor^.ERRCNT := 0;

//            SendAndLog(FLogProc, etInfo, 'ElecWorker', Format('Sensor [%s] Connected', [Sensor^.TAG_NAME]),
//              '',  FEventQry, WConnL, WConnR);


            if ProcessOneSensor(Sensor, Client, FSensorStates[i].Data) then
            begin
//              SendLog(FLogProc, etReport, 'ElecWorker',
//                Format('After processing [%s][ID=%d][ErrCnt=%d]', [Sensor^.IPADDR, Sensor^.TAG_ID, Sensor^.ERRCNT]), '');
              FSensorStates[i].NeedCollect := False; // 수집 성공
            end
            else
              Inc(Sensor^.ERRCNT);
          end
          else
          begin
            Inc(Sensor^.ERRCNT);
            Sensor^.NetError := True;
            SendLog(FLogProc, etError, 'ElecWorker', Format('Sensor [%s] connection failed', [Sensor^.TAG_NAME]), '');
          end;

          if Client.Connected then
            Client.Disconnect;
        end;

      finally
        Client.Free;
      end;

      // IP 상태 갱신
      AnySuccess := False;
      for i := 0 to High(FWorkSensors) do
      begin
        if FWorkSensors[i]^.ERRCNT = 0 then
        begin
          AnySuccess := True;
          Break;
        end;
      end;

      if Dm.FIpMap.TryGetValue(FIP, Info) then
      begin
        Info.LastChecked := Now;

        if AnySuccess then
        begin
          Info.IsAvailable := True;
          Info.RetryCount := 0;
//          SendAndLog(FLogProc, etReport, 'ElecWorker', Format('[%s] Network marked as available', [FIP]),
//            '', FEventQry, WConnL, WConnR);
        end
        else
        begin
          Inc(Info.RetryCount);
          Info.LastFailedTime := Now;
          Info.IsAvailable := False;
          SendLog(FLogProc, etError, 'ElecWorker', Format('[%s] Network marked as unavailable [Retry=%d]',
            [FIP, Info.RetryCount]), '');
        end;

        Dm.FIpMap[FIP] := Info;
      end;

    except
      on E: Exception do
        SendLog(FLogProc, etError, 'ElecWorker', 'Unhandled exception in DoCycle', E.Message);
    end;
  finally
    FCompleteEvent.SetEvent;  // 항상 호출 보장
  end;
end;

function TTh_ElecWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
const
  MAX_CONNECT_RETRIES = 2;
  CONNECT_TIMEOUT_MS = 3000;
  RETRY_DELAY_MS = 500;
var
  RetryCount: Integer;
  WkTtl: string;
begin
  Result := False;
  WkTtl := Format('Sensor [%s]', [Sensor^.TAG_NAME]);

  Client.Host := Sensor^.IPADDR;
  Client.Port := Sensor^.TAG_PORT;
  Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
  Client.ReadTimeout := CONNECT_TIMEOUT_MS;

  RetryCount := 0;
  while (RetryCount < MAX_CONNECT_RETRIES) and (not FStopCycle) and (not Terminated) do
  begin
    try

      if Client.Connected then
        Client.Disconnect(True); // 기존 연결 안전 해제
    
      Client.Connect;
      Result := True;
      Exit;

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
  out OutData: TTPElec): Boolean;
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

//      Success3 := ReadRegisters(Client, Sensor^.TAG_ID, $0504, 10, Data3, WkTtl);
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
//    SendAndLog(FLogProc, etDebug, 'ElecWorker', WkTtl + ' Data Read Success', '', FEventQry, WConnL, WConnR);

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
var
  HiWord, LoWord: Word;
  FloatValue: Single;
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

function TTh_ElecWorker.MapElecData(const Data1, Data2, Data3: array of Word;
const TblName: string; const RecTime: TDateTime): TTPElec;
var
  SensorData: TTPElec;
begin
  FillChar(SensorData, SizeOf(SensorData), 0);
  SensorData.TblName := TblName;
  SensorData.Rec := RecTime;

  // Data1 매핑
  SensorData.V1n    := WordsToFloat(Data1[0],  Data1[1]);
  SensorData.V2n    := WordsToFloat(Data1[2],  Data1[3]);
  SensorData.V3n    := WordsToFloat(Data1[4],  Data1[5]);
  SensorData.I1     := WordsToFloat(Data1[6],  Data1[7]);
  SensorData.I2     := WordsToFloat(Data1[8],  Data1[9]);
  SensorData.I3     := WordsToFloat(Data1[10], Data1[11]);

//  SensorData.V1n    := WordsToFloatMin(Data1[0],  Data1[1], MeaRange.VolMin, MeaRange.VolMax);
//  SensorData.V2n    := WordsToFloatMin(Data1[2],  Data1[3], MeaRange.VolMin, MeaRange.VolMax);
//  SensorData.V3n    := WordsToFloatMin(Data1[4],  Data1[5], MeaRange.VolMin, MeaRange.VolMax);
//  SensorData.I1     := WordsToFloatMin(Data1[6],  Data1[7], MeaRange.CurMin, MeaRange.CurMax);
//  SensorData.I2     := WordsToFloatMin(Data1[8],  Data1[9], MeaRange.CurMin, MeaRange.CurMax);
//  SensorData.I3     := WordsToFloatMin(Data1[10], Data1[11],MeaRange.CurMin, MeaRange.CurMax);

  SensorData.Act1   := WordsToFloat(Data1[12], Data1[13]);//,MeaRange.PowMin, MeaRange.PowMax);
  SensorData.Act2   := WordsToFloat(Data1[14], Data1[15]);//,MeaRange.PowMin, MeaRange.PowMax);
  SensorData.Act3   := WordsToFloat(Data1[16], Data1[17]);//,MeaRange.PowMin, MeaRange.PowMax);
//  SensorData.Act1   := WordsToFloatMin(Data1[12], Data1[13],MeaRange.PowMin, MeaRange.PowMax);
//  SensorData.Act2   := WordsToFloatMin(Data1[14], Data1[15],MeaRange.PowMin, MeaRange.PowMax);
//  SensorData.Act3   := WordsToFloatMin(Data1[16], Data1[17],MeaRange.PowMin, MeaRange.PowMax);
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

//  SensorData.V12    := WordsToFloatMin(Data1[42], Data1[43],MeaRange.VolMin, MeaRange.VolMax);
//  SensorData.V23    := WordsToFloatMin(Data1[44], Data1[45],MeaRange.VolMin, MeaRange.VolMax);
//  SensorData.V31    := WordsToFloatMin(Data1[46], Data1[47],MeaRange.VolMin, MeaRange.VolMax);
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

//  SensorData.SumI   := WordsToFloatMin(Data1[60], Data1[61],MeaRange.CurMin, MeaRange.CurMax);
//  SensorData.AvgVLN := WordsToFloatMin(Data1[62], Data1[63],MeaRange.VolMin, MeaRange.VolMax);
//  SensorData.AvgVLL := WordsToFloatMin(Data1[64], Data1[65],MeaRange.VolMin, MeaRange.VolMax);
//  SensorData.AvgI   := WordsToFloatMin(Data1[66], Data1[67],MeaRange.VolMin, MeaRange.CurMax);
//  SensorData.INeut  := WordsToFloatMin(Data1[68], Data1[69],MeaRange.CurMin, MeaRange.CurMax);


  // Data2 매핑
  SensorData.ThdV1  := WordsToFloat(Data2[0],  Data2[1]);
  SensorData.ThdV2  := WordsToFloat(Data2[2],  Data2[3]);
  SensorData.ThdV3  := WordsToFloat(Data2[4],  Data2[5]);
  SensorData.ThdI1  := WordsToFloat(Data2[6],  Data2[7]);
  SensorData.ThdI2  := WordsToFloat(Data2[8],  Data2[9]);
  SensorData.ThdI3  := WordsToFloat(Data2[10], Data2[11]);
  SensorData.ThdVAvg:= WordsToFloat(Data2[12], Data2[13]);
  SensorData.ThdIAvg:= WordsToFloat(Data2[14], Data2[15]);

  // Data3 매핑
  SensorData.TotActEng:= WordsToFloat(Data3[0], Data3[1]);
  SensorData.TotRecEng:= WordsToFloat(Data3[6], Data3[7]);
  SensorData.TotAppEng:= WordsToFloat(Data3[8], Data3[9]);

//  OutputElecDataToMemo(SensorData);
  Result := SensorData;
end;

procedure TTh_ElecWorker.OutputElecDataToMemo(const ElecData: TTPElec);
var
  FieldStrs: TStringList;
  i, TotalFields: Integer;
  Line: string;
begin
  FieldStrs := TStringList.Create;
  try
    // 헤더 로그 출력
    SendLog(FLogProc, etData, 'ElecWorker', '--- TTPElec Data ---',
      'Time: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', ElecData.Rec) +
      ' | TblName: ' + ElecData.TblName);

    // 필드 문자열 생성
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

    // 9개씩 끊어서 로그 출력
    Line := '';
    TotalFields := FieldStrs.Count;
    for i := 0 to TotalFields - 1 do
    begin
      Line := Line + FieldStrs[i] + #9;

      if ((i + 1) mod 6 = 0) or (i = TotalFields - 1) then
      begin
        SendLog(FLogProc, etData, 'ElecWorker', '', Line.TrimRight);
        Line := '';
      end;
    end;

    SendLog(FLogProc, etData, 'ElecWorker', '--- End of TTPElec Data ---', '');
  finally
    FieldStrs.Free;
  end;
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
