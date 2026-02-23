program Soc_Test2;

uses
  Vcl.Forms,
  socket_u2 in 'socket_u2.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
