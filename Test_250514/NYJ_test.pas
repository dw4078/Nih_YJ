unit NYJ_test;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.Imaging.pngimage, Vcl.Buttons;

type
  TForm1 = class(TForm)
    Button1: TButton;
    Panel1: TPanel;
    Image3: TImage;
    Image2: TImage;
    Image1: TImage;
    Image4: TImage;
    Image5: TImage;
    BitBtn1: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure Image1Click(Sender: TObject);
    procedure Image2Click(Sender: TObject);
    procedure Image3Click(Sender: TObject);
    procedure Image4Click(Sender: TObject);
    procedure Image5Click(Sender: TObject);
  private
    ImageArray: array[1..5] of TImage;
    MenuLabel : array[1..20] of tLabel;
    { Private declarations }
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
  // 기존 Image 컨트롤을 배열에 할당
  ImageArray[1] := Image1;
  ImageArray[2] := Image2;
  ImageArray[3] := Image3;
  ImageArray[4] := Image4;
  ImageArray[5] := Image5;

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
  end;

  MenuLabel[1].Caption := '전체전력';
  MenuLabel[2].Caption := '히트펌프1';
  MenuLabel[3].Caption := '열풍기';

  MenuLabel[4].Caption := '온도센서11';
  MenuLabel[5].Caption := '온도센서12';
  MenuLabel[6].Caption := '온도센서21';
  MenuLabel[7].Caption := '온도센서22';
  MenuLabel[8].Caption := '온도센서31';
  MenuLabel[9].Caption := '온도센서32';
  MenuLabel[10].Caption:= '온도센서41';
  MenuLabel[11].Caption:= '온도센서42';
  MenuLabel[12].Caption:= '온도센서51';
  MenuLabel[13].Caption:= '온도센서52';

  MenuLabel[14].Caption := '유량계1';
  MenuLabel[15].Caption := '유량계2';
  MenuLabel[16].Caption := '유량계3';
  MenuLabel[17].Caption := '유량계4';
  MenuLabel[18].Caption := '유량계5';

  MenuLabel[19].Caption := '설 정';
  MenuLabel[20].Caption := '나가기';

end;

procedure TForm1.Image1Click(Sender: TObject);
var
  i: Integer;
begin
  for i := 1 to 20 do
    MenuLabel[i].Visible := False;

  Panel1.Width := 200;
  image1.Top := 80;

  for i := 1 to 3 do
  begin
    MenuLabel[i].Visible := true;
    MenuLabel[i].Top := image1.Top + 30 * (i - 1);
  end;

  image2.Top := MenuLabel[3].Top + 30;
  image3.Top := image2.Top + 40;
  image4.Top := image3.Top + 40;
  image5.Top := image4.Top + 40;
end;

procedure TForm1.Image2Click(Sender: TObject);
var
  i: Integer;
begin
  for i := 1 to 20 do
    MenuLabel[i].Visible := False;

  Panel1.Width := 200;
  image1.Top := 80;
  image2.Top := image1.Top + 40;

  for i := 4 to 13 do
  begin
    MenuLabel[i].Visible := true;
    MenuLabel[i].Top := image2.Top + 30 * (i - 4);
  end;

  image3.Top := MenuLabel[13].Top + 30;
  image4.Top := image3.Top + 40;
  image5.Top := image4.Top + 40;
end;

procedure TForm1.Image3Click(Sender: TObject);
var
  i: Integer;
begin
  for i := 1 to 20 do
    MenuLabel[i].Visible := False;

  Panel1.Width := 200;
  image1.Top := 80;
  image2.Top := image1.Top + 40;
  image3.Top := image2.Top + 40;

  for i := 14 to 18 do
  begin
    MenuLabel[i].Visible := true;
    MenuLabel[i].Top := image3.Top + 30 * (i - 14);
  end;

  image4.Top := MenuLabel[18].Top + 30;
  image5.Top := image4.Top + 40;
end;

procedure TForm1.Image4Click(Sender: TObject);
var
  i: Integer;
begin
  for i := 1 to 20 do
    MenuLabel[i].Visible := False;

  Panel1.Width := 200;
  MenuLabel[19].Visible := true;

  image1.Top := 80;
  image2.Top := image1.Top + 40;
  image3.Top := image2.Top + 40;
  image4.Top := image3.Top + 40;
  image5.Top := image4.Top + 40;

  MenuLabel[19].Top := image4.Top + 5;


end;

procedure TForm1.Image5Click(Sender: TObject);
var
  i: Integer;
begin
  for i := 1 to 20 do
    MenuLabel[i].Visible := False;

  Panel1.Width := 200;
  MenuLabel[20].Visible := true;

  image1.Top := 80;
  image2.Top := image1.Top + 40;
  image3.Top := image2.Top + 40;
  image4.Top := image3.Top + 40;
  image5.Top := image4.Top + 40;

  MenuLabel[20].Top := image5.Top + 5;

end;

end.
