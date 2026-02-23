program SocketTest;

uses
  Vcl.Forms,
  socket_u11 in 'socket_u11.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
