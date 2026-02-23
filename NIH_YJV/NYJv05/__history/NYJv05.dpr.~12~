program NYJv05;

uses
  Vcl.Forms,
  Vcl.Styles,
  Vcl.Themes,
  DtMdl in 'DtMdl.pas' {Dm: TDataModule},
  YjMain in 'YjMain.pas' {MainF},
  MenuPanel_YJ in 'MenuPanel_YJ.pas',
  ModbusUtils in 'ModbusUtils.pas',
  CommonLog in 'CommonLog.pas',
  CommonTypes in 'CommonTypes.pas',
  FileLogger in 'FileLogger.pas',
  ElecData in 'ElecData.pas' {EDataF},
  Events in 'Events.pas' {EventF},
  Reports in 'Reports.pas' {RptF},
  Settings in 'Settings.pas' {SetF},
  TempDataUtils in 'TempDataUtils.pas',
  CopData in 'CopData.pas' {CopF},
  TempData in 'TempData.pas' {TDataF},
  uEnergyBars in 'uEnergyBars.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := '히트펌프 모니터링 시스템';
  Application.CreateForm(TDm, Dm);
  Application.CreateForm(TMainF, MainF);
  Application.Run;
end.
