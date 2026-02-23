program Soc_Test3;

uses
  Vcl.Forms,
  socket_u3 in 'socket_u3.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
