unit Th_WorkTemp;

interface

uses
  System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes, CommonLog,
  System.Generics.Collections, Vcl.Forms, SyncObjs;

type
  PSensorInfo = ^TSensorInfo;

  TTh_TempWorker = class(TThread)
  private
    FMainForm: TForm;
    FIP: string;
    FLogProc: TLogProc;
    FCycleTimestamp: TDateTime;
    FCompleteEvent: TEvent;
    FWorkSensors: TArray<PSensorInfo>;
    FStopCycle: Boolean;

    procedure DoCycle(ACycleTime: TDateTime);
    procedure SendLog(EventType: TLogEventType; const Source, Msg, Data: string);
    function ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;

    procedure MapTempData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: single);
    procedure MapFlowData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: single);

    procedure BuildWorkSensors;
    function ProcessTempSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
    function ProcessFlowSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
    function ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;

  protected
    procedure Execute; override;
  public
    constructor Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);reintroduce;
    destructor Destroy; override;
    property IP: string read FIP; // FIP에 대한 읽기 전용 속성 추가

    function GetCompleteEvent: TEvent;
    procedure ResetCompleteEvent;

    procedure TriggerCycle(ACycleTime: TDateTime);
    property CompleteEvent: TEvent read FCompleteEvent;
    procedure StopCycle;
  end;

implementation

uses
  DtMdl, Yj_006u, ModbusUtils, Th_Manager;

constructor TTh_TempWorker.Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FCompleteEvent := TEvent.Create(nil, True, False, ''); // 수동 리셋, 비신호 상태
  FMainForm := AMainForm;

  FIP := AIP;
  FLogProc := ALogProc;
  FStopCycle := False;

  FCompleteEvent := TEvent.Create(nil, True, False, '');
  BuildWorkSensors;
end;

destructor TTh_TempWorker.Destroy;
begin
  FCompleteEvent.Free;
  inherited;
end;

procedure TTh_TempWorker.StopCycle;
begin
  FStopCycle := True;
end;

procedure TTh_TempWorker.BuildWorkSensors;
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
end;

procedure TTh_TempWorker.Execute;
begin
  while not Terminated do
    Sleep(1000);
end;

procedure TTh_TempWorker.TriggerCycle(ACycleTime: TDateTime);
var
  Info: TIpStatusInfo;
begin
  if not Dm.FIpMap.TryGetValue(FIP, Info) then Exit;

  if not (Info.IsAvailable or (Info.RetryCount > 0)) then
  begin
    SendLog(etWarning, 'TempWorker',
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

procedure TTh_TempWorker.DoCycle(ACycleTime: TDateTime);
var
  i: Integer;
  Sensor: PSensorInfo;
  SuccessNet, SuccessData: Boolean;
  Info: TIpStatusInfo;
  AnySuccess: Boolean;

  Client: TIdTCPClient;
  RetryCount, ConnectErr: Integer;
  WkTtl: string;

begin
  FCycleTimestamp := ACycleTime;
  SendLog(etReport, 'TempWorker', 'Cycle started', FormatDateTime('hh:nn:ss', ACycleTime));

// 시간 초과 대비
  if Dm.FIpMap.TryGetValue(FIP, Info) then
    Info.IsAvailable := False;

  Client := TIdTCPClient.Create(nil);

  try

    for i := 0 to High(FWorkSensors) do
    begin
      if FStopCycle or Terminated then // 중지 플래그 확인
      begin
        SendLog(etWarning, 'TempWorker', 'Cycle stopped due to timeout or termination', '');
        Break;
      end;

      Sensor := FWorkSensors[i];
      SuccessNet := ConnectSensor(Sensor, Client);

      if SuccessNet then
      begin
        Sensor^.NetError := False;
        SendLog(etReport, 'TempWorker',
                Format('Sensor [%s] connected successfully', [Sensor^.TAG_NAME]), '');
      end
      else
      begin
        Sensor^.NetError := True;
//        Inc(Sensor^.ERRCNT);
        SendLog(etError, 'TempWorker',
                Format('Sensor [%s] connection failed after retries', [Sensor^.TAG_NAME]), '');
        Continue;
      end;

      if Sensor^.ERRCNT >= 2 then
      begin
        if Dm.FIpMap.TryGetValue(Sensor^.IPADDR, Info) and Info.IsAvailable then
        begin
          // 네트워크는 복구된 상태이므로 ERRCNT 초기화하고 재시도 허용
          Sensor^.ERRCNT := 0;
          Sensor^.NetError := False;
          SendLog(etInfo, 'TempWorker',
                  Format('[%s][ID=%d] 네트워크 복구됨, 데이터 수집 재시도 시작', [Sensor^.IPADDR, Sensor^.TAG_ID]), '');
        end
        else
        begin
          SendLog(etWarning, 'TempWorker',
                  Format('[%s][ID=%d] Skipped due to errors', [Sensor^.IPADDR, Sensor^.TAG_ID]), '');
          Continue;
        end;
      end;

      SendLog(etReport, 'TempWorker',
            Format('After [%s][ID=%d][ErrCnt=%d]', [Sensor^.IPADDR, Sensor^.TAG_ID, Sensor^.ERRCNT]), '');
      if Sensor^.TAG_TYPE = 7 then
        SuccessData := ProcessTempSensor(Sensor, Client)
      else if Sensor^.TAG_TYPE = 4 then
        SuccessData := ProcessFlowSensor(Sensor, Client);

      if SuccessData then begin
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
    if Sensor^.NetError = false then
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
      SendLog(etReport, 'TempWorker',
              Format('[%s][ID=%d] Info.IsAvailable=True', [Sensor^.IPADDR, Sensor^.TAG_ID]), '');
    end
    else
    begin
      Inc(Info.RetryCount);
      Info.LastChecked := Now;
      Info.LastFailedTime := Now;
      Info.IsAvailable := False;
      SendLog(etError, 'TempWorker',
              Format('[%s][ID=%d] Info.IsAvailable=False', [Sensor^.IPADDR, Sensor^.TAG_ID]), '');
    end;
    Dm.FIpMap[FIP] := Info;
  end;

  // 완료 신호
  FCompleteEvent.SetEvent;
end;

function TTh_TempWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
  ConnectErr: Integer;
  WkTtl: string;
begin
  Result := False;
  ConnectErr := 0;
  WkTtl := Format('Sensor [%s]', [Sensor^.TAG_NAME]);

  Client.Host := Sensor^.IPADDR;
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
        SendLog(etError, 'TempWorker',
                Format(WkTtl + ' Connect failed [%d/%d]', [ConnectErr, 2]), E.Message);
        if ConnectErr >= 2 then
          Exit(False);
        Sleep(500);
      end;
    end;
  end;
end;

function TTh_TempWorker.ProcessTempSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
  Data1: array[0..1] of Word;
  Success: Boolean;
  RetryCount, ConnectErr: Integer;
  Info: TIpStatusInfo;
  WkTtl: string;
  temp1 : Single;
begin
  Result := False;
  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';

  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (not FStopCycle) do
  begin

    Success := ReadRegisters(Client, Sensor^.TAG_ID, 1, 1, Data1, WkTtl);

    if Success then
    begin
      temp1 := Data1[0] / 10;

      Sensor^.ERRCNT := 0;
      MapTempData(Sensor, FCycleTimestamp, temp1);

      SendLog(etData, 'TempWorker', Format('%s  Data Read Success >> %.2f ',[WkTtl, Temp1]), '');

      Result := True;
      Break;
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;
end;

function TTh_TempWorker.ProcessFlowSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
  Data1: array[0..1] of Word;
  Success: Boolean;
  RetryCount, ConnectErr: Integer;
  Info: TIpStatusInfo;
  WkTtl: string;
  temp1, temp2 : Single;
begin
  Result := False;
  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';

  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (not FStopCycle) do
  begin

    Success := ReadRegisters(Client, Sensor^.TAG_ID, $22, 2, Data1, WkTtl);

    if Success then
    begin
      temp1 := WordsToFloat(Data1[0], Data1[1]);

      Sensor^.ERRCNT := 0;
      MapFlowData(Sensor, FCycleTimestamp, temp1);

      SendLog(etData, 'TempWorker', Format('%s  Data Read Success >> %.2f ',[WkTtl, Temp1]), '');
      Result := True;
      Break;
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;
end;


procedure TTh_TempWorker.MapTempData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: single);
begin
  GTempData.TblName := Sensor^.TBL_NAME;
  GTempData.Rec := RecTime;

  case Sensor.TAG_ID of
    1: // TEMP1, TEMP3, TEMP5, TEMP7, TEMP9
      case Sensor.TAG_GROUP of
        2: Dm.SetTempValue(1,Data1);
        3: Dm.SetTempValue(3,Data1);
        4: Dm.SetTempValue(5,Data1);
        5: Dm.SetTempValue(7,Data1);
        6: Dm.SetTempValue(9,Data1);
      end;
    2: // TEMP2, TEMP4, TEMP6, TEMP8, TEMP10
      case Sensor.TAG_GROUP of
        2: Dm.SetTempValue(2,Data1);
        3: Dm.SetTempValue(4,Data1);
        4: Dm.SetTempValue(6,Data1);
        5: Dm.SetTempValue(8,Data1);
        6: Dm.SetTempValue(10,Data1);
      end;
  end;
end;

procedure TTh_TempWorker.MapFlowData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: single);
begin
  GFlowData.TblName := Sensor^.TBL_NAME;
  GFlowData.Rec := RecTime;

  case Sensor.TAG_GROUP of
    2: Dm.SetFlowValue(1,Data1);
    3: Dm.SetFlowValue(2,Data1);
    4: Dm.SetFlowValue(3,Data1);
    5: Dm.SetFlowValue(4,Data1);
    6: Dm.SetFlowValue(5,Data1);
  end;
end;


function TTh_TempWorker.ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
  StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
var
  Request, Response: TIdBytes;
  i, ByteCount: Integer;
  CRCReceived, CRCCalc: Word;
  RetryCount: Integer;
begin
  Result := False;
  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not FStopCycle) and (not Terminated) do
  begin
    try
      Request := BuildModbusRequest(READ_HOLDING, SlaveID, StartReg, Count);
      Client.IOHandler.InputBuffer.Clear;
      Client.IOHandler.Write(Request);

      Client.IOHandler.ReadBytes(Response, 3, False);
      ByteCount := Response[2];
      Client.IOHandler.ReadBytes(Response, ByteCount + 2, True);

      CRCCalc := ModbusCRC16(Copy(Response, 0, Length(Response) - 2));
      CRCReceived := Response[Length(Response) - 2] + (Response[Length(Response) - 1] shl 8);

      if CRCCalc <> CRCReceived then
        Exit;

      for i := 0 to Count - 1 do
        Data[i] := (Response[3 + i * 2] shl 8) + Response[4 + i * 2];

      Result := True;
      Exit;
    except
      on E: Exception do
      begin
        Inc(RetryCount);
//        SendLog(etError, 'ReadRegisters', Format('%s: %s (Retry %d)', [WkTtl, E.Message, RetryCount]),'');
        SendLog(etError, 'TempWorker',
                         Format('%s: ReadRegisters(Sensor) Exception (Retry %d)', [WkTtl, RetryCount]),E.Message);
        Sleep(DELAY_MS);
      end;
    end;
  end;
end;

function TTh_TempWorker.GetCompleteEvent: TEvent;
begin
  Result := FCompleteEvent;
end;

procedure TTh_TempWorker.ResetCompleteEvent;
begin
  FCompleteEvent.ResetEvent;
end;

procedure TTh_TempWorker.SendLog(EventType: TLogEventType;
    const Source, Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, Source, Msg, Data));
end;


end.

