unit Settings;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Imaging.pngimage, Vcl.ExtCtrls,
  Uni, UniProvider, MySQLUniProvider, MemDS, DBAccess, Vcl.StdCtrls, Vcl.Buttons;

type
  TSetF = class(TForm)
    ImgSet: TImage;
    EdB1: TEdit;
    EdB2: TEdit;
    EdB3: TEdit;
    EdB4: TEdit;
    EdB5: TEdit;
    EdD1: TEdit;
    EdD2: TEdit;
    EdD3: TEdit;
    EdD4: TEdit;
    EdD5: TEdit;
    EdE1: TEdit;
    EdE2: TEdit;
    EdE3: TEdit;
    EdE4: TEdit;
    EdE5: TEdit;
    EdC1: TEdit;
    EdC2: TEdit;
    EdC3: TEdit;
    EdC4: TEdit;
    EdC5: TEdit;
    EdG1: TEdit;
    EdG2: TEdit;
    EdG3: TEdit;
    EdG4: TEdit;
    EdF2: TEdit;
    EdF5: TEdit;
    EdF4: TEdit;
    EdF3: TEdit;
    EdF1: TEdit;
    BtnCls: TBitBtn;
    sBtnOk: TSpeedButton;
    sBtnCc: TSpeedButton;
    PnEquip: TPanel;
    BtnCh: TBitBtn;
    BtnCc3: TBitBtn;
    Ed1: TEdit;
    Ed2: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Panel2: TPanel;
    SpeedButton3: TSpeedButton;
    Ed3: TEdit;
    Ed4: TEdit;
    Ed5: TEdit;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    LbA1: TLabel;
    LbA2: TLabel;
    LbA3: TLabel;
    LbA4: TLabel;
    LbA5: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure EdB1DblClick(Sender: TObject);
    procedure sBtnOkClick(Sender: TObject);
    procedure sBtnCcClick(Sender: TObject);
    procedure BtnClsClick(Sender: TObject);
    procedure SpeedButton3Click(Sender: TObject);
    procedure LbA1DblClick(Sender: TObject);
    procedure Panel2MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure BtnChClick(Sender: TObject);
    procedure BtnCc3Click(Sender: TObject);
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
  DtMdl, Yj_003u;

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
       EdB1.Text := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E103' then
       EdC1.Text := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E104' then
       EdD1.Text := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E105' then
       EdE1.Text := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E106' then
       EdF1.Text := Qry1.FieldByName('cdnm').AsString
    else if Qry1.FieldByName('cdno').AsString = 'E107' then
       EdG1.Text := Qry1.FieldByName('cdnm').AsString;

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
             EdB2.Text := Qry1.FieldByName('IP_ADDR').AsString;
             EdB3.Text := TagNm;
             EdB3.Tag  := TagSq;
           end;
       5 : begin
             EdB4.Text := TagNm;
             EdB4.Tag  := TagSq;
           end;
       6 : begin
             EdB5.Text := TagNm;
             EdB5.Tag  := TagSq;
           end;
       7 : begin
             EdC2.Text := Qry1.FieldByName('IP_ADDR').AsString;
             EdC3.Text := TagNm;
             EdC3.Tag  := TagSq;
           end;
       8 : begin
             EdC4.Text := TagNm;
             EdC4.Tag  := TagSq;
           end;
       9 : begin
             EdC5.Text := TagNm;
             EdC5.Tag  := TagSq;
           end;
       10: begin
             EdD2.Text := Qry1.FieldByName('IP_ADDR').AsString;
             EdD3.Text := TagNm;
             EdD3.Tag  := TagSq;
           end;
       11: begin
             EdD4.Text := TagNm;
             EdD4.Tag  := TagSq;
           end;
       12: begin
             EdD5.Text := TagNm;
             EdD5.Tag  := TagSq;
           end;
       13: begin
             EdE2.Text := Qry1.FieldByName('IP_ADDR').AsString;
             EdE3.Text := TagNm;
             EdE3.Tag  := TagSq;
           end;
       14: begin
             EdE4.Text := TagNm;
             EdE4.Tag  := TagSq;
           end;
       15: begin
             EdE5.Text := TagNm;
             EdE5.Tag  := TagSq;
           end;
       16: begin
             EdF2.Text := Qry1.FieldByName('IP_ADDR').AsString;
             EdF3.Text := TagNm;
             EdF3.Tag  := TagSq;
           end;
       17: begin
             EdF4.Text := TagNm;
             EdF4.Tag  := TagSq;
           end;
       18: begin
             EdF5.Text := TagNm;
             EdF5.Tag  := TagSq;
           end;
       19: begin
             EdG2.Text := Qry1.FieldByName('IP_ADDR').AsString;
             EdG3.Text := 'EC';
             EdG3.Tag  := TagSq;
             EdG4.Text := 'PH';
             EdG4.Tag  := TagSq;
           end;
    end;

    Qry1.Next;

  end;


end;

procedure TSetF.LbA1DblClick(Sender: TObject);
begin
  PnEquip.Visible := true;
  Ed1.Text := LbA1.Caption;
  Ed2.Text := LbA2.Caption;
  Ed3.Text := LbA3.Caption;
  Ed4.Text := LbA4.Caption;
  Ed5.Text := LbA5.Caption;
end;

procedure TSetF.Panel2MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ReleaseCapture;
  SendMessage(PnEquip.Handle, WM_SYSCOMMAND, $F012, 0 );
end;

procedure TSetF.sBtnCcClick(Sender: TObject);
begin
  sBtnOk.Visible := false;
  sBtnCc.Visible := false;
end;

procedure TSetF.sBtnOkClick(Sender: TObject);
begin
  sBtnOk.Visible := false;
  sBtnCc.Visible := false;

  EdF1.Text := inttostr(CurGrp);
  EdF2.Text := inttostr(CurSeq);
end;

procedure TSetF.SpeedButton3Click(Sender: TObject);
begin
  PnEquip.Visible := False;
end;

procedure TSetF.EdB1DblClick(Sender: TObject);
var
  EdTag, EdLeft : integer;
begin
  CurEdit := TEdit(sender);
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

end;


end.
