unit Settings1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Imaging.pngimage, Vcl.ExtCtrls,
  Uni, UniProvider, MySQLUniProvider, MemDS, DBAccess, Vcl.StdCtrls, Vcl.Buttons,
  Vcl.ComCtrls;

type
  TForm1 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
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
  private
    { Private declarations }
    procedure FormCreate(Sender: TObject);
    procedure EdB1DblClick(Sender: TObject);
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
  private
    { Private declarations }
    Conn: TUniConnection;
    Qry1: TUniQuery;
    Qry2: TUniQuery;
    CurEdit: TEdit;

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
  DtMdl, Yj_006u;

var
  CurGrp, CurSeq: Integer;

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

procedure TSetF.BtnCc3Click(Sender: TObject);
begin
  PnEquip.Visible := false;
end;

procedure TSetF.BtnChClick(Sender: TObject);
begin
  PnEquip.Visible := false;
end;

procedure TSetF.BtnClsClick(Sender: TObject);
begin
  Close;
end;

constructor TSetF.Create(AOwner: TComponent);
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

  Qry2 := TUniQuery.Create(Self);  // 역시 Owner는 Self
  Qry2.Connection := Conn;
end;

destructor TSetF.Destroy;
begin
  // 굳이 Free할 필요는 없지만 명시적 해제를 원한다면 다음처럼:
  Qry1.Free;
  Qry2.Free;
  Conn.Free;

  inherited Destroy;
end;

procedure TSetF.FormActivate(Sender: TObject);
begin
  BtnCls.SetFocus;
end;

procedure TSetF.FormCreate(Sender: TObject);
var
  TagGr, TagSq : integer;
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
    Sql.Add('SELECT * FROM atag          ');
    Sql.Add('ORDER BY TAG_GROUP, TAG_SEQ ');
    Open;
  end;


  While not Qry1.Eof do
  begin
    TagGr := Qry1.FieldByName('TAG_GROUP').AsInteger;
    TagSq := Qry1.FieldByName('TAG_SEQ').AsInteger;
    TagNm := Qry1.FieldByName('TAG_NAME').AsString;

    case TagSq of
       1 : begin
             LbA2.Caption := Qry1.FieldByName('IP_ADDR').AsString;
             LbA3.Caption := TagNm;
             LbA3.Tag  := TagSq;
           end;
       2 : begin
             LbA4.Caption := TagNm;
             LbA4.Tag  := TagSq;
           end;
       3 : begin
             LbA5.Caption := TagNm;
             LbA5.Tag  := TagSq;
           end;
       4 : begin
             LbB2.Caption := Qry1.FieldByName('IP_ADDR').AsString;
             LbB3.Caption := TagNm;
             LbB3.Tag  := TagSq;
           end;
       5 : begin
             LbB4.Caption := TagNm;
             LbB4.Tag  := TagSq;
           end;
       6 : begin
             LbB5.Caption := TagNm;
             LbB5.Tag  := TagSq;
           end;
       7 : begin
             LbC2.Caption := Qry1.FieldByName('IP_ADDR').AsString;
             LbC3.Caption := TagNm;
             LbC3.Tag  := TagSq;
           end;
       8 : begin
             LbC4.Caption := TagNm;
             LbC4.Tag  := TagSq;
           end;
       9 : begin
             LbC5.Caption := TagNm;
             LbC5.Tag  := TagSq;
           end;
       10: begin
             LbD2.Caption := Qry1.FieldByName('IP_ADDR').AsString;
             LbD3.Caption := TagNm;
             LbD3.Tag  := TagSq;
           end;
       11: begin
             LbD4.Caption := TagNm;
             LbD4.Tag  := TagSq;
           end;
       12: begin
             LbD5.Caption := TagNm;
             LbD5.Tag  := TagSq;
           end;
       13: begin
             LbE2.Caption := Qry1.FieldByName('IP_ADDR').AsString;
             LbE3.Caption := TagNm;
             LbE3.Tag  := TagSq;
           end;
       14: begin
             LbE4.Caption := TagNm;
             LbE4.Tag  := TagSq;
           end;
       15: begin
             LbE5.Caption := TagNm;
             LbE5.Tag  := TagSq;
           end;
       16: begin
             LbF2.Caption := Qry1.FieldByName('IP_ADDR').AsString;
             LbF3.Caption := TagNm;
             LbF3.Tag  := TagSq;
           end;
       17: begin
             LbF4.Caption := TagNm;
             LbF4.Tag  := TagSq;
           end;
       18: begin
             LbF5.Caption := TagNm;
             LbF5.Tag  := TagSq;
           end;
       19: begin
             LbG2.Caption := Qry1.FieldByName('IP_ADDR').AsString;
             LbG3.Caption := 'EC';
             LbG3.Tag  := TagSq;
             LbG4.Caption := 'PH';
             LbG4.Tag  := TagSq;
           end;
    end;

    Qry1.Next;

  end;


end;

procedure TSetF.LbA1DblClick(Sender: TObject);
var
  Lbl : TLabel;
begin
  Lbl := Tlabel(Sender);
  PnEquip.Visible := true;

  if (Lbl.Name = 'LbA1') or (Lbl.Name = 'LbA2') or (Lbl.Name = 'LbA3') or
     (Lbl.Name = 'LbA4') or (Lbl.Name = 'LbA5') then
  begin
    PnEquip.Left := LbA1.Left - 10;
    PnEquip.Top  := LbA1.Top - 235;

    Ed1.Text := LbA1.Caption;
    Ed2.Text := LbA2.Caption;
    Ed3.Text := LbA3.Caption;
    Ed4.Text := LbA4.Caption;
    Ed5.Text := LbA5.Caption;
    Ed5.Enabled := true;
  end;

  if (Lbl.Name = 'LbB1') or (Lbl.Name = 'LbB2') or (Lbl.Name = 'LbB3') or
     (Lbl.Name = 'LbB4') or (Lbl.Name = 'LbB5') then
  begin
    PnEquip.Left := LbB1.Left - 10;
    PnEquip.Top  := LbB1.Top + 100;

    Ed1.Text := LbB1.Caption;
    Ed2.Text := LbB2.Caption;
    Ed3.Text := LbB3.Caption;
    Ed4.Text := LbB4.Caption;
    Ed5.Text := LbB5.Caption;
    Ed5.Enabled := true;
  end;

  if (Lbl.Name = 'LbC1') or (Lbl.Name = 'LbC2') or (Lbl.Name = 'LbC3') or
     (Lbl.Name = 'LbC4') or (Lbl.Name = 'LbC5') then
  begin
    PnEquip.Left := LbC1.Left - 10;
    PnEquip.Top  := LbC1.Top + 100;

    Ed1.Text := LbC1.Caption;
    Ed2.Text := LbC2.Caption;
    Ed3.Text := LbC3.Caption;
    Ed4.Text := LbC4.Caption;
    Ed5.Text := LbC5.Caption;
  end;

  if (Lbl.Name = 'LbD1') or (Lbl.Name = 'LbD2') or (Lbl.Name = 'LbD3') or
     (Lbl.Name = 'LbD4') or (Lbl.Name = 'LbD5') then
  begin
    PnEquip.Left := LbD1.Left - 110;
    PnEquip.Top  := LbD1.Top + 100;

    Ed1.Text := LbD1.Caption;
    Ed2.Text := LbD2.Caption;
    Ed3.Text := LbD3.Caption;
    Ed4.Text := LbD4.Caption;
    Ed5.Text := LbD5.Caption;
    Ed5.Enabled := true;
  end;

  if (Lbl.Name = 'LbE1') or (Lbl.Name = 'LbE2') or (Lbl.Name = 'LbE3') or
     (Lbl.Name = 'LbE4') or (Lbl.Name = 'LbE5') then
  begin
    PnEquip.Left := LbE1.Left - 110;
    PnEquip.Top  := LbE1.Top - 235;

    Ed1.Text := LbE1.Caption;
    Ed2.Text := LbE2.Caption;
    Ed3.Text := LbE3.Caption;
    Ed4.Text := LbE4.Caption;
    Ed5.Text := LbE5.Caption;
    Ed5.Enabled := true;
  end;

  if (Lbl.Name = 'LbF1') or (Lbl.Name = 'LbF2') or (Lbl.Name = 'LbF3') or
     (Lbl.Name = 'LbF4') or (Lbl.Name = 'LbF5') then
  begin
    PnEquip.Left := LbF1.Left - 10;
    PnEquip.Top  := LbF1.Top - 235;

    Ed1.Text := LbF1.Caption;
    Ed2.Text := LbF2.Caption;
    Ed3.Text := LbF3.Caption;
    Ed4.Text := LbF4.Caption;
    Ed5.Text := LbF5.Caption;
    Ed5.Enabled := true;
  end;

  if (Lbl.Name = 'LbG1') or (Lbl.Name = 'LbG2') or (Lbl.Name = 'LbG3') or
     (Lbl.Name = 'LbG4') then
  begin
    PnEquip.Left := LbG1.Left - 10;
    PnEquip.Top  := LbG1.Top + 80;

    Ed1.Text := LbG1.Caption;
    Ed2.Text := LbG2.Caption;
    Ed3.Text := LbG3.Caption;
    Ed4.Text := LbG4.Caption;
    Ed5.Text := '';
    Ed5.Enabled := false;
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

procedure TSetF.EdB1DblClick(Sender: TObject);
var
  EdTag, EdLeft : integer;
begin
{  CurEdit := TEdit(sender);
  CurEdit.ReadOnly := False;
  CurEdit.SetFocus;

  CurGrp := -1;
  CurSeq := -1;
  if not ParseEditName(CurEdit, CurGrp, CurSeq) then Exit;

  EdTag := TEdit(Sender).Tag;
  EdLeft:= TEdit(Sender).left;  //1: 102, 163, 589, 909
                                //2: 210, 271, 697, 1017
                                //3: 648
  case EdLeft of
   102, 163, 589, 909 :
      begin
        sBtnOk.Left:= TEdit(sender).Left - 32;
        sBtnOk.Top := TEdit(sender).Top - 3;
        sBtnCc.Left:= sBtnOk.Left - 27;
        sBtnCc.Top := TEdit(sender).Top - 3;
      end;

   210, 271, 697, 1017:
      begin
        sBtnOk.Left:= TEdit(sender).Left + 120;
        sBtnOk.Top := TEdit(sender).Top - 3;
        sBtnCc.Left:= sBtnOk.Left + 27;
        sBtnCc.Top := TEdit(sender).Top - 3;
      end;

   648 :
      begin
        sBtnOk.Left:= TEdit(sender).Left + 165;
        sBtnOk.Top := TEdit(sender).Top - 3;
        sBtnCc.Left:= sBtnOk.Left + 27;
        sBtnCc.Top := TEdit(sender).Top - 3;
      end;
  end;

  sBtnOk.Visible := true;
  sBtnCc.Visible := true;
}
end;


end.
