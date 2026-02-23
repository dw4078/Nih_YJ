program NYJ_004;

uses
  Vcl.Forms,
  CommonTypes in 'CommonTypes.pas',
  MenuPanel_YJ in 'MenuPanel_YJ.pas',
  DtMdl in 'DtMdl.pas' {Dm: TDataModule},
  Yj_004u in 'Yj_004u.pas' {MainF},
  Th_ReadElec004 in 'Th_ReadElec004.pas',
  Th_ReadTemp004 in 'Th_ReadTemp004.pas',
  Th_WriteElec004 in 'Th_WriteElec004.pas',
  Th_WriteTemp004 in 'Th_WriteTemp004.pas',
  ElectricData in 'ElectricData.pas' {EDataF},
  TempData in 'TempData.pas' {TDataF},
  FileLogger in 'FileLogger.pas',
  Settings in 'Settings.pas' {SetF},
  Vcl.Themes,
  Vcl.Styles,
  Events in 'Events.pas' {EventF},
  Reports in 'Reports.pas' {RptF},
  ThreadManager in 'ThreadManager.pas',
  Th_ReadFlow004 in 'Th_ReadFlow004.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := '히트펌프 모니터링 시스템';
  Application.CreateForm(TDm, Dm);
  Application.CreateForm(TMainF, MainF);
  Application.Run;
end.
