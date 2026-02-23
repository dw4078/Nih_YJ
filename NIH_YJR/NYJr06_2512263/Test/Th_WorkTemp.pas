unit Th_WorkTemp;

interface

uses
  Windows, System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes, CommonLog,
  System.Generics.Collections, Vcl.Forms, SyncObjs, IdException, IdStack, Math,
  uni, Data.DB, MemDS, DBAccess, UniProvider, MySQLUniProvider, System.Threading;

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

    procedure DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
    function ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;

    procedure MapTempData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: single);
    procedure MapFlowData(Sensor: PSensorInfo; const RecTime: TDateTime; const DataA, DataS: single);

    procedure BuildWorkSensors;
    function ProcessTempSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
    function ProcessFlowSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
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
    procedure TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
    procedure StopCycle;
  end;

implementation

uses
  DtMdl, YjMain, ModbusUtils, Th_Manager;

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

procedure TTh_TempWorker.TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
var
  Info: TIpStatusInfo;
  CaptureTime: TDateTime;
begin
  // 권장 A: Manager IP-Probe 제거에 따른 Worker 단일 connect
  // - 실제 접속 실패/성공 판단 및 ErrCnt 마킹은 DoCycle에서 수행

  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etInfo, 'TempWorker',
      Format('IP [%s] → 사용 가능한 센서 없음', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  if Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    if Info.RetryCount < 0 then
    begin
      SendLog(FLogProc, etWarning, 'TempWorker',
        Format('수집 스킵됨: IP=%s, RetryCount=%d', [FIP, Info.RetryCount]), '');
      FCompleteEvent.SetEvent;
      Exit;
    end;
  end;

  FStopCycle := False;
  FCompleteEvent.ResetEvent;
  CaptureTime := ACycleTime;

  TTask.Run(
    procedure
    begin
      try
        try
          if not Terminated then
            DoCycle(CaptureTime, IsRetry);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'TempWorker', 'DoCycle 예외', E.Message);
        end;
      finally
        FCompleteEvent.SetEvent;
      end;
    end);
end;

procedure TTh_TempWorker.DoCycleprocedure TTh_TempWorker.DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
var
  i: Integer;
  Sensor: PSensorInfo;
  Info: TIpStatusInfo;
  AnySuccess: Boolean;
  Client: TIdTCPClient;
begin
  FCycleTimestamp := ACycleTime;

  // ★ DoCycle 시작 로그 (ElecWorker와 같은 포맷, DB에 남기기 위해 etInfo 사용)
  SendLog(FLogProc, etInfo, 'TempWorker',
    Format('DoCycle:  %s Cycle started: %s',
      [FIP, FormatDateTime('hh:nn:ss', ACycleTime)]),
    '');

  // ★ 이중 보호: 런타임에 전부 비활성화되었으면 즉시 종료
  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etInfo, 'TempWorker',
      Format('IP [%s] → 사용 가능한 센서 없음', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  AnySuccess := False;

  // 1차 수집 시작 시: 이번 주기 ErrCnt 초기화(사용 센서만)
  if not IsRetry then
    for i := 0 to High(FWorkSensors) do
      if FWorkSensors[i]^.TAG_USE then
      begin
        FWorkSensors[i]^.ERRCNT := 0;
        FWorkSensors[i]^.NetError := False;
      end;

  Client := TIdTCPClient.Create(nil);
  try
    // IP 단위 connect 1회
    Client.Host := FIP;
    Client.Port := 0;
    for i := 0 to High(FWorkSensors) do
      if FWorkSensors[i]^.TAG_USE then
      begin
        Client.Port := FWorkSensors[i]^.TAG_PORT;
        Break;
      end;

    Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
    Client.ReadTimeout    := READ_TIMEOUT_MS;
    if Assigned(Client.IOHandler) then
      Client.IOHandler.ReadTimeout := READ_TIMEOUT_MS;

    try
      if Client.Connected then Client.Disconnect;
      Client.Connect;
    except
      on E: Exception do
      begin
        // IP 접속 실패: 이 IP 소속 사용 센서 전체를 실패로 마킹
        for i := 0 to High(FWorkSensors) do
          if FWorkSensors[i]^.TAG_USE then
          begin
            Inc(FWorkSensors[i]^.ERRCNT);
            FWorkSensors[i]^.NetError := True;
          end;

        SendLog(FLogProc, etError, 'TempWorker',
          Format('IP [%s] 접속 실패 → 센서 전체 ErrCnt 마킹 후 종료', [FIP]),
          E.Message);
        Exit;
      end;
    end;

    for i := 0 to High(FWorkSensors) do
    begin
      if Terminated or FStopCycle then
      begin
        SendLog(FLogProc, etWarning, 'TempWorker', 'Cycle stopped by termination or timeout', '');
        Break;
      end;

      Sensor := FWorkSensors[i];

      if not Sensor^.TAG_USE then
        Continue;

      // 2차 수집: 1차에서 실패한 센서만 재시도
      if IsRetry and (Sensor^.ERRCNT = 0) then
        Continue;

      if Sensor^.TAG_TYPE = 7 then
      begin
        if ProcessTempSensor(Sensor, Client, IsRetry) then
        begin
          Sensor^.ERRCNT := 0;
          Sensor^.NetError := False;
          AnySuccess := True;
        end
        else
        begin
          Inc(Sensor^.ERRCNT);
          Sensor^.NetError := True;
        end;
      end
      else if Sensor^.TAG_TYPE = 4 then
      begin
        if ProcessFlowSensor(Sensor, Client, IsRetry) then
        begin
          Sensor^.ERRCNT := 0;
          Sensor^.NetError := False;
          AnySuccess := True;
        end
        else
        begin
          Inc(Sensor^.ERRCNT);
          Sensor^.NetError := True;
          // 기존 로직 유지: 유량 실패 시 사이클 중단
          FStopCycle := True;
          SendLog(FLogProc, etWarning, 'TempWorker', Format('%s Cycle interrupted due to failure', [FIP]), '');
          Break;
        end;
      end;
    end;

  finally
    try
      if Client.Connected then
        Client.Disconnect;
    except
    end;
    Client.Free;
  end;

//  SendLog(FLogProc, etReport, 'TempWorker',
//    Format('After processing [%s][ID=%d][ErrCnt=%d]', [Sensor^.IPADDR, Sensor^.TAG_ID, Sensor^.ERRCNT]), '');

  // ★ IP 상태 갱신: 성공 여부에 따라 Success/Failure 기록 (A/C 케이스 반영)
  if Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    if AnySuccess then Info.RegisterSuccess else Info.RegisterFailure;
    Dm.FIpMap[FIP] := Info;
  end;

  FCompleteEvent.SetEvent;
end;

function TTh_TempWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
begin
  Client.Host := Sensor^.IPADDR;
  Client.Port := Sensor^.TAG_PORT;

  // ★★★★★ 이 3줄이 생명줄입니다 ★★★★★
  Client.ConnectTimeout := CONNECT_TIMEOUT_MS;   // 6초 안에 연결 안 되면 포기
  Client.ReadTimeout    := READ_TIMEOUT_MS;      // 12초 안에 데이터 안 오면 포기 (가장 중요!!)
  // IOHandler.ReadTimeout도 추가로 설정 (중복 적용으로 더 안전하게)
  if Assigned(Client.IOHandler) then
    Client.IOHandler.ReadTimeout := 5000;  // 읽기 타임아웃: 5초 (O - 공식 지원)

  try
    if Client.Connected then Client.Disconnect;
    Client.Connect;
    Result := Client.Connected;
  except
    on E: Exception do
    begin
      Result := False;
      // 로그는 상위에서 처리
    end;
  end;
end;

function TTh_TempWorker.ProcessTempSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
var
  Data1: array[0..1] of Word;
  Success: Boolean;
  RetryCount: Integer;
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

      if IsRetry then
        SendLog(FLogProc, etInfo, 'TempWorker', Format('%s  Data Read Success[Retry]',[WkTtl]),
            Format('%.2f ',[Temp1]))
      else
        SendLog(FLogProc, etReport, 'TempWorker', Format('%s  Data Read Success',[WkTtl]), Format('%.2f ',[Temp1]));

      Result := True;
      Break;
    end
    else
    begin
      Temp1 := NaN;
      SendLog(FLogProc, etWarning, 'TempWorker', Format('%s  Read Failed (Retry %d)', [WkTtl, RetryCount + 1]), '');
    end;

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;

  // ★ 성공/실패와 무관하게 Map 호출(전역 구조체 누적)
  MapTempData(Sensor, FCycleTimestamp, Temp1);

end;

function TTh_TempWorker.ProcessFlowSensor(Sensor: PSensorInfo; Client: TIdTCPClient; IsRetry: Boolean): Boolean;
var
  Data1: array[0..3] of Word;
  Success: Boolean;
  RetryCount: Integer;
  WkTtl: string;
  SFlow, AFlow : Single;
  IntVal: Cardinal;
begin
  Result := False;
  WkTtl := Sensor^.TAG_NAME + ' (' + Sensor^.IPADDR + ')';

  RetryCount := 0;
  AFlow := NaN; SFlow := NaN;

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

      if IsRetry then
        SendLog(FLogProc, etInfo, 'TempWorker', Format('%s  Data Read Success[Retry]',[WkTtl]),
            Format('%.2f ',[SFlow]))
      else
        SendLog(FLogProc, etReport, 'TempWorker', Format('%s  Data Read Success',[WkTtl]),
            Format('%.2f ',[SFlow]));


      Result := True;
      Break;
    end
    else
      SendLog(FLogProc, etWarning, 'TempWorker', Format('%s  Read Failed (Retry %d)', [WkTtl, RetryCount + 1]), '');

    Inc(RetryCount);
    Sleep(DELAY_MS);

  end;

  // ★ 성공/실패와 무관하게 Map 호출(전역 구조체 누적)
  MapFlowData(Sensor, FCycleTimestamp, AFlow, SFlow);
end;


procedure TTh_TempWorker.MapTempData(Sensor: PSensorInfo; const RecTime: TDateTime; const Data1: single);
begin
  // ★ Temp도 한 주기의 대표 TblName/Rec을 일관 고정 (최초 1회만)
  if GTempData.TblName = '' then GTempData.TblName := Sensor^.TBL_NAME;
  if GTempData.Rec = 0 then GTempData.Rec := RecTime;

//  SendAndLog(FLogProc, etInfo, 'TempWorker', Format('MapTempData Data1 %d, %d Value = %.2f)',
//    [Sensor.TAG_ID, Sensor.TAG_GROUP, Data1]), '', FEventQry, WConnL, WConnR);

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
  // ★ Flow는 EcPhWorker와 동일하게 최초 1회만 Tbl/Rec 고정
  SafeSetTblAndRec(GFlowData, Sensor^.TBL_NAME, RecTime);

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
  Level: TLogEventType;
  StartTime: UInt64;
const
  ABSOLUTE_TIMEOUT_MS = 8000;  // 절대 8초 넘으면 포기
begin
  Result := False;
  StartTime := Windows.GetTickCount64;
  RetryCount := 0;

  while (RetryCount < MAX_TOTAL_RETRIES) and (not FStopCycle) and (not Terminated) do
  begin
// ★ 절대 타임아웃 체크 (8초 넘으면 무조건 포기)
    if (Windows.GetTickCount64 - StartTime) > ABSOLUTE_TIMEOUT_MS then
    begin
      SendLog(FLogProc, etError, 'TempWorker',
        Format('%s: 절대 타임아웃 %dms 초과 → 강제 종료', [WkTtl, ABSOLUTE_TIMEOUT_MS]), '');
      Exit(False);
    end;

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

        // 중간 재시도는 Warning, 마지막은 Error 로
        if RetryCount >= MAX_TOTAL_RETRIES then
          Level := etError
        else
          Level := etWarning;

        SendLog(FLogProc, Level, 'TempWorker',
          Format('%s: SocketError - %s (Retry %d/%d)',
            [WkTtl, E.Message, RetryCount, MAX_TOTAL_RETRIES]),
          '');

        // 연결 정리
        try
          if Client.Connected then
          begin
            try
              Client.Disconnect;
            except
              on E2: Exception do
                SendLog(FLogProc, etWarning, 'TempWorker',
                  WkTtl + ' Disconnect Error', E2.Message);
            end;
          end;
        except
          // Disconnect 중 예외는 무시
        end;

        if RetryCount >= MAX_TOTAL_RETRIES then
          Exit(False);

        Sleep(DELAY_MS);
      end;

      on E: EIdException do
      begin
        Inc(RetryCount);

        // 메시지 안에 'Read timed out' 이 있으면 Warning, 아니면 Error
        if Pos('Read timed out', E.Message) > 0 then
          Level := etWarning
        else
          Level := etError;

        SendLog(FLogProc, Level, 'TempWorker',
          Format('%s Indy Exception: %s (Retry %d/%d)',
           [WkTtl, E.Message, RetryCount, MAX_TOTAL_RETRIES]),
          '');

        if Pos('Read timed out', E.Message) > 0 then
          if Assigned(Client) and Client.Connected then
            Client.Disconnect; // <-- 이것도 통신 안정화에 도움

        Sleep(DELAY_MS);

        if RetryCount >= MAX_TOTAL_RETRIES then
        begin
          // 최종 포기 시에는 무조건 Error 한 번 찍고 종료
          SendLog(FLogProc, etError, 'TempWorker',
            Format('%s: giving up after %d Indy exceptions',
              [WkTtl, MAX_TOTAL_RETRIES]),
            '');
          Exit(False);
        end;
      end;

      on E: Exception do
      begin
        Inc(RetryCount);
//        SendAndLog(FLogProc, etError, 'ReadRegisters', Format('%s: %s (Retry %d)', [WkTtl, E.Message, RetryCount]),'');
        SendLog(FLogProc, etError, 'TempWorker',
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

{
procedure TTh_TempWorker.SendLog(EventType: TLogEventType;
    const Source, Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, Source, Msg, Data));
end;
}

end.

