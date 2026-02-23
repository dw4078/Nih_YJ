unit CommonTypes;

interface

uses
  DateUtils, Math, System.SysUtils, SyncObjs, System.Generics.Collections;

type
  // ============================================================================
  // 전력 데이터 레코드 (히트펌프 1, 2, 3)
  // ============================================================================
  // ha2512 프로젝트는 전력 센서가 3개로 증가했으나
  // 각 센서는 간단한 합계 데이터만 수집 (상세 항목 축소)

  TTPElec = record
    TblName: string;           // 테이블 이름 (t0102001, t0102002, t0102003)
    Rec: TDateTime;            // 측정 시간

    // 합계 데이터만 저장 (히트펌프별 간소화된 구조)
    TotAct: Double;            // 합계 유효전력 (kW)
    TotRec: Double;            // 합계 무효전력 (kVar)
    TotApp: Double;            // 합계 피상전력 (kVA)
    TotPF: Double;             // 합계 역률
    TotActEng: Double;         // 누적 유효전력량 (kWh)
    TotRecEng: Double;         // 누적 무효전력량 (kVarh)
    TotAppEng: Double;         // 누적 피상전력량 (kVAh)
  end;

  // ============================================================================
  // 온도/유량/습도 통합 데이터 레코드
  // ============================================================================
  // ha2512 프로젝트는 단일 테이블(t0188001)에 모든 환경 데이터 통합

  TTPEnv = record
    TblName: string;           // 테이블 이름 (t0188001)
    Rec: TDateTime;            // 측정 시간

    // 온도 센서 (입구/출구)
    TEMP1I, TEMP1O: Double;    // 온도센서1 입구/출구
    TEMP2I, TEMP2O: Double;    // 온도센서2 입구/출구
    TEMP3I, TEMP3O: Double;    // 온도센서3 입구/출구

    // 누적 유량
    AFLOW1: Double;            // 유량센서1 누적
    AFLOW2: Double;            // 유량센서2 누적
    AFLOW3: Double;            // 유량센서3 누적

    // 온습도 센서 A1, A2 (온도, 습도, 조도)
    TEMPA1, HUMDA1, ILLUA1: Double;
    TEMPA2, HUMDA2, ILLUA2: Double;

    // 유량 센서 B1 (누적)
    AFLOWB1: Double;

    // 온도 센서 C1, C2
    TEMPC1, TEMPC2: Double;

    // 히트펌프 1 계산값
    DTIME1: Double;            // 가동 시간 (분)
    DTEMP1: Double;            // 온도차 (℃)
    DFLOW1: Double;            // 순간 유량 (L/min)
    DENG1: Double;             // 열량 (kWh)
    SCAL1: Double;             // 누적 열량 (kWh)
    COP1: Double;              // 성적계수 (COP)

    // 히트펌프 2 계산값
    DTIME2: Double;            // 가동 시간 (분)
    DTEMP2: Double;            // 온도차 (℃)
    DFLOW2: Double;            // 순간 유량 (L/min)
    DENG2: Double;             // 열량 (kWh)
    SCAL2: Double;             // 누적 열량 (kWh)
    COP2: Double;              // 성적계수 (COP)

    // 히트펌프 3 계산값
    DTIME3: Double;            // 가동 시간 (분)
    DTEMP3: Double;            // 온도차 (℃)
    DFLOW3: Double;            // 순간 유량 (L/min)
    DENG3: Double;             // 열량 (kWh)
    SCAL3: Double;             // 누적 열량 (kWh)
    COP3: Double;              // 성적계수 (COP)
  end;

  // 배열 타입
  TTPElecArr = array of TTPElec;
  TTPEnvArr = array of TTPEnv;

  // ============================================================================
  // 센서 정보 레코드 (모니터링용 - 표시 및 상태 확인용)
  // ============================================================================
  TSensorInfo = record
    EQCD      : string;        // 장비 코드 (E101~E109)
    TAG_NAME  : string;        // 센서 이름
    TBL_NAME  : string;        // 테이블 이름
    TAG_PROTO : Integer;       // 프로토콜 (1:Modbus, 2:온습도, 3:유량B1)
    TAG_TYPE  : Integer;       // 센서 타입 (2:전력, 4:유량, 7:온도/습도)
    TAG_SEQ   : Byte;          // 순번
    TAG_LOC   : Byte;          // 위치
    TAG_GROUP : Byte;          // 그룹
    TAG_USE   : Boolean;       // 사용 여부
    IPADDR    : string;        // IP 주소
    TAG_PORT  : Integer;       // 포트
    TAG_ID    : Byte;          // ID
    // 모니터링용 상태 정보
    LastUpdate: TDateTime;     // 마지막 업데이트 시간
    IsOnline  : Boolean;       // 온라인 상태
  end;

  PSensorInfo = ^TSensorInfo;

  // ============================================================================
  // 로그 이벤트 타입
  // ============================================================================
  TLogEventType = (
    etError,      // 오류
    etWarning,    // 경고
    etInfo,       // 정보
    etReport,     // 리포트
    etData,       // 데이터
    etDebug,      // 디버그
    etExit        // 종료
  );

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

  // ============================================================================
  // 테이블 업데이트 이벤트 (DB 변경 감지용)
  // ============================================================================
  TUpdateSourceType = (ustLocal, ustRemote);

  TTableUpdateEvent = record
    TableName: string;
    Timestamp: TDateTime;
    SourceType: TUpdateSourceType;
  end;

  TTableUpdateProc = procedure(const UpdateEvent: TTableUpdateEvent) of object;

  // ============================================================================
  // IP/센서 상태 정보 (모니터링용)
  // ============================================================================
  TIpStatusInfo = record
    IsAvailable: Boolean;
    LastFailedTime: TDateTime;
    RetryCount: Integer;
    LastChecked: TDateTime;

    EQCD: string;
    EQNAME: string;
    IPCLS: string;

    procedure Reset;
    function StatusText: string;
  end;

  // ============================================================================
  // 사용자 정보
  // ============================================================================
  TUserInfo = record
    UId, UPw, UCls: String;
  end;

  // ============================================================================
  // 측정 범위 (차트/게이지 표시용)
  // ============================================================================
  TMeasureRange = record
    // 전력 관련
    PowMin, PowMax: Double;    // 전력 범위 (kW)
    EngMin, EngMax: Double;    // 전력량 범위 (kWh)
    PFMin, PFMax: Double;      // 역률 범위

    // 온도 관련
    TmpMin, TmpMax: Double;    // 온도 범위 (℃)
    DtmpMin, DtmpMax: Double;  // 온도차 범위 (℃)

    // 유량 관련
    FlwMin, FlwMax: Double;    // 순간 유량 범위 (L/min)
    AflwMin, AflwMax: Double;  // 누적 유량 범위 (L)

    // 습도/조도 관련
    HumMin, HumMax: Double;    // 습도 범위 (%)
    IlluMin, IlluMax: Double;  // 조도 범위 (lux)

    // COP 관련
    CopMin, CopMax: Double;    // COP 범위
    CalMin, CalMax: Double;    // 열량 범위 (kWh)
  end;

  // ============================================================================
  // 로그 이벤트 큐 (스레드 세이프)
  // ============================================================================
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

implementation

{ TLogEvent }

constructor TLogEvent.Create(AType: TLogEventType; const ASource, AMsg, AData: string);
begin
  EventType := AType;
  Source := ASource;
  Message := AMsg;
  Data := AData;
  Timestamp := Now;
end;

{ TIpStatusInfo }

procedure TIpStatusInfo.Reset;
begin
  IsAvailable := True;
  LastFailedTime := 0;
  RetryCount := 0;
  LastChecked := Now;
end;

function TIpStatusInfo.StatusText: string;
begin
  if not IsAvailable then
    Result := Format('비정상 (재시도: %d회)', [RetryCount])
  else if RetryCount > 0 then
    Result := Format('복구됨 (이전 실패: %d회)', [RetryCount])
  else
    Result := '정상';
end;

{ TLogEventQueue }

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

end.
