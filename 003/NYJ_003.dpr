program NYJ_003;

uses
  Vcl.Forms,
  CommonTypes in 'CommonTypes.pas',
  MenuPanel_YJ in 'MenuPanel_YJ.pas',
  DtMdl in 'DtMdl.pas' {Dm: TDataModule},
  Yj_003u in 'Yj_003u.pas' {MainF},
  Th_ReadElec003 in 'Th_ReadElec003.pas',
  Th_ReadTemp003 in 'Th_ReadTemp003.pas',
  Th_ReadFlow003 in 'Th_ReadFlow003.pas',
  Th_WriteElec003 in 'Th_WriteElec003.pas',
  Th_WriteTemp003 in 'Th_WriteTemp003.pas',
  ElectricData in 'ElectricData.pas' {EDataF},
  TempData in 'TempData.pas' {TDataF},
  FileLogger in 'FileLogger.pas',
  Settings in 'Settings.pas' {SetF},
  Vcl.Themes,
  Vcl.Styles;

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := '히트펌프 모니터링 시스템';
  Application.CreateForm(TDm, Dm);
  Application.CreateForm(TMainF, MainF);
  Application.Run;
end.
