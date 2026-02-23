unit DtMdl;

interface

uses
  CommonTypes, System.SysUtils, System.Classes, Uni, Data.DB, MemDS, DBAccess,
  UniProvider, MySQLUniProvider, Generics.Collections, Math;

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
    FLocalQueElec: TArray<TThreadedQueue<TTPElec>>;
    FLocalQueTemp: TArray<TThreadedQueue<TTPTemp>>;
    FLocalQueFlow: TArray<TThreadedQueue<TTPFlow>>;
    FLocalQueElecCapacity: Integer;
    FLocalQueTempCapacity: Integer;
    FLocalQueFlowCapacity: Integer;

    // 메뉴 드라이브 로직용 변수
    FCurrentTableName: string;
    FFilterCondition: string;
    FSortField: string;

    procedure InitializeQueues;
  public
    FSensors: TArray<TSensorInfo>;

    TcpErr: Boolean;
    DataErr: Boolean;
    TcpErr_Cnt: Integer;
    TcpErr_Hold: Integer;
    Min3Pow: Single;
    Max3Pow: Single;

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property Conn: TUniConnection read FConn;
    property LocalQueElec: TArray<TThreadedQueue<TTPElec>> read FLocalQueElec;
    property LocalQueTemp: TArray<TThreadedQueue<TTPTemp>> read FLocalQueTemp;
    property LocalQueFlow: TArray<TThreadedQueue<TTPFlow>> read FLocalQueFlow;
    property Sensors: TArray<TSensorInfo> read FSensors;
    property LocalQueElecCapacity: Integer read FLocalQueElecCapacity;
    property LocalQueTempCapacity: Integer read FLocalQueTempCapacity;
    property LocalQueFlowCapacity: Integer read FLocalQueFlowCapacity;

    // 메뉴 드라이브 로직용 속성
    property CurrentTableName: string read FCurrentTableName write FCurrentTableName;
    property FilterCondition: string read FFilterCondition write FFilterCondition;
    property SortField: string read FSortField write FSortField;

    procedure LoadSensors;
    procedure SetMenuInfo;
    procedure LoadTableData(const TableName: string);
    procedure ApplyFilter(const Filter: string);
    procedure ApplySort(const FieldName: string);
  end;

var
  Dm: TDm;
  Arr_MenuPI: array of TRecMenuP;
  GrpIMenuC: array of RecArrMenuC;
  TagCnt: integer;
  EquipMap: TDictionary<string, string>;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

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

  FLocalQueElecCapacity := 500;
  FLocalQueTempCapacity := 500;
  FLocalQueFlowCapacity := 500;

  TcpErr := False;
  DataErr := False;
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
  for I := Low(FLocalQueElec) to High(FLocalQueElec) do
  begin
    FLocalQueElec[I].Free;
    FLocalQueTemp[I].Free;
    FLocalQueFlow[I].Free;
  end;
  FConn.Free;

  EquipMap.Free;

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

  EquipMap := TDictionary<string, string>.Create;

  TagCnt := TblTag.RecordCount;
  LoadSensors;
end;

procedure TDm.InitializeQueues;
begin
  SetLength(FLocalQueElec, 1);
  SetLength(FLocalQueTemp, 1);
  SetLength(FLocalQueFlow, 1);
  FLocalQueElec[0] := TThreadedQueue<TTPElec>.Create(FLocalQueElecCapacity, 1000, 1000);
  FLocalQueTemp[0] := TThreadedQueue<TTPTemp>.Create(FLocalQueTempCapacity, 1000, 1000);
  FLocalQueFlow[0] := TThreadedQueue<TTPFlow>.Create(FLocalQueFlowCapacity, 1000, 1000);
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

end.
