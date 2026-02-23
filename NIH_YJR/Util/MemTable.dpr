program MemTable;

uses
  Vcl.Forms,
  uMtbl_Main in 'uMtbl_Main.pas' {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
