unit Th_WorkEcPh;

interface

uses
  System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes, CommonLog,
  System.Generics.Collections, Vcl.Forms, SyncObjs, IdException, IdStack, Math,
  Uni, Data.DB, MemDS, DBAccess, UniProvider, MySQLUniProvider;

type

  TTh_EcPhWorker = class(TThread)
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
    procedure MapEcPhData(Sensor: PSensorInfo; const RecTime: TDateTime; const Ec, Ph: Single);

    procedure BuildWorkSensors;
    function  ProcessEcPhSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
    function  ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
//    procedure Event2Db_Local(const LogEvent: TLogEvent);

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
        SendLog(FLogProc, etError, 'EcPhWorker', 'InitConn: 로컬 DB 연결 실패', E.Message);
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
        SendLog(FLogProc, etError, 'EcPhWorker', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  FEventQry := TUniQuery.Create(nil);
end;

destructor TTh_EcPhWorker.Destroy;
begin
  FEventQry.Free;
  WConnL.Free;
  WConnR.Free;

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
    SendAndLog(FLogProc, etWarning, 'EcPhWorker',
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

procedure TTh_EcPhWorker.DoCycle(ACycleTime: TDateTime);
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
      SendAndLog(FLogProc, etInfo, 'EcPhWorker', 'Cycle started : ' + FormatDateTime('hh:nn:ss', ACycleTime),
          '', FEventQry, WConnL, WConnR);

      if Dm.FIpMap.TryGetValue(FIP, Info) then
        Info.IsAvailable := False;

      Client := TIdTCPClient.Create(nil);
      try
        for i := 0 to High(FWorkSensors) do
        begin
          if Terminated or FStopCycle then
          begin
            SendAndLog(FLogProc, etWarning, 'EcPhWorker', 'Cycle stopped by termination or timeout', '',
              FEventQry, WConnL, WConnR);
            Break;
          end;

          Sensor := FWorkSensors[i];
          SuccessNet := ConnectSensor(Sensor, Client);

          if not SuccessNet then
          begin
            Sensor^.NetError := True;
            Inc(Sensor^.ERRCNT);
            SendAndLog(FLogProc, etError, 'EcPhWorker', Format('Sensor [%s] connection failed', [Sensor^.TAG_NAME]), '',
              FEventQry, WConnL, WConnR);
            Continue;
          end;

          Sensor^.NetError := False;
          SendAndLog(FLogProc, etInfo, 'EcPhWorker', Format('Sensor [%s] connected', [Sensor^.TAG_NAME]), '',
            FEventQry, WConnL, WConnR);

          SuccessData := ProcessEcPhSensor(Sensor, Client);

          if SuccessData then
          begin
            Sensor^.ERRCNT := 0;
            Sensor^.NetError := False;
          end
          else
            Inc(Sensor^.ERRCNT);

          SendAndLog(FLogProc, etInfo, 'EcPhWorker',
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
          SendAndLog(FLogProc, etReport, 'EcPhWorker', Format('[%s] Network marked as available', [FIP]), '',
            FEventQry, WConnL, WConnR);
        end
        else
        begin
          Inc(Info.RetryCount);
          Info.LastFailedTime := Now;
          Info.IsAvailable := False;
          SendAndLog(FLogProc, etError, 'EcPhWorker', Format('[%s] Network marked as unavailable [Retry=%d]',
            [FIP, Info.RetryCount]), '', FEventQry, WConnL, WConnR);
        end;
        Dm.FIpMap[FIP] := Info;
      end;

    except
      on E: Exception do
        SendAndLog(FLogProc, etError, 'EcPhWorker', 'Unhandled exception in DoCycle', E.Message,
          FEventQry, WConnL, WConnR);
    end;
  finally
    FCompleteEvent.SetEvent;
  end;
end;

function TTh_EcPhWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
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
        SendAndLog(FLogProc, etWarning, 'EcPhWorker',
          Format('%s Connect failed [%d/%d]', [WkTtl, RetryCount, MAX_CONNECT_RETRIES]),
          E.Message, FEventQry, WConnL, WConnR);

        if RetryCount >= MAX_CONNECT_RETRIES then
        begin
          SendAndLog(FLogProc, etError, 'EcPhWorker',
            Format('%s connection failed after %d retries', [WkTtl, MAX_CONNECT_RETRIES]), '',
              FEventQry, WConnL, WConnR);
          Exit(False);
        end;

        Sleep(RETRY_DELAY_MS);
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
    sleep(100);

    if Success then
    begin
      Ec1 := Data1[0];
      Ph1 := Data1[1] / 100;

//      if (Ec1 > MeaRange.EcMin) or (Ec1 < MeaRange.EcMax) then
//        Ec1 := MeaRange.EcMin;

//      if (Ph1 > MeaRange.PhMin) or (Ph1 < MeaRange.PhMax) then
//        Ph1 := MeaRange.PhMin;

      Sensor^.ERRCNT := 0;
//      MapEcPhData(Sensor, FCycleTimestamp, Ec1, Ph1);

      SendAndLog(FLogProc, etData, 'EcPhWorker', Format('%s Data Read Success', [WkTtl]),
        Format('Ec: %.0f, Ph :%.2f ',[Ec1, Ph1]), FEventQry, WConnL, WConnR);
      Result := True;
      Break;
    end
    else
    begin
      Ec1 := NaN;
      Ph1 := Nan;
      SendAndLog(FLogProc, etWarning, 'TempWorker', Format('%s  Read Failed (Retry %d)', [WkTtl, RetryCount + 1]),
        '', FEventQry, WConnL, WConnR);
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;

  // 성공 여부와 관계없이 MapTempData는 항상 호출
  MapEcPhData(Sensor, FCycleTimestamp, Ec1, Ph1);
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
        SendAndLog(FLogProc, etError, 'ElecWorker',
          Format('%s: SocketError - %s (Retry %d)', [WkTtl, E.Message, RetryCount + 1]), '',
            FEventQry, WConnL, WConnR);

        try
          if Client.Connected then
            Client.Disconnect;
        except
          on E2: Exception do
            SendAndLog(FLogProc, etWarning, 'TempWorker', WkTtl + ' Disconnect Error', E2.Message,
              FEventQry, WConnL, WConnR);
        end;
      end;

      on E: EIdException do
      begin
        Inc(RetryCount);
        SendAndLog(FLogProc, etError, 'ElecWorker', WkTtl + ' Indy Exception: ', E.Message,
          FEventQry, WConnL, WConnR);
        Sleep(DELAY_MS);
      end;

      on E: Exception do
      begin
        Inc(RetryCount);
//        SendAndLog(etError, 'ElecWorker', Format('ReadRegisters Exception %s: %s (Retry %d)', [WkTtl, E.Message, RetryCount]),'');
        SendAndLog(FLogProc, etError, 'ElecWorker',
                         Format('%s: ReadRegisters(Sensor) Exception (Retry %d)', [WkTtl, RetryCount]), E.Message,
                           FEventQry, WConnL, WConnR);
        Sleep(DELAY_MS);
      end;
    end;
  end;
end;

function TTh_EcPhWorker.GetCompleteEvent: TEvent;
begin
  Result := FCompleteEvent;
end;

procedure TTh_EcPhWorker.ResetCompleteEvent;
begin
  FCompleteEvent.ResetEvent;
end;

{
procedure TTh_EcPhWorker.Event2Db_Local(const LogEvent: TLogEvent);
var
  eCls: string;
begin
  if LogEvent.EventType = etData then Exit;

  case LogEvent.EventType of
    etError:   eCls := 'Error';
    etWarning: eCls := 'Warn';
    etInfo:    eCls := 'Info';
    etReport:  eCls := 'Report';
  else
    Exit;
  end;

  // SQL 및 파라미터 설정 (1회만)
  FEventQry.Close;
  FEventQry.SQL.Text :=
    'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
    'VALUES (:evtime, :evcls, :evsrc, :evrem)';

  FEventQry.ParamByName('evtime').AsDateTime := LogEvent.Timestamp;
  FEventQry.ParamByName('evcls').AsString := eCls;
  FEventQry.ParamByName('evsrc').AsString := LogEvent.Source;
  FEventQry.ParamByName('evrem').AsString := LogEvent.Message;

  // Local DB 기록
  if Assigned(WConnL) and WConnL.Connected then
  begin
    try
      FEventQry.Connection := WConnL;
      FEventQry.ExecSQL;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'Event2Db', 'Local DB 저장 실패', E.Message);
    end;
  end;

  // Remote DB 기록
  if Assigned(WConnR) and WConnR.Connected then
  begin
    try
      FEventQry.Connection := WConnR;
      FEventQry.ExecSQL;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'Event2Db', 'Remote DB 저장 실패', E.Message);
    end;
  end;
end;


procedure TTh_EcPhWorker.SendLog(EventType: TLogEventType;
    const Source, Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, Source, Msg, Data));
end;


procedure TTh_EcPhWorker.SendAndLog(EventType: TLogEventType;
  const Source, Msg, Data: string);
var
  E: TLogEvent;
begin
  E := TLogEvent.Create(EventType, Source, Msg, Data);
  SendLog(EventType, Source, Msg, Data); // 화면/파일 로그
  Event2Db_Local(E);                     // DB 기록
end;
}

end.

