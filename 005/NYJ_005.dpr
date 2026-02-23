program NYJ_005;

uses
  Vcl.Forms,
  CommonTypes in 'CommonTypes.pas',
  MenuPanel_YJ in 'MenuPanel_YJ.pas',
  DtMdl in 'DtMdl.pas' {Dm: TDataModule},
  Yj_005u in 'Yj_005u.pas' {MainF},
  ElectricData in 'ElectricData.pas' {EDataF},
  TempData in 'TempData.pas' {TDataF},
  FileLogger in 'FileLogger.pas',
  Settings in 'Settings.pas' {SetF},
  Vcl.Themes,
  Vcl.Styles,
  Events in 'Events.pas' {EventF},
  Reports in 'Reports.pas' {RptF},
  Th_Manager in 'Th_Manager.pas',
  Th_ElecWorker in 'Th_ElecWorker.pas',
  CommonLog in 'CommonLog.pas',
  ModbusUtils in 'ModbusUtils.pas',
  Th_TempWorker in 'Th_TempWorker.pas',
  Th_EcPhWorker in 'Th_EcPhWorker.pas',
  Th_WriteElec in 'Th_WriteElec.pas',
  Th_WriteTemp in 'Th_WriteTemp.pas',
  Th_WriteFlow in 'Th_WriteFlow.pas',
  Th_RWriteElec in 'Th_RWriteElec.pas',
  Th_RWriteFlow in 'Th_RWriteFlow.pas',
  Th_RWriteTemp in 'Th_RWriteTemp.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := '히트펌프 모니터링 시스템';
  Application.CreateForm(TDm, Dm);
  Application.CreateForm(TMainF, MainF);
  Application.Run;
end.
