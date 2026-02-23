program NYJ_002;

uses
  Vcl.Forms,
  MenuPanel in 'MenuPanel.pas',
  CommonTypes in 'CommonTypes.pas',
  DtMdl in 'DtMdl.pas' {Dm: TDataModule},
  Yj_002u in 'Yj_002u.pas' {MainF},
  Th_ReadElec002 in 'Th_ReadElec002.pas',
  Th_ReadTemp002 in 'Th_ReadTemp002.pas',
  Th_WriteElec002 in 'Th_WriteElec002.pas',
  Th_WriteTemp002 in 'Th_WriteTemp002.pas' {$R *.res};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'YJ_002';
  Application.CreateForm(TDm, Dm);
  Application.CreateForm(TMainF, MainF);
  Application.Run;
end.
