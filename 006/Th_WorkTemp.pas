unit Th_WorkTemp;

interface

uses
  System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes, CommonLog,
  System.Generics.Collections, Vcl.Forms, SyncObjs, IdException, IdStack, Math,
  uni, Data.DB, MemDS, DBAccess, UniProvider, MySQLUniProvider;

type
  TTh_TempWorker = class(TThread)
  private
    WConnL: TUniConnection;
    WConnR: TUniConnection;
    FEventQry: TUniQuery;

    FMainForm: TForm;
    FIP: string;
    FLogProc: TLogProc;
    FCycleTimestamp: TDateTime;
    FCompleteEvent: TEvent;
    FWorkSensors: TArray<PSensorInfo>;
    FStopCycle: Boolean;

    procedure DoCycle(ACycleTime: TDateTime);
//    procedure SendLog(EventType: TLogEventType; const Source, Msg, Data: string);
    function ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;

    procedure MapTempData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: single);
    procedure MapFlowData(Sensor: PSensorInfo; const RecTime: TDateTime; const DataA, DataS: single);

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
    property  CompleteEvent: TEvent read FCompleteEvent;

    function  GetCompleteEvent: TEvent;
    procedure ResetCompleteEvent;
    procedure TriggerCycle(ACycleTime: TDateTime);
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
        SendLog(FLogProc, etError, 'TempWorker', 'InitConn: 로컬 DB 연결 실패', E.Message);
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
        SendLog(FLogProc, etError, 'TempWorker', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  FEventQry := TUniQuery.Create(nil);

end;

destructor TTh_TempWorker.Destroy;
begin
  FEventQry.Free;
  WConnL.Free;
  WConnR.Free;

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
    SendAndLog(FLogProc, etWarning, 'TempWorker',
      Format('수집 스킵됨: IP=%s, IsAvailable=False, RetryCount=%d', [FIP, Info.RetryCount]), '',
        FEventQry, WConnL, WConnR);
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
begin
  try
    try
      FCycleTimestamp := ACycleTime;
      SendAndLog(FLogProc, etInfo, 'TempWorker', 'Cycle started : ' + FormatDateTime('hh:nn:ss', ACycleTime),
        '', FEventQry, WConnL, WConnR);

      if Dm.FIpMap.TryGetValue(FIP, Info) then
        Info.IsAvailable := False;

      Client := TIdTCPClient.Create(nil);
      try
        for i := 0 to High(FWorkSensors) do
        begin
          if Terminated or FStopCycle then
          begin
            SendAndLog(FLogProc, etWarning, 'TempWorker', 'Cycle stopped by termination or timeout', '',
              FEventQry, WConnL, WConnR);
            Break;
          end;

          Sensor := FWorkSensors[i];
          SuccessNet := ConnectSensor(Sensor, Client);

          if not SuccessNet then
          begin
            Sensor^.NetError := True;
            Inc(Sensor^.ERRCNT);
            SendAndLog(FLogProc, etError, 'TempWorker', Format('Sensor [%s] connection failed', [Sensor^.TAG_NAME]), '',
              FEventQry, WConnL, WConnR);
            Continue;
          end;

          Sensor^.NetError := False;
          SendAndLog(FLogProc, etInfo, 'TempWorker', Format('Sensor [%s] connected', [Sensor^.TAG_NAME]), '',
            FEventQry, WConnL, WConnR);

          // 수집 조건: TAG_TYPE 4 = Flow, 7 = Temp
          if Sensor^.TAG_TYPE = 7 then
            SuccessData := ProcessTempSensor(Sensor, Client)
          else if Sensor^.TAG_TYPE = 4 then
            SuccessData := ProcessFlowSensor(Sensor, Client)
          else
            SuccessData := False;

          if SuccessData then
          begin
            Sensor^.ERRCNT := 0;
            Sensor^.NetError := False;
          end
          else
            Inc(Sensor^.ERRCNT);

          SendAndLog(FLogProc, etInfo, 'TempWorker',
            Format('After processing [%s][ID=%d][ErrCnt=%d]', [Sensor^.IPADDR, Sensor^.TAG_ID, Sensor^.ERRCNT]), '',
              FEventQry, WConnL, WConnR);

          if Client.Connected then
            Client.Disconnect;
        end;
      finally
        Client.Free;
      end;

      // IP 상태 갱신
      AnySuccess := False;
      for i := 0 to High(FWorkSensors) do
        if FWorkSensors[i]^.ERRCNT = 0 then
        begin
          AnySuccess := True;
          Break;
        end;

      if Dm.FIpMap.TryGetValue(FIP, Info) then
      begin
        Info.LastChecked := Now;
        if AnySuccess then
        begin
          Info.IsAvailable := True;
          Info.RetryCount := 0;
          SendAndLog(FLogProc, etReport, 'TempWorker', Format('[%s] Network marked as available', [FIP]), '',
            FEventQry, WConnL, WConnR);
        end
        else
        begin
          Inc(Info.RetryCount);
          Info.LastFailedTime := Now;
          Info.IsAvailable := False;
          SendAndLog(FLogProc, etError, 'TempWorker', Format('[%s] Network marked as unavailable [Retry=%d]',
          [FIP, Info.RetryCount]), '', FEventQry, WConnL, WConnR);
        end;
        Dm.FIpMap[FIP] := Info;
      end;

    except
      on E: Exception do
        SendAndLog(FLogProc, etError, 'TempWorker', 'Unhandled exception in DoCycle', E.Message,
          FEventQry, WConnL, WConnR);
    end;
  finally
    FCompleteEvent.SetEvent;
  end;
end;

function TTh_TempWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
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
        Client.Disconnect(True);

      Client.Connect;
      Result := True;
      Exit;
    except
      on E: Exception do
      begin
        Inc(RetryCount);
        SendAndLog(FLogProc, etWarning, 'TempWorker',
          Format('%s Connect failed [%d/%d]', [WkTtl, RetryCount, MAX_CONNECT_RETRIES]),
          E.Message,  FEventQry, WConnL, WConnR);

        if RetryCount >= MAX_CONNECT_RETRIES then
        begin
          SendAndLog(FLogProc, etError, 'TempWorker',
            Format('%s connection failed after %d retries', [WkTtl, MAX_CONNECT_RETRIES]), '',
              FEventQry, WConnL, WConnR);
          Exit(False);
        end;

        Sleep(RETRY_DELAY_MS);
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
    sleep(100);

    if Success then
    begin
      temp1 := Data1[0] / 10;
//      if (temp1 > MeaRange.TmpMin) or (temp1 < MeaRange.TmpMax) then
//        temp1 := MeaRange.TmpMin;
      if (temp1 > MeaRange.TmpMax) then
         temp1 := NaN;

      Sensor^.ERRCNT := 0;

      SendAndLog(FLogProc, etData, 'TempWorker', Format('%s  Data Read Success',[WkTtl]),
        Format('%.2f ',[Temp1]), FEventQry, WConnL, WConnR);

      Result := True;
      Break;
    end
    else
    begin
      Temp1 := NaN;
      SendAndLog(FLogProc, etWarning, 'TempWorker', Format('%s  Read Failed (Retry %d)', [WkTtl, RetryCount + 1]), '',
        FEventQry, WConnL, WConnR);
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;

  // 성공 여부와 관계없이 MapTempData는 항상 호출
  MapTempData(Sensor, FCycleTimestamp, Temp1);

end;

function TTh_TempWorker.ProcessFlowSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
  Data1: array[0..3] of Word;
  Success: Boolean;
  RetryCount, ConnectErr: Integer;
  Info: TIpStatusInfo;
  WkTtl: string;
  SFlow, AFlow : Single;
  IntVal: Cardinal;

  HexStr: string;
  i: Integer;
  HiB, LoB: Byte;
begin
  Result := False;
  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';

  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not Terminated) and (not FStopCycle) do
  begin

    Success := ReadRegisters(Client, Sensor^.TAG_ID, $20, 4, Data1, WkTtl);
    sleep(100);

    if Success then
    begin

//      HexStr := '';
//      for i := 0 to High(Data1) do
//      begin
//        HexStr := HexStr + IntToHex((Data1[i] shr 8) and $FF, 2) + ' ';
//        HexStr := HexStr + IntToHex(Data1[i] and $FF, 2);
//        if i < High(Data1) then
//          HexStr := HexStr + ' ';
//      end;
//      SendAndLog(FLogProc, etInfo, 'Received Flow Data', Format('%s ReadRegisters HEX: %s', [WkTtl, HexStr]), '',
//        FEventQry, WConnL, WConnR);

      IntVal := WordsToCardinal(Data1[3], Data1[2]);
      AFlow := IntVal / 100;
//      if (AFlow > MeaRange.FlaMin) or (AFlow < MeaRange.FlaMax) then
//        AFlow := MeaRange.FlaMin;

      IntVal := WordsToCardinal(Data1[1], Data1[0]);
      SFlow := IntVal / 10;
//      if (SFlow > MeaRange.FlrMin) or (SFlow < MeaRange.FlrMax) then
//        SFlow := MeaRange.FlrMin;

      Sensor^.ERRCNT := 0;
//      MapFlowData(Sensor, FCycleTimestamp, AFlow, SFlow);

      SendAndLog(FLogProc, etData, 'TempWorker', Format('%s  Data Read Success',[WkTtl]),
        Format('%.2f ',[SFlow]), FEventQry, WConnL, WConnR);

      Result := True;
      Break;
    end
    else
    begin
      AFlow := NaN;
      SFlow := NaN;

      SendAndLog(FLogProc, etWarning, 'TempWorker', Format('%s  Read Failed (Retry %d)', [WkTtl, RetryCount + 1]), '',
        FEventQry, WConnL, WConnR);
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;

  // 성공 여부와 관계없이 MapTempData는 항상 호출
  MapFlowData(Sensor, FCycleTimestamp, AFlow, SFlow);
end;


procedure TTh_TempWorker.MapTempData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: single);
begin
  GTempData.TblName := Sensor^.TBL_NAME;
  GTempData.Rec := RecTime;

  SendAndLog(FLogProc, etInfo, 'TempWorker', Format('MapTempData Data1 %d, %d Value = %.2f)',
    [Sensor.TAG_ID, Sensor.TAG_GROUP, Data1]), '', FEventQry, WConnL, WConnR);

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

procedure TTh_TempWorker.MapFlowData(Sensor: PSensorInfo; const RecTime: TDateTime; const DataA, DataS: single);
begin
  GFlowData.TblName := Sensor^.TBL_NAME;
  GFlowData.Rec := RecTime;

  case Sensor.TAG_GROUP of
    2: Dm.SetFlowValue(1,DataA, DataS);
    3: Dm.SetFlowValue(2,DataA, DataS);
    4: Dm.SetFlowValue(3,DataA, DataS);
    5: Dm.SetFlowValue(4,DataA, DataS);
    6: Dm.SetFlowValue(5,DataA, DataS);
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

      SetLength(Response, 3);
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
      on E: EIdSocketError do
      begin
        Inc(RetryCount);
        SendAndLog(FLogProc, etError, 'TempWorker',
          Format('%s: SocketError - %s (Retry %d)', [WkTtl, E.Message, RetryCount + 1]), '',
            FEventQry, WConnL, WConnR);

        try
          if Client.Connected then
          begin

            try
              Client.Disconnect;
            except
              on E2: Exception do
                SendAndLog(FLogProc, etWarning, 'TempWorker', WkTtl + ' Disconnect Error', E2.Message,
                  FEventQry, WConnL, WConnR);
            end;
          end;

        except

        end;
      end;

      on E: EIdException do
      begin
        Inc(RetryCount); // 누락된 부분 추가!
        SendAndLog(FLogProc, etError, 'TempWorker', Format('%s Indy Exception: ', [WkTtl]), E.Message,
          FEventQry, WConnL, WConnR);
        Sleep(DELAY_MS); // 타임아웃에 대한 딜레이도 부여
      end;

      on E: Exception do
      begin
        Inc(RetryCount);
//        SendAndLog(FLogProc, etError, 'ReadRegisters', Format('%s: %s (Retry %d)', [WkTtl, E.Message, RetryCount]),'');
        SendAndLog(FLogProc, etError, 'TempWorker',
                         Format('%s: ReadRegisters(Sensor) Exception (Retry %d)', [WkTtl, RetryCount]),E.Message,
                           FEventQry, WConnL, WConnR);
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

{
procedure TTh_TempWorker.SendLog(EventType: TLogEventType;
    const Source, Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, Source, Msg, Data));
end;
}

end.

