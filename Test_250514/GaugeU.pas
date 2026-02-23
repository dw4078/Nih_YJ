unit GaugeU;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, SemiCircleGauge, Vcl.StdCtrls,
  Vcl.ComCtrls;

type
  TForm1 = class(TForm)
    TrackBar1: TTrackBar;
    Edit1: TEdit;
    Button1: TButton;
    procedure FormCreate(Sender: TObject);
    procedure TrackBar1Change(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    FGauge: TSemiCircleGauge;
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
begin
  // 동적으로 게이지 생성
  FGauge := TSemiCircleGauge.Create(Self);
  FGauge.Parent := Self;
  FGauge.Left := 50;
  FGauge.Top := 50;
  FGauge.Width := 200;
  FGauge.Height := 125;
  FGauge.MinValue := 0;
  FGauge.MaxValue := 100;
  FGauge.Value := 50.0;

  // 트랙바 설정
  TrackBar1.Left := 50;
  TrackBar1.Top := FGauge.Top + FGauge.Height + 20;
  TrackBar1.Width := 200;
  TrackBar1.Min := 0;
  TrackBar1.Max := 100;
  TrackBar1.Position := Round(FGauge.Value);

  // 에디트와 버튼 설정
  Edit1.Left := 50;
  Edit1.Top := TrackBar1.Top + TrackBar1.Height + 10;
  Edit1.Width := 100;
  Edit1.Text := FloatToStr(FGauge.Value);

  Button1.Left := Edit1.Left + Edit1.Width + 10;
  Button1.Top := Edit1.Top;
  Button1.Caption := 'Set Value';
end;

procedure TForm1.TrackBar1Change(Sender: TObject);
begin
  FGauge.Value := TrackBar1.Position;
  Edit1.Text := FloatToStr(FGauge.Value);
end;

procedure TForm1.Button1Click(Sender: TObject);
var
  NewValue: Single;
begin
  if TryStrToFloat(Edit1.Text, NewValue) then
  begin
    FGauge.Value := NewValue;
    TrackBar1.Position := Round(FGauge.Value);
  end;
end;

end.
