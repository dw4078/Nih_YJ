unit ElectricData;

interface

uses
  CommonTypes,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.WinXPanels,
  Vcl.Imaging.pngimage, Vcl.ExtCtrls, DBGridEhGrouping, ToolCtrlsEh,
  DBGridEhToolCtrls, DynVarsEh, Data.DB, DBAccess, Uni, MemDS, EhLibVCL,
  GridsEh, DBAxisGridsEh, DBGridEh, Vcl.ComCtrls, VclTee.TeeGDIPlus,
  VCLTee.TeEngine, VCLTee.Series, VCLTee.TeeProcs, VCLTee.Chart, VCLTee.DBChart,
  Math, System.Generics.Collections, System.Generics.Defaults;

type
  TCalcData = record
    AvgV : Single;
    AvgC : Single;
    TotP : Single;
    AccE : int64;
  end;

  TEDataF = class(TForm)
    Label1: TLabel;
    Panel1: TPanel;
    Panel2: TPanel;
    Label2: TLabel;
    LblSensor: TLabel;
    ImgArrL: TImage;
    ImgArrR: TImage;
    Panel3: TPanel;
    PgVol: TLabel;
    PgCur: TLabel;
    PgPwr: TLabel;
    PgEng: TLabel;
    CardPanel1: TCardPanel;
    Card0: TCard;
    Image0: TImage;
    LbVAvg0: TLabel;
    LbCAvg0: TLabel;
    LbPTot0: TLabel;
    LbENet0: TLabel;
    PgSum: TLabel;
    Lblbld: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Qry1: TUniQuery;
    Ds1: TUniDataSource;
    Card1: TCard;
    Card2: TCard;
    Card3: TCard;
    Card4: TCard;
    CdPnCur: TCardPanel;
    CdCur0: TCard;
    Image2: TImage;
    LbCa1: TLabel;
    LbCavg1: TLabel;
    LbCb1: TLabel;
    LbCc1: TLabel;
    CdCur1: TCard;
    CdCur2: TCard;
    CdCur3: TCard;
    CdCur4: TCard;
    CdCur5: TCard;
    CdCur6: TCard;
    CdCur7: TCard;
    CdPnVol: TCardPanel;
    CdVol1: TCard;
    CdVol2: TCard;
    CdVol3: TCard;
    CdVol4: TCard;
    CdVol5: TCard;
    CdVol0: TCard;
    LbVab1: TLabel;
    LbVavg1: TLabel;
    LbVbc1: TLabel;
    LbVca1: TLabel;
    Image1: TImage;
    CdPnPwr: TCardPanel;
    CdPwr0: TCard;
    Image3: TImage;
    LbPa1: TLabel;
    LbPtot1: TLabel;
    LbPb1: TLabel;
    LbPc1: TLabel;
    CdPwr1: TCard;
    CdPwr2: TCard;
    CdPwr3: TCard;
    CdPwr4: TCard;
    CdPnEng: TCardPanel;
    CdEng0: TCard;
    Image4: TImage;
    LbErec1: TLabel;
    LbEnet1: TLabel;
    LbEdel1: TLabel;
    LbEsum1: TLabel;
    CdEng1: TCard;
    CdEng2: TCard;
    PgGrp: TLabel;
    Card5: TCard;
    DBChart1: TDBChart;
    Series1: TLineSeries;
    QryGrp: TUniQuery;
    LbTime0: TLabel;
    procedure ImgArrLClick(Sender: TObject);
    procedure ImgArrRClick(Sender: TObject);
    procedure Qry1AfterOpen(DataSet: TDataSet);
    procedure PgSumClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    PnVol : Array[0..5] of TPanel;
    LbVol : Array[0..5] of TLabel;
    PnCur : Array[0..7] of TPanel;
    LbCur : Array[0..7] of TLabel;
    PnPwr : Array[0..4] of TPanel;
    LbPwr : Array[0..4] of TLabel;
    PnEng : Array[0..2] of TPanel;
    LbEng : Array[0..2] of TLabel;

    procedure MkCurMenu;
    procedure PnCurClick(Sender: TObject);
    procedure LbCurClick(Sender: TObject);

    procedure MkVolMenu;
    procedure PnVolClick(Sender: TObject);
    procedure LbVolClick(Sender: TObject);

    procedure MkPwrMenu;
    procedure PnPwrClick(Sender: TObject);
    procedure LbPwrClick(Sender: TObject);

    procedure MkEngMenu;
    procedure PnEngClick(Sender: TObject);
    procedure LbEngClick(Sender: TObject);

  public
    CSsData : TTPElec;
    { Public declarations }
  end;

var
  EDataF: TEDataF;
  CalcData : TCalcData;

implementation

{$R *.dfm}
uses DtMdl, Yj_005u;

procedure TEDataF.FormCreate(Sender: TObject);
var
  i : integer;
  MaxTime, MinTime : tdatetime;
begin
  if Qry1.Connection = nil then Qry1.Connection := Dm.Conn;
  if QryGrp.Connection = nil then QryGrp.Connection := Dm.Conn;

  with QryGrp do
  begin
    Close;
    SQL.Text := 'SELECT * FROM t0102001 ' +
                'ORDER BY Rec DESC ' +
                'LIMIT 1440 ';   // 2880 ';   // 4 * 24 * 30
    Open;
  end;

  DBChart1.Legend.Visible := False;
  QryGrp.First;
  MaxTime := QryGrp.FieldByName('Rec').AsDateTime;
  QryGrp.MoveBy(720 + 360);
  MinTime := QryGrp.FieldByName('Rec').AsDateTime;
  DBChart1.BottomAxis.SetMinMax(MinTime, MaxTime + 1);

  with Dm.QryG do
  begin
    Close;
    SQL.Text := 'SELECT MIN(V1n) AS MinV1n, MAX(V1n) AS MaxV1n ' +
                ' FROM ( ' +
                ' SELECT V1n ' +
                ' FROM t0102001 ' +
                ' ORDER BY Rec DESC ' +
                ' LIMIT 1440     ' +
                ' ) AS subquery ';
    Open;
  end;
  DBChart1.LeftAxis.SetMinMax(Dm.QryG.Fields[0].AsFloat - 3, Dm.QryG.Fields[1].AsFloat + 3);
//  DBChart1.LeftAxis.SetMinMax(365, 390);


  DBChart1.MarginTop := 10; // »ó´Ü ¿©¹é 50ÇÈ¼¿
  DBChart1.MarginBottom := 10; // ÇÏ´Ü ¿©¹é 50ÇÈ¼¿

  CardPanel1.ActiveCardIndex := 0;
  MkVolMenu;
  MkCurMenu;
  MkPwrMenu;
  MkEngMenu;

end;


procedure TEDataF.ImgArrLClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j > 0 then MainF.PanelClick(MenuCGrp[i][j - 1]);
end;

procedure TEDataF.ImgArrRClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j < (MenuPArr[i].SubMenuCnt - 1) then MainF.PanelClick(MenuCGrp[i][j + 1]);
end;

procedure TEDataF.PgSumClick(Sender: TObject);
begin
  CardPanel1.ActiveCardIndex := Tlabel(Sender).Tag;

//³ª´®½ºÄù¾îOTF
//#45208#45588#49828#53272#50612'OTF ExtraBold'
  PgSum.Font.Name:= '³ª´®½ºÄù¾îOTF';
  PgVol.Font.Name:= '³ª´®½ºÄù¾îOTF';
  PgCur.Font.Name:= '³ª´®½ºÄù¾îOTF';
  PgPwr.Font.Name:= '³ª´®½ºÄù¾îOTF';
  PgEng.Font.Name:= '³ª´®½ºÄù¾îOTF';
  PgGrp.Font.Name:= '³ª´®½ºÄù¾îOTF';
  PgSum.Font.Color := clBlack;
  PgVol.Font.Color := clBlack;
  PgCur.Font.Color := clBlack;
  PgPwr.Font.Color := clBlack;
  PgEng.Font.Color := clBlack;
  PgGrp.Font.Color := clBlack;


  case Tlabel(Sender).Tag of
   0 :
     begin
       PgSum.Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
       PgSum.Font.Color := $12B1FB;
     end;
   1 :
     begin
       PgVol.Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
       PgVol.Font.Color := $12B1FB;
     end;
   2 :
     begin
       PgCur.Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
       PgCur.Font.Color := $12B1FB;
     end;
   3 :
     begin
       PgPwr.Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
       PgPwr.Font.Color := $12B1FB;
     end;
   4 :
     begin
       PgEng.Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
       PgEng.Font.Color := $12B1FB;
     end;
   5 :
     begin
       PgGrp.Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
       PgGrp.Font.Color := $12B1FB;
     end;
  end;

end;

procedure TEDataF.Qry1AfterOpen(DataSet: TDataSet);
var
  MaxTime, MinTime : tDateTime;
begin
  Label9.Caption := CSsData.TblName;

  try
    // TTPInp ÀÔ·Â µ¥ÀÌÅÍ ¸ÅÇÎ
//    CSsData.TblName := TableName;
    CSsData.Rec := Qry1.FieldByName('Rec').AsDateTime;
    CSsData.V1n := Qry1.FieldByName('V1n').AsFloat;
    CSsData.V2n := Qry1.FieldByName('V2n').AsFloat;
    CSsData.V3n := Qry1.FieldByName('V3n').AsFloat;
    CSsData.I1  := Qry1.FieldByName('I1').AsFloat;
    CSsData.I2  := Qry1.FieldByName('I2').AsFloat;
    CSsData.I3  := Qry1.FieldByName('I3').AsFloat;
    CSsData.Act1  := Qry1.FieldByName('Act1').AsFloat;
    CSsData.Act2  := Qry1.FieldByName('Act2').AsFloat;
    CSsData.Act3  := Qry1.FieldByName('Act3').AsFloat;

    EDataF.Label8.Caption := DateTimeToStr(CSsData.Rec);

    // TTPCal °è»ê µ¥ÀÌÅÍ ¸ÅÇÎ
    CSsData.Rec1  := Qry1.FieldByName('Rec1').AsFloat;
    CSsData.Rec2  := Qry1.FieldByName('Rec2').AsFloat;
    CSsData.Rec3  := Qry1.FieldByName('Rec3').AsFloat;
    CSsData.TotRec:= Qry1.FieldByName('TotRec').AsFloat;
    CSsData.App1  := Qry1.FieldByName('App1').AsFloat;
    CSsData.App2  := Qry1.FieldByName('App2').AsFloat;
    CSsData.App3  := Qry1.FieldByName('App3').AsFloat;
    CSsData.TotApp:= Qry1.FieldByName('TotApp').AsFloat;
    CSsData.Pf1 := Qry1.FieldByName('Pf1').AsFloat;
    CSsData.Pf2 := Qry1.FieldByName('Pf2').AsFloat;
    CSsData.Pf3 := Qry1.FieldByName('Pf3').AsFloat;
    CSsData.TotPF := Qry1.FieldByName('TotPF').AsFloat;
    CSsData.Ang1 := Qry1.FieldByName('Ang1').AsFloat;
    CSsData.Ang2 := Qry1.FieldByName('Ang2').AsFloat;
    CSsData.Ang3 := Qry1.FieldByName('Ang3').AsFloat;
    CSsData.TotAng := Qry1.FieldByName('TotAng').AsFloat;
    CSsData.V12 := Qry1.FieldByName('V12').AsFloat;
    CSsData.V23 := Qry1.FieldByName('V23').AsFloat;
    CSsData.V31 := Qry1.FieldByName('V31').AsFloat;
    CSsData.TotAct := Qry1.FieldByName('TotAct').AsFloat;
    CSsData.SumI := Qry1.FieldByName('SumI').AsFloat;
    CSsData.AvgVLN:= Qry1.FieldByName('AvgVLN').AsFloat;
    CSsData.AvgVLL:= Qry1.FieldByName('AvgVLL').AsFloat;
    CSsData.AvgI  := Qry1.FieldByName('AvgI').AsFloat;
    CSsData.INeut := Qry1.FieldByName('INeut').AsFloat;

    // TTPEtc Ãß°¡ µ¥ÀÌÅÍ ¸ÅÇÎ
    CSsData.Freq  := Qry1.FieldByName('Freq').AsFloat;
    CSsData.TotRec  := Qry1.FieldByName('TotRec').AsFloat;
    CSsData.TotApp  := Qry1.FieldByName('TotApp').AsFloat;
    CSsData.ThdV1 := Qry1.FieldByName('ThdV1').AsFloat;
    CSsData.ThdV2 := Qry1.FieldByName('ThdV2').AsFloat;
    CSsData.ThdV3 := Qry1.FieldByName('ThdV3').AsFloat;
    CSsData.ThdI1 := Qry1.FieldByName('ThdI1').AsFloat;
    CSsData.ThdI2 := Qry1.FieldByName('ThdI2').AsFloat;
    CSsData.ThdI3 := Qry1.FieldByName('ThdI3').AsFloat;
    CSsData.ThdVAvg := Qry1.FieldByName('ThdVAvg').AsFloat;
    CSsData.ThdIAvg := Qry1.FieldByName('ThdIAvg').AsFloat;
    CSsData.TotActEng  := Qry1.FieldByName('TotActEng').AsFloat;
    CSsData.TotRecEng:= Qry1.FieldByName('TotRecEng').AsFloat;
    CSsData.TotAppEng  := Qry1.FieldByName('TotAppEng').AsFloat;

    EDataF.Label8.Caption := FloattoStr(CSsData.V3n);

    CalcData.AvgV := (CSsData.V1n + CSsData.V2n + CSsData.V3n) /3;
    CalcData.AvgC := (CSsData.I1 + CSsData.I2 + CSsData.I3) /3;
    CalcData.TotP := CSsData.Act1 + CSsData.Act2 + CSsData.Act3;

  except
    on E: Exception do
    begin
      // ¿¡·¯ ·Î±× (CommonTypesÀÇ TLogEvent »ç¿ë)
//      LogEvent.EventType := etError;
//      LogEvent.Message := 'CalcThread Error: ' + E.Message;
//      LogEvent.Timestamp := Now;
      // DtMdl ¶Ç´Â ´Ù¸¥ À¯´Ö¿¡¼­ ·Î±× Ã³¸® È£Ãâ
    end;
  end;

  LbVAvg0.Caption := Format('%.1f',[CalcData.AvgV]);
  LbCAvg0.Caption := Format('%.3f',[CalcData.AvgC]);
  LbPTot0.Caption := Format('%.3f',[CalcData.TotP]);
  LbTime0.Caption := FormatDateTime('HH:mm:ss', CSsData.Rec);

  LbVab1.Caption  := Format('%.1f',[CSsData.V12]);
  LbVbc1.Caption  := Format('%.1f',[CSsData.V23]);
  LbVca1.Caption  := Format('%.1f',[CSsData.V31]);
  LbVAvg1.Caption := Format('%.1f',[CalcData.AvgV]);

  LbCa1.Caption   := Format('%.3f',[CSsData.I1]);
  LbCb1.Caption   := Format('%.3f',[CSsData.I2]);
  LbCc1.Caption   := Format('%.3f',[CSsData.I3]);
  LbCAvg1.Caption := Format('%.3f',[CalcData.AvgC]);

  LbPa1.Caption   := Format('%.3f',[CSsData.Act1]);
  LbPb1.Caption   := Format('%.3f',[CSsData.Act2]);
  LbPc1.Caption   := Format('%.3f',[CSsData.Act3]);
  LbPTot1.Caption := Format('%.3f',[CalcData.TotP]);

//  LbErec1.Caption := Format('%.3f',[CSsData.I1]);
//  LbEdel1.Caption := Format('%.3f',[CSsData.I2]);
//  LbEsum1.Caption := Format('%.3f',[CSsData.I3]);
//  LbENet1.Caption := Format('%.3f',[CalcData.AvgC]);

  with QryGrp do
  begin
    Close;
    SQL.Text := 'SELECT * FROM ' + CSsData.TblName + ' ' +
                'ORDER BY Rec DESC ' +
                'LIMIT 1440 ';   // 2880 ';   // 4 * 24 * 30
    Open;
  end;

  MaxTime := QryGrp.FieldByName('rec').AsDateTime;
  QryGrp.MoveBy(720 + 360);
  MinTime := QryGrp.FieldByName('rec').AsDateTime;
  DBChart1.BottomAxis.SetMinMax(MinTime, MaxTime + 1);

  with Dm.QryG do
  begin
    Close;
    SQL.Text := 'SELECT MIN(V1n) AS MinV1n, MAX(V1n) AS MaxV1n ' +
                ' FROM ( ' +
                ' SELECT V1n FROM ' + CSsData.TblName + ' ' +
                ' ORDER BY Rec DESC ' +
                ' LIMIT 1440     ' +
                ' ) AS subquery ';
    Open;
  end;
  DBChart1.LeftAxis.SetMinMax(Dm.QryG.Fields[0].AsFloat - 3, Dm.QryG.Fields[1].AsFloat + 3);

end;


procedure TEDataF.MkVolMenu;
var
  i : integer;
begin
  for i := Low(PnVol) to High(PnVol) do
  begin
    PnVol[i] := TPanel.Create(Self);
    LbVol[i] := TLabel.Create(Self);

    PnVol[i].Parent := Card1;
    PnVol[i].Left := 75;
    PnVol[i].Top  := 45 + i * 45;
    PnVol[i].Height := 42;
    PnVol[i].Width := 235;
    PnVol[i].ParentBackground := False;
    PnVol[i].Tag := i;
    PnVol[i].OnClick := PnVolClick;

    LbVol[i].Parent := PnVol[i];
    LbVol[i].Left:= 15;
    LbVol[i].Top := 10;
    LbVol[i].Font.Name := '³ª´®½ºÄù¾îOTF';
    LbVol[i].Font.Size := 16;
    LbVol[i].Font.Style := [fsbold];
    LbVol[i].Tag := i;
    LbVol[i].OnClick := LbVolClick;
  end;

  LbVol[0].Caption := 'Line to Line';
  LbVol[1].Caption := 'Line to Neutral';
  LbVol[2].Caption := 'LN Fund.';
  LbVol[3].Caption := 'LN THD %';
  LbVol[4].Caption := 'Frequency';
  LbVol[5].Caption := 'Residual';

  PnVol[0].Color := $00FCF2EB;
  CdPnVol.ActiveCardIndex := 0;
end;

procedure TEDataF.PnVolClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TPanel(Sender).Tag;  // Å¬¸¯ÇÑ ÆÐ³ÎÀÇ ÀÎµ¦½º
  CdPnVol.ActiveCardIndex := idx;

  for i := Low(PnVol) to High(PnVol) do
  begin
    PnVol[i].Color := clBtnFace;
    LbVol[i].Font.Name := '³ª´®½ºÄù¾îOTF';
  end;

  PnVol[idx].Color := $00FCF2EB;
  LbVol[idx].Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
end;

procedure TEDataF.LbVolClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TLabel(Sender).Tag;  // Å¬¸¯ÇÑ ÆÐ³ÎÀÇ ÀÎµ¦½º
  CdPnVol.ActiveCardIndex := idx;

  for i := Low(LbVol) to High(LbVol) do
  begin
    PnVol[i].Color := clBtnFace;
    LbVol[i].Font.Name := '³ª´®½ºÄù¾îOTF';
  end;

  PnVol[idx].Color := $00FCF2EB;
  LbVol[idx].Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
end;

procedure TEDataF.MkCurMenu;
var
  i : integer;
begin
  for i := Low(PnCur) to High(PnCur) do
  begin
    PnCur[i] := TPanel.Create(Self);
    LbCur[i] := TLabel.Create(Self);

    PnCur[i].Parent := Card2;
    PnCur[i].Left := 75;
    PnCur[i].Top  := 45 + i * 45;
    PnCur[i].Height := 42;
    PnCur[i].Width := 235;
    PnCur[i].ParentBackground := False;
    PnCur[i].Tag := i;
    PnCur[i].OnClick := PnCurClick;

    LbCur[i].Parent := PnCur[i];
    LbCur[i].Left:= 15;
    LbCur[i].Top := 10;
    LbCur[i].Font.Name := '³ª´®½ºÄù¾îOTF';
    LbCur[i].Font.Size := 16;
    LbCur[i].Font.Style := [fsbold];
    LbCur[i].Tag := i;
    LbCur[i].OnClick := LbCurClick;
  end;

  LbCur[0].Caption := 'RMS';
  LbCur[1].Caption := 'Fundamental';
  LbCur[2].Caption := 'Demand';
  LbCur[3].Caption := 'THD %';
  LbCur[4].Caption := 'TDD %';
  LbCur[5].Caption := 'Creat Factor';
  LbCur[6].Caption := 'K-Factor';
  LbCur[7].Caption := 'Leakage';

  PnCur[0].Color := $00FCF2EB;
  CdPnCur.ActiveCardIndex := 0;
end;

procedure TEDataF.PnCurClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TPanel(Sender).Tag;  // Å¬¸¯ÇÑ ÆÐ³ÎÀÇ ÀÎµ¦½º
  CdPnCur.ActiveCardIndex := idx;

  for i := Low(PnCur) to High(PnCur) do
  begin
    PnCur[i].Color := clBtnFace;
    LbCur[i].Font.Name := '³ª´®½ºÄù¾îOTF';
  end;

  PnCur[idx].Color := $00FCF2EB;
  LbCur[idx].Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
end;

procedure TEDataF.LbCurClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TLabel(Sender).Tag;  // Å¬¸¯ÇÑ ÆÐ³ÎÀÇ ÀÎµ¦½º
  CdPnCur.ActiveCardIndex := idx;

  for i := Low(LbCur) to High(LbCur) do
  begin
    PnCur[i].Color := clBtnFace;
    LbCur[i].Font.Name := '³ª´®½ºÄù¾îOTF';
  end;

  PnCur[idx].Color := $00FCF2EB;
  LbCur[idx].Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
end;


procedure TEDataF.MkPwrMenu;
var
  i : integer;
begin
  for i := Low(PnPwr) to High(PnPwr) do
  begin
    PnPwr[i] := TPanel.Create(Self);
    LbPwr[i] := TLabel.Create(Self);

    PnPwr[i].Parent := Card3;
    PnPwr[i].Left := 75;
    PnPwr[i].Top  := 45 + i * 45;
    PnPwr[i].Height := 42;
    PnPwr[i].Width := 235;
    PnPwr[i].ParentBackground := False;
    PnPwr[i].Tag := i;
    PnPwr[i].OnClick := PnPwrClick;

    LbPwr[i].Parent := PnPwr[i];
    LbPwr[i].Left:= 15;
    LbPwr[i].Top := 10;
    LbPwr[i].Font.Name := '³ª´®½ºÄù¾îOTF';
    LbPwr[i].Font.Size := 16;
    LbPwr[i].Font.Style := [fsbold];
    LbPwr[i].Tag := i;
    LbPwr[i].OnClick := LbPwrClick;
  end;

  LbPwr[0].Caption := 'Active(P)';
  LbPwr[1].Caption := 'Reactive(Q)';
  LbPwr[2].Caption := 'Apparent(S)';
  LbPwr[3].Caption := 'PF';
  LbPwr[4].Caption := 'Demand';

  PnPwr[0].Color := $00FCF2EB;
  CdPnPwr.ActiveCardIndex := 0;
end;

procedure TEDataF.PnPwrClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TPanel(Sender).Tag;  // Å¬¸¯ÇÑ ÆÐ³ÎÀÇ ÀÎµ¦½º
  CdPnPwr.ActiveCardIndex := idx;

  for i := Low(PnPwr) to High(PnPwr) do
  begin
    PnPwr[i].Color := clBtnFace;
    LbPwr[i].Font.Name := '³ª´®½ºÄù¾îOTF';
  end;

  PnPwr[idx].Color := $00FCF2EB;
  LbPwr[idx].Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
end;

procedure TEDataF.LbPwrClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TLabel(Sender).Tag;  // Å¬¸¯ÇÑ ÆÐ³ÎÀÇ ÀÎµ¦½º
  CdPnPwr.ActiveCardIndex := idx;

  for i := Low(LbPwr) to High(LbPwr) do
  begin
    PnPwr[i].Color := clBtnFace;
    LbPwr[i].Font.Name := '³ª´®½ºÄù¾îOTF';
  end;

  PnPwr[idx].Color := $00FCF2EB;
  LbPwr[idx].Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
end;


procedure TEDataF.MkEngMenu;
var
  i : integer;
begin
  for i := Low(PnEng) to High(PnEng) do
  begin
    PnEng[i] := TPanel.Create(Self);
    LbEng[i] := TLabel.Create(Self);

    PnEng[i].Parent := Card4;
    PnEng[i].Left := 75;
    PnEng[i].Top  := 45 + i * 45;
    PnEng[i].Height := 42;
    PnEng[i].Width := 235;
    PnEng[i].ParentBackground := False;
    PnEng[i].Tag := i;
    PnEng[i].OnClick := PnEngClick;

    LbEng[i].Parent := PnEng[i];
    LbEng[i].Left:= 15;
    LbEng[i].Top := 10;
    LbEng[i].Font.Name := '³ª´®½ºÄù¾îOTF';
    LbEng[i].Font.Size := 16;
    LbEng[i].Font.Style := [fsbold];
    LbEng[i].Tag := i;
    LbEng[i].OnClick := LbEngClick;
  end;

  LbEng[0].Caption := 'Energy(P)';
  LbEng[1].Caption := 'Energy(Q)';
  LbEng[2].Caption := 'Energy(S)';

  PnEng[0].Color := $00FCF2EB;
  CdPnEng.ActiveCardIndex := 0;
end;

procedure TEDataF.PnEngClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TPanel(Sender).Tag;  // Å¬¸¯ÇÑ ÆÐ³ÎÀÇ ÀÎµ¦½º
  CdPnEng.ActiveCardIndex := idx;

  for i := Low(PnEng) to High(PnEng) do
  begin
    PnEng[i].Color := clBtnFace;
    LbEng[i].Font.Name := '³ª´®½ºÄù¾îOTF';
  end;

  PnEng[idx].Color := $00FCF2EB;
  LbEng[idx].Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
end;

procedure TEDataF.LbEngClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TLabel(Sender).Tag;  // Å¬¸¯ÇÑ ÆÐ³ÎÀÇ ÀÎµ¦½º
  CdPnEng.ActiveCardIndex := idx;

  for i := Low(LbEng) to High(LbEng) do
  begin
    PnEng[i].Color := clBtnFace;
    LbEng[i].Font.Name := '³ª´®½ºÄù¾îOTF';
  end;

  PnEng[idx].Color := $00FCF2EB;
  LbEng[idx].Font.Name := '³ª´®½ºÄù¾îOTF ExtraBold';
end;


end.


