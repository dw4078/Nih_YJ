program NYJ_001;

uses
  Vcl.Forms,
  NYJ_001u in 'NYJ_001u.pas' {Form1},
  Th_Read001 in 'Th_Read001.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'DJB_002';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
