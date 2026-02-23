unit ThreadManager;
{$DEFINE DEBUG}

interface

uses
  System.Classes, System.SysUtils, Vcl.Forms, CommonTypes, Th_ReadElec004, Th_ReadTemp004,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdGlobal;

const
  MODBUS_READ_HOLDING  = $03;
  MODBUS_READ_INPUT    = $04;

type
  TTh_Manager = class(TThread)
  private
    FMainForm: TForm; // TMainF 대신 TForm으로 일반화
    FLogProc: TLogProc; // 로그 프로시저
    FInterval: Integer; // 실행 간격 (밀리초)

    FTmpTemp: TTPTemp;
    FTmpFlow: TTPFlow;

    procedure Execute; override;

// For common
    procedure PnNetErr;
    procedure PnDataErr;
    procedure SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
    function WordsToFloat(HighWord, LowWord: Word): Single;
    function WordToFloat(Value: Word): Single;
    function GetMinuteTimestamp: TDateTime;
    function ModbusCRC16(const Data: TIdBytes): Word;
    function BuildModbusRequest(FuncCode: Byte; SlaveID: Byte; StartAddr, Quantity: Word): TIdBytes;
    function ReadModbusRegisters(Client: TIdTCPClient; FuncCode: Byte; SlaveID: Byte;
        StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;

// For Electric Data
    function ReadRegisters_Elec(Client: TIdTCPClient; SlaveID: Byte;
        StartReg, Count: Integer;var Data: array of Word; const WkTtl: string): Boolean;
    function ProcessSensor_Elec(var Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
    function MapElecData(const Data1, Data2, Data3: array of Word; const TblName: string; const RecTime: TDateTime): TTPElec;
    procedure OutputElecDataToMemo(const ElecData: TTPElec);
    procedure PushToQueue_Elec(Data: TTPElec);

// For Temperuture Data
    function ReadRegisters_Temp(Client: TIdTCPClient; SlaveID: Byte; StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
    function ProcessSensor_Temp(var Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
    procedure MapTempData(var SensorData: TTPTemp; const Data: array of Word;
      const TblName: string; const RecTime: TDateTime; GroupIdx, Uid: Integer);
    function TempDataValid(const Temp: TTPTemp): Boolean;
    procedure PushToQueue_Temp(Data: TTPTemp);
    procedure OutputTempDataToMemo(const TempData: TTPTemp);

// For Flow Data
    function ProcessSensor_Flow(var Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
    procedure MapFlowData(var SensorData: TTPFlow; const Data: array of Word;
      const TblName: string; const RecTime: TDateTime; GroupIdx, Uid: Integer);
    procedure OutputFlowDataToMemo(const FlowData: TTPFlow);

  public
    constructor Create(AMainForm: TForm; ALogProc: TLogProc; AInterval: Integer); reintroduce;
    destructor Destroy; override;
  end;

implementation

uses
  DtMdl, Yj_004u;

constructor TTh_Manager.Create(AMainForm: TForm; ALogProc: TLogProc; AInterval: Integer);
begin
  inherited Create(True); // 일시 중지 상태로 생성
  FMainForm := AMainForm;
  FLogProc := ALogProc;
  FInterval := AInterval;
  FreeOnTerminate := True; // 종료 시 자동 해제
end;

destructor TTh_Manager.Destroy;
begin
//
//  inherited;
end;

procedure TTh_Manager.Execute;
const
  MAX_RETRIES = 3; // 전체 재시도 최대 3회
var
  LogEvent: TLogEvent;
  CycleTimestamp: TDateTime;
  AllSensorsFailed: Boolean;

  i, TagType : integer;
begin
  while not Terminated do
  begin
    if not (FMainForm as TMainF).FIsManuallyStopped then
    begin

      CycleTimestamp := GetMinuteTimestamp;

      // 센서 데이터 읽기(Elec)
      for i := 0 to High(Dm.Sensors) do
      begin
        TagType := Dm.Sensors[i].TAG_TYPE;

        if TagType = 2 then
          ProcessSensor_Elec(Dm.Sensors[i], CycleTimestamp);
      end;

      // 센서 데이터 읽기(Temp)
      FillChar(FTmpTemp, SizeOf(FTmpTemp), 0);  // 누적 구조 초기화

      for i := 0 to High(Dm.Sensors) do
      begin
        TagType := Dm.Sensors[i].TAG_TYPE;

        if (TagType = 7) and ((Dm.Sensors[i].IP_ADDR = '192.168.0.152') or
                              (Dm.Sensors[i].IP_ADDR = '192.168.0.153')) then
          ProcessSensor_Temp(Dm.Sensors[i], CycleTimestamp);
      end;

//      if TempDataValid(FTmpTemp) then
//      begin
        OutputTempDataToMemo(FTmpTemp);  // queue push 직전
        PushToQueue_Temp(FTmpTemp);
//      end;


      // 센서 데이터 읽기(Temp)
      FillChar(FTmpFlow, SizeOf(FTmpFlow), 0);  // 누적 구조 초기화

      for i := 0 to High(Dm.Sensors) do
      begin
        TagType := Dm.Sensors[i].TAG_TYPE;

        if ((TagType = 4) or (TagType = 11)) and
           ((Dm.Sensors[i].IP_ADDR = '192.168.0.152') or
            (Dm.Sensors[i].IP_ADDR = '192.168.0.153') or
            (Dm.Sensors[i].IP_ADDR = '192.168.0.156')) then
          ProcessSensor_Flow(Dm.Sensors[i], CycleTimestamp);
      end;

      OutputFlowDataToMemo(FTmpFlow);  // queue push 직전
//        PushToQueue_Flow(FTmpFlow);

      AllSensorsFailed := True;
      for i := 0 to High(Dm.Sensors) do
        if (Dm.Sensors[i].ERRCNT < MAX_RETRIES) then
        begin
          AllSensorsFailed := False;
          Break;
        end;

      if AllSensorsFailed then
      begin
        SendLogEvent(etError, '⚠ 모든 센서가 네트워크 오류 상태입니다. 폴링 중단 또는 복구 시도 필요', '');
        // → 이후 일정 주기로 NetError 센서에 대해 재시도하는 로직 추가 가능
      end;

    end;

    // 지정된 간격(기본값: 1분 = 60000ms) 대기
    Sleep(FInterval);
  end;
end;


// Common Procedure

procedure TTh_Manager.PnNetErr;
begin
  if Dm.TcpErr then
    MainF.PnNetErr(True)
  else
    MainF.PnNetErr(False);
end;

procedure TTh_Manager.PnDataErr;
begin
  if Dm.DataErr then
    MainF.PnDataErr(True)
  else
    MainF.PnDataErr(False);
end;

procedure TTh_Manager.SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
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

function TTh_Manager.WordsToFloat(HighWord, LowWord: Word): Single;
var
  Combined: Cardinal;
  ResultFloat: Single absolute Combined;
begin
  Combined := (HighWord shl 16) or LowWord;
  Result := ResultFloat;
end;

function TTh_Manager.WordToFloat(Value: Word): Single;
begin
  Result := Value;
end;

function TTh_Manager.GetMinuteTimestamp: TDateTime;
begin
  Result := StrToDateTime(FormatDateTime('yyyy-mm-dd hh:nn', Now));
end;

function TTh_Manager.ModbusCRC16(const Data: TIdBytes): Word;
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

function TTh_Manager.BuildModbusRequest(FuncCode: Byte; SlaveID: Byte; StartAddr, Quantity: Word): TIdBytes;
var
  Payload: TIdBytes;
  CRC: Word;
begin
  SetLength(Payload, 6);
  Payload[0] := SlaveID;
  Payload[1] := FuncCode;           // 함수 코드 인자로 대체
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

function TTh_Manager.ReadModbusRegisters(Client: TIdTCPClient; FuncCode: Byte; SlaveID: Byte;
    StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
const
  MAX_RETRIES = 3;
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

      Request := BuildModbusRequest(FuncCode, SlaveID, StartReg, Count);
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


// Read Electric Data

function TTh_Manager.ReadRegisters_Elec(Client: TIdTCPClient; SlaveID: Byte;
    StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
const
  MAX_RETRIES = 3; // 각 블록별 최대 2회 재시도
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

      Request := BuildModbusRequest(MODBUS_READ_INPUT, SlaveID, StartReg, Count);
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

function TTh_Manager.ProcessSensor_Elec(var Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
const
  DELAY_MS = 30;
  MAX_TOTAL_RETRIES = 3; // 전체 재시도 최대 3회
var
  SElec: TIdTCPClient;
  WkTtl: string;
  Data1: array[0..69] of Word;
  Data2: array[0..15] of Word;
  Data3: array[0..9] of Word;
  ElecData: TTPElec;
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
      Success1 := ReadModbusRegisters(SElec, MODBUS_READ_INPUT, Sensor.TAG_ID, $0000, 70, Data1, WkTtl);
      Success2 := ReadModbusRegisters(SElec, MODBUS_READ_INPUT, Sensor.TAG_ID, $007C, 16, Data2, WkTtl);
      Success3 := ReadModbusRegisters(SElec, MODBUS_READ_INPUT, Sensor.TAG_ID, $0504, 10, Data3, WkTtl);

      if Success1 and Success2 and Success3 then
      begin
        // 모든 블록 성공 시 데이터 매핑 및 큐 푸시
        ElecData := MapElecData(Data1, Data2, Data3, Sensor.TBL_NAME, CycleTimestamp);
        PushToQueue_Elec(ElecData);
        SendLogEvent(etData, WkTtl + ' : Data Read Success', '');
        Dm.DataErr := False;
        Synchronize(PnDataErr);
        Dm.TcpErr_Cnt := 0;

        Sensor.ERRCNT := 0;  // ✅ 성공 시 초기화
        Result := True;
        Break;
      end
      else
      begin
        // 일부 블록 실패 시 재시도
        Inc(TotalRetryCount);
        Inc(Sensor.ERRCNT);

        SendLogEvent(etError, WkTtl + ' : Partial Data Read Failed (Attempt ' + IntToStr(TotalRetryCount) + ')',
            Format('Data1=%s, Data2=%s, Data3=%s', [BoolToStr(Success1, True), BoolToStr(Success2, True), BoolToStr(Success3, True)]));
        if TotalRetryCount < MAX_TOTAL_RETRIES then
          Sleep(DELAY_MS);
      end;
    end;

    Sleep(DELAY_MS);
  finally
    if SElec.Connected then
      SElec.Disconnect;
    SElec.Free;
  end;
end;

function TTh_Manager.MapElecData(const Data1, Data2, Data3: array of Word; const TblName: string; const RecTime: TDateTime): TTPElec;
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

procedure TTh_Manager.OutputElecDataToMemo(const ElecData: TTPElec);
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

procedure TTh_Manager.PushToQueue_Elec(Data: TTPElec);
begin
  if Assigned(Dm) and (Length(Dm.LocalQueElec) > 0) then
  begin
    if Dm.LocalQueElec[0].QueueSize < Dm.LocalQueElecCapacity then
      Dm.LocalQueElec[0].PushItem(Data)
    else
      SendLogEvent(etError, 'Electric Queue size limit exceeded', '');
  end;
end;


// Read Temperuture Data

function TTh_Manager.ProcessSensor_Temp(var Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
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
      Success := ReadModbusRegisters(STemp, MODBUS_READ_HOLDING, Sensor.TAG_ID, 1, 1, Data, WkTtl);

      if Success then
      begin
        MapTempData(FTmpTemp, Data, Sensor.TBL_NAME, CycleTimestamp, Sensor.TAG_GROUP, Sensor.TAG_ID);
        SendLogEvent(etData, WkTtl + ' : Temperature Read Success', '');
        // FTmpTemp에 누적만 하고 Push는 하지 않음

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
        Inc(Sensor.ERRCNT);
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

function TTh_Manager.ReadRegisters_Temp(Client: TIdTCPClient; SlaveID: Byte; StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
const
  MAX_RETRIES = 3;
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

      Request := BuildModbusRequest(MODBUS_READ_HOLDING, SlaveID, StartReg, Count);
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

procedure TTh_Manager.MapTempData(var SensorData: TTPTemp; const Data: array of Word;
  const TblName: string; const RecTime: TDateTime; GroupIdx, Uid: Integer);
begin
  // 기본 정보는 최초 1회만 세팅 (조건부 초기화 가능)
  if SensorData.TblName = '' then
  begin
    SensorData.TblName := TblName;
    SensorData.Rec := RecTime;
  end;

  case Uid of
    1:
      case GroupIdx of
        2: SensorData.TEMP1 := WordToFloat(Data[0]) / 10;
        3: SensorData.TEMP3 := WordToFloat(Data[0]) / 10;
        4: SensorData.TEMP5 := WordToFloat(Data[0]) / 10;
        5: SensorData.TEMP7 := WordToFloat(Data[0]) / 10;
        6: SensorData.TEMP9 := WordToFloat(Data[0]) / 10;
      end;
    2:
      case GroupIdx of
        2: SensorData.TEMP2 := WordToFloat(Data[0]) / 10;
        3: SensorData.TEMP4 := WordToFloat(Data[0]) / 10;
        4: SensorData.TEMP6 := WordToFloat(Data[0]) / 10;
        5: SensorData.TEMP8 := WordToFloat(Data[0]) / 10;
        6: SensorData.TEMP10 := WordToFloat(Data[0]) / 10;
      end;
  end;
end;

procedure TTh_Manager.OutputTempDataToMemo(const TempData: TTPTemp);
var
  Output: TStringList;
  Fields: array[1..10] of Single;
  FieldNames: array[1..10] of string;
  i: Integer;
  Line: string;
begin
  Output := TStringList.Create;
  try
    Output.Add('--- TTPTemp Data ---');
    Output.Add('Time : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', TempData.Rec) +
               ' | TblName: ' + TempData.TblName);

    // TEMP1 ~ TEMP10 값 정리
    Fields[1] := TempData.TEMP1;  FieldNames[1] := 'TEMP1';
    Fields[2] := TempData.TEMP2;  FieldNames[2] := 'TEMP2';
    Fields[3] := TempData.TEMP3;  FieldNames[3] := 'TEMP3';
    Fields[4] := TempData.TEMP4;  FieldNames[4] := 'TEMP4';
    Fields[5] := TempData.TEMP5;  FieldNames[5] := 'TEMP5';
    Fields[6] := TempData.TEMP6;  FieldNames[6] := 'TEMP6';
    Fields[7] := TempData.TEMP7;  FieldNames[7] := 'TEMP7';
    Fields[8] := TempData.TEMP8;  FieldNames[8] := 'TEMP8';
    Fields[9] := TempData.TEMP9;  FieldNames[9] := 'TEMP9';
    Fields[10] := TempData.TEMP10; FieldNames[10] := 'TEMP10';

    Line := '';
    for i := 1 to 10 do
    begin
      Line := Line + Format('%s=%.2f', [FieldNames[i], Fields[i]]) + #9;

      if (i mod 5 = 0) or (i = 10) then
      begin
        Output.Add(Line.TrimRight);
        Line := '';
      end;
    end;

    Output.Add('----------------------');

    // MemoLog 출력
    Synchronize(
      procedure
      begin
        if Assigned(FMainForm) and (FMainForm is TMainF) then
          (FMainForm as TMainF).MemoLog.Lines.AddStrings(Output);
      end);
  finally
    Output.Free;
  end;
end;

function TTh_Manager.TempDataValid(const Temp: TTPTemp): Boolean;
begin
  Result :=
    (Temp.TEMP1 <> 0) or (Temp.TEMP2 <> 0) or
    (Temp.TEMP3 <> 0) or (Temp.TEMP4 <> 0) or
    (Temp.TEMP5 <> 0) or (Temp.TEMP6 <> 0) or
    (Temp.TEMP7 <> 0) or (Temp.TEMP8 <> 0) or
    (Temp.TEMP9 <> 0) or (Temp.TEMP10 <> 0);
end;

procedure TTh_Manager.PushToQueue_Temp(Data: TTPTemp);
begin
  if Assigned(Dm) and (Length(Dm.LocalQueTemp) > 0) then
  begin
    if Dm.LocalQueTemp[0].QueueSize < Dm.LocalQueTempCapacity then
      Dm.LocalQueTemp[0].PushItem(Data)
    else
      SendLogEvent(etError, 'Temperature Queue size limit exceeded', '');
  end;
end;



// Read Flow Data

function TTh_Manager.ProcessSensor_Flow(var Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
const
  DELAY_MS = 30;
  MAX_TOTAL_RETRIES = 3;
  FLOW_READ_REG = 34; // 0x22 (유량계 데이터 시작 주소)
var
  FlowData: array[0..1] of Word; // 2 워드 (32비트)
  EcPhData: array[0..3] of Word; // 2 워드 (EC 1 워드, PH 1 워드)
  WkTtl: string;
  SFlow: TIdTCPClient;
  SensorData: TTPFlow;
  Success: Boolean;
  TotalRetryCount: Integer;
  i, Uid, GroupIdx: Integer;
begin
  Result := False;
  WkTtl := Sensor.TAG_NAME + ' (' + Sensor.IP_ADDR + ')';

  if Sensor.NetError then
  begin
    SendLogEvent(etInfo, WkTtl + ' : Skipped due to network error', '');
    Exit;
  end;

  SFlow := TIdTCPClient.Create(nil);
  try
    sFlow.Host := Sensor.IP_ADDR;
    sFlow.Port := Sensor.TAG_PORT;
    sFlow.ConnectTimeout := 5000;
    sFlow.ReadTimeout := 3000;

    try
      sFlow.Connect;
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
      if Sensor.TAG_TYPE = 4 then    // Flow
      begin

        FillChar(FlowData, SizeOf(FlowData), 0);
        SensorData.TblName := Sensor.TBL_NAME;

        Uid := Sensor.TAG_ID;
        GroupIdx := Sensor.TAG_GROUP;

        Success := ReadModbusRegisters(SFlow, MODBUS_READ_HOLDING, Uid, $22, 2, FlowData, WkTtl);

        if Success then
        begin
          MapFlowData(FTmpFlow, FlowData, Sensor.TBL_NAME, CycleTimestamp, Sensor.TAG_GROUP, Sensor.TAG_ID);
          SendLogEvent(etData, WkTtl + ' : Flow Read Success', '');

          Dm.DataErr := False;
          Synchronize(PnDataErr);
          Dm.TcpErr_Cnt := 0;
          Sensor.ERRCNT := 0;
          Result := True;
          Break;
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

      if Sensor.TAG_TYPE = 11 then    // Flow
      begin

        FillChar(EcPhData, SizeOf(EcPhData), 0);
        SensorData.TblName := Sensor.TBL_NAME;

        Uid := Sensor.TAG_ID;
        GroupIdx := Sensor.TAG_GROUP;

        Success := ReadModbusRegisters(SFlow, MODBUS_READ_INPUT, Uid, 1, 2, EcPhData, WkTtl);

        if Success then
        begin
          MapFlowData(FTmpFlow, EcPhData, Sensor.TBL_NAME, CycleTimestamp, Sensor.TAG_GROUP, Sensor.TAG_ID);
          SendLogEvent(etData, WkTtl + ' : EC/PH Read Success', '');

          Dm.DataErr := False;
          Synchronize(PnDataErr);
          Dm.TcpErr_Cnt := 0;
          Sensor.ERRCNT := 0;
          Result := True;
          Break;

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
    if sFlow.Connected then
      sFlow.Disconnect;
    sFlow.Free;
  end;
end;

procedure TTh_Manager.MapFlowData(var SensorData: TTPFlow; const Data: array of Word;
  const TblName: string; const RecTime: TDateTime; GroupIdx, Uid: Integer);
begin
  // 기본 정보는 최초 1회만 세팅 (조건부 초기화 가능)
  if SensorData.TblName = '' then
  begin
    SensorData.TblName := TblName;
    SensorData.Rec := RecTime;
  end;

  case Uid of
    3: // TEMP1, TEMP2, TEMP3, TEMP4, TEMP5
       case GroupIdx of
         2: SensorData.FLOW1 := WordsToFloat(Data[0], Data[1]);
         3: SensorData.FLOW2 := WordsToFloat(Data[0], Data[1]);
         4: SensorData.FLOW3 := WordsToFloat(Data[0], Data[1]);
         5: SensorData.FLOW4 := WordsToFloat(Data[0], Data[1]);
         6: SensorData.FLOW5 := WordsToFloat(Data[0], Data[1]);
       end;
    7: begin
         SensorData.EC := WordsToFloat(Data[0], Data[1]);
         SensorData.PH := WordsToFloat(Data[2], Data[3]);
       end;
  end;
end;



procedure TTh_Manager.OutputFlowDataToMemo(const FlowData: TTPFlow);
var
  Output: TStringList;
  Fields: array[1..7] of Single;
  FieldNames: array[1..7] of string;
  i: Integer;
  Line: string;
begin
  Output := TStringList.Create;
  try
    Output.Add('--- TTPTemp Data ---');
    Output.Add('Time : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', FlowData.Rec) +
               ' | TblName: ' + FlowData.TblName);

    // FLOW1 ~ FLOW 7 값 정리
    Fields[1] := FlowData.Flow1;  FieldNames[1] := 'FLOW1';
    Fields[2] := flowData.FLOW2;  FieldNames[2] := 'FLOW2';
    Fields[3] := flowData.FLOW3;  FieldNames[3] := 'FLOW3';
    Fields[4] := flowData.FLOW4;  FieldNames[4] := 'FLOW4';
    Fields[5] := flowData.FLOW5;  FieldNames[5] := 'FLOW5';
    Fields[6] := flowData.EC;  FieldNames[6] := 'EC';
    Fields[7] := flowData.PH;  FieldNames[7] := 'PH';

    Line := '';
    for i := 1 to 7 do
    begin
      Line := Line + Format('%s=%.2f', [FieldNames[i], Fields[i]]) + #9;

      if (i mod 5 = 0) or (i = 10) then
      begin
        Output.Add(Line.TrimRight);
        Line := '';
      end;
    end;

    Output.Add('----------------------');

    // MemoLog 출력
    Synchronize(
      procedure
      begin
        if Assigned(FMainForm) and (FMainForm is TMainF) then
          (FMainForm as TMainF).MemoLog.Lines.AddStrings(Output);
      end);
  finally
    Output.Free;
  end;
end;



end.
