program Soc_Test1;

uses
  Vcl.Forms,
  socket_u1 in 'socket_u1.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
