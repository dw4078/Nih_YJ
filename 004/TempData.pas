unit TempData;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, VclTee.TeeGDIPlus, Data.DB,
  DBGridEhGrouping, ToolCtrlsEh, DBGridEhToolCtrls, DynVarsEh, EhLibVCL,
  GridsEh, DBAxisGridsEh, DBGridEh, VCLTee.TeEngine, VCLTee.Series,
  VCLTee.TeeProcs, VCLTee.Chart, VCLTee.DBChart, Vcl.Imaging.pngimage,
  Vcl.ExtCtrls, Vcl.WinXPanels, Vcl.StdCtrls, Vcl.Buttons,
  Uni, UniProvider, MySQLUniProvider, MemDS, DBAccess;

type
  TTDataF = class(TForm)
    TCardPn: TCardPanel;
    Card1: TCard;
    Card2: TCard;
    ImgTemp: TImage;
    DBChart1: TDBChart;
    Series1: TLineSeries;
    Dbg1: TDBGridEh;
    LbTemp1Ss: TLabel;
    LbTemp2Ss: TLabel;
    LbFlow1Ss: TLabel;
    LbEquip: TLabel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    ImgEcph: TImage;
    ImgArrL: TImage;
    ImgArrR: TImage;
    LbTemp1: TLabel;
    LbTemp2: TLabel;
    LbFlow1: TLabel;
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure ImgArrLClick(Sender: TObject);
    procedure ImgArrRClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    Conn: TUniConnection;
    Qry1: TUniQuery;
    QryT: TUniQuery;
    DsT : TUniDataSource;

    procedure Set_Temp(EquipNo: string);
    procedure Set_EcPh(EquipNo: string);

  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Set_Equip(EquipNo: string);
    procedure Set_DbgColor(EquipNo: string);
  end;

var
  TDataF: TTDataF;

implementation

{$R *.dfm}
uses
  DtMdl, Yj_004u;

constructor TTDataF.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Conn := TUniConnection.Create(Self);  // Self를 Owner로 넘김 → 자동 해제 가능
  Conn.ProviderName := 'MySQL';
  Conn.Server := 'localhost';
  Conn.Database := 'yj2503';
  Conn.Username := 'yj2503';
  Conn.Password := '*yj2503';
  Conn.LoginPrompt := False;
  Conn.Connected := True;

  Qry1 := TUniQuery.Create(Self);  // 역시 Owner는 Self
  Qry1.Connection := Conn;

  QryT := TUniQuery.Create(Self);  // 역시 Owner는 Self
  QryT.Connection := Conn;

  DsT := TUniDataSource.Create(Self);
  DsT.DataSet := QryT;

  ImgTemp.Align := alClient;
  ImgEcPh.Align := alClient;
  ImgEcPh.Visible := false;

  Dbg1.DataSource := DsT;

end;

destructor TTDataF.Destroy;
begin
  // 굳이 Free할 필요는 없지만 명시적 해제를 원한다면 다음처럼:
  Qry1.Free;
  QryT.Free;
  Conn.Free;

  inherited Destroy;
end;

procedure TTDataF.FormCreate(Sender: TObject);
begin
   TCardPn.ActiveCardIndex := 0;
end;

procedure TTDataF.ImgArrLClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j > 0 then MainF.PanelClick(MenuCGrp[i][j - 1]);
end;

procedure TTDataF.ImgArrRClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j < (MenuPArr[i].SubMenuCnt - 1) then MainF.PanelClick(MenuCGrp[i][j + 1]);
end;


procedure TTDataF.BitBtn1Click(Sender: TObject);
begin
  TCardPn.ActiveCardIndex := 0;
end;

procedure TTDataF.BitBtn2Click(Sender: TObject);
var
  i, j, k : integer;
begin
  TCardPn.ActiveCardIndex := 1;

  if not QryT.Active then
  begin
    with QryT do
    begin
      Close;
      Sql.Clear;
      Sql.Add('SELECT a.rec,                        ');
      Sql.Add('       a.temp1, a.temp2, b.flow1,    ');
      Sql.Add('       a.temp3, a.temp4, b.flow2,    ');
      Sql.Add('       a.temp5, a.temp6, b.flow3,    ');
      Sql.Add('       a.temp7, a.temp8, b.flow4,    ');
      Sql.Add('       a.temp9, a.temp10, b.flow5,   ');
      Sql.Add('       b.ec, b.ph                    ');
      Sql.Add('FROM t0188001 a LEFT JOIN t0188002 b ');
      Sql.Add('ON a.rec = b.rec ORDER BY a.rec      ');
      Open;
    end;

    QryT.Fields[0].DisplayLabel := '축정시간';

    j := 1;
    for i := 0 to Length(Dm.FSensors) - 1 do
    begin
      if Dm.FSensors[i].TAG_TYPE in [7,4] then
      begin
        QryT.Fields[j].DisplayLabel := Dm.FSensors[i].TAG_NAME;
        inc(j);
      end;
    end;

    QryT.Fields[j].DisplayLabel := 'EC';
    QryT.Fields[j + 1].DisplayLabel := 'PH';

  end;

  Set_DbgColor(MainF.SelMenu.MenuPn.EquipNo);

end;


procedure TTDataF.Set_DbgColor(EquipNo: string);
var
  i : integer;
begin
  for i :=0  to Dbg1.Columns.Count - 1 do
     Dbg1.Columns[i].Color := clWindow;

  i := strtoint(MainF.SelMenu.MenuPn.EquipNo);

  if i = 7 then    // EC/PH
  begin
    Dbg1.Columns[(i-2) * 3 + 1].Color := $80B3BA;
    Dbg1.Columns[(i-2) * 3 + 2].Color := $80B3BA;
  end
  else
  begin
    Dbg1.Columns[(i-2) * 3 + 1].Color := $EAE6C7;
    Dbg1.Columns[(i-2) * 3 + 2].Color := $EAE6C7;
    Dbg1.Columns[(i-2) * 3 + 3].Color := $C7F7FA;
  end;
end;


procedure TTDataF.Set_Equip(EquipNo: string);
begin
  if EquipNo = '' then Exit;

  if EquipNo = '07' then
  begin
    ImgTemp.Visible := False;
    ImgEcph.Visible := True;
    LbFlow1Ss.Visible := False;
    LbFlow1.Visible := False;
    LbTemp1.Left := 165;

    Set_EcPh(EquipNo);
  end
  else
  begin
    ImgTemp.Visible := True;
    ImgEcph.Visible := False;
    LbFlow1Ss.Visible := True;
    LbFlow1.Visible := True;
    LbTemp1.Left := 215;

    Set_Temp(EquipNo);
  end;

end;

procedure TTDataF.Set_Temp(EquipNo: string);
begin

  with Qry1 do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM atag                   ');
    Sql.Add('WHERE SUBSTR(tag_equip, 3,2) = :EqNo ');
    Sql.Add('AND TAG_TYPE = 7 ');
    Sql.Add('ORDER BY TAG_SEQ ');
    ParamByName('EqNo').AsString := EquipNo;
    Open;
  end;

  Qry1.First;
  if not Qry1.Eof then
    LbTemp1Ss.Caption := Qry1.FieldByName('TAG_NAME').AsString;

  Qry1.Next;
  if not Qry1.Eof then
    LbTemp2Ss.Caption := Qry1.FieldByName('TAG_NAME').AsString;

  with Qry1 do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM atag                   ');
    Sql.Add('WHERE SUBSTR(tag_equip, 3,2) = :EqNo ');
    Sql.Add('AND TAG_TYPE = 4 ');
    Sql.Add('ORDER BY TAG_SEQ ');
    ParamByName('EqNo').AsString := EquipNo;
    Open;
  end;

  Qry1.First;
  if not Qry1.Eof then
    LbFlow1Ss.Caption := Qry1.FieldByName('TAG_NAME').AsString;

end;

procedure TTDataF.Set_EcPh(EquipNo: string);
begin
  with Qry1 do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM atag                   ');
    Sql.Add('WHERE SUBSTR(tag_equip, 3,2) = :EqNo ');
    Sql.Add('AND TAG_TYPE = 11 ');
    Sql.Add('ORDER BY TAG_SEQ ');
    ParamByName('EqNo').AsString := EquipNo;
    Open;
  end;

  Qry1.First;
  if not Qry1.Eof then
  begin
    LbTemp1Ss.Caption := Qry1.FieldByName('TAG_NAME').AsString;
    LbTemp2Ss.Caption := LbTemp1Ss.Caption;
  end;
end;

end.
