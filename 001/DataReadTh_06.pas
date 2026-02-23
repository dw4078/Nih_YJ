unit DataReadTh_06;

interface

uses
  CommonTypes,
  System.Classes, Data.DB, MemDS, DBAccess, Uni, UniProvider, MySQLUniProvider,
  System.SysUtils, Vcl.ExtCtrls, Winapi.Windows, Winapi.Messages, Math,
  DateUtils;

type
  TDataReadThread = class(TThread)
  private
    FInpData: TTPInp;         // CommonTypes에서 가져옴
    FCalData: TTPCal;
    FEtcData: TTPEtc;
    FFullData: TTPFull;

    FUniConn: TUniConnection;
    FQry01: TUniQuery;
    FLogProc: TLogProc;
    FTimer: TTimer;

    FStableCount: Integer;    // 안정 상태 카운터
    FPrevQueueSize: Integer;  // 이전 큐 크기

    procedure SetupConnection;
    procedure ReadRecord1(index : integer; skipcnt : integer);
    procedure SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
    procedure OnTimer(Sender: TObject);
    procedure ClearData;  // 초기화 헬퍼 메서드
    function  GetThreadIndexForSensor(const TblName: string): Integer;
  protected
    procedure Execute; override;
    procedure TerminatedSet; override;
    procedure EmptyMemoLine;
  public
    constructor Create(LogProc: TLogProc); reintroduce;
    destructor Destroy; override;
    property FullData: TTPFull read FFullData;  // 외부에서 읽기 가능
  end;

var
  TblArr: TArray<string>;

const
  WM_TERMINATE_THREAD = WM_USER + 1;
  QUEUE_CAPACITY = 1000;       // 큐 최대 용량
  MIN_TIMER_INTERVAL = 2000;   // 최소 타이머 간격 (2초)
  MAX_TIMER_INTERVAL = 20000;  // 최대 타이머 간격 (20초)
  STABLE_THRESHOLD = 5;        // 안정 상태로 간주할 연속 횟수

implementation

uses
  System.TypInfo, DtMdl, TKF_006u;

var
  InputTime : tDatetime;
  StartLoc: TArray<integer>;

constructor TDataReadThread.Create(LogProc: TLogProc);
begin
  inherited Create(True);
//  InputTime := EncodeDateTime(2025, 1, 1, 0, 0, 0, 0);
//  InputTime := EncodeDateTime(2025, 7, 1, 0, 0, 0, 0);
  InputTime := EncodeDateTime(2025, 6, 9, 0, 0, 0, 0);
  FLogProc := LogProc;

  FStableCount := 0;
  FPrevQueueSize := 0; // 초기값

  SetupConnection;
end;

destructor TDataReadThread.Destroy;
begin
  if Assigned(FTimer) then
  begin
    FTimer.Enabled := False;
    FTimer.Free;
  end;
  if FUniConn.Connected then
    FUniConn.Disconnect;
  FQry01.Free;
  FUniConn.Free;
  inherited;
end;

procedure TDataReadThread.SetupConnection;
begin
  FUniConn := TUniConnection.Create(nil);
  FUniConn.ProviderName := 'MySQL';
  FUniConn.Server := 'localhost';
  FUniConn.Database := 'tkf2503';
  FUniConn.Username := 'tkf2503';
  FUniConn.Password := '*tkf2503';
  FUniConn.Port := 3306;

  FQry01 := TUniQuery.Create(nil);
  FQry01.Connection := FUniConn;
  FQry01.SQL.Text := 'SELECT * FROM basedata ORDER BY rec';

  try
    FUniConn.Connect;
    FQry01.Open;
    SendLogEvent(etInfo, 'Connected to localhost database', '');
  except
    on E: Exception do
    begin
      SendLogEvent(etError, 'Connection failed: ' + E.Message, '');
      raise;
    end;
  end;
end;

procedure TDataReadThread.SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
var
  LogEvent: TLogEvent;
begin
  if Assigned(FLogProc) then
  begin
    LogEvent.EventType := EventType;
    LogEvent.Message := Msg;
    LogEvent.Data := Data;
//    LogEvent.Timestamp := FInpData.Rec;;
    LogEvent.Timestamp := Now;
    Synchronize(procedure
    begin
      FLogProc(LogEvent);
    end);
  end;
end;

procedure TDataReadThread.ClearData;
begin
  FillChar(FInpData, SizeOf(TTPInp), 0);
  FillChar(FCalData, SizeOf(TTPCal), 0);
  FillChar(FEtcData, SizeOf(TTPEtc), 0);
  FillChar(FFullData, SizeOf(TTPFull), 0);
end;

procedure TDataReadThread.ReadRecord1(index: Integer; skipcnt: Integer);
var
  BaseData, CalcData1, CalcData2: string;
  TblHead : string;
  i : integer;
begin
  try
    if not FQry01.Active then
      FQry01.Open;

    FQry01.First;
    FQry01.MoveBy(StartLoc[index]);

    if not FQry01.IsEmpty then
    begin
      // 원본 데이터 읽기
      FInpData.V1n := FQry01.FieldByName('VL1').AsFloat;
      FInpData.V2n := FQry01.FieldByName('VL2').AsFloat;
      FInpData.V3n := FQry01.FieldByName('VL3').AsFloat;
      FInpData.I1 := FQry01.FieldByName('AL1').AsFloat;
      FInpData.I2 := FQry01.FieldByName('AL2').AsFloat;
      FInpData.I3 := FQry01.FieldByName('AL3').AsFloat;
      FInpData.Act1 := FQry01.FieldByName('WL1').AsFloat;
      FInpData.Act2 := FQry01.FieldByName('WL2').AsFloat;
      FInpData.Act3 := FQry01.FieldByName('WL3').AsFloat;

      // 선간 전압 계산 (이상적인 3상 기준)
      FCalData.V12 := Sqrt(3) * FInpData.V1n;
      FCalData.V23 := Sqrt(3) * FInpData.V2n;
      FCalData.V31 := Sqrt(3) * FInpData.V3n;

      // 평균 전압
      FCalData.AvgVLN := (FInpData.V1n + FInpData.V2n + FInpData.V3n) / 3;
      FCalData.AvgVLL := (FCalData.V12 + FCalData.V23 + FCalData.V31) / 3;

      // 피상전력
      FCalData.App1 := FInpData.V1n * FInpData.I1;
      FCalData.App2 := FInpData.V2n * FInpData.I2;
      FCalData.App3 := FInpData.V3n * FInpData.I3;
      FCalData.TotApp := FCalData.App1 + FCalData.App2 + FCalData.App3;

      // 무효전력
      FCalData.Rec1 := Sqrt(Max(Sqr(FCalData.App1) - Sqr(FInpData.Act1), 0));
      FCalData.Rec2 := Sqrt(Max(Sqr(FCalData.App2) - Sqr(FInpData.Act2), 0));
      FCalData.Rec3 := Sqrt(Max(Sqr(FCalData.App3) - Sqr(FInpData.Act3), 0));
      FCalData.TotRec := FCalData.Rec1 + FCalData.Rec2 + FCalData.Rec3;

      // 역률 및 위상각
      FCalData.Pf1 := IfThen(FCalData.App1 <> 0, FInpData.Act1 / FCalData.App1, 0);
      FCalData.Pf2 := IfThen(FCalData.App2 <> 0, FInpData.Act2 / FCalData.App2, 0);
      FCalData.Pf3 := IfThen(FCalData.App3 <> 0, FInpData.Act3 / FCalData.App3, 0);
      FCalData.TotPF := (FCalData.Pf1 + FCalData.Pf2 + FCalData.Pf3) / 3;

      FCalData.Ang1 := ArcCos(FCalData.Pf1) * (180 / Pi);
      FCalData.Ang2 := ArcCos(FCalData.Pf2) * (180 / Pi);
      FCalData.Ang3 := ArcCos(FCalData.Pf3) * (180 / Pi);
      FCalData.TotAng := (FCalData.Ang1 + FCalData.Ang2 + FCalData.Ang3) / 3;

      // 전류합 및 평균
      FCalData.SumI := FInpData.I1 + FInpData.I2 + FInpData.I3;
      FCalData.AvgI := FCalData.SumI / 3;

      // 중성선 전류 근사
      FCalData.INeut := Sqrt(Sqr(FInpData.I1) + Sqr(FInpData.I2) + Sqr(FInpData.I3)
                     - (FInpData.I1 * FInpData.I2 +
                        FInpData.I2 * FInpData.I3 +
                        FInpData.I3 * FInpData.I1));
      FCalData.TotAct := FInpData.Act1 + FInpData.Act2 + FInpData.Act3;

      FFullData.Inp := FInpData;
      FFullData.Cal := FCalData;

// 유효성 검사
      if (FFullData.Inp.TblName = '') or (FFullData.Inp.V1n = 0) then
        SendLogEvent(etError, 'Invalid data before push: TblName=' + FFullData.Inp.TblName, '')
      else
      begin
        SendLogEvent(etInfo, 'Pushing to queue: TblName=' + FFullData.Inp.TblName, '');

        i := GetThreadIndexForSensor(FFullData.Inp.TblName);
        if i <> -1  then begin
          Dm.LocalQueue[i].PushItem(FFullData);
          Dm.RemoteQueue[i].PushItem(FFullData);
        end;

      end;

//      SendLogEvent(etInfo, 'Pushing to queue: V1n=' + FloatToStr(FFullData.Inp.V1n), '');
//      Dm.LocalDataQueue.PushItem(FFullData);  // 개별 센서 데이터 푸시

{      // 첫 번째 줄:
      BaseData := Format('V1n=%.1f, V2n=%.1f, V3n=%.1f, ' +  #9 +
                         'I1=%.2f, I2=%.2f, I3=%.2f, ' +  #9 +
                         'Act1=%.3f, Act2=%.3f, Act3=%.3f ',
                         [FInpData.V1n, FInpData.V2n, FInpData.V3n,
                          FInpData.I1,  FInpData.I2,  FInpData.I3,
                          FInpData.Act1,  FInpData.Act2,  FInpData.Act3 ]);
      SendLogEvent(etData, 'Record retrieved', BaseData);

      // 두 번째 줄:  선간전압(이상적인 3상 기준), 평균 전압, 피상전력, 무효전력,
      CalcData1 := Format('V12=%.2f, V23=%.2f, V31=%.2f, AvgVLN=%.2f, AvgVLL=%.2f, ' +  #9 +
                          'App1=%.3f, App2=%.3f, App3=%.3f, TotApp=%.3f, ' +  #9 +
                          'Rec1=%.3f, Rec2=%.3f, Rec3=%.3f, TotRec=%.3f ',
                          [FCalData.V12, FCalData.V23, FCalData.V31,
                           FCalData.AvgVLN, FCalData.AvgVLL,
                           FCalData.App1, FCalData.App2, FCalData.App3, FCalData.TotApp,
                           FCalData.Rec1, FCalData.Rec2, FCalData.Rec3, FCalData.TotRec]);
      SendLogEvent(etData, 'Calculated Data ' + inttostr(index + 1), CalcData1);

      // 세 번째 줄:  역률 및 위상각// 전류합 및 평균 // 중성선 전류 근사
      CalcData2 := Format('Pf1=%.3f, Pf2=%.3f, Pf3=%.3f, PFAvg=%.3f, ' + #9 +
                          'Ang1=%.2f, Ang2=%.2f, Ang3=%.2f, TotAng=%.2f, ' + #9 +
                          'SumI=%.3f, AvgI=%.3f, INeut=%.3f, TotAct=%.3f ',
                          [ FCalData.Pf1, FCalData.Pf2, FCalData.Pf3, FCalData.TotPF,
                            FCalData.Ang1, FCalData.Ang2, FCalData.Ang3, FCalData.TotAng,
                            FCalData.SumI, FCalData.AvgI, FCalData.INeut, FCalData.TotAct]);
      SendLogEvent(etData, 'Calculated Data ' + inttostr(index + 1), CalcData2);
}

      StartLoc[index] := StartLoc[index] + 1;
      FQry01.Next;
      if FQry01.Eof then StartLoc[index] := 1;
    end
    else
      SendLogEvent(etInfo, 'No data found', '');
  except
    on E: Exception do
    begin
      SendLogEvent(etError, 'Error: ' + E.Message, '');
      if not FUniConn.Connected then
      begin
        FUniConn.Connect;
        SendLogEvent(etInfo, 'Reconnected to database', '');
      end;
    end;
  end;
end;

function TDataReadThread.GetThreadIndexForSensor(const TblName: string): Integer;
var
  I, J: Integer;
begin
  for I := 0 to Length(Dm.FAssignments) - 1 do
  begin
    for J := 0 to Length(Dm.FAssignments[I].TagIds) - 1 do
    begin
      if Dm.FAssignments[I].TagIds[J] = TblName then
      begin
        Result := Dm.FAssignments[I].ThreadIndex;
        Exit;
      end;
    end;
  end;

  // 찾지 못한 경우 -1 반환
  Result := -1;
end;

procedure TDataReadThread.OnTimer(Sender: TObject);
var
  i: Integer;
  QueueFullThreshold: Integer;   // 80% 임계값 (대기 기준)
  QueueSlowThreshold: Integer;   // 30% 임계값 (타이머 증가 기준)
  QueueTargetThreshold: Integer; // 5% 목표 (타이머 감소 기준)
  QueueSizeChange, Diff, MxQSize: Integer;      // 큐 크기 변화량
begin
  if not Terminated then
  begin
    QueueFullThreshold := Round(QUEUE_CAPACITY * 0.8);   // 1120
    QueueSlowThreshold := Round(QUEUE_CAPACITY * 0.3);   // 420
    QueueTargetThreshold := Round(QUEUE_CAPACITY * 0.05); // 70

    Synchronize(EmptyMemoLine);

    // 큐 크기 변화 계산
    MxQSize := 0;
    for i := Low(Dm.LocalQueue) to High(Dm.LocalQueue) do
    begin
//      if (Dm.LocalQueue[i].QueueSize > 0) then
        SendLogEvent(etInfo, 'Dm.LocalQueue[' + inttostr(i) + '].QueueSize = ' + IntToStr(Dm.LocalQueue[i].QueueSize), '');

      if (Dm.LocalQueue[i].QueueSize > MxQSize) then
        MxQSize := Dm.LocalQueue[i].QueueSize;
    end;
    SendLogEvent(etInfo, 'MxQSize = ' + IntToStr(MxQSize), '');

    QueueSizeChange := MxQSize - FPrevQueueSize;
    FPrevQueueSize := MxQSize;
    Diff := abs(QueueSizeChange);
    SendLogEvent(etInfo, 'Diff = ' + inttostr(Diff) + ', ' +
                         'QueueSizeChange = ' + inttostr(QueueSizeChange) , '');

    for i := Low(Dm.RemoteQueue) to High(Dm.RemoteQueue) do
      SendLogEvent(etInfo, 'Dm.RemoteQueue[' + inttostr(i) + '].QueueSize = ' + IntToStr(Dm.RemoteQueue[i].QueueSize), '');


    if ((MxQSize/QUEUE_CAPACITY) > 0.01) then
    begin

      // 큐 크기가 감소 중이면
      if QueueSizeChange < 0 then
      begin
        if ((MxQSize / QUEUE_CAPACITY) < 0.05)  then //10% 이내
        begin
          FTimer.Interval := FTimer.Interval - 500;
          SendLogEvent(etInfo, 'Timer interval decreased to ' + IntToStr(FTimer.Interval) + 'ms', '');
        end
        else
        begin
          FTimer.Interval := FTimer.Interval - 1000;
          SendLogEvent(etInfo, 'Timer interval decreased to ' + IntToStr(FTimer.Interval) + 'ms', '');
        end;
      end
      else if QueueSizeChange > 0 then
      begin
        if ((MxQSize / QUEUE_CAPACITY) < 0.05) then // 10% 이내
        begin
          FTimer.Interval := FTimer.Interval + 500;
          SendLogEvent(etInfo, 'Timer interval increased to ' + IntToStr(FTimer.Interval) + 'ms', '');
        end
        else
        begin
          FTimer.Interval := FTimer.Interval + 1000;
          SendLogEvent(etInfo, 'Timer interval increased to ' + IntToStr(FTimer.Interval) + 'ms', '');
        end;
      end;
    end;

    Synchronize(EmptyMemoLine);
    SendLogEvent(etInfo, 'Insert Data: ', DateTimeToStr(InputTime));

    Synchronize(EmptyMemoLine);
    SendLogEvent(etInfo, Format('skip cnt %d, %d, %d, %d, %d, %d, %d, %d, %d, %d, %d, %d, %d, %d',
                                [(StartLoc[0]), (StartLoc[1]), (StartLoc[2]), (StartLoc[3]), (StartLoc[4]),
                                 (StartLoc[5]), (StartLoc[6]), (StartLoc[7]), (StartLoc[8]), (StartLoc[9]),
                                 (StartLoc[10]), (StartLoc[11]), (StartLoc[12]), (StartLoc[13])]), '');
    Synchronize(EmptyMemoLine);

    for i := Low(TblArr) to High(TblArr) do
    begin
      ClearData; // 데이터 처리전 배열 초기화
      FInpData.TblName := TblArr[i];
      FInpData.Rec := InputTime;
      ReadRecord1(i, StartLoc[i]);

      // TPFullArr[i] := FFullData; // TPFullArr가 선언되지 않았으므로 주석 처리
      // Dm.LocalDataQueue.PushItem(FFullData); // 큐에 푸시
    end;

    InputTime := IncMinute(InputTime, 15);
  end;
end;

procedure TDataReadThread.EmptyMemoLine;
begin
  MainF.memo1.Lines.Add('');
end;

procedure TDataReadThread.TerminatedSet;
begin
  inherited;
  FTimer.Enabled := False;
  PostThreadMessage(ThreadID, WM_TERMINATE_THREAD, 0, 0);
end;

procedure TDataReadThread.Execute;
var
  Msg: TMsg;
  i: Integer;
begin
  TblArr := ['t0102001', 't0102002', 't0102003', 't0102004',
              't0202001', 't0202002', 't0202003', 't0202004',
              't0302001', 't0302002', 't0302003',
              't0402001', 't0402002', 't0402003'];

  SetLength(StartLoc, Length(TblArr));

  for i := Low(TblArr) to High(TblArr) do
  begin
    StartLoc[i] := Random(3000);
  end;
  StartLoc[0] := 1;
  StartLoc[4] := 501;
  StartLoc[8] := 1001;
  StartLoc[11] := 1501;

  FTimer := TTimer.Create(nil);
  FTimer.Interval := 3 * 1000; // 초기 2초
  FTimer.OnTimer := OnTimer;
  FTimer.Enabled := True;
  OnTimer(nil); // 즉시 첫 실행

  while not Terminated do
  begin
    WaitMessage;
    while PeekMessage(Msg, 0, 0, 0, PM_REMOVE) do
    begin
      if Msg.message = WM_TERMINATE_THREAD then
      begin
        Terminate;
        Break;
      end;
      TranslateMessage(Msg);
      DispatchMessage(Msg);
    end;
  end;

  FTimer.Enabled := False;
end;

end.
