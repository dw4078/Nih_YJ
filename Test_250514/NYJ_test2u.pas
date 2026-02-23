unit NYJ_test2u;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.Imaging.pngimage, Vcl.Buttons, QuickRpt;

type
  TForm1 = class(TForm)
    Image1: TImage;
    Image2: TImage;
    Image3: TImage;
    Image4: TImage;
    Image5: TImage;
    imgMenu: TImage;
    lblTitle: TLabel;
    Panel1: TPanel;
    PnGrid: TPanel;
    PnLog: TPanel;
    pnlToolbar: TPanel;
    Lbl1: TLabel;
    Lbl2: TLabel;
    Lbl3: TLabel;
    Lbl4: TLabel;
    Lbl5: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure Image1Click(Sender: TObject);
    procedure Image2Click(Sender: TObject);
    procedure Image3Click(Sender: TObject);
    procedure Image4Click(Sender: TObject);
    procedure Image5Click(Sender: TObject);
    procedure imgMenuClick(Sender: TObject);
  private
    ImgArray: array[1..5] of TImage;
    ImgLabel: array[1..5] of TLabel;
    ImageArray: array[1..5] of TImage;
    MenuLabel : array[1..20] of tLabel;
    fullExpand : boolean;
    { Private declarations }
    procedure ClearMenu;
    procedure PnLogAlign;
    procedure LmenuExpand;
    procedure MenuLabelClick(Sender: TObject);
    procedure locateImgLabel;
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  fullExpand := False;

  // 기존 Image 컨트롤을 배열에 할당
  ImgArray[1] := Image1;
  ImgArray[2] := Image2;
  ImgArray[3] := Image3;
  ImgArray[4] := Image4;
  ImgArray[5] := Image5;

  ImgLabel[1] := Lbl1;
  ImgLabel[2] := Lbl2;
  ImgLabel[3] := Lbl3;
  ImgLabel[4] := Lbl4;
  ImgLabel[5] := Lbl5;


  for i := 1 to 20 do
  begin
    MenuLabel[i] := TLabel.Create(Panel1);  // Panel1이 소유자
    MenuLabel[i].Parent := Panel1;          // 패널에 부착
    MenuLabel[i].Font.Height := -19;
    MenuLabel[i].Font.Name := '나눔스퀘어 네오 OTF';
//    MenuLabel[i].Caption := 'Label ' + IntToStr(i);
    MenuLabel[i].Left := 55;
    MenuLabel[i].Top := 20 + 30 * i;
    MenuLabel[i].Visible := False;

    MenuLabel[i].OnClick := MenuLabelClick;
  end;

  MenuLabel[1].Caption := '전체전력';
  MenuLabel[2].Caption := '히트펌프 1';
  MenuLabel[3].Caption := '열풍기';

  MenuLabel[4].Caption := '온도센서 11';
  MenuLabel[5].Caption := '온도센서 12';
  MenuLabel[6].Caption := '온도센서 21';
  MenuLabel[7].Caption := '온도센서 22';
  MenuLabel[8].Caption := '온도센서 31';
  MenuLabel[9].Caption := '온도센서 32';
  MenuLabel[10].Caption:= '온도센서 41';
  MenuLabel[11].Caption:= '온도센서 42';
  MenuLabel[12].Caption:= '온도센서 51';
  MenuLabel[13].Caption:= '온도센서 52';

  MenuLabel[14].Caption := '유량계 1';
  MenuLabel[15].Caption := '유량계 2';
  MenuLabel[16].Caption := '유량계 3';
  MenuLabel[17].Caption := '유량계 4';
  MenuLabel[18].Caption := '유량계 5';

  MenuLabel[19].Caption := '설 정';
  MenuLabel[20].Caption := '나가기';
end;

procedure TForm1.Image1Click(Sender: TObject);
var
  i: Integer;
begin
  if (Panel1.Width = 200) and
     (MenuLabel[1].Visible = true) and
     (not fullExpand) then
  begin
    PnLog.Align := alClient;
    Panel1.Width := 55;
    ClearMenu;
    Exit;
  end;

  PnLogAlign;

  ClearMenu;
  Panel1.Width := 200;

  for i := 1 to 3 do
  begin
    MenuLabel[i].Visible := true;
    MenuLabel[i].Top := image1.Top + 30 * (i - 1);
  end;

  image2.Top := MenuLabel[3].Top + 30;
  image3.Top := image2.Top + 55;
  image4.Top := image3.Top + 55;
  image5.Top := image4.Top + 55;
  locateImgLabel;

  fullExpand := false;
end;

procedure TForm1.Image2Click(Sender: TObject);
var
  i: Integer;
begin
  if (Panel1.Width = 200) and
     (MenuLabel[4].Visible = true) and
     (not fullExpand) then
  begin
    PnLog.Align := alClient;
    Panel1.Width := 55;
    ClearMenu;
    Exit;
  end;

  PnLogAlign;

  ClearMenu;
  Panel1.Width := 200;

  image2.Top := image1.Top + 55;

  for i := 4 to 13 do
  begin
    MenuLabel[i].Visible := true;
    MenuLabel[i].Top := image2.Top + 30 * (i - 4);
  end;

  image3.Top := MenuLabel[13].Top + 30;
  image4.Top := image3.Top + 55;
  image5.Top := image4.Top + 55;
  locateImgLabel;

  fullExpand := False;
end;

procedure TForm1.Image3Click(Sender: TObject);
var
  i: Integer;
begin
  if (Panel1.Width = 200) and
     (MenuLabel[14].Visible = true) and
     (not fullExpand) then
  begin
    PnLog.Align := alClient;
    Panel1.Width := 55;
    ClearMenu;
    Exit;
  end;

  PnLogAlign;

  ClearMenu;
  Panel1.Width := 200;

  for i := 14 to 18 do
  begin
    MenuLabel[i].Visible := true;
    MenuLabel[i].Top := image3.Top + 30 * (i - 14);
  end;

  image4.Top := MenuLabel[18].Top + 30;
  image5.Top := image4.Top + 55;
  locateImgLabel;

  fullExpand := False;
end;

procedure TForm1.Image4Click(Sender: TObject);
begin
  if (Panel1.Width = 200) and
     (MenuLabel[19].Visible = true) and
     (not fullExpand) then
  begin
    PnLog.Align := alClient;
    Panel1.Width := 55;
    ClearMenu;
    Exit;
  end;

  PnLogAlign;

  ClearMenu;
  Panel1.Width := 200;


  MenuLabel[19].Visible := true;
  MenuLabel[19].Top := image4.Top + 3;
  locateImgLabel;

  fullExpand := False;
end;

procedure TForm1.Image5Click(Sender: TObject);
begin
  Close;
end;

procedure TForm1.ClearMenu;
var
  i: Integer;
begin
  for i := 1 to 20 do
    MenuLabel[i].Visible := False;

  for i := 1 to 5 do
  begin
    ImgArray[i].Top := 15 + 75 * ( i -1);
    ImgLabel[i].Top := ImgArray[i].Top + 35;
  end;

end;

procedure TForm1.locateImgLabel;
var
  i: Integer;
begin
  for i := 1 to 5 do
    ImgLabel[i].Top := ImgArray[i].Top + 35;

end;


procedure TForm1.imgMenuClick(Sender: TObject);
begin
  if fullExpand then
  begin
    PnLog.Align := alClient;
    Panel1.Width := 55;
    ClearMenu;
    fullExpand := False;
  end
  else begin
    PnLogAlign;
    LmenuExpand;
    fullExpand := True;
  end;
end;


procedure TForm1.PnLogAlign;
begin
  PnLog.Left := PnLog.Left;
  PnLog.Width := PnLog.Width;
  PnLog.Height:= Form1.Height - pnlToolbar.Height;
  Panel1.BringToFront;
  PnLog.Align := alNone;
end;


procedure TForm1.LmenuExpand;
var
  i: Integer;
begin
  Panel1.Width := 200;
  ImgArray[1].Top := 15;

  for i := 1 to 3 do
  begin
    MenuLabel[i].Visible := true;
    MenuLabel[i].Top := image1.Top + 30 * (i - 1);
  end;

  image2.Top := MenuLabel[3].Top + 45;
  for i := 4 to 13 do
  begin
    MenuLabel[i].Visible := true;
    MenuLabel[i].Top := image2.Top + 30 * (i - 4);
  end;

  image3.Top := MenuLabel[13].Top + 45;
  for i := 14 to 18 do
  begin
    MenuLabel[i].Visible := true;
    MenuLabel[i].Top := image3.Top + 30 * (i - 14);
  end;

  image4.Top := MenuLabel[18].Top + 45;
  MenuLabel[19].Visible := true;
  MenuLabel[19].Top := image4.Top + 3;

  image5.Top := MenuLabel[19].Top + 45;
  MenuLabel[20].Visible := true;
  MenuLabel[20].Top := image5.Top + 3;

  locateImgLabel;
end;


procedure TForm1.MenuLabelClick(Sender: TObject);
var
  LabelIndex: Integer;
begin
  for LabelIndex := 1 to 20 do
  begin
    if Sender = MenuLabel[LabelIndex] then
    begin
      if LabelIndex = 20 then
      begin
        Close;
      end;
      Exit;
    end;
  end;
end;


end.
