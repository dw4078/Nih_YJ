program NYJv_002;

uses
  Vcl.Forms,
  Vcl.Styles,
  Vcl.Themes,
  DtMdl in 'DtMdl.pas' {Dm: TDataModule},
  Yj_006u in 'Yj_006u.pas' {MainF},
  MenuPanel_YJ in 'MenuPanel_YJ.pas',
  CommonTypes in 'CommonTypes.pas',
  ElecData in 'ElecData.pas' {EDataF},
  TempData in 'TempData.pas' {TDataF},
  Events in 'Events.pas' {EventF},
  Reports in 'Reports.pas' {RptF},
  Settings in 'Settings.pas' {SetF};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := '히트펌프 모니터링 시스템';
  Application.CreateForm(TDm, Dm);
  Application.CreateForm(TMainF, MainF);
  Application.Run;
end.
