unit DtMdl;

interface

uses
  CommonTypes,
  System.SysUtils, System.Classes, Uni, Data.DB, MemDS, DBAccess, UniProvider,
  MySQLUniProvider, Generics.Collections, Math;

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
    FSensors: TArray<TSensorInfo>;
    FLocalQueElec: TArray<TThreadedQueue<TTPElec>>;
    FLocalQueEtc: TArray<TThreadedQueue<TTPEtc>>;
    FLocalQueElecCapacity: Integer;
    FLocalQueEtcCapacity: Integer;
    { Private declarations }

    procedure LoadSensors;

  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property Conn: TUniConnection read FConn;
    property LocalQueElec: TArray<TThreadedQueue<TTPElec>> read FLocalQueElec;
    property LocalQueEtc: TArray<TThreadedQueue<TTPEtc>> read FLocalQueEtc;
    property Sensors: TArray<TSensorInfo> read FSensors;

    property LocalQueElecCapacity: Integer read FLocalQueElecCapacity; // 공개 속성 추가
    property LocalQueEtcCapacity: Integer read FLocalQueEtcCapacity; // 공개 속성 추가

    procedure SetMenuInfo;
  end;

var
  Dm: TDm;
  Arr_MenuPI : array of TRecMenuP;
  GrpIMenuC  : array of RecArrMenuC;
  TagCnt : integer;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

constructor TDm.Create(AOwner: TComponent);
var
  i : integer;
begin
  inherited;

  FConn := TUniConnection.Create(Self); // 소유자 지정: 자동 해제됨
  FConn.ProviderName := 'MySQL';
  FConn.Server := 'localhost';
  FConn.Database := 'yj2503';
  FConn.Username := 'yj2503';
  FConn.Password := '*yj2503';
  FConn.Port := 3306;
  FConn.LoginPrompt := False;
  FConn.Connect;

  FLocalQueEtcCapacity := 500;
  FLocalQueElecCapacity := 500;
end;

destructor TDm.Destroy;
var
  I: Integer;
begin
  for I := Low(FLocalQueElec) to High(FLocalQueElec) do // 필드 이름 변경
  begin
    FLocalQueElec[I].Free;
    FLocalQueEtc[I].Free;
  end;
  FConn.Free;

  inherited;
end;


procedure TDm.DataModuleCreate(Sender: TObject);
var
  I: Integer;
begin
  if QryG.Connection = nil then QryG.Connection := FConn;
  if QryH.Connection = nil then QryH.Connection := FConn;
  if TblG.Connection = nil then TblG.Connection := FConn;
  if TblH.Connection = nil then TblH.Connection := FConn;
  if TblTag.Connection = nil then TblTag.Connection := FConn;

  Conn.Connect;
  TblTag.Open;

  TagCnt := TblTag.RecordCount;
  LoadSensors;

end;

procedure TDm.LoadSensors;
begin
  SetLength(FSensors, 0);

  TblTag.First;

   while not TblTag.Eof do
  begin
      SetLength(FSensors, Length(FSensors) + 1);

    with FSensors[High(FSensors)] do
    begin
      TAG_NAME  := TblTag.FieldByName('TAG_NAME').AsString;
      TBL_NAME  := TblTag.FieldByName('TBL_NAME').AsString;
      TAG_TYPE  := TblTag.FieldByName('TAG_TYPE').AsInteger;
      TAG_SEQ   := TblTag.FieldByName('TAG_SEQ').AsInteger;
      TAG_LOC   := TblTag.FieldByName('TAG_LOC').AsInteger;
      TAG_GROUP := TblTag.FieldByName('TAG_GROUP').AsInteger;
      IP_ADDR   := TblTag.FieldByName('IP_ADDR').AsString;
      TAG_PORT  := TblTag.FieldByName('TAG_PORT').AsInteger;
      TAG_ID    := TblTag.FieldByName('TAG_ID').AsInteger;
    end;

    TblTag.Next;

  end;

end;


procedure TDm.SetMenuInfo;
var
  i, j, BldCnt : integer;
begin
  SetLength(Arr_MenuPI, 0);
  SetLength(GrpIMenuC, 0);

  SetLength(Arr_MenuPI, 6);
  Arr_MenuPI[0].Caption := '전체에너지 사용량';
  Arr_MenuPI[1].Caption := '전원센서';
  Arr_MenuPI[2].Caption := '온도센서';
  Arr_MenuPI[3].Caption := '유량계 Etc';
  Arr_MenuPI[4].Caption := '이벤트';
  Arr_MenuPI[5].Caption := '설정';

  SetLength(GrpIMenuC, 6);

  SetLength(GrpIMenuC[0].ArrIMenuC, 0);

  with QryG do
  begin
    Close;
    SQl.Clear;
    Sql.Add('SELECT * FROM atag ');
    Sql.Add('WHERE TAG_TYPE = 2 ');   // 전원센서
    Sql.Add('ORDER BY TAG_SEQ   ');
    Open;
  end;
  SetLength(GrpIMenuC[1].ArrIMenuC, QryG.RecordCount);
  Arr_MenuPI[1].SubCount:= QryG.RecordCount;

  i := 0;
  while not QryG.Eof do
  begin
    GrpIMenuC[1].ArrIMenuC[i].Caption := QryG.FieldByName('TAG_NAME').AsString;
    inc(i);
    QryG.Next;
  end;

  with QryG do
  begin
    Close;
    SQl.Clear;
    Sql.Add('SELECT * FROM atag  ');
    Sql.Add('WHERE TAG_TYPE = 7  ');   // 온도센서
    Sql.Add('ORDER BY TAG_SEQ   ');
    Open;
  end;
  SetLength(GrpIMenuC[2].ArrIMenuC, QryG.RecordCount);
  Arr_MenuPI[2].SubCount:= QryG.RecordCount;

  i := 0;
  while not QryG.Eof do
  begin
    GrpIMenuC[2].ArrIMenuC[i].Caption := QryG.FieldByName('TAG_NAME').AsString;
    inc(i);
    QryG.Next;
  end;

  with QryG do
  begin
    Close;
    SQl.Clear;
    Sql.Add('SELECT * FROM atag  ');
    Sql.Add('WHERE TAG_TYPE = 4 or TAG_TYPE = 11 ');   // 유량계, EC/PH
    Sql.Add('ORDER BY TAG_SEQ   ');
    Open;
  end;
  SetLength(GrpIMenuC[3].ArrIMenuC, QryG.RecordCount);
  Arr_MenuPI[3].SubCount:= QryG.RecordCount;

  i := 0;
  while not QryG.Eof do
  begin
    GrpIMenuC[3].ArrIMenuC[i].Caption := QryG.FieldByName('TAG_NAME').AsString;
    inc(i);
    QryG.Next;
  end;

end;


end.
