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
    QryEvL: TUniQuery;
    QryTag: TUniQuery;
    QryEvR: TUniQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    // 메뉴 드라이브 로직용 변수
    FCurrentTableName: string;
    FFilterCondition: string;
    FSortField: string;

  public
    ConnL: TUniConnection;
    FileLogger: TFileLogger;

    EquipMap: TDictionary<string, string>;
    TempIpIndexMap: TDictionary<string, Integer>;
    FIpMap: TDictionary<string, TIpStatusInfo>;
    FSensors: TArray<TSensorInfo>;

    TagCnt: integer;
    MeaRange: TMeasureRange;
    ConnLOk : boolean;
    ConnLMsg, ConnRMsg : string;

    CycleInterval: Cardinal;

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property Conn1: TUniConnection read ConnL;
    property Sensors: TArray<TSensorInfo> read FSensors;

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

    procedure InitGlobalLogFilter;
    function  GetSettingsIniPath: string;
    function  LoadLogFilterFromIni: TLogEventTypes;
    procedure SaveLogFilterToIni(const Filter: TLogEventTypes);
    function  GetCycleIntervalFromDB: integer;
    function  LoadMeasureRangeFromIni: TMeasureRange;

  end;

var
  Dm: TDm;
  Arr_MenuPI: array of TRecMenuP;
  GrpIMenuC: array of RecArrMenuC;
  GlobalLogFilter: TLogEventTypes;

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
var
  Host: string;
begin
  inherited;

  if ParamCount >= 1 then
    Host := ParamStr(1)    // localhost
  else
    Host := '14.42.209.171';

  ConnL := TUniConnection.Create(Self);
  ConnL.ProviderName := 'MySQL';
  ConnL.Server := Host; //'14.42.209.171'; //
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

  InitGlobalLogFilter;
  MeaRange:= LoadMeasureRangeFromini;

end;

destructor TDm.Destroy;
begin
//  ConnL.Free;
//  FileLogger.Free;

//  if Assigned(FIpMap) then
//    FIpMap.Free;

//  EquipMap.Free;
//  TempIpIndexMap.Free;

  inherited;
end;

procedure TDm.DataModuleCreate(Sender: TObject);
begin
  if QryG.Connection = nil then QryG.Connection := Conn1;
  if QryH.Connection = nil then QryH.Connection := Conn1;
  if TblG.Connection = nil then TblG.Connection := Conn1;

  if QryTag.Connection = nil then QryTag.Connection := Conn1;
  if QryEvL.Connection = nil then QryEvL.Connection := Conn1;

  CycleInterval := 5 * 60 * 1000; // GetCycleIntervalFromDB * 60 * 1000;

  FIpMap:= TDictionary<string, TIpStatusInfo>.Create();
  EquipMap := TDictionary<string, string>.Create;

  FileLogger := TFileLogger.Create(ExtractFilePath(ParamStr(0)) + 'log');

  InitTempIpIndexMap;

  QryTag.Open;
  TagCnt := QryTag.RecordCount;
  LoadSensors;
end;

procedure TDm.DataModuleDestroy(Sender: TObject);
begin
  // 데이터베이스 연결 해제
  if Assigned(ConnL) and ConnL.Connected then
  begin
    ConnL.Close; // 연결 닫기
  end;
  FreeAndNil(ConnL); // 연결 객체 해제

  // 쿼리 및 테이블 닫기
  if QryG.Active then QryG.Close;
  if QryH.Active then QryH.Close;
  if TblG.Active then TblG.Close;
  if QryEvL.Active then QryEvL.Close;
  if QryTag.Active then QryTag.Close;
  if QryEvR.Active then QryEvR.Close;

  FreeAndNil(QryG);
  FreeAndNil(QryH);
  FreeAndNil(TblG);
  FreeAndNil(QryEvL);
  FreeAndNil(QryTag);
  FreeAndNil(QryEvR);

  FreeAndNil(FileLogger);
  FreeAndNil(FIpMap);
  FreeAndNil(EquipMap);
  FreeAndNil(TempIpIndexMap);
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
  Arr_MenuPI[7].Visible :=  false; //'관리자';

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


end.
