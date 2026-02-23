unit Th_WorkElec;

interface

uses
  System.Classes, System.SysUtils, IdTCPClient, IdGlobal, CommonTypes,
  CommonLog, System.Generics.Collections, Vcl.Forms, SyncObjs,
  IdIOHandler, IdIOHandlerStack, IdTCPConnection, IdException, IdStack,
  Math, Uni, Data.DB, MemDS, DBAccess, UniProvider, MySQLUniProvider,
  System.Threading;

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

    FMainForm: TForm;
    FIP: string;
    FLogProc: TLogProc;
    FCycleTimestamp: TDateTime;
    FWorkSensors: TArray<PSensorInfo>;
    FCompleteEvent: TEvent;
    FStopCycle: Boolean;

    procedure DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
    function ProcessOneSensor(Sensor: PSensorInfo; Client: TIdTCPClient;
      out OutData: TTPElec; IsRetry: Boolean ): Boolean;

    function ReadRegisters(Client: TIdTCPClient; SlaveID: Byte;
      StartReg, Count: Integer; var Data: array of Word;
      const WkTtl: string): Boolean;

    procedure BuildWorkSensors;
    function ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;

    procedure InitNaNElecData(var AData: TTPElec);
    procedure MapElecData1(const Data1: array of Word; var AData: TTPElec);
    procedure MapElecData2(const Data2: array of Word; var AData: TTPElec);
    procedure MapElecData3(const Data3: array of Word; var AData: TTPElec);

    function TryConnectHostPort(const AIP: string; APort: Integer;
      const Info: TIpStatusInfo): Boolean;

  public
    GElecData: TTPElec;
    FSensorStates: TElecSensorStateArray;

    constructor Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc); reintroduce;
    destructor Destroy; override;

    property IP: string read FIP;
    property CompleteEvent: TEvent read FCompleteEvent;

    procedure TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
    procedure Execute; override;

    function GetCompleteEvent: TEvent;
    procedure ResetCompleteEvent;
    procedure StopCycle;
  end;

implementation

uses
  DtMdl, YjMain, ModbusUtils;

{ ---------- helpers ---------- }

procedure SetFltOrNull(Q: TParams; const ParamName: string; const V: Double);
begin
  if IsNan(V) then
    Q.ParamByName(ParamName).Clear
  else
    Q.ParamByName(ParamName).AsFloat := V;
end;

procedure PrepareSaveElecData(SP: TUniStoredProc);
begin
  SP.StoredProcName := 'SaveElecData';
  SP.Prepare;
end;

procedure BindSaveElecDataParams(SP: TUniStoredProc; const D: TTPElec);
begin
  SP.ParamByName('p_TblName').AsString := D.TblName;
  SP.ParamByName('p_Rec').AsDateTime := D.Rec;

  SetFltOrNull(SP.Params, 'p_V1n', D.V1n);
  SetFltOrNull(SP.Params, 'p_V2n', D.V2n);
  SetFltOrNull(SP.Params, 'p_V3n', D.V3n);

  SetFltOrNull(SP.Params, 'p_I1', D.I1);
  SetFltOrNull(SP.Params, 'p_I2', D.I2);
  SetFltOrNull(SP.Params, 'p_I3', D.I3);

  SetFltOrNull(SP.Params, 'p_Act1', D.Act1);
  SetFltOrNull(SP.Params, 'p_Act2', D.Act2);
  SetFltOrNull(SP.Params, 'p_Act3', D.Act3);

  SetFltOrNull(SP.Params, 'p_Rec1', D.Rec1);
  SetFltOrNull(SP.Params, 'p_Rec2', D.Rec2);
  SetFltOrNull(SP.Params, 'p_Rec3', D.Rec3);

  SetFltOrNull(SP.Params, 'p_App1', D.App1);
  SetFltOrNull(SP.Params, 'p_App2', D.App2);
  SetFltOrNull(SP.Params, 'p_App3', D.App3);

  SetFltOrNull(SP.Params, 'p_pf1', D.pf1);
  SetFltOrNull(SP.Params, 'p_pf2', D.pf2);
  SetFltOrNull(SP.Params, 'p_pf3', D.pf3);

  SetFltOrNull(SP.Params, 'p_Ang1', D.Ang1);
  SetFltOrNull(SP.Params, 'p_Ang2', D.Ang2);
  SetFltOrNull(SP.Params, 'p_Ang3', D.Ang3);

  SetFltOrNull(SP.Params, 'p_V12', D.V12);
  SetFltOrNull(SP.Params, 'p_V23', D.V23);
  SetFltOrNull(SP.Params, 'p_V31', D.V31);

  SetFltOrNull(SP.Params, 'p_Freq', D.Freq);

  SetFltOrNull(SP.Params, 'p_TotAct', D.TotAct);
  SetFltOrNull(SP.Params, 'p_TotRec', D.TotRec);
  SetFltOrNull(SP.Params, 'p_TotApp', D.TotApp);
  SetFltOrNull(SP.Params, 'p_TotPF', D.TotPF);
  SetFltOrNull(SP.Params, 'p_TotAng', D.TotAng);

  SetFltOrNull(SP.Params, 'p_SumI', D.SumI);
  SetFltOrNull(SP.Params, 'p_AvgVLN', D.AvgVLN);
  SetFltOrNull(SP.Params, 'p_AvgVLL', D.AvgVLL);
  SetFltOrNull(SP.Params, 'p_AvgI', D.AvgI);
  SetFltOrNull(SP.Params, 'p_INeut', D.INeut);

  SetFltOrNull(SP.Params, 'p_ThdV1', D.ThdV1);
  SetFltOrNull(SP.Params, 'p_ThdV2', D.ThdV2);
  SetFltOrNull(SP.Params, 'p_ThdV3', D.ThdV3);

  SetFltOrNull(SP.Params, 'p_ThdI1', D.ThdI1);
  SetFltOrNull(SP.Params, 'p_ThdI2', D.ThdI2);
  SetFltOrNull(SP.Params, 'p_ThdI3', D.ThdI3);

  SetFltOrNull(SP.Params, 'p_ThdVAvg', D.ThdVAvg);
  SetFltOrNull(SP.Params, 'p_ThdIAvg', D.ThdIAvg);

  SetFltOrNull(SP.Params, 'p_TotActEng', D.TotActEng);
  SetFltOrNull(SP.Params, 'p_TotRecEng', D.TotRecEng);
  SetFltOrNull(SP.Params, 'p_TotAppEng', D.TotAppEng);
end;

procedure PrepareEnqueueElec(Q: TUniQuery);
begin
  Q.SQL.Text :=
    'INSERT IGNORE INTO q_elec (' +
    ' tbl_name, Rec,' +
    ' V1n,V2n,V3n,I1,I2,I3,Act1,Act2,Act3,Rec1,Rec2,Rec3,App1,App2,App3,' +
    ' pf1,pf2,pf3,Ang1,Ang2,Ang3,V12,V23,V31,Freq,TotAct,TotRec,TotApp,TotPF,TotAng,' +
    ' SumI,AvgVLN,AvgVLL,AvgI,INeut,ThdV1,ThdV2,ThdV3,ThdI1,ThdI2,ThdI3,ThdVAvg,ThdIAvg,' +
    ' TotActEng,TotRecEng,TotAppEng' +
    ') VALUES (' +
    ' :tbl_name, :Rec,' +
    ' :V1n,:V2n,:V3n,:I1,:I2,:I3,:Act1,:Act2,:Act3,:Rec1,:Rec2,:Rec3,:App1,:App2,:App3,' +
    ' :pf1,:pf2,:pf3,:Ang1,:Ang2,:Ang3,:V12,:V23,:V31,:Freq,:TotAct,:TotRec,:TotApp,:TotPF,:TotAng,' +
    ' :SumI,:AvgVLN,:AvgVLL,:AvgI,:INeut,:ThdV1,:ThdV2,:ThdV3,:ThdI1,:ThdI2,:ThdI3,:ThdVAvg,:ThdIAvg,' +
    ' :TotActEng,:TotRecEng,:TotAppEng' +
    ')';
  Q.Prepare;
end;

procedure BindEnqueueElecParams(Q: TUniQuery; const D: TTPElec);
begin
  Q.ParamByName('tbl_name').AsString := D.TblName;
  Q.ParamByName('Rec').AsDateTime := D.Rec;

  SetFltOrNull(Q.Params, 'V1n', D.V1n);
  SetFltOrNull(Q.Params, 'V2n', D.V2n);
  SetFltOrNull(Q.Params, 'V3n', D.V3n);

  SetFltOrNull(Q.Params, 'I1', D.I1);
  SetFltOrNull(Q.Params, 'I2', D.I2);
  SetFltOrNull(Q.Params, 'I3', D.I3);

  SetFltOrNull(Q.Params, 'Act1', D.Act1);
  SetFltOrNull(Q.Params, 'Act2', D.Act2);
  SetFltOrNull(Q.Params, 'Act3', D.Act3);

  SetFltOrNull(Q.Params, 'Rec1', D.Rec1);
  SetFltOrNull(Q.Params, 'Rec2', D.Rec2);
  SetFltOrNull(Q.Params, 'Rec3', D.Rec3);

  SetFltOrNull(Q.Params, 'App1', D.App1);
  SetFltOrNull(Q.Params, 'App2', D.App2);
  SetFltOrNull(Q.Params, 'App3', D.App3);

  SetFltOrNull(Q.Params, 'pf1', D.pf1);
  SetFltOrNull(Q.Params, 'pf2', D.pf2);
  SetFltOrNull(Q.Params, 'pf3', D.pf3);

  SetFltOrNull(Q.Params, 'Ang1', D.Ang1);
  SetFltOrNull(Q.Params, 'Ang2', D.Ang2);
  SetFltOrNull(Q.Params, 'Ang3', D.Ang3);

  SetFltOrNull(Q.Params, 'V12', D.V12);
  SetFltOrNull(Q.Params, 'V23', D.V23);
  SetFltOrNull(Q.Params, 'V31', D.V31);

  SetFltOrNull(Q.Params, 'Freq', D.Freq);

  SetFltOrNull(Q.Params, 'TotAct', D.TotAct);
  SetFltOrNull(Q.Params, 'TotRec', D.TotRec);
  SetFltOrNull(Q.Params, 'TotApp', D.TotApp);
  SetFltOrNull(Q.Params, 'TotPF', D.TotPF);
  SetFltOrNull(Q.Params, 'TotAng', D.TotAng);

  SetFltOrNull(Q.Params, 'SumI', D.SumI);
  SetFltOrNull(Q.Params, 'AvgVLN', D.AvgVLN);
  SetFltOrNull(Q.Params, 'AvgVLL', D.AvgVLL);
  SetFltOrNull(Q.Params, 'AvgI', D.AvgI);
  SetFltOrNull(Q.Params, 'INeut', D.INeut);

  SetFltOrNull(Q.Params, 'ThdV1', D.ThdV1);
  SetFltOrNull(Q.Params, 'ThdV2', D.ThdV2);
  SetFltOrNull(Q.Params, 'ThdV3', D.ThdV3);

  SetFltOrNull(Q.Params, 'ThdI1', D.ThdI1);
  SetFltOrNull(Q.Params, 'ThdI2', D.ThdI2);
  SetFltOrNull(Q.Params, 'ThdI3', D.ThdI3);

  SetFltOrNull(Q.Params, 'ThdVAvg', D.ThdVAvg);
  SetFltOrNull(Q.Params, 'ThdIAvg', D.ThdIAvg);

  SetFltOrNull(Q.Params, 'TotActEng', D.TotActEng);
  SetFltOrNull(Q.Params, 'TotRecEng', D.TotRecEng);
  SetFltOrNull(Q.Params, 'TotAppEng', D.TotAppEng);
end;

{ ---------- TTh_ElecWorker ---------- }

constructor TTh_ElecWorker.Create(AMainForm: TForm; const AIP: string; ALogProc: TLogProc);
begin
  inherited Create(True);
  FreeOnTerminate := False;

  FCompleteEvent := TEvent.Create(nil, True, False, '');
  FMainForm := AMainForm;
  FStopCycle := False;

  FIP := AIP;
  FLogProc := ALogProc;

  BuildWorkSensors;

  // DoCycle(Task) 내부에서 TUniConnection/TUniQuery/TUniStoredProc 생성/해제
  WConnL := nil;
end;

destructor TTh_ElecWorker.Destroy;
begin
  FreeAndNil(WConnL);
  FreeAndNil(FCompleteEvent);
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

procedure TTh_ElecWorker.TriggerCycle(ACycleTime: TDateTime; IsRetry: Boolean = False);
var
  Info: TIpStatusInfo;
  CaptureTime: TDateTime;
  IpSem: TSemaphore;
begin
  // 권장 A: Worker가 실제 수집 시점에 IP connect를 수행(Manager/Worker 이중 connect 제거)

  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etWarning, 'ElecWorker',
      Format('IP=%s 에서 사용가능한 센서가 없음', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  if Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    if Info.RetryCount < 0 then
    begin
      SendLog(FLogProc, etWarning, 'ElecWorker',
        Format('수집 스킵됨: IP=%s, RetryCount=%d', [FIP, Info.RetryCount]), '');
      FCompleteEvent.SetEvent;
      Exit;
    end;
  end;

  FStopCycle := False;
  FCompleteEvent.ResetEvent;
  CaptureTime := ACycleTime;

  IpSem := GetIpSemaphore(FIP);
  if IpSem.WaitFor(15000) <> wrSignaled then
  begin
    SendLog(FLogProc, etWarning, 'ElecWorker',
      Format('IP [%s] 동시접속 대기 타임아웃', [FIP]), '');
    FCompleteEvent.SetEvent;
    Exit;
  end;

  TTask.Run(
    procedure
    begin
      try
        try
          if not Terminated then
            DoCycle(CaptureTime, IsRetry);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'ElecWorker', 'DoCycle 예외', E.Message);
        end;
      finally
        FCompleteEvent.SetEvent;
        IpSem.Release;
      end;
    end
  );
end;

function TTh_ElecWorker.TryConnectHostPortfunction TTh_ElecWorker.TryConnectHostPort(const AIP: string; APort: Integer;
  const Info: TIpStatusInfo): Boolean;
var
  Client: TIdTCPClient;
  Retry, MaxRetries: Integer;
begin
  Result := False;

  MaxRetries := 1;
  if Info.IsAvailable then
    MaxRetries := 3;

  Client := TIdTCPClient.Create(nil);
  try
    Client.Host := AIP;
    Client.Port := APort;
    Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
    Client.ReadTimeout := READ_TIMEOUT_MS;

    Retry := 0;
    while Retry < MaxRetries do
    begin
      try
        if Client.Connected then
          Client.Disconnect(True);

        Client.Connect;
        Result := Client.Connected;
        Exit;
      except
        on E: Exception do
        begin
          Inc(Retry);
          if Retry >= MaxRetries then
            Exit(False);
          Sleep(RETRY_DELAY_MS);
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
end;

procedure TTh_ElecWorker.DoCycle(ACycleTime: TDateTime; IsRetry: Boolean);
var
  ConnL: TUniConnection;
  SP: TUniStoredProc;
  QEnq: TUniQuery;
  EnqTry: Integer;

  i: Integer;
  Sensor: PSensorInfo;
  Info: TIpStatusInfo;
  AnySuccess: Boolean;
  Client: TIdTCPClient;
  CycleType: string;
  EnqOk: Boolean;
begin
  FCycleTimestamp := ACycleTime;

  if IsRetry then
    CycleType := 'Retry'
  else
    CycleType := 'Normal';

  SendLog(FLogProc, etInfo, 'ElecWorker',
    Format('DoCycle: %s %s Cycle started', [CycleType, FIP]),
    FormatDateTime('hh:nn:ss', ACycleTime));

  end;

  if not Dm.HasAnyUsedSensor(FIP) then
  begin
    SendLog(FLogProc, etInfo, 'ElecWorker',
      Format('IP [%s] → 사용 가능한 센서 없음', [FIP]), '');
    Exit;
  end;

  AnySuccess := False;

  // 1차 수집 시작 시: 이번 주기 ErrCnt 초기화(사용 센서만)
  if not IsRetry then
  begin
    for i := 0 to High(FWorkSensors) do
      if FWorkSensors[i]^.TAG_USE then
      begin
        FWorkSensors[i]^.ERRCNT := 0;
        FWorkSensors[i]^.NetError := False;
      end;
  end;

  ConnL := TUniConnection.Create(nil);
  SP := TUniStoredProc.Create(nil);
  QEnq := TUniQuery.Create(nil);
  try
    ConnL.ProviderName := 'MySQL';
    ConnL.Server := 'localhost';
    ConnL.Database := 'yj2503';
    ConnL.Username := 'yj2503';
    ConnL.Password := '*yj2503';
    ConnL.Port := MySQL_PORT;
    ConnL.LoginPrompt := False;

    try
      ConnL.Connect;
    except
      on E: Exception do
      begin
        SendLog(FLogProc, etError, 'ElecWorker', 'Local DB Connect 실패', E.Message);
        Exit;
      end;
    end;

    SP.Connection := ConnL;
    QEnq.Connection := ConnL;

    PrepareSaveElecData(SP);
    PrepareEnqueueElec(QEnq);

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
      // 동일 IP 내 포트는 동일하다고 가정
      Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
      Client.ReadTimeout := READ_TIMEOUT_MS;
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

          SendLog(FLogProc, etError, 'ElecWorker',
            Format('IP [%s] 접속 실패 → 센서 전체 ErrCnt 마킹 후 종료', [FIP]),
            E.Message);
          Exit;
        end;
      end;

      for i := 0 to High(FWorkSensors) do
      begin
        if Terminated or FStopCycle then
        begin
          SendLog(FLogProc, etWarning, 'ElecWorker', 'Cycle stopped by termination or timeout', '');
          Break;
        end;

        Sensor := FWorkSensors[i];

        if not Sensor^.TAG_USE then
          Continue;

        // 2차 수집: 1차에서 실패한 센서만 재시도
        if IsRetry and (Sensor^.ERRCNT = 0) then
          Continue;

        // 이미 연결된 Client로 Modbus Read 수행
        if ProcessOneSensor(Sensor, Client, FSensorStates[i].Data, IsRetry) then
        begin
          try
            // 1) localhost 목적 테이블 저장
            BindSaveElecDataParams(SP, FSensorStates[i].Data);
            SP.ExecProc;

            // 2) q_elec enqueue (실패해도 재수집은 불필요)
            EnqOk := False;
            EnqTry := 0;
            while True do
            begin
              try
                BindEnqueueElecParams(QEnq, FSensorStates[i].Data);
                QEnq.Execute;
                EnqOk := True;
                Break;
              except
                on E: Exception do
                begin
                  Inc(EnqTry);
                  if EnqTry >= 2 then
                  begin
                    SendLog(FLogProc, etError, 'ElecWorker',
                      Format('q_elec enqueue 실패: %s %s',
                        [FSensorStates[i].Data.TblName,
                         FormatDateTime('yyyy-mm-dd hh:nn:ss', FSensorStates[i].Data.Rec)]),
                      E.Message);
                    Break;
                  end;
                  Sleep(100);
                end;
              end;
            end;

            Sensor^.NetError := False;
            Sensor^.ERRCNT := 0;
            AnySuccess := True;

            if not EnqOk then
              SendLog(FLogProc, etWarning, 'ElecWorker', '목적테이블 저장 성공, q_elec enqueue 실패', '');

          except
            on E: Exception do
            begin
              Inc(Sensor^.ERRCNT);
              Sensor^.NetError := True;
              SendLog(FLogProc, etError, 'ElecWorker',
                Format('Local Save 실패: %s %s',
                  [Sensor^.TAG_NAME, FormatDateTime('yyyy-mm-dd hh:nn:ss', FCycleTimestamp)]),
                E.Message);
            end;
          end;
        end
        else
        begin
          Inc(Sensor^.ERRCNT);
          Sensor^.NetError := True;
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

  finally
    QEnq.Free;
    SP.Free;

    try
      if ConnL.Connected then
        ConnL.Disconnect;
    except
    end;
    ConnL.Free;
  end;

  if Dm.FIpMap.TryGetValue(FIP, Info) then
  begin
    if AnySuccess then
      Info.RegisterSuccess
    else
      Info.RegisterFailure;

    Dm.FIpMap[FIP] := Info;
  end;
end;

function TTh_ElecWorker.ConnectSensor(Sensor: PSensorInfo; Client: TIdTCPClient): Boolean;
var
  RetryCount, MaxRetries: Integer;
  Info: TIpStatusInfo;
  WkTtl: string;
begin
  Result := False;

  if Assigned(Sensor) then
    WkTtl := Format('Sensor [%s]', [Sensor^.TAG_NAME])
  else
    WkTtl := Format('Host [%s]', [FIP]);

  if Assigned(Sensor) then
  begin
    Client.Host := Sensor^.IPADDR;
    Client.Port := Sensor^.TAG_PORT;
  end
  else
  begin
    Client.Host := FIP;
    Client.Port := 0;
  end;

  Client.ConnectTimeout := CONNECT_TIMEOUT_MS;
  Client.ReadTimeout := READ_TIMEOUT_MS;

  MaxRetries := 1;
  if Dm.FIpMap.TryGetValue(FIP, Info) and Info.IsAvailable then
    MaxRetries := 2;

  RetryCount := 0;
  while (RetryCount < MaxRetries) and (not FStopCycle) and (not Terminated) do
  begin
    try
      if Client.Connected then
        Client.Disconnect(True);

      Client.Connect;
      Exit(True);
    except
      on E: Exception do
      begin
        Inc(RetryCount);
        SendLog(FLogProc, etError, 'ElecWorker',
          Format('%s Connect failed [%d/%d]', [WkTtl, RetryCount, MAX_CONNECT_RETRIES]),
          E.Message);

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
  AData.Rec := 0;

  AData.V1n := NaN;  AData.V2n := NaN;  AData.V3n := NaN;
  AData.I1 := NaN;   AData.I2 := NaN;   AData.I3 := NaN;

  AData.Act1 := NaN; AData.Act2 := NaN; AData.Act3 := NaN;
  AData.Rec1 := NaN; AData.Rec2 := NaN; AData.Rec3 := NaN;
  AData.App1 := NaN; AData.App2 := NaN; AData.App3 := NaN;

  AData.pf1 := NaN;  AData.pf2 := NaN;  AData.pf3 := NaN;
  AData.Ang1 := NaN; AData.Ang2 := NaN; AData.Ang3 := NaN;

  AData.V12 := NaN;  AData.V23 := NaN;  AData.V31 := NaN;

  AData.Freq := NaN;
  AData.TotAct := NaN;  AData.TotRec := NaN;  AData.TotApp := NaN;
  AData.TotPF := NaN;   AData.TotAng := NaN;

  AData.SumI := NaN;
  AData.AvgVLN := NaN;  AData.AvgVLL := NaN;  AData.AvgI := NaN;

  AData.INeut := NaN;

  AData.ThdV1 := NaN; AData.ThdV2 := NaN; AData.ThdV3 := NaN;
  AData.ThdI1 := NaN; AData.ThdI2 := NaN; AData.ThdI3 := NaN;

  AData.ThdVAvg := NaN; AData.ThdIAvg := NaN;

  AData.TotActEng := NaN;
  AData.TotRecEng := NaN;
  AData.TotAppEng := NaN;
end;

function TTh_ElecWorker.ProcessOneSensor(Sensor: PSensorInfo; Client: TIdTCPClient;
  out OutData: TTPElec; IsRetry: Boolean): Boolean;
var
  Data1: array[0..69] of Word;
  Data2: array[0..15] of Word;
  Data3: array[0..17] of Word;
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
        Continue;
      end;
    end;

    InitNaNElecData(OutData);
    OutData.TblName := Sensor^.TBL_NAME;
    OutData.Rec := FCycleTimestamp;

    MapElecData1(Data1, OutData);
    MapElecData2(Data2, OutData);
    MapElecData3(Data3, OutData);

    Sensor^.ERRCNT := 0;

    if IsRetry then
      SendLog(FLogProc, etInfo, 'ElecWorker', Format('%s  Data Read Success[Retry]', [WkTtl]), '')
    else
      SendLog(FLogProc, etReport, 'ElecWorker', Format('%s  Data Read Success', [WkTtl]), '');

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
      Data[i] := (Response[3 + i * 2] shl 8) or Response[3 + i * 2 + 1];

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
begin
  AData.V1n := WordsToFloat(Data1[0], Data1[1]);
  AData.V2n := WordsToFloat(Data1[2], Data1[3]);
  AData.V3n := WordsToFloat(Data1[4], Data1[5]);

  AData.I1 := WordsToFloat(Data1[6], Data1[7]);
  AData.I2 := WordsToFloat(Data1[8], Data1[9]);
  AData.I3 := WordsToFloat(Data1[10], Data1[11]);

  AData.Act1 := WordsToFloat(Data1[12], Data1[13]);
  AData.Act2 := WordsToFloat(Data1[14], Data1[15]);
  AData.Act3 := WordsToFloat(Data1[16], Data1[17]);

  AData.Rec1 := WordsToFloat(Data1[18], Data1[19]);
  AData.Rec2 := WordsToFloat(Data1[20], Data1[21]);
  AData.Rec3 := WordsToFloat(Data1[22], Data1[23]);

  AData.App1 := WordsToFloat(Data1[24], Data1[25]);
  AData.App2 := WordsToFloat(Data1[26], Data1[27]);
  AData.App3 := WordsToFloat(Data1[28], Data1[29]);

  AData.pf1 := WordsToFloat(Data1[30], Data1[31]);
  AData.pf2 := WordsToFloat(Data1[32], Data1[33]);
  AData.pf3 := WordsToFloat(Data1[34], Data1[35]);

  AData.Ang1 := WordsToFloat(Data1[36], Data1[37]);
  AData.Ang2 := WordsToFloat(Data1[38], Data1[39]);
  AData.Ang3 := WordsToFloat(Data1[40], Data1[41]);

  AData.V12 := WordsToFloat(Data1[42], Data1[43]);
  AData.V23 := WordsToFloat(Data1[44], Data1[45]);
  AData.V31 := WordsToFloat(Data1[46], Data1[47]);

  AData.Freq := WordsToFloat(Data1[48], Data1[49]);

  AData.TotAct := WordsToFloat(Data1[50], Data1[51]);
  AData.TotRec := WordsToFloat(Data1[52], Data1[53]);
  AData.TotApp := WordsToFloat(Data1[54], Data1[55]);
  AData.TotPF := WordsToFloat(Data1[56], Data1[57]);
  AData.TotAng := WordsToFloat(Data1[58], Data1[59]);

  AData.SumI := WordsToFloat(Data1[60], Data1[61]);
  AData.AvgVLN := WordsToFloat(Data1[62], Data1[63]);
  AData.AvgVLL := WordsToFloat(Data1[64], Data1[65]);
  AData.AvgI := WordsToFloat(Data1[66], Data1[67]);
  AData.INeut := WordsToFloat(Data1[68], Data1[69]);
end;

procedure TTh_ElecWorker.MapElecData2(const Data2: array of Word; var AData: TTPElec);
begin
  AData.ThdV1 := WordsToFloat(Data2[0], Data2[1]);
  AData.ThdV2 := WordsToFloat(Data2[2], Data2[3]);
  AData.ThdV3 := WordsToFloat(Data2[4], Data2[5]);

  AData.ThdI1 := WordsToFloat(Data2[6], Data2[7]);
  AData.ThdI2 := WordsToFloat(Data2[8], Data2[9]);
  AData.ThdI3 := WordsToFloat(Data2[10], Data2[11]);

  AData.ThdVAvg := WordsToFloat(Data2[12], Data2[13]);
  AData.ThdIAvg := WordsToFloat(Data2[14], Data2[15]);
end;

procedure TTh_ElecWorker.MapElecData3(const Data3: array of Word; var AData: TTPElec);
begin
  AData.TotActEng := WordsToFloat(Data3[4], Data3[5]);
  AData.TotRecEng := WordsToFloat(Data3[12], Data3[13]);
  AData.TotAppEng := WordsToFloat(Data3[16], Data3[17]);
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

