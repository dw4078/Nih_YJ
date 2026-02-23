program Gauge1;

uses
  Vcl.Forms,
  GaugeU in 'GaugeU.pas' {Form1},
  SemiCircleGauge in 'SemiCircleGauge.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
