program NYJ_0011;

uses
  Vcl.Forms,
  Th_Read001 in 'Th_Read001.pas',
  DtMdl in 'DtMdl.pas' {Dm: TDataModule},
  Yj_001u in 'Yj_001u.pas' {MainF},
  MenuPanel in 'MenuPanel.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'DJB_002';
  Application.CreateForm(TDm, Dm);
  Application.CreateForm(TMainF, MainF);
  Application.Run;
end.
