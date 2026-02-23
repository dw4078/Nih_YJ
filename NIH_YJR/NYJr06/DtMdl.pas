unit DtMdl;

interface

uses
  FileLogger,
  CommonTypes, System.SysUtils, System.Classes, Uni, Data.DB, MemDS, DBAccess,
  UniProvider, MySQLUniProvider, Generics.Collections, Math, SyncObjs,
  IniFiles,Vcl.Graphics, Vcl.Imaging.pngimage, windows;

{$R Nihyj_img.res}
  procedure LoadPngFromResource(Picture: TPicture; const ResName: string);
  procedure InitializeGlobalSync;
  procedure FinalizeGlobalSync;
  function GetIpSemaphore(const AIP: string): TSemaphore;

const
  BUILD_SEQ = '01';
  MySQL_PORT = 3306;
  RDB_IP = '14.42.209.171';
  CYCLE_INTERVAL_MS = 5 * 60 * 1000; // 5분 단위 (밀리초)

  MAX_CONNECT_RETRIES = 2;
  CONNECT_TIMEOUT_MS  = 6000;
  READ_TIMEOUT_MS     = 12000;
  RETRY_DELAY_MS      = 1200;
  NET_RECOVERY_THRESHOLD = 2;

type
  TRecMenuP = record
    Caption: string;
    BldCode: string;
    SubCount: integer;
    SubSel: integer;
    Visible: boolean;
  end;

  TRecMenuC = record
    Caption: string;
    Visible: boolean;
  end;

  RecArrMenuC = record
    ArrIMenuC: array of TRecMenuC;
  end;

  TDm = class(TDataModule)
    MySQLProv: TMySQLUniProvider;
    QryG: TUniQuery;
    TblG: TUniTable;
    QryH: TUniQuery;
    TblH: TUniTable;
    QryEvL: TUniQuery;
    QryTag: TUniQuery;
    QryEvR: TUniQuery;
    ConnT: TUniConnection;
    QryGL: TUniQuery;
    QryGR: TUniQuery;
    QryEV: TUniQuery;
    procedure DataModuleCreate(Sender: TObject);
  private
    FLQueTemp: TArray<TThreadedQueue<TTPTemp>>;
    FLQueFlow: TArray<TThreadedQueue<TTPFlow>>;
    FLQueTempCapacity: Integer;
    FLQueFlowCapacity: Integer;

    FRQueTemp: TArray<TThreadedQueue<TTPTemp>>;
    FRQueFlow: TArray<TThreadedQueue<TTPFlow>>;
    FRQueTempCapacity: Integer;
    FRQueFlowCapacity: Integer;

    // 메뉴 드라이브 로직용 변수
    FCurrentTableName: string;
    FFilterCondition: string;
    FSortField: string;

    FIpMapLock: TCriticalSection;

    procedure InitializeQueues;
  public
    ConnL: TUniConnection;
    ConnR: TUniConnection;
    FileLogger: TFileLogger;

    EquipMap: TDictionary<string, string>;
    TempIpIndexMap: TDictionary<string, Integer>;
    FIpMap: TDictionary<string, TIpStatusInfo>;
    FSensors: TArray<TSensorInfo>;

    TcpErr: Boolean;
    DataErr: Boolean;
    RDbErr: Boolean;
    TcpErr_Cnt: Integer;
    TcpErr_Hold: Integer;
    Min3Pow: Single;
    Max3Pow: Single;
//    CycleInterval: Cardinal;

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property Conn1: TUniConnection read ConnL;
    property Conn2: TUniConnection read ConnR;
    property Sensors: TArray<TSensorInfo> read FSensors;

    property LQueTemp: TArray<TThreadedQueue<TTPTemp>> read FLQueTemp;
    property LQueFlow: TArray<TThreadedQueue<TTPFlow>> read FLQueFlow;
    property LQueTempCapacity: Integer read FLQueTempCapacity;
    property LQueFlowCapacity: Integer read FLQueFlowCapacity;

    property RQueTemp: TArray<TThreadedQueue<TTPTemp>> read FRQueTemp;
    property RQueFlow: TArray<TThreadedQueue<TTPFlow>> read FRQueFlow;
    property RQueTempCapacity: Integer read FRQueTempCapacity;
    property RQueFlowCapacity: Integer read FRQueFlowCapacity;

    // 메뉴 드라이브 로직용 속성
    property CurrentTableName: string read FCurrentTableName write FCurrentTableName;
    property FilterCondition: string read FFilterCondition write FFilterCondition;
    property SortField: string read FSortField write FSortField;

    procedure LoadSensors;
    procedure SetSensorErrorCount(const AIP: string; ATagID: Byte; AErrCount: Integer);
    procedure IncSensorErrorCount(const AIP: string; ATagID: Byte);
    procedure ResetSensorErrorCount(const AIP: string; ATagID: Byte);
    procedure InitTempIpIndexMap;

    procedure LoadIPInfo;
    procedure LoadTableData(const TableName: string);
    procedure ApplyFilter(const Filter: string);
    procedure ApplySort(const FieldName: string);

    procedure SetTempValue(Index: Integer; Value: Single);
    procedure SetFlowValue(Index: Integer; ValueA, ValueS: Single);

    procedure InitGlobalLogFilter;
    function  GetSettingsIniPath: string;
    function  LoadLogFilterFromIni: TLogEventTypes;
    procedure SaveLogFilterToIni(const Filter: TLogEventTypes);
//    function  GetCycleIntervalFromDB: integer;
    function  LoadMeasureRangeFromIni: TMeasureRange;
    function  NewTempDbConnection(IsBackup: Boolean): TUniConnection;
    procedure TryReconnectBackupDb;

    function HasAnyUsedSensor(const AIP: string): Boolean; // ← 추가

    // ---- FIpMap thread-safe access ----
    function TryGetIpInfoLocked(const AIP: string; out Info: TIpStatusInfo): Boolean;
    procedure SetIpInfoLocked(const AIP: string; const Info: TIpStatusInfo);

    // 선택(권장): 존재할 때만 업데이트
    function UpdateIpInfoLocked(const AIP: string; const Updater: TFunc<TIpStatusInfo, TIpStatusInfo>): Boolean;
  end;

var
  Dm: TDm;
  Arr_MenuPI: array of TRecMenuP;
  GrpIMenuC: array of RecArrMenuC;
  TagCnt: integer;
  GTempData: TTPTemp;
  GFlowData: TTPFlow;
  GTempLock, GFlowLock: TCriticalSection;
  GlobalLogFilter: TLogEventTypes;
  MeaRange: TMeasureRange;
  ConnLOk, ConnROk : boolean;
  ConnLMsg, ConnRMsg : string;
  StartTime, NextCycleTime: TDateTime; // 주기 시작 시각, 다음 주기 시작 시각
  GIpSemaphoreMap: TDictionary<string, TSemaphore>;  // IP별 세마포어 (동시 1개만 허용)
  GGlobalInitLock: TCriticalSection;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}
uses Settings;

// 프로그램 시작/종료 시 초기화 (YjMain.FormDestroy)
procedure InitializeGlobalSync;
begin
  GGlobalInitLock := TCriticalSection.Create;
  GIpSemaphoreMap := TDictionary<string, TSemaphore>.Create;
end;

procedure FinalizeGlobalSync;
var
  Pair: TPair<string, TSemaphore>;
begin
  for Pair in GIpSemaphoreMap do
    Pair.Value.Free;
  GIpSemaphoreMap.Free;
  GGlobalInitLock.Free;
end;

// IP별 세마포어 가져오기 (없으면 생성)
function GetIpSemaphore(const AIP: string): TSemaphore;
begin
  GGlobalInitLock.Acquire;
  try
    if not GIpSemaphoreMap.TryGetValue(AIP, Result) then
    begin
      // ← 반드시 이렇게 4개 파라미터 써야 10.2에서 됨!
      Result := TSemaphore.Create(nil, 1, 1, '');   // Security, Initial, Max, Name
      GIpSemaphoreMap.Add(AIP, Result);
    end;
  finally
    GGlobalInitLock.Release;
  end;
end;

procedure LoadPngFromResource(Picture: TPicture; const ResName: string);
var
  ResStream: TResourceStream;
  Png: TPngImage;
begin
  ResStream := TResourceStream.Create(HInstance, ResName, RT_RCDATA);
  try
    Png := TPngImage.Create;
    try
      Png.LoadFromStream(ResStream);
      Picture.Assign(Png);
    finally
      Png.Free;
    end;
  finally
    ResStream.Free;
  end;
end;

procedure TDm.InitGlobalLogFilter;
begin
  GlobalLogFilter := LoadLogFilterFromIni;  // ← 설정 유닛에서 함수 호출
end;

function TDm.GetSettingsIniPath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'settings.ini';
end;

constructor TDm.Create(AOwner: TComponent);
begin
  inherited;

  InitializeGlobalSync;
  FIpMapLock := TCriticalSection.Create;

  ConnL := TUniConnection.Create(Self);
  ConnL.ProviderName := 'MySQL';
  ConnL.Server := 'localhost';
  ConnL.Database := 'yj2503';
  ConnL.Username := 'yj2503';
  ConnL.Password := '*yj2503';
  ConnL.Port := MySQL_PORT;
  ConnL.LoginPrompt := False;

  ConnR := TUniConnection.Create(Self);
  ConnR.ProviderName := 'MySQL';
  ConnR.Server := RDb_IP;
  ConnR.Database := 'yj2503';
  ConnR.Username := 'yj2503';
  ConnR.Password := '*yj2503';
  ConnR.Port := MySQL_PORT;
  ConnR.LoginPrompt := False;

  FLQueTempCapacity := 500;   FLQueFlowCapacity := 500;
  FRQueTempCapacity := 500;   FRQueFlowCapacity := 500;

  TcpErr := False;
  DataErr := False;
  RDbErr := False;
  TcpErr_Cnt := 0;
  TcpErr_Hold := 1000;
  Min3Pow := 0.0;
  Max3Pow := 1000000.0;

  InitializeQueues;
end;

destructor TDm.Destroy;
var
  I: Integer;
begin
  for I := Low(FLQueTemp) to High(FLQueTemp) do
  begin
    FreeAndNil(FLQueTemp[I]);
    FreeAndNil(FLQueFlow[I]);
  end;

  for I := Low(FRQueTemp) to High(FRQueTemp) do
  begin
    FreeAndNil(FRQueTemp[I]);
    FreeAndNil(FRQueFlow[I]);
  end;

  EquipMap.Free;
  TempIpIndexMap.Free;
  FreeAndNil(FIpMapLock);

  inherited;
end;

procedure TDm.DataModuleCreate(Sender: TObject);
begin
  if QryG.Connection = nil then QryG.Connection := Conn1;
  if QryH.Connection = nil then QryH.Connection := Conn1;
  if TblG.Connection = nil then TblG.Connection := Conn1;
  if TblH.Connection = nil then TblH.Connection := Conn1;

  if QryTag.Connection = nil then QryTag.Connection := Conn1;
  if QryEvL.Connection = nil then QryEvL.Connection := Conn1;
  if QryEvR.Connection = nil then QryEvR.Connection := Conn2;
  if QryEv.Connection  = nil then QryEv.Connection  := Conn1;

//  CycleInterval := 5 * 60 * 1000; // GetCycleIntervalFromDB * 60 * 1000;

// 연결 시도
  ConnLOk := true;
  try
    ConnL.Connect;
  except
    on E: Exception do
    begin
      ConnLMsg := 'Database 연결 실패: ' + E.Message;
      ConnLOk := False;
    end;
  end;

  ConnROk := true;
  try
    ConnR.Connect;
  except
    on E: EAccessViolation do
    begin
      ConnRMsg := '원격 Database 연결 실패: Access Violation - ' + E.Message;
      ConnROk := False;
    end;
    on E: Exception do
    begin
      ConnRMsg := '원격 Database 연결 실패: ' + E.Message;
      ConnROk := False;
    end;
  end;

  FIpMap:= TDictionary<string, TIpStatusInfo>.Create();
  EquipMap := TDictionary<string, string>.Create;

  FileLogger := TFileLogger.Create(ExtractFilePath(ParamStr(0)) + 'log');

  InitTempIpIndexMap;

  QryTag.Open;
  TagCnt := QryTag.RecordCount;
  LoadSensors;

  InitGlobalLogFilter;
  MeaRange:= LoadMeasureRangeFromini;

end;

procedure TDm.InitializeQueues;
begin
  SetLength(FLQueTemp, 1);
  SetLength(FLQueFlow, 1);
  FLQueTemp[0] := TThreadedQueue<TTPTemp>.Create(FLQueTempCapacity, 500, 500);
  FLQueFlow[0] := TThreadedQueue<TTPFlow>.Create(FLQueFlowCapacity, 500, 500);

  SetLength(FRQueTemp, 1);
  SetLength(FRQueFlow, 1);
  FRQueTemp[0] := TThreadedQueue<TTPTemp>.Create(FRQueTempCapacity, 500, 500);
  FRQueFlow[0] := TThreadedQueue<TTPFlow>.Create(FRQueFlowCapacity, 500, 500);
end;

procedure TDm.LoadSensors;
var
  i : integer;
begin
  SetLength(FSensors, 0);

  QryTag.Refresh;
  QryTag.Last;
  SetLength(FSensors, TagCnt);
  QryTag.First;

  i := 0;
  while not QryTag.Eof do
  begin
    with FSensors[i] do
    begin
      try
        EQNAME   := QryTag.FieldByName('EQNAME').AsString;
        EQCD     := QryTag.FieldByName('EQCD').AsString;
        TAG_NAME := QryTag.FieldByName('TAG_NAME').AsString;
        TBL_NAME := QryTag.FieldByName('TBL_NAME').AsString;
        TAG_TYPE := QryTag.FieldByName('TAG_TYPE').AsInteger;
        TAG_SEQ  := QryTag.FieldByName('TAG_SEQ').AsInteger;
        TAG_USE  := QryTag.FieldByName('TAG_USE').AsBoolean;
        TAG_LOC  := QryTag.FieldByName('TAG_LOC').AsInteger;
        TAG_GROUP:= QryTag.FieldByName('TAG_GROUP').AsInteger;
        IPADDR   := QryTag.FieldByName('IPADDR').AsString;

        TAG_PORT := QryTag.FieldByName('TAG_PORT').AsInteger;
        TAG_ID := QryTag.FieldByName('TAG_ID').AsInteger;
        ERRCNT := 0;
        NetError := False;
      except
        on E: Exception do
        begin
          raise Exception.Create('Error loading sensor: ' + E.Message);
        end;
      end;
    end;
    inc(i);
    QryTag.Next;
  end;

end;

procedure TDm.InitTempIpIndexMap;
var
  i, Index: Integer;
  IP: string;
begin
  TempIpIndexMap := TDictionary<string, Integer>.Create;
  Index := 0;

  for i := 0 to High(FSensors) do
  begin
    if FSensors[i].TAG_TYPE = 7 then // 온도 센서만 대상
    begin
      IP := FSensors[i].IPADDR;

      if not TempIpIndexMap.ContainsKey(IP) then
      begin
        TempIpIndexMap.Add(IP, Index);
        Inc(Index);
      end;
    end;
  end;
end;

procedure TDm.SetSensorErrorCount(const AIP: string; ATagID: Byte; AErrCount: Integer);
var
  i: Integer;
begin
  for i := 0 to High(FSensors) do
  begin
    if (FSensors[i].IPADDR = AIP) and (FSensors[i].TAG_ID = ATagID) then
    begin
      FSensors[i].ERRCNT := AErrCount;
      Exit; // 첫 번째 일치 항목만 수정
    end;
  end;
end;

procedure TDm.IncSensorErrorCount(const AIP: string; ATagID: Byte);
var
  i: Integer;
begin
  for i := 0 to High(FSensors) do
  begin
    if (FSensors[i].IPADDR = AIP) and (FSensors[i].TAG_ID = ATagID) then
    begin
      Inc(FSensors[i].ERRCNT);
      Exit;
    end;
  end;
end;

procedure TDm.ResetSensorErrorCount(const AIP: string; ATagID: Byte);
begin
  SetSensorErrorCount(AIP, ATagID, 0);
end;


procedure TDm.LoadIPInfo;
var
  IP: string;
  Info: TIpStatusInfo;
begin
  with QryG do
  begin
    Close;
    SQL.Clear;
    SQL.Add('SELECT * FROM iptable');
    SQL.Add('GROUP BY EQCD');
    Open;
  end;

  FIpMapLock.Acquire;
  try
    FIpMap.Clear;

    QryG.First;
    while not QryG.Eof do
    begin
      IP := QryG.Fields[0].AsString;

      Info.EQCD := QryG.FieldByName('EQCD').AsString;
      Info.EQNAME := QryG.FieldByName('EQNAME').AsString;
      Info.IPCLS := QryG.FieldByName('IPCLS').AsString;

      if QryG.FieldByName('IpUse').AsBoolean = False then
      begin
        Info.IpUse := False;
        Info.IsAvailable := False;
        Info.RetryCount := -1;
        Info.LastFailedTime := 0;
        Info.LastChecked := Now;
      end
      else
      begin
        Info.IpUse := True;
        Info.IsAvailable := True;
        Info.LastChecked := Now;
        // 나머지 필드가 record에 존재하면 초기화 정책을 맞추세요.
      end;

      FIpMap.AddOrSetValue(IP, Info);
      QryG.Next;
    end;
  finally
    FIpMapLock.Release;
  end;
end;

procedure TDm.LoadTableData(const TableName: string);
begin
  FCurrentTableName := TableName;
  TblG.Close;
  TblG.TableName := TableName;
  TblG.Open;
end;

procedure TDm.ApplyFilter(const Filter: string);
begin
  FFilterCondition := Filter;
  TblG.Filter := Filter;
  TblG.Filtered := (Filter <> '');
end;

procedure TDm.ApplySort(const FieldName: string);
begin
  FSortField := FieldName;
  TblG.IndexFieldNames := FieldName;
end;


procedure TDm.SetTempValue(Index: Integer; Value: Single);
begin
  GTempLock.Enter;
  try
    case Index of
      1: GTempData.Temp1 := Value;
      2: GTempData.Temp2 := Value;
      3: GTempData.Temp3 := Value;
      4: GTempData.Temp4 := Value;
      5: GTempData.Temp5 := Value;
      6: GTempData.Temp6 := Value;
      7: GTempData.Temp7 := Value;
      8: GTempData.Temp8 := Value;
      9: GTempData.Temp9 := Value;
     10: GTempData.Temp10:= Value;
    end;
  finally
    GTempLock.Leave;
  end;
end;


procedure TDm.SetFlowValue(Index: Integer; ValueA, ValueS: Single);
begin

  GFlowLock.Enter;
  try
    case Index of
      1: begin
           GFlowData.Flow1 := ValueS;
           GFlowData.AFlow1:= ValueA;
         end;
      2: begin
           GFlowData.Flow2 := ValueS;
           GFlowData.AFlow2:= ValueA;
         end;
      3: begin
           GFlowData.Flow3 := ValueS;
           GFlowData.AFlow3:= ValueA;
         end;
      4: begin
           GFlowData.Flow4 := ValueS;
           GFlowData.AFlow4:= ValueA;
         end;
      5: begin
           GFlowData.Flow5 := ValueS;
           GFlowData.AFlow5:= ValueA;
         end;
    end;
  finally
    GFlowLock.Leave;
  end;

end;

function TDm.LoadLogFilterFromIni: TLogEventTypes;
var
  Ini: TIniFile;
  Filter: TLogEventTypes;
begin
  Ini := TIniFile.Create(GetSettingsIniPath);
  try
    Filter := [];
    Include(Filter, etDebug);
    if Ini.ReadBool('LogFilter', 'Info', True) then
      Include(Filter, etInfo);
    if Ini.ReadBool('LogFilter', 'Warning', True) then
      Include(Filter, etWarning);
    if Ini.ReadBool('LogFilter', 'Error', True) then
      Include(Filter, etError);
    if Ini.ReadBool('LogFilter', 'Data', True) then
      Include(Filter, etData);
    if Ini.ReadBool('LogFilter', 'Report', True) then
      Include(Filter, etReport);
    Result := Filter;
  finally
    Ini.Free;
  end;
end;

function TDm.LoadMeasureRangeFromIni: TMeasureRange;
var
  Ini: TIniFile;
  R: TMeasureRange;
  FS: TFormatSettings;
begin
  FS := TFormatSettings.Invariant; // 항상 '.' 소수점 사용
  Ini := TIniFile.Create(GetSettingsIniPath);
  try
    R.VolMin := StrToFloat(Ini.ReadString('Measure Range', 'VolMin', '0'), FS);
    R.VolMax := StrToFloat(Ini.ReadString('Measure Range', 'VolMax', '480'), FS);
    R.CurMin := StrToFloat(Ini.ReadString('Measure Range', 'CurMin', '0'), FS);
    R.CurMax := StrToFloat(Ini.ReadString('Measure Range', 'CurMax', '400'), FS);
    R.PowMin := StrToFloat(Ini.ReadString('Measure Range', 'PowMin', '0'), FS);
    R.PowMax := StrToFloat(Ini.ReadString('Measure Range', 'PowMax', '192'), FS);
    R.TmpMin := StrToFloat(Ini.ReadString('Measure Range', 'TmpMin', '-100'), FS);
    R.TmpMax := StrToFloat(Ini.ReadString('Measure Range', 'TmpMax', '200'), FS);
    R.FlaMin := StrToFloat(Ini.ReadString('Measure Range', 'FlaMin', '0'), FS);
    R.FlaMax := StrToFloat(Ini.ReadString('Measure Range', 'FlaMax', '999999'), FS);
    R.FlrMin := StrToFloat(Ini.ReadString('Measure Range', 'FlrMin', '9'), FS);
    R.FlrMax := StrToFloat(Ini.ReadString('Measure Range', 'FlrMax', '9999.9'), FS);
    R.EcMin  := StrToFloat(Ini.ReadString('Measure Range', 'EcMin', '0'), FS);
    R.EcMax  := StrToFloat(Ini.ReadString('Measure Range', 'EcMax', '5000'), FS);
    R.PhMin  := StrToFloat(Ini.ReadString('Measure Range', 'PhMin', '0'), FS);
    R.PhMax  := StrToFloat(Ini.ReadString('Measure Range', 'PhMax', '14'), FS);
  finally
    Ini.Free;
  end;
  Result := R;
end;

{
function TDm.GetCycleIntervalFromDB: integer;
var
  Ini: TIniFile;
  Minutes : integer;
begin
  Minutes := 0;

  with QryG do
  begin
    Close;
    SQL.Text := 'SELECT * FROM confi ' +
                'WHERE cfname = :cfname ';
    ParamByName('cfname').AsString := 'CycleInterval';
    Open;
  end;

  Minutes := strtoint(QryG.FieldByName('cfval').AsString);

  if (Minutes > 30) or (Minutes < 2) then
    Minutes := 2;

  Result := Minutes;
end;
}

procedure TDm.SaveLogFilterToIni(const Filter: TLogEventTypes);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(GetSettingsIniPath);
  try
    Ini.WriteBool('LogFilter', 'Info', etInfo in Filter);
    Ini.WriteBool('LogFilter', 'Warning', etWarning in Filter);
    Ini.WriteBool('LogFilter', 'Error', etError in Filter);
    Ini.WriteBool('LogFilter', 'Data', etData in Filter);
    Ini.WriteBool('LogFilter', 'Report', etReport in Filter);
  finally
    Ini.Free;
  end;
end;


function TDm.NewTempDbConnection(IsBackup: Boolean): TUniConnection;
var
  Conn: TUniConnection;
begin
  Conn := TUniConnection.Create(nil);
  Conn.ProviderName := 'MySQL';

  if IsBackup then
  begin
    Conn.Server := ConnR.Server;
    Conn.Database := ConnR.Database;
    Conn.Username := ConnR.Username;
    Conn.Password := ConnR.Password;
    Conn.Port := ConnR.Port;
  end
  else
  begin
    Conn.Server := ConnL.Server;
    Conn.Database := ConnL.Database;
    Conn.Username := ConnL.Username;
    Conn.Password := ConnL.Password;
    Conn.Port := ConnL.Port;
  end;

  Conn.LoginPrompt := False;
  Conn.Connected := True;
  Result := Conn;
end;


procedure TDm.TryReconnectBackupDb;
begin
  if Assigned(ConnR) and not ConnR.Connected then
  begin
    try
      ConnR.Connected := True;
    except
      on E: Exception do
      begin
        LogFileFallback(etError, 'Dm', '백업 DB 재연결 실패', E.Message);

        if Assigned(ConnL) and ConnL.Connected then
        begin
          try
            QryGL.Connection := ConnL;
            QryGL.Close;
            QryGL.SQL.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
                               'VALUES (:evtime, :evcls, :evsrc, :evrem)';
            QryGL.ParamByName('evtime').AsDateTime := Now;
            QryGL.ParamByName('evcls').AsString := 'Warn';
            QryGL.ParamByName('evsrc').AsString := 'MainF';
            QryGL.ParamByName('evrem').AsString := '백업 DB 재연결 실패: ' + E.Message;
            QryGL.ExecSQL;
          except
            // 무시
          end;
        end;
      end;
    end;
  end;
end;

function TDm.HasAnyUsedSensor(const AIP: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(FSensors) do
    if (FSensors[i].IPADDR = AIP)and (FSensors[i].TAG_USE) then
      Exit(True);
end;

function TDm.TryGetIpInfoLocked(const AIP: string; out Info: TIpStatusInfo): Boolean;
begin
  FIpMapLock.Acquire;
  try
    Result := FIpMap.TryGetValue(AIP, Info);
  finally
    FIpMapLock.Release;
  end;
end;

procedure TDm.SetIpInfoLocked(const AIP: string; const Info: TIpStatusInfo);
begin
  FIpMapLock.Acquire;
  try
    // 존재하지 않아도 갱신 가능하게
    FIpMap.AddOrSetValue(AIP, Info);
  finally
    FIpMapLock.Release;
  end;
end;

// 선택(권장)
function TDm.UpdateIpInfoLocked(const AIP: string;
  const Updater: TFunc<TIpStatusInfo, TIpStatusInfo>): Boolean;
var
  Cur: TIpStatusInfo;
begin
  Result := False;
  if not Assigned(Updater) then Exit;

  FIpMapLock.Acquire;
  try
    if not FIpMap.TryGetValue(AIP, Cur) then
      Exit(False);

    Cur := Updater(Cur);
    FIpMap.AddOrSetValue(AIP, Cur);
    Result := True;
  finally
    FIpMapLock.Release;
  end;
end;


initialization
  GTempLock := TCriticalSection.Create;
  GFlowLock := TCriticalSection.Create;

finalization
  GTempLock.Free;
  GFlowLock.Free;

end.
