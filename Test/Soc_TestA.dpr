program Soc_TestA;

uses
  Vcl.Forms,
  socket_All in 'socket_All.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
