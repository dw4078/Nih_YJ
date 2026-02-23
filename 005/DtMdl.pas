unit DtMdl;

interface

uses
  CommonTypes, System.SysUtils, System.Classes, Uni, Data.DB, MemDS, DBAccess,
  UniProvider, MySQLUniProvider, Generics.Collections, Math, SyncObjs;

const
  IP_ELEC = '192.168.0.157';
  IP_ECPH = '192.168.0.156';

type
  TRecMenuP = record
    Caption: string;
    BldCode: string;
    SubCount: integer;
  end;

  TRecMenuC = record
    Caption: string;
  end;

  RecArrMenuC = record
    ArrIMenuC: array of TRecMenuC;
  end;

  TDm = class(TDataModule)
    MySQLProv: TMySQLUniProvider;
    QryG: TUniQuery;
    TblG: TUniTable;
    TblTag: TUniTable;
    QryH: TUniQuery;
    TblH: TUniTable;
    ConnT: TUniConnection;
    procedure DataModuleCreate(Sender: TObject);
  private
    FConn: TUniConnection;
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

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property Conn: TUniConnection read FConn;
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
    procedure SetFlowValue(Index: Integer; Value: Single);
    function GetSettingsIniPath: string;

  end;

var
  Dm: TDm;
  Arr_MenuPI: array of TRecMenuP;
  GrpIMenuC: array of RecArrMenuC;
  TagCnt: integer;
  GTempData: TTPTemp;
  GFlowData: TTPFlow;
  GTempLock, GFlowLock: TCriticalSection;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

function TDm.GetSettingsIniPath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'settings.ini';
end;

constructor TDm.Create(AOwner: TComponent);
begin
  inherited;

  FConn := TUniConnection.Create(Self);
  FConn.ProviderName := 'MySQL';
  FConn.Server := 'localhost';
  FConn.Database := 'yj2503';
  FConn.Username := 'yj2503';
  FConn.Password := '*yj2503';
  FConn.Port := 3306;
  FConn.LoginPrompt := False;
  FConn.Connect;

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

  FConn.Free;

  if Assigned(FIpMap) then
    FIpMap.Free;

  EquipMap.Free;
  TempIpIndexMap.Free;

  inherited;
end;

procedure TDm.DataModuleCreate(Sender: TObject);
begin
  if QryG.Connection = nil then QryG.Connection := FConn;
  if QryH.Connection = nil then QryH.Connection := FConn;
  if TblG.Connection = nil then TblG.Connection := FConn;
  if TblH.Connection = nil then TblH.Connection := FConn;
  if TblTag.Connection = nil then TblTag.Connection := FConn;

  Conn.Connect;
  TblTag.Open;

  FIpMap:= TDictionary<string, TIpStatusInfo>.Create();
  EquipMap := TDictionary<string, string>.Create;

  InitTempIpIndexMap;

  TagCnt := TblTag.RecordCount;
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

  TblTag.Last;
  SetLength(FSensors, TagCnt);
  TblTag.First;

  i := 0;
  while not TblTag.Eof do
  begin
    with FSensors[i] do
    begin

      try
        EQUIP_NO := TblTag.FieldByName('TAG_EQUIP').AsString;
        TAG_NAME := TblTag.FieldByName('TAG_NAME').AsString;
        TBL_NAME := TblTag.FieldByName('TBL_NAME').AsString;
        TAG_TYPE := TblTag.FieldByName('TAG_TYPE').AsInteger;
        TAG_SEQ := TblTag.FieldByName('TAG_SEQ').AsInteger;
        TAG_USE := TblTag.FieldByName('TAG_USE').AsBoolean;
        TAG_LOC := TblTag.FieldByName('TAG_LOC').AsInteger;
        TAG_GROUP := TblTag.FieldByName('TAG_GROUP').AsInteger;
        IP_ADDR := TblTag.FieldByName('IP_ADDR').AsString;

        TAG_PORT := 8899;
        TAG_ID := TblTag.FieldByName('TAG_ID').AsInteger;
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
    TblTag.Next;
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
      IP := FSensors[i].IP_ADDR;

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
    if (FSensors[i].IP_ADDR = AIP) and (FSensors[i].TAG_ID = ATagID) then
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
    if (FSensors[i].IP_ADDR = AIP) and (FSensors[i].TAG_ID = ATagID) then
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
    SQL.Add('SELECT IP_ADDR, SUM(TAG_USE) AS tUse FROM atag');
    SQL.Add('GROUP BY IP_ADDR');
    Open;
  end;

  QryG.First;
  while not QryG.Eof do
  begin
    IP := QryG.Fields[0].AsString;

    if QryG.Fields[1].AsInteger = 0 then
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
      Info := Default(TIpStatusInfo); // 모든 값 0 초기화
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


procedure TDm.SetFlowValue(Index: Integer; Value: Single);

begin
  GFlowLock.Enter;
  try
    case Index of
      1: GFlowData.Flow1 := Value;
      2: GFlowData.Flow2 := Value;
      3: GFlowData.Flow3 := Value;
      4: GFlowData.Flow4 := Value;
      5: GFlowData.Flow5 := Value;
    end;
  finally
    GFlowLock.Leave;
  end;
end;


initialization
  GTempLock := TCriticalSection.Create;
  GFlowLock := TCriticalSection.Create;

finalization
  GTempLock.Free;
  GFlowLock.Free;

end.
