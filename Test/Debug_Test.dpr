program Debug_Test;

uses
  Vcl.Forms,
  Debug_TestU in 'Debug_TestU.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
