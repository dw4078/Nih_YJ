unit DtMdl;

interface

uses
  FileLogger,
  CommonTypes, System.SysUtils, System.Classes, Uni, Data.DB, MemDS, DBAccess,
  UniProvider, MySQLUniProvider, Generics.Collections, Math, SyncObjs,
  IniFiles,Vcl.Graphics, Vcl.Imaging.pngimage, windows;

{$R Nihyj_img.res}
    procedure LoadPngFromResource(Picture: TPicture; const ResName: string);

const
  BUILD_SEQ = '01';
  MySQL_PORT = 3306;
  RDB_IP = '14.42.209.171';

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
    FLQueElec: TArray<TThreadedQueue<TTPElec>>;
    FLQueTemp: TArray<TThreadedQueue<TTPTemp>>;
    FLQueFlow: TArray<TThreadedQueue<TTPFlow>>;
    FLQueElecCapacity: Integer;
    FLQueTempCapacity: Integer;
    FLQueFlowCapacity: Integer;

    FRQueElec: TArray<TThreadedQueue<TTPElec>>;
    FRQueTemp: TArray<TThreadedQueue<TTPTemp>>;
    FRQueFlow: TArray<TThreadedQueue<TTPFlow>>;
    FRQueElecCapacity: Integer;
    FRQueTempCapacity: Integer;
    FRQueFlowCapacity: Integer;

    // 메뉴 드라이브 로직용 변수
    FCurrentTableName: string;
    FFilterCondition: string;
    FSortField: string;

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
    CycleInterval: Cardinal;

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property Conn1: TUniConnection read ConnL;
    property Conn2: TUniConnection read ConnR;
    property Sensors: TArray<TSensorInfo> read FSensors;

    property LQueElec: TArray<TThreadedQueue<TTPElec>> read FLQueElec;
    property LQueTemp: TArray<TThreadedQueue<TTPTemp>> read FLQueTemp;
    property LQueFlow: TArray<TThreadedQueue<TTPFlow>> read FLQueFlow;
    property LQueElecCapacity: Integer read FLQueElecCapacity;
    property LQueTempCapacity: Integer read FLQueTempCapacity;
    property LQueFlowCapacity: Integer read FLQueFlowCapacity;

    property RQueElec: TArray<TThreadedQueue<TTPElec>> read FRQueElec;
    property RQueTemp: TArray<TThreadedQueue<TTPTemp>> read FRQueTemp;
    property RQueFlow: TArray<TThreadedQueue<TTPFlow>> read FRQueFlow;
    property RQueElecCapacity: Integer read FRQueElecCapacity;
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
    procedure SetMenuInfo;
    procedure LoadTableData(const TableName: string);
    procedure ApplyFilter(const Filter: string);
    procedure ApplySort(const FieldName: string);

    procedure SetTempValue(Index: Integer; Value: Single);
    procedure SetFlowValue(Index: Integer; ValueA, ValueS: Single);

    procedure InitGlobalLogFilter;
    function  GetSettingsIniPath: string;
    function  LoadLogFilterFromIni: TLogEventTypes;
    procedure SaveLogFilterToIni(const Filter: TLogEventTypes);
    function  GetCycleIntervalFromDB: integer;
    function  LoadMeasureRangeFromIni: TMeasureRange;
    function  NewTempDbConnection(IsBackup: Boolean): TUniConnection;
    procedure TryReconnectBackupDb;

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

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}
uses Settings;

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

  ConnL := TUniConnection.Create(Self);
  ConnL.ProviderName := 'MySQL';
  ConnL.Server := 'localhost'; //'14.42.209.171'; //
  ConnL.Database := 'yj2503';
  ConnL.Username := 'yj2503';
  ConnL.Password := '*yj2503';
  ConnL.Port := MySQL_PORT; // 3306;
  ConnL.LoginPrompt := False;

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

  ConnR := TUniConnection.Create(Self);
  ConnR.ProviderName := 'MySQL';
  ConnR.Server := RDb_IP; //'14.42.209.171';
  ConnR.Database := 'yj2503';
  ConnR.Username := 'yj2503';
  ConnR.Password := '*yj2503';
  ConnR.Port := MySQL_PORT; //3306;
  ConnR.LoginPrompt := False;

  ConnROk := true;
  try
    ConnR.Connect;
  except
    on E: Exception do
    begin
      ConnRMsg := '원격 Database 연결 실패: ' + E.Message;
      ConnROk := False;
    end;
  end;

  FLQueElecCapacity := 500;  FLQueTempCapacity := 500;   FLQueFlowCapacity := 500;
  FRQueElecCapacity := 500;  FRQueTempCapacity := 500;   FRQueFlowCapacity := 500;

  TcpErr := False;
  DataErr:= False;
  RDbErr := False;
  TcpErr_Cnt := 0;
  TcpErr_Hold := 1000;
  Min3Pow := 0.0;
  Max3Pow := 1000000.0;

  InitializeQueues;
  InitGlobalLogFilter;
  MeaRange:= LoadMeasureRangeFromini;

end;

destructor TDm.Destroy;
var
  I: Integer;
begin
  for I := Low(FLQueElec) to High(FLQueElec) do
  begin
    FLQueElec[I].Free;
    FLQueTemp[I].Free;
    FLQueFlow[I].Free;
  end;

  for I := Low(FRQueElec) to High(FRQueElec) do
  begin
    FRQueElec[I].Free;
    FRQueTemp[I].Free;
    FRQueFlow[I].Free;
  end;

  ConnL.Free;
  ConnR.Free;
  FileLogger.Free;

  if Assigned(FIpMap) then
    FIpMap.Free;

  EquipMap.Free;
  TempIpIndexMap.Free;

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

  CycleInterval := 5 * 60 * 1000; // GetCycleIntervalFromDB * 60 * 1000;

  FIpMap:= TDictionary<string, TIpStatusInfo>.Create();
  EquipMap := TDictionary<string, string>.Create;

  FileLogger := TFileLogger.Create(ExtractFilePath(ParamStr(0)) + 'log');

  InitTempIpIndexMap;

  QryTag.Open;
  TagCnt := QryTag.RecordCount;
  LoadSensors;
end;

procedure TDm.InitializeQueues;
begin
  SetLength(FLQueElec, 1);
  SetLength(FLQueTemp, 1);
  SetLength(FLQueFlow, 1);
  FLQueElec[0] := TThreadedQueue<TTPElec>.Create(FLQueElecCapacity, 1000, 1000);
  FLQueTemp[0] := TThreadedQueue<TTPTemp>.Create(FLQueTempCapacity, 1000, 1000);
  FLQueFlow[0] := TThreadedQueue<TTPFlow>.Create(FLQueFlowCapacity, 1000, 1000);

  SetLength(FRQueElec, 1);
  SetLength(FRQueTemp, 1);
  SetLength(FRQueFlow, 1);
  FRQueElec[0] := TThreadedQueue<TTPElec>.Create(FRQueElecCapacity, 1000, 1000);
  FRQueTemp[0] := TThreadedQueue<TTPTemp>.Create(FRQueTempCapacity, 1000, 1000);
  FRQueFlow[0] := TThreadedQueue<TTPFlow>.Create(FRQueFlowCapacity, 1000, 1000);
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
  i: Integer;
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

  QryG.First;
  while not QryG.Eof do
  begin
    IP := QryG.Fields[0].AsString;
    Info.EQCD := QryG.FieldByName('EQCD').AsString;
    Info.EQNAME := QryG.FieldByName('EQNAME').AsString;
    Info.IPCLS := QryG.FieldByName('IPCLS').AsString;

    if QryG.FieldByName('IpUse').asBoolean = False then
    begin
      // 미사용 IP → Available = False, RetryCount = -1로 표시 (예시)
      Info.IsAvailable := False;
      Info.RetryCount := -1; // "Unuse" 의미
      Info.LastFailedTime := 0;
      Info.LastChecked := Now;
    end
    else
    begin
      // 사용 가능한 IP지만 아직 상태 모름 → Unknown
//      Info := Default(TIpStatusInfo); // 모든 값 0 초기화
      Info.IsAvailable := True;       // 사용가능
      Info.LastChecked := Now;
    end;

    FIpMap.Add(IP, Info);
    QryG.Next;
  end;
end;

procedure TDm.SetMenuInfo;
var
  i: integer;
  lcdnm, lcdno : string;
begin
  SetLength(Arr_MenuPI, 0);
  SetLength(GrpIMenuC,  0);

  SetLength(Arr_MenuPI, 8);            // 주메뉴 수
  SetLength(GrpIMenuC,  8);             // 부메뉴 그룹수
  Arr_MenuPI[0].Caption := '전체에너지 사용량';
  Arr_MenuPI[1].Caption := '전원센서';
  Arr_MenuPI[2].Caption := '온도센서';
  Arr_MenuPI[3].Caption := '유량/PH 센서';
  Arr_MenuPI[4].Caption := '시설장치';
  Arr_MenuPI[5].Caption := '이벤트';
  Arr_MenuPI[6].Caption := '설정';
  Arr_MenuPI[7].Caption := '관리자';

  for i := Low(Arr_MenuPI) to High(Arr_MenuPI) do
  begin
    Arr_MenuPI[i].Visible := true;
  end;

  Arr_MenuPI[0].Visible :=  false; //'전체에너지 사용량';
  Arr_MenuPI[2].Visible :=  false; //'온도센서';
  Arr_MenuPI[3].Visible :=  false; //'유량/PH 센서';

  SetLength(GrpIMenuC[0].ArrIMenuC, 0);

  // 전원 센서 (TAG_TYPE=2)
  with QryG do
  begin
    Close;
    SQL.Clear;
    SQL.Add('SELECT * FROM atag WHERE TAG_TYPE = 2 ORDER BY TAG_SEQ');
    Open;
  end;
  SetLength(GrpIMenuC[1].ArrIMenuC, QryG.RecordCount);
  Arr_MenuPI[1].SubCount := QryG.RecordCount;

  i := 0;
  while not QryG.Eof do
  begin
    GrpIMenuC[1].ArrIMenuC[i].Caption := QryG.FieldByName('TAG_NAME').AsString;
    Inc(i);
    QryG.Next;
  end;

  // 온도 센서 (TAG_TYPE=7)
  with QryG do
  begin
    Close;
    SQL.Clear;
    SQL.Add('SELECT cdnm, cdno FROM cds   ');
    SQL.Add('WHERE cdno like :lcdno ');
    SQL.Add('AND cdno > :ucdno ORDER BY cdno');
    ParamByName('lcdno').AsString := 'E1%';
    ParamByName('ucdno').AsString := 'E101';
    Open;
  end;
  SetLength(GrpIMenuC[4].ArrIMenuC, QryG.RecordCount);
  Arr_MenuPI[4].SubCount := QryG.RecordCount;

  i := 0;
  while not QryG.Eof do
  begin
    lcdnm := QryG.FieldByName('cdnm').AsString;
    lcdno := QryG.FieldByName('cdno').AsString;

    GrpIMenuC[4].ArrIMenuC[i].Caption := lcdnm;
    EquipMap.Add(lcdnm, copy(lcdno,3,2));
    Inc(i);
    QryG.Next;
  end;



{  // 유량계 및 EC/PH (TAG_TYPE=4 or 11)
  with QryG do
  begin
    Close;
    SQL.Clear;
    SQL.Add('SELECT * FROM atag WHERE TAG_TYPE IN (4, 11) ORDER BY TAG_SEQ');
    Open;
  end;
  SetLength(GrpIMenuC[3].ArrIMenuC, QryG.RecordCount);
  Arr_MenuPI[3].SubCount := QryG.RecordCount;

  i := 0;
  while not QryG.Eof do
  begin
    GrpIMenuC[3].ArrIMenuC[i].Caption := QryG.FieldByName('TAG_NAME').AsString;
    Inc(i);
    QryG.Next;
  end;

}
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
  Ini := TIniFile.Create(Dm.GetSettingsIniPath);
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
  Ini := TIniFile.Create(Dm.GetSettingsIniPath);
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

procedure TDm.SaveLogFilterToIni(const Filter: TLogEventTypes);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(Dm.GetSettingsIniPath);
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



initialization
  GTempLock := TCriticalSection.Create;
  GFlowLock := TCriticalSection.Create;

finalization
  GTempLock.Free;
  GFlowLock.Free;

end.
