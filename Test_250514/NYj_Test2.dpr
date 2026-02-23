program NYj_Test2;

uses
  Vcl.Forms,
  NYJ_test2u in 'NYJ_test2u.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
