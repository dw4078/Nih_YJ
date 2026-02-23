unit Th_WorkEcPh;

interface

uses
  System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes, CommonLog,
  System.Generics.Collections, Vcl.Forms, SyncObjs;

type
  PSensorInfo = ^TSensorInfo;

  TTh_EcPhWorker = class(TThread)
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
    procedure MapEcPhData(Sensor: PSensorInfo; const RecTime: TDateTime; const Ec, Ph: Single);

    procedure BuildWorkSensors;
    function ProcessEcPhSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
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

constructor TTh_EcPhWorker.Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FCompleteEvent := TEvent.Create(nil, True, False, ''); // 수동 리셋, 비신호 상태
  FMainForm := AMainForm;
  FStopCycle := False;

  FIP := AIP;
  FLogProc := ALogProc;

  FCompleteEvent := TEvent.Create(nil, True, False, '');
  BuildWorkSensors;
end;

destructor TTh_EcPhWorker.Destroy;
begin
  FCompleteEvent.Free;
  inherited;
end;

procedure TTh_EcPhWorker.StopCycle;
begin
  FStopCycle := True;
end;

procedure TTh_EcPhWorker.BuildWorkSensors;
var
  i: Integer;
  EcPhList: TList<PSensorInfo>;
begin
  EcPhList := TList<PSensorInfo>.Create;
  try
    for i := 0 to High(Dm.Sensors) do
      if Dm.Sensors[i].IPADDR = FIP then
        EcPhList.Add(@Dm.Sensors[i]);
    FWorkSensors := EcPhList.ToArray;
  finally
    EcPhList.Free;
  end;
end;

procedure TTh_EcPhWorker.Execute;
begin
  while not Terminated do
    Sleep(1000);
end;

procedure TTh_EcPhWorker.TriggerCycle(ACycleTime: TDateTime);
var
  Info: TIpStatusInfo;
begin
  if not Dm.FIpMap.TryGetValue(FIP, Info) then Exit;

  if not (Info.IsAvailable or (Info.RetryCount > 0)) then
  begin
    SendLog(etWarning, 'EcPhWorker',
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

procedure TTh_EcPhWorker.DoCycle(ACycleTime: TDateTime);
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
  SendLog(etReport, 'EcPhWorker', 'Cycle started', FormatDateTime('hh:nn:ss', ACycleTime));

  if Dm.FIpMap.TryGetValue(FIP, Info) then
    Info.IsAvailable := False;

  Client := TIdTCPClient.Create(nil);

  try

    for i := 0 to High(FWorkSensors) do
    begin
      if FStopCycle or Terminated then // 중지 플래그 확인
      begin
        SendLog(etWarning, 'EcPhWorker', 'Cycle stopped due to timeout or termination', '');
        Break;
      end;

      Sensor := FWorkSensors[i];
      SuccessNet := ConnectSensor(Sensor, Client);

      if SuccessNet then
      begin
        Sensor^.NetError := False;
        SendLog(etReport, 'EcPhWorker',
                Format('Sensor [%s] connected successfully', [Sensor^.TAG_NAME]), '');
        // 추가 작업 (예: 데이터 읽기)
      end
      else
      begin
        Sensor^.NetError := True;
//        Inc(Sensor^.ERRCNT);
        SendLog(etError, 'EcPhWorker',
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
          SendLog(etInfo, 'EcPhWorker',
                  Format('[%s][ID=%d] 네트워크 복구됨, 데이터 수집 재시도 시작', [Sensor^.IPADDR, Sensor^.TAG_ID]), '');
        end
        else
        begin
          SendLog(etWarning, 'EcPhWorker',
                  Format('[%s][ID=%d] Skipped due to errors', [Sensor^.IPADDR, Sensor^.TAG_ID]), '');
          Continue;
        end;
      end;

//    SendLog(etInfo, 'EcPhWorker',
//            Format('After [%s][ID=%d][ErrCnt=%d]', [Sensor^.IPADDR, Sensor^.TAG_ID, Sensor^.ERRCNT]), '');
      SuccessData := ProcessEcPhSensor(Sensor, Client);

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
      SendLog(etReport, 'EcPhWorker',
              Format('[%s][ID=%d] Info.IsAvailable=True', [Sensor^.IPADDR, Sensor^.TAG_ID]), '');
    end
    else
    begin
      Inc(Info.RetryCount);
      Info.LastChecked := Now;
      Info.LastFailedTime := Now;
      Info.IsAvailable := False;
      SendLog(etError, 'EcPhWorker',
              Format('[%s][ID=%d] Info.IsAvailable=False', [Sensor^.IPADDR, Sensor^.TAG_ID]), '');
    end;
    Dm.FIpMap[FIP] := Info;
  end;

  // 완료 신호
  FCompleteEvent.SetEvent;
end;

function TTh_EcPhWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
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
        SendLog(etError, 'EcPhWorker',
                Format(WkTtl + ' Connect failed [%d/%d]', [ConnectErr, 2]), E.Message);
        if ConnectErr >= 2 then
          Exit(False);
        Sleep(500);
      end;
    end;
  end;
end;

function TTh_EcPhWorker.ProcessEcPhSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
  Data1: array[0..1] of Word;
  Success: Boolean;
  RetryCount, ConnectErr: Integer;
  Info: TIpStatusInfo;
  ElecData: TTPElec;
  WkTtl: string;
  Ec1, Ph1 : Single;
begin
  Result := False;
  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';

  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (not FStopCycle) do
  begin

    Success := ReadRegisters(Client, Sensor^.TAG_ID, 1, 2, Data1, WkTtl);

    if Success then
    begin
      Ec1 := Data1[0];
      Ph1 := Data1[1] / 100;

      Sensor^.ERRCNT := 0;
      MapEcPhData(Sensor, FCycleTimestamp, Ec1, Ph1);

      SendLog(etData, 'EcPhWorker', Format('%s Data Read Success >> Ec: %.0f, Ph :%.2f ',[WkTtl, Ec1, Ph1]), '');
      Result := True;
      Break;
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;
end;

procedure TTh_EcPhWorker.MapEcPhData(Sensor: PSensorInfo; const RecTime: TDateTime; const Ec, Ph: Single);
begin
  GFlowData.TblName := Sensor^.TBL_NAME;
  GFlowData.Rec := RecTime;

  GFlowData.EC := Ec;
  GFlowData.PH := Ph;
end;


function TTh_EcPhWorker.ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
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
      Request := BuildModbusRequest(READ_INPUT, SlaveID, StartReg, Count);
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
//        SendLog(etError, 'ElecWorker', Format('ReadRegisters Exception %s: %s (Retry %d)', [WkTtl, E.Message, RetryCount]),'');
        SendLog(etError, 'ElecWorker',
                         Format('%s: ReadRegisters(Sensor) Exception (Retry %d)', [WkTtl, RetryCount]),E.Message);
        Sleep(DELAY_MS);
      end;
    end;
  end;
end;

procedure TTh_EcPhWorker.SendLog(EventType: TLogEventType;
    const Source, Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, Source, Msg, Data));
end;

function TTh_EcPhWorker.GetCompleteEvent: TEvent;
begin
  Result := FCompleteEvent;
end;

procedure TTh_EcPhWorker.ResetCompleteEvent;
begin
  FCompleteEvent.ResetEvent;
end;

end.

