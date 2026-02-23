unit Settings;

interface

uses
  CommonTypes,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, System.Generics.Collections,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Imaging.pngimage, Vcl.ExtCtrls,
  Uni, UniProvider, MySQLUniProvider, MemDS, DBAccess, Vcl.StdCtrls, Vcl.Buttons,
  Vcl.ComCtrls, DBGridEhGrouping, ToolCtrlsEh, DBGridEhToolCtrls, DynVarsEh,
  EhLibVCL, GridsEh, DBAxisGridsEh, DBGridEh, Data.DB, IniFiles, System.UITypes,
  Vcl.Menus;

type
  tUsMd = (umAdd, umEdt, umNor);

  TSetF = class(TForm)
    PgCon: TPageControl;
    Ts1: TTabSheet;
    ImgSet: TImage;
    LbA1: TLabel;
    LbA2: TLabel;
    LbA3: TLabel;
    LbA4: TLabel;
    LbA5: TLabel;
    LbB1: TLabel;
    LbB2: TLabel;
    LbB3: TLabel;
    LbB4: TLabel;
    LbB5: TLabel;
    LbC1: TLabel;
    LbC2: TLabel;
    LbC3: TLabel;
    LbC4: TLabel;
    LbC5: TLabel;
    LbD1: TLabel;
    LbD2: TLabel;
    LbD3: TLabel;
    LbD4: TLabel;
    LbD5: TLabel;
    LbE1: TLabel;
    LbE2: TLabel;
    LbE3: TLabel;
    LbE4: TLabel;
    LbE5: TLabel;
    LbF1: TLabel;
    LbF2: TLabel;
    LbF3: TLabel;
    LbF4: TLabel;
    LbF5: TLabel;
    LbG1: TLabel;
    LbG2: TLabel;
    LbG3: TLabel;
    LbG4: TLabel;
    BtnCls: TBitBtn;
    PnEquip: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    BtnCh: TBitBtn;
    BtnCc3: TBitBtn;
    Ed1: TEdit;
    Ed2: TEdit;
    Panel2: TPanel;
    SpeedButton3: TSpeedButton;
    Ed3: TEdit;
    Ed4: TEdit;
    Ed5: TEdit;
    Ts2: TTabSheet;
    Ts3: TTabSheet;
    Pn1: TPanel;
    LblWork: TLabel;
    ImgTs2: TImage;
    Dbg1: TDBGridEh;
    BtnConf: TBitBtn;
    BtnCanc: TBitBtn;
    BtnAdd: TBitBtn;
    BtnEdt: TBitBtn;
    BtnDel: TBitBtn;
    ImgTs3: TImage;
    GBox1: TGroupBox;
    ChkError: TCheckBox;
    ChkWarning: TCheckBox;
    ChkData: TCheckBox;
    ChkInfo: TCheckBox;
    BtnLogSave: TBitBtn;
    PnUsr: TPanel;
    Label6: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Label7: TLabel;
    EdID: TEdit;
    EDPw: TEdit;
    ChPw: TCheckBox;
    Memo1: TMemo;
    RbS: TRadioButton;
    RbA: TRadioButton;
    LblEdEq: TLabel;
    chkReport: TCheckBox;
    GBox3: TGroupBox;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Edit1: TEdit;
    Edit2: TEdit;
    Edit3: TEdit;
    Edit4: TEdit;
    Edit5: TEdit;
    Edit6: TEdit;
    Edit7: TEdit;
    Edit8: TEdit;
    Edit9: TEdit;
    Edit10: TEdit;
    Edit11: TEdit;
    Edit12: TEdit;
    Edit13: TEdit;
    Edit14: TEdit;
    BtnMeaSave: TBitBtn;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    Label23: TLabel;
    Label24: TLabel;
    Label25: TLabel;
    Label26: TLabel;
    Label27: TLabel;
    Label28: TLabel;
    Label29: TLabel;
    Label30: TLabel;
    Label31: TLabel;
    Edit15: TEdit;
    Edit16: TEdit;
    Label32: TLabel;
    Label33: TLabel;
    LbA6: TLabel;
    LbB6: TLabel;
    LbC6: TLabel;
    LbD6: TLabel;
    LbE6: TLabel;
    LbF6: TLabel;
    LbG6: TLabel;
    BtnClear: TBitBtn;
    CbDelBk: TCheckBox;
    CbUse3: TCheckBox;
    CbUse4: TCheckBox;
    CbUse5: TCheckBox;
    CbA3: TCheckBox;
    CbA4: TCheckBox;
    CbA5: TCheckBox;
    CbB3: TCheckBox;
    CbB4: TCheckBox;
    CbB5: TCheckBox;
    CbC3: TCheckBox;
    CbC4: TCheckBox;
    CbC5: TCheckBox;
    CbD3: TCheckBox;
    CbD4: TCheckBox;
    CbD5: TCheckBox;
    CbE3: TCheckBox;
    CbE4: TCheckBox;
    CbE5: TCheckBox;
    CbF3: TCheckBox;
    CbF4: TCheckBox;
    CbF5: TCheckBox;
    CbG3: TCheckBox;
    PopupMenu1: TPopupMenu;
    procedure FormCreate(Sender: TObject);
    procedure BtnClsClick(Sender: TObject);
    procedure SpeedButton3Click(Sender: TObject);
    procedure LbA1DblClick(Sender: TObject);
    procedure Panel2MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure BtnChClick(Sender: TObject);
    procedure BtnCc3Click(Sender: TObject);
    procedure LbA1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormActivate(Sender: TObject);
    procedure BtnLogSaveClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure ChkErrorClick(Sender: TObject);
    procedure BtnConfClick(Sender: TObject);
    procedure BtnAddClick(Sender: TObject);
    procedure BtnEdtClick(Sender: TObject);
    procedure BtnDelClick(Sender: TObject);
    procedure ChPwClick(Sender: TObject);
    procedure BtnMeaSaveClick(Sender: TObject);
    procedure Edit1Exit(Sender: TObject);
    procedure BtnClearClick(Sender: TObject);
    procedure CbF3MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  private
    { Private declarations }
//    Conn: TUniConnection;
    Qry1: TUniQuery;
    Qry2: TUniQuery;
    TblU: TUniTable;
    DsU : TUniDataSource;
    procedure TblUAfterScroll(DataSet: TDataSet);
    Function  Check_UsrAdd: Boolean;
    procedure TblUupwGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure ApplyFieldEvents;
    procedure CheckPnEquip(EquipNo: String);
    procedure DispEquipInfo;
    function  IsValidIPv4(const IP: string): Boolean;
    procedure GetMeasureRage;
    procedure ProcessEdFl1(nCdNm, oCdNm: string);
    procedure ProcessEdFl2(nIp, oIp, sEqCd: string);
    procedure ProcessEdFl3(nTagNm, oTagNm: string);
    procedure ProcessCbFl(Cb1, CbUse1: tCheckbox);

  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  SetF: TSetF;

implementation

{$R *.dfm}
uses
  DtMdl, YjMain;

var
  usMd : tUsMd = umNor;

function ParseEditName(Edit: TEdit; out Group, Index: Integer): Boolean;
var
  Name: string;
  GroupChar: Char;
begin
  Result := False;
  if Edit = nil then Exit;

  Name := Edit.Name;
  // 이름 형식이 'EdX#' (예: EdA1)인지 확인
  if (Length(Name) >= 4) and (Copy(Name, 1, 2) = 'Ed') then
  begin
    GroupChar := UpCase(Name[3]); // 그룹 문자 (A-G)
    if (GroupChar >= 'A') and (GroupChar <= 'G') then
    begin
      Group := Ord(GroupChar) - Ord('A') + 1; // A=1, B=2, ..., G=7
      Index := Edit.Tag;
//      Index := StrToIntDef(Name[4], -1); // 인덱스 (1-5)
//      if (Index >= 1) and (Index <= 5) then
        Result := True;
    end;
  end;
end;

constructor TSetF.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

{  Conn := TUniConnection.Create(Self);  // Self를 Owner로 넘김 → 자동 해제 가능
  Conn.ProviderName := 'MySQL';
  Conn.Server := 'localhost';
  Conn.Database := 'yj2503';
  Conn.Username := 'yj2503';
  Conn.Password := '*yj2503';
  Conn.Port := MySQL_PORT;   //3306;
  Conn.LoginPrompt := False;
  Conn.Connected := True;
}
  Qry1 := TUniQuery.Create(Self);       // Owner는 Self
  Qry1.Connection := Dm.ConnL; //   Conn;

  Qry2 := TUniQuery.Create(Self);
  Qry2.Connection := Dm.ConnL; // Conn;

  TblU := TUniTable.Create(Self);
  TblU.Connection := Dm.ConnL; // Conn;

  DsU := TUniDatasource.Create(Self);
  DsU.DataSet := TblU;

  if MainF.CUser.UCls = 'S' then
  begin
    Ts2.TabVisible  := true;
    Ts3.TabVisible  := true;
  end
  else
  begin
    Ts2.TabVisible  := false;
    Ts3.TabVisible  := false;
  end;
end;

destructor TSetF.Destroy;
begin
  // 굳이 Free할 필요는 없지만 명시적 해제를 원한다면 다음처럼:
  Qry1.Free;
  Qry2.Free;
  TblU.Free;
  DsU.Free;
//  Conn.Free;

  inherited Destroy;
end;

procedure TSetF.FormActivate(Sender: TObject);
begin
//  BtnCls.SetFocus;
end;

procedure TSetF.FormShow(Sender: TObject);
begin
  chkInfo.Checked    := etInfo in GlobalLogFilter;
  chkWarning.Checked := etWarning in GlobalLogFilter;
  chkError.Checked   := etError in GlobalLogFilter;
  chkData.Checked    := etData in GlobalLogFilter;
  chkReport.Checked  := etReport in GlobalLogFilter;
end;

procedure TSetF.FormCreate(Sender: TObject);
begin
  ImgTs2.Align := alclient;
  ImgTs3.Align := alclient;
  PgCon.ActivePageIndex := 0;

  DispEquipInfo;

  TblU.AfterScroll := TblUAfterscroll;
  TblU.TableName := 'ausr';
  TblU.Open;
  ApplyFieldEvents;

  Dbg1.DataSource := DsU;

  GetMeasureRage;
end;

procedure TSetF.GetMeasureRage;
var
  FS: TFormatSettings;
begin
  FS := TFormatSettings.Invariant;

  Edit1.Text := FormatFloat('#,##0.00', MeaRange.VolMin, FS); //FloatToStr(MeaRange.VolMin);
  Edit2.Text := FormatFloat('#,##0.00', MeaRange.VolMax, FS);
  Edit3.Text := FormatFloat('#,##0.000',MeaRange.CurMin, FS);
  Edit4.Text := FormatFloat('#,##0.000',MeaRange.CurMax, FS);
  Edit5.Text := FormatFloat('#,##0.000',MeaRange.PowMin, FS);
  Edit6.Text := FormatFloat('#,##0.000',MeaRange.PowMax, FS);
  Edit7.Text := FormatFloat('#,##0.0',  MeaRange.TmpMin, FS);
  Edit8.Text := FormatFloat('#,##0.0',  MeaRange.TmpMax, FS);
  Edit9.Text := FormatFloat('#,##0',    MeaRange.FlaMin, FS);
  Edit10.Text:= FormatFloat('#,##0',    MeaRange.FlaMax, FS);
  Edit11.Text:= FormatFloat('#,##0.0',  MeaRange.FlrMin, FS);
  Edit12.Text:= FormatFloat('#,##0.0',  MeaRange.FlrMax, FS);
  Edit13.Text:= FormatFloat('#,##0',    MeaRange.EcMin, FS);
  Edit14.Text:= FormatFloat('#,##0',    MeaRange.EcMax, FS);
  Edit15.Text:= FormatFloat('#,##0.0',  MeaRange.PhMin, FS);
  Edit16.Text:= FormatFloat('#,##0.0',  MeaRange.PhMax, FS);
end;

procedure TSetF.DispEquipInfo;
var
  TagGr, TagSq  : integer;
  TagUs : Boolean;
  TagNm : string;
begin
  with Qry1 do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM cds      ');
    Sql.Add('WHERE cdno LIKE :Lcdno ');
    Sql.Add('AND cdno <> :Ecdno     ');
    Sql.Add('ORDER BY cdno          ');
    ParamByName('Lcdno').AsString := 'E1%';
    ParamByName('Ecdno').AsString := 'E100';
    Open;
  end;

  While not Qry1.Eof do
  begin
    if Qry1.FieldByName('cdno').AsString = 'E101' then
       LbA1.Caption := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E102' then
       LbB1.Caption := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E103' then
       LbC1.Caption := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E104' then
       LbD1.Caption := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E105' then
       LbE1.Caption := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E106' then
       LbF1.Caption := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E107' then
       LbG1.Caption := Qry1.FieldByName('cdnm').AsString;

    Qry1.Next;
  end;

  with Qry1 do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM atag a, iptable b ');
    Sql.Add('WHERE a.EQCD = b.EQCD           ');
    Sql.Add('ORDER BY a.TAG_GROUP, a.TAG_SEQ ');
    Open;
  end;

  While not Qry1.Eof do
  begin
    TagGr := Qry1.FieldByName('TAG_GROUP').AsInteger;
    TagSq := Qry1.FieldByName('TAG_SEQ').AsInteger;
    TagNm := Qry1.FieldByName('TAG_NAME').AsString;
    TagUs := Qry1.FieldByName('TAG_USE').AsBoolean;

    case TagSq of
       1 : begin
             LbA2.Caption := Qry1.FieldByName('IPADDR').AsString;
             LbA3.Caption := TagNm;
             LbA3.Tag  := TagSq;
             LbA6.Caption := Qry1.FieldByName('EQCD').AsString;
             if TagUs then CbA3.Checked := True
             else CbA3.Checked := False;
           end;
       2 : begin
             LbA4.Caption := TagNm;
             LbA4.Tag  := TagSq;
             if TagUs then CbA4.Checked := True
             else CbA4.Checked := False;
           end;
       3 : begin
             LbA5.Caption := TagNm;
             LbA5.Tag  := TagSq;
             if TagUs then CbA5.Checked := True
             else CbA5.Checked := False;
           end;
       4 : begin
             LbB2.Caption := Qry1.FieldByName('IPADDR').AsString;
             LbB3.Caption := TagNm;
             LbB3.Tag  := TagSq;
             LbB6.Caption := Qry1.FieldByName('EQCD').AsString;
             if TagUs then CbB3.Checked := True
             else CbB3.Checked := False;
           end;
       5 : begin
             LbB4.Caption := TagNm;
             LbB4.Tag  := TagSq;
             if TagUs then CbB4.Checked := True
             else CbB4.Checked := False;
           end;
       6 : begin
             LbB5.Caption := TagNm;
             LbB5.Tag  := TagSq;
             if TagUs then CbB5.Checked := True
             else CbB5.Checked := False;
           end;
       7 : begin
             LbC2.Caption := Qry1.FieldByName('IPADDR').AsString;
             LbC3.Caption := TagNm;
             LbC3.Tag  := TagSq;
             LbC6.Caption := Qry1.FieldByName('EQCD').AsString;
             if TagUs then CbC3.Checked := True
             else CbC3.Checked := False;
           end;
       8 : begin
             LbC4.Caption := TagNm;
             LbC4.Tag  := TagSq;
             if TagUs then CbC4.Checked := True
             else CbC4.Checked := False;
           end;
       9 : begin
             LbC5.Caption := TagNm;
             LbC5.Tag  := TagSq;
             if TagUs then CbC5.Checked := True
             else CbC5.Checked := False;
           end;
       10: begin
             LbD2.Caption := Qry1.FieldByName('IPADDR').AsString;
             LbD3.Caption := TagNm;
             LbD3.Tag  := TagSq;
             LbD6.Caption := Qry1.FieldByName('EQCD').AsString;
             if TagUs then CbD3.Checked := True
             else CbD3.Checked := False;
           end;
       11: begin
             LbD4.Caption := TagNm;
             LbD4.Tag  := TagSq;
             if TagUs then CbD4.Checked := True
             else CbD4.Checked := False;
           end;
       12: begin
             LbD5.Caption := TagNm;
             LbD5.Tag  := TagSq;
             if TagUs then CbD5.Checked := True
             else CbD5.Checked := False;
           end;
       13: begin
             LbE2.Caption := Qry1.FieldByName('IPADDR').AsString;
             LbE3.Caption := TagNm;
             LbE3.Tag  := TagSq;
             LbE6.Caption := Qry1.FieldByName('EQCD').AsString;
             if TagUs then CbE3.Checked := True
             else CbE3.Checked := False;
           end;
       14: begin
             LbE4.Caption := TagNm;
             LbE4.Tag  := TagSq;
             if TagUs then CbE4.Checked := True
             else CbE4.Checked := False;
           end;
       15: begin
             LbE5.Caption := TagNm;
             LbE5.Tag  := TagSq;
             if TagUs then CbE5.Checked := True
             else CbE5.Checked := False;
           end;
       16: begin
             LbF2.Caption := Qry1.FieldByName('IPADDR').AsString;
             LbF3.Caption := TagNm;
             LbF3.Tag  := TagSq;
             LbF6.Caption := Qry1.FieldByName('EQCD').AsString;
             if TagUs then CbF3.Checked := True
             else CbF3.Checked := False;
           end;
       17: begin
             LbF4.Caption := TagNm;
             LbF4.Tag  := TagSq;
             if TagUs then CbF4.Checked := True
             else CbF4.Checked := False;
           end;
       18: begin
             LbF5.Caption := TagNm;
             LbF5.Tag  := TagSq;
             if TagUs then CbF5.Checked := True
             else CbF5.Checked := False;
           end;
       19: begin
             LbG2.Caption := Qry1.FieldByName('IPADDR').AsString;
             LbG3.Caption := 'EC';
             LbG3.Tag  := TagSq;
             LbG4.Caption := 'PH';
             LbG4.Tag  := TagSq;
             LbG6.Caption := Qry1.FieldByName('EQCD').AsString;
             if TagUs then CbG3.Checked := True
             else CbG3.Checked := False;
           end;
    end;

    Qry1.Next;

  end;
end;


procedure TSetF.Edit1Exit(Sender: TObject);
var
  FS: TFormatSettings;
  S: string;
  V: Single;
  Ed1 : TEdit;
begin
  FS := TFormatSettings.Invariant;
  S := StringReplace(TEdit(Sender).Text, FS.ThousandSeparator, '', [rfReplaceAll]);
  Ed1 := TEdit(Sender);

  if not TryStrToFloat(S, V, FS) then
  begin
    ShowMessage(Format('입력값 "%s" 이(가) 잘못된 숫자 형식입니다.', [TEdit(Sender).Text]));
    Ed1.SetFocus;
    Exit;
  end;

  if (Ed1 = Edit1) or (Ed1 = Edit2) then
     Ed1.Text := FormatFloat('#,##0.00', V, FS)
  else if (Ed1 = Edit3)  or (Ed1 = Edit4) or
          (Ed1 = Edit5)  or (Ed1 = Edit6) then
     Ed1.Text := FormatFloat('#,##0.000', V, FS)
  else if (Ed1 = Edit7)  or (Ed1 = Edit8) or
          (Ed1 = Edit11) or (Ed1 = Edit12) or
          (Ed1 = Edit15) or (Ed1 = Edit16) then
     Ed1.Text := FormatFloat('#,##0.0', V, FS)
  else if (Ed1 = Edit9)  or (Ed1 = Edit10) or
          (Ed1 = Edit13) or (Ed1 = Edit14) then
     Ed1.Text := FormatFloat('#,##0', V, FS);

end;

procedure TSetF.BtnAddClick(Sender: TObject);
begin
  PnUsr.Enabled := true;
  LblWork.Caption := '[신규 사용자 생성]';

  EdId.Text := '';
  EdPw.Text := '';
  RbA.Checked := true;

  usMd := umAdd;

  BtnAdd.Visible := False;
  BtnEdt.Visible := False;
  BtnDel.Visible := False;

  BtnConf.Visible := true;
  BtnCanc.Visible := true;
end;

procedure TSetF.BtnEdtClick(Sender: TObject);
begin
  PnUsr.Enabled := true;
  LblWork.Caption := '[사용자 정보수정]';

  usMd := umEdt;

  BtnAdd.Visible := False;
  BtnEdt.Visible := False;
  BtnDel.Visible := False;

  BtnConf.Visible := true;
  BtnCanc.Visible := true;
end;

procedure TSetF.BtnDelClick(Sender: TObject);
var
  usRep: Integer;
begin
  usRep := MessageDlg('사용자 정보를 삭제하면 복구할 수없습니다.'+#13+#10+'삭제 하시겠습니까?', mtWarning, [mbYes, mbNo], 0);

  if usRep = mrYes then begin
    try
      with Dm.QryG do begin
        Close;
        Sql.Clear;
        Sql.Add('DELETE FROM ausr ');
        Sql.Add('WHERE uid = :uid  ');
        ParamByName('uid').AsString := EdId.Text;
        ExecSql;
      end;
      MainF.LogEvent_Direct(etInfo, 'Setting', 'ID [' + EdId.Text + '] 사용자 정보 삭제', '');
      ShowMessage('ID [' + EdId.Text + '] 사용자 정보가 삭제 되었습니다.');
    except
      on E: Exception do
        ShowMessage('사용자 정보를 삭제할 수 없습니다 : ' + E.Message); // 일반 예외 처리
    end;

    TblU.Refresh;
  end;
end;

procedure TSetF.BtnCc3Click(Sender: TObject);
begin
  PnEquip.Visible := false;
end;

procedure TSetF.BtnChClick(Sender: TObject);
begin
  CheckPnEquip(LblEdEq.Caption);

  PnEquip.Visible := false;
end;

procedure TSetF.CbF3MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  Abort;
end;

procedure TSetF.CheckPnEquip(EquipNo: String);
var
  Edno : integer;
  Lb1, Lb2, Lb3, Lb4, Lb5 : tlabel;
  EdFl1, EdFl2, EdFl3, EdFl4, EdFl5 : boolean;
  Cb3, Cb4, Cb5 :TCheckBox;
  CbFl3, CbFl4, CbFl5 : boolean;
  EqCd1 : string;
begin
  Edno := strtoint(EquipNo);

  Ed1.Text := trim(Ed1.Text);
  Ed2.Text := trim(Ed2.Text);
  Ed3.Text := trim(Ed3.Text);
  Ed4.Text := trim(Ed4.Text);
  Ed5.Text := trim(Ed5.Text);

  case Edno of
    1: begin
         Lb1 := LbA1;    Lb2 := LbA2;    Lb3 := LbA3;   Lb4 := LbA4;    Lb5 := LbA5;
         Cb3 := CbA3;    Cb4 := CbA4;    Cb5 := CbA5;
         EqCd1 := LbA6.Caption;
       end;
    2: begin
         Lb1 := LbB1;    Lb2 := LbB2;    Lb3 := LbB3;   Lb4 := LbB4;    Lb5 := LbB5;
         Cb3 := CbB3;    Cb4 := CbB4;    Cb5 := CbB5;
         EqCd1 := LbB6.Caption;
       end;
    3: begin
         Lb1 := LbC1;    Lb2 := LbC2;    Lb3 := LbC3;   Lb4 := LbC4;    Lb5 := LbC5;
         Cb3 := CbC3;    Cb4 := CbC4;    Cb5 := CbC5;
         EqCd1 := LbC6.Caption;
       end;
    4: begin
         Lb1 := LbD1;    Lb2 := LbD2;    Lb3 := LbD3;   Lb4 := LbD4;    Lb5 := LbD5;
         Cb3 := CbD3;    Cb4 := CbD4;    Cb5 := CbD5;
         EqCd1 := LbD6.Caption;
       end;
    5: begin
         Lb1 := LbE1;    Lb2 := LbE2;    Lb3 := LbE3;   Lb4 := LbE4;    Lb5 := LbE5;
         Cb3 := CbE3;    Cb4 := CbE4;    Cb5 := CbE5;
         EqCd1 := LbE6.Caption;
       end;
    6: begin
         Lb1 := LbF1;    Lb2 := LbF2;    Lb3 := LbF3;   Lb4 := LbF4;    Lb5 := LbF5;
         Cb3 := CbF3;    Cb4 := CbF4;    Cb5 := CbF5;
         EqCd1 := LbF6.Caption;
       end;
    7: begin
         Lb1 := LbG1;    Lb2 := LbG2;    Lb3 := LbG3;   Lb4 := LbG4;
         Cb3 := CbG3;
         EqCd1 := LbG6.Caption;
       end;
  end;

  EdFl1 := True;  EdFl2 := True;  EdFl3 := True;  EdFl4 := True;  EdFl5 := True;
  CbFl3 := True;  CbFl4 := True;  CbFl5 := True;

  if (Lb1.Caption <> Ed1.Text) then  EdFl1 := False;
  if (Lb2.Caption <> Ed2.Text) then  EdFl2 := False;
  if (Lb3.Caption <> Ed3.Text) then  EdFl3 := False;
  if (Lb4.Caption <> Ed4.Text) then  EdFl4 := False;

  if (EdNo <> 7) and (Lb5.Caption <> Ed5.Text) then  EdFl5 := False;

  if (EdNo = 7) then
  begin
    if (Cb3.Checked <> CbUse3.Checked) then CbFl3 := False;

  end
  else
  begin
    if (Cb3.Checked <> CbUse3.Checked) then CbFl3 := False;
    if (Cb4.Checked <> CbUse4.Checked) then CbFl4 := False;
    if (Cb5.Checked <> CbUse5.Checked) then CbFl5 := False;
  end;

  if EdFl1 and EdFl2 and EdFl3 and EdFl4 and EdFl5 and
     CbFl3 and CbFl4 and CbFl5 then
  begin
    ShowMessage('수정할 내용이 없습니다!!');
    exit;
  end;

  if not EdFl1 then
    ProcessEdFl1(Ed1.Text, Lb1.Caption);

  if not EdFl2 then
  begin
    // 1. 입력된 IP가 유효한지 검사
    if not IsValidIPv4(Ed2.Text) then
    begin
      ShowMessage('유효한 IP 주소를 입력하세요.');
      Exit;
    end;

    ProcessEdFl2(Ed2.Text, Lb2.Caption, EqCd1);

    // FIpMap 초기화 후 다시 채우기, Dm.LoadSensors 는 공통처리 사항
    if Assigned(Dm.FIpMap) then
      Dm.FIpMap.Free;

    Dm.FIpMap := TDictionary<string, TIpStatusInfo>.Create;
    Dm.LoadIPInfo;
  end;

  if not EdFl3 then ProcessEdFl3(Ed3.Text, Lb3.Caption);
  if not EdFl4 then ProcessEdFl3(Ed4.Text, Lb4.Caption);
  if not EdFl5 then ProcessEdFl3(Ed5.Text, Lb5.Caption);

  if not CbFl3 then ProcessCbFl(Cb3, CbUse3);
  if not CbFl4 then ProcessCbFl(Cb4, CbUse4);
  if not CbFl5 then ProcessCbFl(Cb5, CbUse5);


  // 4. 센서 및 IP 정보 다시 로드
  if (not EdFl2) or (not EdFl3) or (not EdFl4) or (not EdFl5) or
     (not CbFl3) or (not CbFl4) or (not CbFl5) then
    Dm.LoadSensors;

  DispEquipInfo;

  PnEquip.Visible := false;
end;


procedure TSetF.ProcessEdFl1(nCdNm, oCdNm : string);
begin
  Dm.QryGL.Connection := Dm.ConnL;
  Dm.QryGR.Connection := Dm.ConnR;

  try
    Dm.ConnL.StartTransaction;

    with Dm.QryGL do
    begin
      SQL.Text := 'UPDATE cds SET cdnm = :ncdnm ' +
                  'WHERE cdnm = :ocdnm AND      ' +
                  'cdno <> ''E100'' AND         ' +
                  'cdno LIKE ''E1%''            ';
      ParamByName('ncdnm').AsString := nCdNm; // MEd1.Text;
      ParamByName('ocdnm').AsString := oCdNm; // Lb1.Caption;
      ExecSQL;
    end;

    Dm.ConnL.Commit;

  except
    on E: Exception do
    begin
      Dm.ConnL.Rollback;
      Dm.FileLogger.WriteLog_Direct(etError, 'Set', '장치명 변경실패(Update cds)', E.Message);
    end;
  end;

  Dm.TryReconnectBackupDb;

  if ConnROk then
  begin
    try
      Dm.ConnR.StartTransaction;

      with Dm.QryGR do
      begin
        SQL.Text := 'UPDATE cds SET cdnm = :ncdnm ' +
                    'WHERE cdnm = :ocdnm AND      ' +
                    'cdno <> ''E100'' AND         ' +
                    'cdno LIKE ''E1%''            ';
        ParamByName('ncdnm').AsString := nCdNm; // Ed1.Text;
        ParamByName('ocdnm').AsString := oCdNm; // Lb1.Caption;
        ExecSQL;
      end;

      Dm.ConnR.Commit;

    except
      on E: Exception do
      begin
        Dm.ConnR.Rollback;
        Dm.FileLogger.WriteLog_Direct(etError, 'Set', ' 장치명 변경실패(Update cds/Remote Db)', E.Message);
      end;
    end;

  end;

end;

procedure TSetF.ProcessEdFl2(nIp, oIp, sEqCd : string);
begin
  Dm.QryGL.Connection := Dm.ConnL;
  Dm.QryGR.Connection := Dm.ConnR;

  try
    Dm.ConnL.StartTransaction;

    with Dm.QryGL do
    begin
    // 2. atag 테이블에서 IP 수정
      Close;
      SQL.Text := 'UPDATE atag SET IP_ADDR = :NEWIP WHERE EQCD = :EqCd';
      ParamByName('NEWIP').AsString := nIp;
      ParamByName('EQCD').AsString := sEqCd;
      ExecSQL;
    end;

    // 3. iptable 테이블에서 IP 수정
    with Dm.QryGL do
    begin
      Close;
      SQL.Text := 'UPDATE iptable SET IPADDR = :NEWIP WHERE EQCD = :EqCd';
      ParamByName('NEWIP').AsString := nIp;
      ParamByName('EQCD').AsString := sEqCd;
      ExecSQL;
    end;

    Dm.ConnL.Commit;

  except
    on E: Exception do
    begin
      Dm.ConnL.Rollback;
      Dm.FileLogger.WriteLog_Direct(etError, 'Set', 'UpDate atag/iptable 오류', E.Message);
    end;
  end;

  Dm.TryReconnectBackupDb;

  if ConnROk then
  begin

    try

      Dm.ConnR.StartTransaction;

      with Dm.QryGR do
      begin
      // 2. atag 테이블에서 IP 수정
        Close;
        SQL.Text := 'UPDATE atag SET IP_ADDR = :NEWIP WHERE EQCD = :EqCd';
        ParamByName('NEWIP').AsString := nIp;
        ParamByName('EQCD').AsString := sEqCd;
        ExecSQL;
      end;

      // 3. iptable 테이블에서 IP 수정
      with Dm.QryGR do
      begin
        Close;
        SQL.Text := 'UPDATE iptable SET IPADDR = :NEWIP WHERE EQCD = :EqCd';
        ParamByName('NEWIP').AsString := nIp;
        ParamByName('EQCD').AsString := sEqCd;
        ExecSQL;
      end;

      Dm.ConnR.Commit;

    except
      on E: Exception do
      begin
        Dm.ConnR.Rollback;
        Dm.FileLogger.WriteLog_Direct(etError, 'Set', 'UpDate atag/iptable(Remote Db) 오류', E.Message);
      end;
    end;

  end;

end;

procedure TSetF.ProcessEdFl3(nTagNm, oTagNm : string);
begin
  Dm.QryGL.Connection := Dm.ConnL;
  Dm.QryGR.Connection := Dm.ConnR;

  try
    Dm.ConnL.StartTransaction;

    with Dm.QryGL do
    begin
      SQL.Text := 'UPDATE atag SET TAG_NAME = :nTagname ' +
                  'WHERE TAG_NAME = :oTagname          ';

      ParamByName('nTagname').AsString := nTagNm; // MEd1.Text;
      ParamByName('oTagname').AsString := oTagNm; // Lb1.Caption;
      ExecSQL;
    end;

    Dm.ConnL.Commit;

  except
    on E: Exception do
    begin
      Dm.ConnL.Rollback;
      Dm.FileLogger.WriteLog_Direct(etError, 'Set', ' 센서명 변경(Update atag)  실패', E.Message);
    end;
  end;

  Dm.TryReconnectBackupDb;

  if ConnROk then
  begin
    try
      Dm.ConnR.StartTransaction;

      with Dm.QryGR do
      begin
        SQL.Text := 'UPDATE atag SET TAG_NAME = :nTagname ' +
                    'WHERE TAG_NAME = :oTagname           ';

        ParamByName('nTagname').AsString := nTagNm; // MEd1.Text;
        ParamByName('oTagname').AsString := oTagNm; // Lb1.Caption;
        ExecSQL;
      end;

      Dm.ConnR.Commit;

    except
      on E: Exception do
      begin
        Dm.ConnR.Rollback;
        Dm.FileLogger.WriteLog_Direct(etError, 'Set', ' 센서명 변경(Update atag/Remote Db)  실패', E.Message);
      end;
    end;

  end;

end;


procedure TSetF.ProcessCbFl(Cb1, CbUse1: tCheckbox);
var
  TagSeq : integer;
  TagUse : boolean;
begin
  TagSeq := Cb1.Tag;
  TagUse := CbUse1.Checked;

  Dm.QryGL.Connection := Dm.ConnL;
  Dm.QryGR.Connection := Dm.ConnR;

  try
    Dm.ConnL.StartTransaction;

    with Dm.QryGL do
    begin
      Close;
      SQL.Text := 'UPDATE atag SET TAG_USE = :nUse ' +
                  'WHERE TAG_SEQ = :Tagseq          ';

      ParamByName('nUse').AsBoolean := TagUse;
      ParamByName('Tagseq').AsInteger := TagSeq;
      ExecSQL;
    end;

    Dm.ConnL.Commit;

  except
    on E: Exception do
    begin
      Dm.ConnL.Rollback;
      Dm.FileLogger.WriteLog_Direct(etError, 'Set', ' 센서사용 변경(Update atag)  실패', E.Message);
    end;
  end;

  Dm.TryReconnectBackupDb;

  if ConnROk then
  begin
    try
      Dm.ConnR.StartTransaction;

      with Dm.QryGR do
      begin
        Close;
        SQL.Text := 'UPDATE atag SET TAG_USE = :nUse ' +
                    'WHERE TAG_SEQ = :Tagseq         ';

        ParamByName('nUse').AsBoolean := TagUse;
        ParamByName('Tagseq').AsInteger := TagSeq;
        ExecSQL;
      end;

      Dm.ConnR.Commit;

    except
      on E: Exception do
      begin
        Dm.ConnR.Rollback;
        Dm.FileLogger.WriteLog_Direct(etError, 'Set', ' 센서사용 변경(Update atag/Remote Db)  실패', E.Message);
      end;
    end;

  end;

end;


function TSetF.IsValidIPv4(const IP: string): Boolean;
var
  Parts: TArray<string>;
  I, N: Integer;
begin
  Result := False;

  Parts := IP.Split(['.']);
  if Length(Parts) <> 4 then
    Exit;

  for I := 0 to 3 do
  begin
    if not TryStrToInt(Parts[I], N) then
      Exit;
    if (N < 0) or (N > 255) then
      Exit;
  end;

  Result := True;
end;


procedure TSetF.BtnClearClick(Sender: TObject);
var
  usRep: Integer;
begin
  usRep := MessageDlg('기록데이터 전체를 삭제하는 기능입니다.'+#13+#10+'삭제 하시겠습니까?', mtWarning, [mbYes, mbNo], 0);

  if usRep = mrYes then begin
    try                                      // 로컬서버 데이터 삭제
      with Dm.QryG do begin
        Close;
        Sql.Text := 'DELETE FROM t0102001 ';
        ExecSql;

        Close;
        Sql.Text := 'DELETE FROM t0102002 ';
        ExecSql;

        Close;
        Sql.Text := 'DELETE FROM t0102003 ';
        ExecSql;

        Close;
        Sql.Text := 'DELETE FROM t0188001 ';
        ExecSql;

        Close;
        Sql.Text := 'DELETE FROM t0188002 ';
        ExecSql;

        Close;
        Sql.Text := 'DELETE FROM hevent';
        ExecSql;

      end;

      MainF.LogEvent_Direct(etInfo, 'Data All Clear', '기록 데이터 전체 삭제', '');
      ShowMessage('기록 데이터 전체가 삭제 되었습니다.');
    except
      on E: Exception do
        ShowMessage('데이터 삭제를 할 수 없습니다 : ' + E.Message); // 일반 예외 처리
    end;

    if CbDelBk.Checked and ConnROk  then    // 백업서버 데이터 삭제
    begin
      try
        with Dm.QryGr do begin
          Connection := Dm.ConnR;
          Close;
          Sql.Text := 'DELETE FROM t0102001 ';
          ExecSql;

          Close;
          Sql.Text := 'DELETE FROM t0102002 ';
          ExecSql;

          Close;
          Sql.Text := 'DELETE FROM t0102003 ';
          ExecSql;

          Close;
          Sql.Text := 'DELETE FROM t0188001 ';
          ExecSql;

          Close;
          Sql.Text := 'DELETE FROM t0188002 ';
          ExecSql;
        end;

        MainF.LogEvent_Direct(etInfo, 'Backup Server Data All Clear', '백업서버 기록 데이터 전체 삭제', '');
        ShowMessage('백업서버 기록 데이터 전체가 삭제 되었습니다.');
      except
        on E: Exception do
          ShowMessage('백업서버 데이터 삭제를 할 수 없습니다 : ' + E.Message); // 일반 예외 처리
      end;

    end;

  end;

end;

procedure TSetF.BtnClsClick(Sender: TObject);
begin
  Close;
end;

procedure TSetF.BtnConfClick(Sender: TObject);
var
  Btn : TbitBtn;
begin
  Btn := TbitBtn(Sender);

  PnUsr.Enabled := False;

  if Btn = BtnConf then
  begin
    if not Check_UsrAdd then
      Exit;
  end;

  if Btn = BtnCanc then
    TblUAfterScroll(TblU);

  BtnAdd.Visible := true;
  BtnEdt.Visible := true;
  BtnDel.Visible := true;

  BtnConf.Visible := False;
  BtnCanc.Visible := False;

  usMd := umNor;
end;

procedure TSetF.ChPwClick(Sender: TObject);
begin
  if ChPw.Checked then EdPw.PasswordChar := #0
  else EdPw.PasswordChar := '*';
end;

Function TSetF.Check_UsrAdd: Boolean;
var
  NId : string;
begin
  Result :=  False;

  if (trim(EdId.Text) = '') or  (trim(EdId.Text) = '') then begin
    showmessage('ID또는 비밀번호 작성이 되지 않았습니다!');;
    exit;
  end;

  if (Length(EdId.Text) > 10) or (Length(EdId.Text) < 5) then begin
    showmessage('ID는 5자 이상 10자 이내로 작성해 주세요!');
    exit;
  end;

  if (Length(EdPW.Text) > 10) or (Length(EdPw.Text) < 5)  then begin
    showmessage('비밀번호는 5자 이상 10자 이내로 작성해 주세요!');
    exit;
  end;

  if usMd = umAdd then begin
    try
      NId := trim(EdID.Text);
      with Dm.QryG do begin
        Close;
        Sql.Clear;
        Sql.Add('INSERT INTO ausr (uid, upw) ');
        Sql.Add('VALUES (:uid, :upw) ');
        ParamByName('uid').AsString := NId;
        ParamByName('upw').AsString := trim(EdPw.Text);
        ExecSql;
      end;
      TblU.Refresh;
      TblU.First;
      TblU.Locate('uid', NId, []);
      MainF.LogEvent_Direct(etInfo, 'Setting', 'ID [' + NId + '] 사용자 정보 추가', '');
      ShowMessage('ID [' + NId + '] 사용자 정보가 추가 되었습니다.');
    except
      on E: Exception do
        ShowMessage('사용자 정보를 추가할 수 없습니다 : ' + E.Message); // 일반 예외 처리
    end;
  end;

  if usMd = umEdt then begin
    try
      NId := trim(EdID.Text);
      with TblU do begin
        Edit;
        FieldByName('uid').AsString := NId;
        FieldByName('upw').AsString := trim(EdPw.Text);
        Post;
      end;
      TblU.Refresh;
      TblU.First;
      TblU.Locate('uid', NId, []);
      MainF.LogEvent_Direct(etInfo, 'Setting', 'ID [' + NId + '] 사용자 정보 수정', '');
      ShowMessage('ID [' + NId + '] 사용자 정보가 수정 되었습니다.');
    except
      on E: Exception do
        ShowMessage('사용자 정보를 수정할 수 없습니다 : ' + E.Message); // 일반 예외 처리
    end;
  end;

  TblUAfterScroll(TblU);
  usMd := umNor;

  Result := True;
end;


procedure TSetF.BtnLogSaveClick(Sender: TObject);
var
  NewFilter: TLogEventTypes;
begin
  NewFilter := [];
  Include(NewFilter, etDebug);

  if ChkInfo.Checked    then Include(NewFilter, etInfo);
  if ChkWarning.Checked then Include(NewFilter, etWarning);
  if ChkError.Checked   then Include(NewFilter, etError);
  if ChkData.Checked    then Include(NewFilter, etData);
  if ChkReport.Checked  then Include(NewFilter, etReport);

  GlobalLogFilter := NewFilter;     // 즉시 반영
  Dm.SaveLogFilterToIni(NewFilter); // 저장
end;

procedure TSetF.BtnMeaSaveClick(Sender: TObject);
const
  Keys: array[0..15] of string = (
    'VolMin', 'VolMax', 'CurMin', 'CurMax',
    'PowMin', 'PowMax', 'TmpMin', 'TmpMax',
    'FlaMin', 'FlaMax', 'FlrMin', 'FlrMax',
    'EcMin',  'EcMax',  'PhMin',  'PhMax'
  );

var
  Edits: array[0..15] of TEdit;
  Ini: TIniFile;
  FS: TFormatSettings;
  S: string;
  i: Integer;
  V: single;
begin
  FS := TFormatSettings.Invariant;
  Ini := TIniFile.Create(Dm.GetSettingsIniPath);
  try
    Edits[0]  := Edit1;   Edits[1]  := Edit2;
    Edits[2]  := Edit3;   Edits[3]  := Edit4;
    Edits[4]  := Edit5;   Edits[5]  := Edit6;
    Edits[6]  := Edit7;   Edits[7]  := Edit8;
    Edits[8]  := Edit9;   Edits[9]  := Edit10;
    Edits[10] := Edit11;  Edits[11] := Edit12;
    Edits[12] := Edit13;  Edits[13] := Edit14;
    Edits[14] := Edit15;  Edits[15] := Edit16;

    for i := 0 to 15 do
    begin
      S := StringReplace(Edits[i].Text, FS.ThousandSeparator, '', [rfReplaceAll]);
      V := StrToFloat(S, FS);

      Ini.WriteString('Measure Range', Keys[i], S);

      case i of
        0: MeaRange.VolMin := V;
        1: MeaRange.VolMax := V;
        2: MeaRange.CurMin := V;
        3: MeaRange.CurMax := V;
        4: MeaRange.PowMin := V;
        5: MeaRange.PowMax := V;
        6: MeaRange.TmpMin := V;
        7: MeaRange.TmpMax := V;
        8: MeaRange.FlaMin := V;
        9: MeaRange.FlaMax := V;
       10: MeaRange.FlrMin := V;
       11: MeaRange.FlrMax := V;
       12: MeaRange.EcMin  := V;
       13: MeaRange.EcMax  := V;
       14: MeaRange.PhMin  := V;
       15: MeaRange.PhMax  := V;
      end;
    end;
  finally
    Ini.Free;
  end;

  GetMeasureRage;
  showmessage('설정값이 저장 되었습니다!');
end;

procedure TSetF.TblUAfterScroll(DataSet: TDataSet);
begin
  EdId.Text := TblU.FieldByName('uid').AsString;
  EdPw.Text := TblU.FieldByName('upw').AsString;
  Memo1.Text := TblU.FieldByName('urem').AsString;

  if TblU.FieldByName('ucls').AsString = 'S' then RbS.Checked := true
  else RbA.Checked := true;
end;

procedure TSetF.ChkErrorClick(Sender: TObject);
begin

  if not ChkError.Checked then ChkError.Checked := true;

end;

procedure TSetF.LbA1DblClick(Sender: TObject);
var
  Lbl : TLabel;
begin
  Lbl := Tlabel(Sender);
  PnEquip.Visible := true;

  CbUse4.Visible := True;
  CbUse5.Visible := True;

  if (Lbl.Name = 'LbA1') or (Lbl.Name = 'LbA2') or (Lbl.Name = 'LbA3') or
     (Lbl.Name = 'LbA4') or (Lbl.Name = 'LbA5') then
  begin
    PnEquip.Left := 58;
    PnEquip.Top  := 235;

    Ed1.Text := LbA1.Caption;
    Ed2.Text := LbA2.Caption;
    Ed3.Text := LbA3.Caption;
    Ed4.Text := LbA4.Caption;
    Ed5.Text := LbA5.Caption;
    Ed5.Enabled := true;

    CbUse3.Checked := CbA3.Checked;
    CbUse4.Checked := CbA4.Checked;
    CbUse5.Checked := CbA5.Checked;

    LblEdEq.Caption := '1';
  end;

  if (Lbl.Name = 'LbB1') or (Lbl.Name = 'LbB2') or (Lbl.Name = 'LbB3') or
     (Lbl.Name = 'LbB4') or (Lbl.Name = 'LbB5') then
  begin
    PnEquip.Left := 830;
    PnEquip.Top  := 105;

    Ed1.Text := LbB1.Caption;
    Ed2.Text := LbB2.Caption;
    Ed3.Text := LbB3.Caption;
    Ed4.Text := LbB4.Caption;
    Ed5.Text := LbB5.Caption;
    Ed5.Enabled := true;

    CbUse3.Checked := CbB3.Checked;
    CbUse4.Checked := CbB4.Checked;
    CbUse5.Checked := CbB5.Checked;

    LblEdEq.Caption := '2';
  end;

  if (Lbl.Name = 'LbC1') or (Lbl.Name = 'LbC2') or (Lbl.Name = 'LbC3') or
     (Lbl.Name = 'LbC4') or (Lbl.Name = 'LbC5') then
  begin
    PnEquip.Left := 230;
    PnEquip.Top  := 155;

    Ed1.Text := LbC1.Caption;
    Ed2.Text := LbC2.Caption;
    Ed3.Text := LbC3.Caption;
    Ed4.Text := LbC4.Caption;
    Ed5.Text := LbC5.Caption;

    CbUse3.Checked := CbC3.Checked;
    CbUse4.Checked := CbC4.Checked;
    CbUse5.Checked := CbC5.Checked;

    LblEdEq.Caption := '3';
  end;

  if (Lbl.Name = 'LbD1') or (Lbl.Name = 'LbD2') or (Lbl.Name = 'LbD3') or
     (Lbl.Name = 'LbD4') or (Lbl.Name = 'LbD5') then
  begin
    PnEquip.Left := 550;
    PnEquip.Top  := 155;

    Ed1.Text := LbD1.Caption;
    Ed2.Text := LbD2.Caption;
    Ed3.Text := LbD3.Caption;
    Ed4.Text := LbD4.Caption;
    Ed5.Text := LbD5.Caption;
    Ed5.Enabled := true;

    CbUse3.Checked := CbD3.Checked;
    CbUse4.Checked := CbD4.Checked;
    CbUse5.Checked := CbD5.Checked;

    LblEdEq.Caption := '4';
  end;

  if (Lbl.Name = 'LbE1') or (Lbl.Name = 'LbE2') or (Lbl.Name = 'LbE3') or
     (Lbl.Name = 'LbE4') or (Lbl.Name = 'LbE5') then
  begin
    PnEquip.Left := 550;
    PnEquip.Top  := 105;

    Ed1.Text := LbE1.Caption;
    Ed2.Text := LbE2.Caption;
    Ed3.Text := LbE3.Caption;
    Ed4.Text := LbE4.Caption;
    Ed5.Text := LbE5.Caption;
    Ed5.Enabled := true;

    CbUse3.Checked := CbE3.Checked;
    CbUse4.Checked := CbE4.Checked;
    CbUse5.Checked := CbE5.Checked;

    LblEdEq.Caption := '5';
  end;

  if (Lbl.Name = 'LbF1') or (Lbl.Name = 'LbF2') or (Lbl.Name = 'LbF3') or
     (Lbl.Name = 'LbF4') or (Lbl.Name = 'LbF5') then
  begin
    PnEquip.Left := 230;
    PnEquip.Top  := 105;

    Ed1.Text := LbF1.Caption;
    Ed2.Text := LbF2.Caption;
    Ed3.Text := LbF3.Caption;
    Ed4.Text := LbF4.Caption;
    Ed5.Text := LbF5.Caption;
    Ed5.Enabled := true;

    CbUse3.Checked := CbF3.Checked;
    CbUse4.Checked := CbF4.Checked;
    CbUse5.Checked := CbF5.Checked;

    LblEdEq.Caption := '6';
  end;

  if (Lbl.Name = 'LbG1') or (Lbl.Name = 'LbG2') or (Lbl.Name = 'LbG3') or
     (Lbl.Name = 'LbG4') then
  begin
    PnEquip.Left := 230;
    PnEquip.Top  := 285;

    Ed1.Text := LbG1.Caption;
    Ed2.Text := LbG2.Caption;
    Ed3.Text := LbG3.Caption;
    Ed4.Text := LbG4.Caption;
    Ed5.Text := '';
    Ed5.Enabled := false;

    CbUse3.Checked := CbG3.Checked;
    CbUse4.Visible := False;
    CbUse5.Visible := False;

    LblEdEq.Caption := '7';
  end;
end;


procedure TSetF.LbA1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbRight then
  begin
    LbA1DblClick(Sender);
  end;
end;

procedure TSetF.Panel2MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ReleaseCapture;
  SendMessage(PnEquip.Handle, WM_SYSCOMMAND, $F012, 0 );
end;

procedure TSetF.SpeedButton3Click(Sender: TObject);
begin
  PnEquip.Visible := False;
end;

procedure TSetF.TblUupwGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := StringOfChar('*', Length(Sender.AsString));
end;

procedure TSetF.ApplyFieldEvents;
var
  F: TField;
begin
  F := TblU.FieldByName('upw');
  if Assigned(F) then
    F.OnGetText := TblUupwGetText;
end;

end.
