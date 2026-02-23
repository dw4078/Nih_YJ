unit CommonTypes;

interface

uses
  DateUtils, Math, System.SysUtils, SyncObjs, System.Generics.Collections;

type
  TTPElec = record
    TblName: string;
    Rec: TDateTime;

    V1n, V2n, V3n: Single;
    I1, I2, I3: Single;
    Act1, Act2, Act3: Single;
    Rec1, Rec2, Rec3: Single;
    App1, App2, App3: Single;
    pf1, pf2, pf3: Single;
    Ang1, Ang2, Ang3: Single;
    V12, V23, V31: Single;
    Freq, TotAct, TotRec: Single;
    TotApp, TotPF, TotAng: Single;
    SumI, AvgVLN, AvgVLL: Single;
    AvgI, INeut: Single;
    ThdV1, ThdV2, ThdV3: Single;
    ThdI1, ThdI2, ThdI3: Single;
    ThdVAvg, ThdIAvg: Single;
    TotActEng, TotRecEng, TotAppEng: Single;
  end;

  TTPTemp = record
    TblName: string;
    Rec: TDateTime;

    TEMP1, TEMP2: Single;
    TEMP3, TEMP4: Single;
    TEMP5, TEMP6: Single;
    TEMP7, TEMP8: Single;
    TEMP9, TEMP10: Single;
  end;

  TTPFlow = record
    TblName: string;
    Rec: TDateTime;

    FLOW1, FLOW2, FLOW3, FLOW4, FLOW5: Single;
    AFLOW1, AFLOW2, AFLOW3, AFLOW4, AFLOW5: Single;
    EC, PH: Single;
  end;

  TTPElecArr = array of TTPElec;
  TTPTempArr = array of TTPTemp;
  TTPFlowpArr = array of TTPFlow;

  TSensorInfo = record
    EQNAME  : string;
    EQCD    : string;
    TAG_NAME: string;
    TBL_NAME: string;
    TAG_TYPE: Integer;
    TAG_SEQ : Byte;
    TAG_LOC : Byte;
    TAG_GROUP: Byte;
    TAG_USE : boolean;
    IPADDR  : string;
    TAG_PORT: Integer;
    TAG_ID  : Byte;
    ERRCNT  : Integer;
    NetError: Boolean;
  end;

  PSensorInfo = ^TSensorInfo;

  TLogEventType = (etError, etWarning, etInfo, etReport, etData, etDebug, etExit);
  TLogEventTypes = set of TLogEventType;

  TLogEvent = record
    EventType: TLogEventType;
    Source: string;
    Message: string;
    Data: string;
    Timestamp: TDateTime;

    constructor Create(AType: TLogEventType; const ASource, AMsg, AData: string);
  end;

  TLogProc = procedure(const LogEvent: TLogEvent) of object;

  TUpdateSourceType = (ustLocal, ustRemote);

  TTableUpdateEvent = record
    TableName: string;
    Timestamp: TDateTime;
    SourceType: TUpdateSourceType;
  end;

  TTableUpdateProc = procedure(const UpdateEvent: TTableUpdateEvent) of object;

  TIpStatusInfo = record
    IpUse: Boolean;          // ★ 신규: 정책적 사용 여부(DB not_use 기반)
    IsAvailable: Boolean;    // (기존 유지) ★ 런타임 Online/Offline

    LastFailedTime: TDateTime;
    RetryCount: Integer;
    LastChecked: TDateTime;

    InRecoveryMode: Boolean;
    RecoveryWaitSec: Integer;
    RecoveryBackoffBase: Integer;

    EQCD: string;
    EQNAME: string;
    IPCLS : string;

    procedure Reset;
    procedure RegisterFailure;
    procedure RegisterSuccess;
    function StatusText: string;
  end;

  TUserInfo = record
    UId, UPw, UCls: String;
  end;

  TMeasureRange = record
    VolMin, VolMax: Single;
    CurMin, CurMax: Single;
    PowMin, PowMax: Single;
    TmpMin, TmpMax: Single;
    FlaMin, FlaMax: Single;
    FlrMin, FlrMax: Single;
    EcMin,  EcMax:  Single;
    PhMin,  PhMax:  Single;
  end;

  TLogEventQueue = class
  private
    FQueue: TQueue<TLogEvent>;
    FLock: TCriticalSection;
  public
    constructor Create;
    destructor Destroy; override;

    procedure PushItem(const Item: TLogEvent);
    function PopItem(var Item: TLogEvent): Boolean;
    function QueueSize: Integer;
  end;

  procedure InitNaNFlowData(var D: TTPFlow);
  procedure InitNaNTempData(var T: TTPTemp);
  procedure SafeSetTblAndRec(var D: TTPFlow; const ATbl: string; ARec: TDateTime);
  function HasAnyTempData(const T: TTPTemp): Boolean;
  function HasAnyFlowData(const F: TTPFlow): Boolean;
implementation

{ TLogEvent }

constructor TLogEvent.Create(AType: TLogEventType; const ASource, AMsg, AData: string);
begin
  EventType := AType;
  Source := ASource;
  if AData = '' then
    Message := AMsg
  else
    Message := AMsg + ': ' + AData;
  Data := AData;
  Timestamp := Now;
end;

procedure TIpStatusInfo.Reset;
begin
  //IpUse는 제외
  IsAvailable := True;
  LastFailedTime := 0;
  RetryCount := 0;
  LastChecked := Now;
  InRecoveryMode := False;
  RecoveryWaitSec := 0;
  RecoveryBackoffBase := 60; // 기본: 60초
end;

procedure TIpStatusInfo.RegisterFailure;
begin
  //IpUse는 제외
  IsAvailable := False;

  Inc(RetryCount);
  LastFailedTime := Now;
  LastChecked := Now;
  IsAvailable := False;
  InRecoveryMode := True;

  if RecoveryWaitSec = 0 then
    RecoveryWaitSec := RecoveryBackoffBase
  else if RecoveryWaitSec < 1800 then
    RecoveryWaitSec := Min(RecoveryWaitSec * 2, 1800); // 최대 30분
end;

procedure TIpStatusInfo.RegisterSuccess;
begin
  IsAvailable := True;

  RetryCount := 0;
  LastFailedTime := 0;
  LastChecked := Now;
  IsAvailable := True;
  InRecoveryMode := False;
  RecoveryWaitSec := 0;
end;

function TIpStatusInfo.StatusText: string;
begin
  if InRecoveryMode then
    Result := Format('복구 대기 중 (%d초 후 시도)', [RecoveryWaitSec])
  else if not IsAvailable then
    Result := '비정상 상태'
  else
    Result := '정상';
end;


constructor TLogEventQueue.Create;
begin
  inherited;
  FQueue := TQueue<TLogEvent>.Create;
  FLock := TCriticalSection.Create;
end;

destructor TLogEventQueue.Destroy;
begin
  FLock.Free;
  FQueue.Free;
  inherited;
end;

procedure TLogEventQueue.PushItem(const Item: TLogEvent);
begin
  FLock.Acquire;
  try
    FQueue.Enqueue(Item);
  finally
    FLock.Release;
  end;
end;

function TLogEventQueue.PopItem(var Item: TLogEvent): Boolean;
begin
  Result := False;
  FLock.Acquire;
  try
    if FQueue.Count > 0 then
    begin
      Item := FQueue.Dequeue;
      Result := True;
    end;
  finally
    FLock.Release;
  end;
end;

function TLogEventQueue.QueueSize: Integer;
begin
  FLock.Acquire;
  try
    Result := FQueue.Count;
  finally
    FLock.Release;
  end;
end;

procedure InitNaNFlowData(var D: TTPFlow);
begin
  D.TblName := '';
  D.Rec := 0;
  D.FLOW1 := NaN; D.FLOW2 := NaN; D.FLOW3 := NaN; D.FLOW4 := NaN; D.FLOW5 := NaN;
  D.AFLOW1 := NaN; D.AFLOW2 := NaN; D.AFLOW3 := NaN; D.AFLOW4 := NaN; D.AFLOW5 := NaN;
  D.EC := NaN; D.PH := NaN;
end;

procedure InitNaNTempData(var T: TTPTemp);
begin
  T.TblName := '';
  T.Rec := 0;
  T.TEMP1 := NaN; T.TEMP2 := NaN; T.TEMP3 := NaN; T.TEMP4 := NaN; T.TEMP5 := NaN;
  T.TEMP6 := NaN; T.TEMP7 := NaN; T.TEMP8 := NaN; T.TEMP9 := NaN; T.TEMP10 := NaN;
end;

procedure SafeSetTblAndRec(var D: TTPFlow; const ATbl: string; ARec: TDateTime);
begin
  if D.TblName = '' then D.TblName := ATbl;
  if D.Rec = 0 then D.Rec := ARec;
end;


function HasAnyTempData(const T: TTPTemp): Boolean;
begin
  // 대표키(Rec/TblName) 중 하나라도 설정되어 있고,
  // TEMP1..TEMP10 중 하나라도 NaN이 아니면 true
  Result :=
    (T.Rec <> 0) or (T.TblName <> '');
  if not Result then Exit;

  Result :=
    (not IsNan(T.TEMP1)) or (not IsNan(T.TEMP2)) or
    (not IsNan(T.TEMP3)) or (not IsNan(T.TEMP4)) or
    (not IsNan(T.TEMP5)) or (not IsNan(T.TEMP6)) or
    (not IsNan(T.TEMP7)) or (not IsNan(T.TEMP8)) or
    (not IsNan(T.TEMP9)) or (not IsNan(T.TEMP10));
end;

function HasAnyFlowData(const F: TTPFlow): Boolean;
begin
  // 대표키(Rec/TblName) 중 하나라도 설정되어 있고,
  // FLOW/AFLOW/EC/PH 중 하나라도 NaN이 아니면 true
  Result :=
    (F.Rec <> 0) or (F.TblName <> '');
  if not Result then Exit;

  Result :=
    (not IsNan(F.FLOW1)) or (not IsNan(F.FLOW2)) or (not IsNan(F.FLOW3)) or
    (not IsNan(F.FLOW4)) or (not IsNan(F.FLOW5)) or
    (not IsNan(F.AFLOW1)) or (not IsNan(F.AFLOW2)) or (not IsNan(F.AFLOW3)) or
    (not IsNan(F.AFLOW4)) or (not IsNan(F.AFLOW5)) or
    (not IsNan(F.EC)) or (not IsNan(F.PH));
end;

end.

