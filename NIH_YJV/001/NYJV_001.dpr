program NYJV_001;

uses
  Vcl.Forms,
  Vcl.Styles,
  Vcl.Themes,
  DtMdl in 'DtMdl.pas' {Dm: TDataModule},
  Yj_006u in 'Yj_006u.pas' {MainF},
  MenuPanel_YJ in 'MenuPanel_YJ.pas',
  ModbusUtils in 'ModbusUtils.pas',
  CommonLog in 'CommonLog.pas',
  CommonTypes in 'CommonTypes.pas',
  FileLogger in 'FileLogger.pas',
  ElectricData in 'ElectricData.pas' {EDataF},
  TempData in 'TempData.pas' {TDataF},
  Events in 'Events.pas' {EventF},
  Reports in 'Reports.pas' {RptF},
  Settings in 'Settings.pas' {SetF},
  Th_WorkEcPh in 'Th_WorkEcPh.pas',
  Th_WorkElec in 'Th_WorkElec.pas',
  Th_Manager in 'Th_Manager.pas',
  Th_RWriteElec in 'Th_RWriteElec.pas',
  Th_RWriteFlow in 'Th_RWriteFlow.pas',
  Th_RWriteTemp in 'Th_RWriteTemp.pas',
  Th_WorkTemp in 'Th_WorkTemp.pas',
  Th_WriteElec in 'Th_WriteElec.pas',
  Th_WriteFlow in 'Th_WriteFlow.pas',
  Th_WriteTemp in 'Th_WriteTemp.pas' {$R *.res};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := '히트펌프 모니터링 시스템';
  Application.CreateForm(TDm, Dm);
  Application.CreateForm(TMainF, MainF);
  Application.CreateForm(TSetF, SetF);
  Application.Run;
end.
