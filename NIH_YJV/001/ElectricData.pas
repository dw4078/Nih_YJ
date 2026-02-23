unit ElectricData;

interface

uses
  CommonTypes, //MenuPanel_YJ,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.WinXPanels,
  Vcl.Imaging.pngimage, Vcl.ExtCtrls, DBGridEhGrouping, ToolCtrlsEh,
  DBGridEhToolCtrls, DynVarsEh, Data.DB, DBAccess, Uni, MemDS, EhLibVCL,
  GridsEh, DBAxisGridsEh, DBGridEh, Vcl.ComCtrls, VclTee.TeeGDIPlus,
  VCLTee.TeEngine, VCLTee.Series, VCLTee.TeeProcs, VCLTee.Chart, VCLTee.DBChart,
  Math, System.Generics.Collections, System.Generics.Defaults, Vcl.DBCtrls,
  Vcl.Buttons, IOUtils, System.DateUtils;

type
  TCalcData = record
    AvgV : Single;
    AvgC : Single;
    TotP : Single;
    AccE : int64;
  end;

  TEDataF = class(TForm)
    Card0: TCard;
    Card1: TCard;
    Card2: TCard;
    Card3: TCard;
    Card4: TCard;
    Card5: TCard;
    CardPanel1: TCardPanel;
    CdCur0: TCard;
    CdCur2: TCard;
    CdCur1: TCard;
    CdEng0: TCard;
    CdPnCur: TCardPanel;
    CdPnEng: TCardPanel;
    CdPnPwr: TCardPanel;
    CdPnVol: TCardPanel;
    CdPwr0: TCard;
    CdPwr1: TCard;
    CdPwr2: TCard;
    CdPwr3: TCard;
    CdVol0: TCard;
    CdVol1: TCard;
    CdVol2: TCard;
    DBChart1: TDBChart;
    Image0: TImage;
    Image1: TImage;
    Image2: TImage;
    Image3: TImage;
    Image4: TImage;
    Label1: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    LbCa1: TLabel;
    LbCAvg0: TLabel;
    LbCavg1: TLabel;
    LbCb1: TLabel;
    LbCc1: TLabel;
    LbERec1: TLabel;
    LbENet0: TLabel;
    LbEAct1: TLabel;
    LbEApp1: TLabel;
    Lblbld: TLabel;
    LbPAct1: TLabel;
    LbPAct2: TLabel;
    LbPAct3: TLabel;
    LbPTot0: TLabel;
    LbPActT: TLabel;
    LbTime0: TLabel;
    LbVab1: TLabel;
    LbVAvg0: TLabel;
    LbVavg1: TLabel;
    LbVbc1: TLabel;
    LbVca1: TLabel;
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    PgCur: TLabel;
    PgEng: TLabel;
    PgGrp: TLabel;
    PgPwr: TLabel;
    PgSum: TLabel;
    PgVol: TLabel;
    Timer1: TTimer;
    Timer5: TTimer;
    LbTime1: TLabel;
    Label3: TLabel;
    Image5: TImage;
    LbVan: TLabel;
    LbVbn: TLabel;
    LbVcn: TLabel;
    Image6: TImage;
    LbVThda: TLabel;
    LbVThdb: TLabel;
    LbVThdc: TLabel;
    LbVThdAvg: TLabel;
    LbFreq: TLabel;
    Image7: TImage;
    Image8: TImage;
    LbCThda: TLabel;
    LbCThdb: TLabel;
    LbCThdc: TLabel;
    LbCThdAvg: TLabel;
    LbCSumI: TLabel;
    LbCNeutI: TLabel;
    Image9: TImage;
    Image10: TImage;
    Image11: TImage;
    LbPRec1: TLabel;
    LbPRec2: TLabel;
    LbPRec3: TLabel;
    LbPRecT: TLabel;
    LbPApp1: TLabel;
    LbPApp2: TLabel;
    LbPApp3: TLabel;
    LbPAppT: TLabel;
    LbPPf1: TLabel;
    LbPPf2: TLabel;
    LbPPf3: TLabel;
    LbPPfT: TLabel;
    PgDta: TLabel;
    Card6: TCard;
    Dbg1: TDBGridEh;
    DbN1: TDBNavigator;
    PnCsv: TPanel;
    Label4: TLabel;
    PnCsvTop: TPanel;
    SpeedButton3: TSpeedButton;
    RbAll: TRadioButton;
    Rb1W: TRadioButton;
    Rb1M: TRadioButton;
    Rb3M: TRadioButton;
    Rb6M: TRadioButton;
    Rb1Y: TRadioButton;
    RbSel: TRadioButton;
    PnDate: TPanel;
    Label5: TLabel;
    DtpS: TDateTimePicker;
    DtpE: TDateTimePicker;
    BtnOrdChk: TBitBtn;
    BtnCls: TBitBtn;
    EdCsv: TEdit;
    BtnCSV: TBitBtn;
    Image12: TImage;
    ImgArrR: TImage;
    LblSensor: TLabel;
    ImgArrL: TImage;
    Series1: TLineSeries;
    Series2: TLineSeries;
    Series3: TLineSeries;
    CBoxChart: TComboBox;
    PnDisp: TPanel;
    LbDt: TLabel;
    LbS1: TLabel;
    LbS2: TLabel;
    LbS3: TLabel;
    LbS1T: TLabel;
    LbS2T: TLabel;
    LbS3T: TLabel;
    procedure ImgArrLClick(Sender: TObject);
    procedure ImgArrRClick(Sender: TObject);
    procedure Qry1AfterOpen(DataSet: TDataSet);
    procedure PgSumClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure Timer5Timer(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnCSVClick(Sender: TObject);
    procedure BtnClsClick(Sender: TObject);
    procedure PnCsvTopMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SpeedButton3Click(Sender: TObject);
    procedure RbAllClick(Sender: TObject);
    procedure Rb1WClick(Sender: TObject);
    procedure Rb1MClick(Sender: TObject);
    procedure Rb3MClick(Sender: TObject);
    procedure Rb6MClick(Sender: TObject);
    procedure Rb1YClick(Sender: TObject);
    procedure RbSelClick(Sender: TObject);
    procedure BtnOrdChkClick(Sender: TObject);
    procedure CBoxChartClick(Sender: TObject);
    procedure DBChart1ClickSeries(Sender: TCustomChart; Series: TChartSeries;
      ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X,
      Y: Integer);
    function  FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
    procedure DBChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
  private
    { Private declarations }
    Qry1: TUniQuery;
    QryC: TUniQuery;
    DsT : TUniDataSource;

    PnVol : Array[0..2] of TPanel;
    LbVol : Array[0..2] of TLabel;
    PnCur : Array[0..2] of TPanel;
    LbCur : Array[0..2] of TLabel;
    PnPwr : Array[0..3] of TPanel;
    LbPwr : Array[0..3] of TLabel;
    PnEng : Array[0..0] of TPanel;
    LbEng : Array[0..0] of TLabel;
    SelIdx: Array[0..3] of Integer;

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

    procedure SetLabalBlank;
    procedure SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
    procedure SetupChart;
    procedure SelectChart(idx: integer);

  public
    CSsData : TTPElec;
    CurTbl : string;
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  EDataF: TEDataF;
  CalcData : TCalcData;

implementation

{$R *.dfm}
uses DtMdl, Yj_006u;
var
  Series1, Series2, Series3: TLineSeries;


constructor TEDataF.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Qry1 := TUniQuery.Create(Self);  // 역시 Owner는 Self
  Qry1.Connection := Dm.Conn1;
  Qry1.AfterOpen := Qry1AfterOpen;

  QryC := TUniQuery.Create(Self);  // 역시 Owner는 Self
  QryC.Connection := Dm.Conn1;

  DsT := TUniDataSource.Create(Self);
  DsT.DataSet := Qry1;

  Dbg1.DataSource := DsT;
  DbN1.DataSource := DsT;

  SelIdx[0] := 0;
  SelIdx[1] := 3;
  SelIdx[2] := 6;
  SelIdx[3] := 10;

  PnCSV.Left:= 980;
  PnCSV.Top := 280;

end;

destructor TEDataF.Destroy;
begin
  // 굳이 Free할 필요는 없지만 명시적 해제를 원한다면 다음처럼:
  Qry1.Free;
  QryC.Free;
  DsT.Free;

  inherited Destroy;
end;

procedure TEDataF.FormCreate(Sender: TObject);
begin
  if Qry1.Connection = nil then Qry1.Connection := Dm.Conn1;
  if QryC.Connection = nil then QryC.Connection := Dm.Conn1;

  DBChart1.Title.Text.Clear;
  LbDt.Caption := '';    LbS1.Caption := '';   LbS2.Caption := '';  LbS3.Caption := '';
  LbS1t.Caption:= '';    LbS2t.Caption:= '';   LbS3t.Caption:= '';

  LbTime0.Caption := FormatDateTime('HH:mm:ss', Now);
  if CurTbl = '' then
    CurTbl := MainF.SelMenu.MenuPn.Tag_Id;

  Timer1Timer(timer1);
  Timer1.Interval := Dm.CycleInterval;
  Timer1.Enabled := true;

  CardPanel1.ActiveCardIndex := 0;
  MkVolMenu;
  MkCurMenu;
  MkPwrMenu;
  MkEngMenu;

  SetLabalBlank;

  DtpS.Date := IncMonth(Now, -1);
  DtpE.Date := Now;

  Series1.DataSource := QryC;
  Series2.DataSource := QryC;
  Series3.DataSource := QryC;
  SelectChart(0);
  SetupChart;
end;

procedure TEDataF.SelectChart(idx: integer);
begin
  CBoxChart.ItemIndex := idx;
  CBoxChartClick(CBoxChart);
end;

procedure TEDataF.SetupChart;
var
  YMin, YMax, YRange: Double;
  XMin, XMax, XRange: Double;
  i: Integer;
  Series: TChartSeries;
begin
  // 모든 시리즈의 X, Y 최소/최대 값 계산
  YMin := MaxDouble;
  YMax := -MaxDouble;
  XMin := MaxDouble;
  XMax := -MaxDouble;

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin
    Series := DBChart1.Series[i];
    if Series.Visible = False then Continue;

    Series.CheckDataSource; // 데이터 소스 새로고침
    if Series.Count > 0 then
    begin
      YMin := Min(YMin, Series.YValues.MinValue);
      YMax := Max(YMax, Series.YValues.MaxValue);
      XMin := Min(XMin, Series.XValues.MinValue);
      XMax := Max(XMax, Series.XValues.MaxValue);
    end;
  end;

  // Y축 범위 설정
  YRange := YMax - YMin;
  DBChart1.Axes.Left.Automatic := False;
  if YRange = 0 then
    DBChart1.Axes.Left.SetMinMax(YMin - 1, YMax + 1)
  else
    DBChart1.Axes.Left.SetMinMax(YMin - YRange * 0.10, YMax + YRange * 0.10);

  // X축 범위 설정
  XRange := XMax - XMin;
  DBChart1.Axes.Bottom.Automatic := False;
  if XRange = 0 then
    DBChart1.Axes.Bottom.SetMinMax(XMin - 1 / 24, XMax + 1 / 24)
  else
    DBChart1.Axes.Bottom.SetMinMax(XMin, XMax + XRange * 0.15);

  // X축 날짜 표시 설정
  DBChart1.Axes.Bottom.LabelStyle := talValue;
  DBChart1.Axes.Bottom.DateTimeFormat := 'mm-dd hh:nn';
  DBChart1.Axes.Bottom.Increment := 1 / (24 * 2); // 30분 간격
//  DBChart1.Axes.Bottom.Increment := 1 / 24 ;        // 1시간 간격
  DBChart1.Axes.Bottom.ExactDateTime := True;
  DBChart1.Axes.Bottom.LabelsSeparation := 10;
//  DBChart1.Axes.Bottom.LabelsAngle := 45; // 레이블 회전 (옵션)

end;

procedure TEDataF.CBoxChartClick(Sender: TObject);
var
  GItem : integer;
begin
  GItem := CBoxChart.ItemIndex;

  if GItem = 5 then Series3.Visible := False
  else Series3.Visible := TRue;

  case GItem of
    0 : begin                                 // 0 Line to Line Voltage    AB BC CA
          Series1.Legend.Text := 'Line A to B';
          Series1.YValues.ValueSource := 'V12';
          Series2.Legend.Text := 'Line B to C';
          Series2.YValues.ValueSource := 'V23';
          Series3.Legend.Text := 'Line C to A';
          Series3.YValues.ValueSource := 'V31';
        end;                                  // 1 Line to Neutral Voltage
    1 : begin                                 // Line A to Neutral  Line B to Neutral Line C to Neutral
          Series1.Legend.Text := 'Line A to Neutral';
          Series1.YValues.ValueSource := 'V1n';
          Series2.Legend.Text := 'Line B to Neutral';
          Series2.YValues.ValueSource := 'V2n';
          Series3.Legend.Text := 'Line C to Neutral';
          Series3.YValues.ValueSource := 'V3n';
        end;
    2 : begin                                 //2 Line to Neutral THD  	Phase1 THD  Phase2 THD  Phase3 THD
          Series1.Legend.Text := 'Phase1 THD';
          Series1.YValues.ValueSource := 'ThdV1';
          Series2.Legend.Text := 'Phase2 THD';
          Series2.YValues.ValueSource := 'ThdV2';
          Series3.Legend.Text := 'Phase3 THD';
          Series3.YValues.ValueSource := 'ThdV3';
        end;
    3 : begin                                 //3 Current   A B C
          Series1.Legend.Text := 'Line A';
          Series1.YValues.ValueSource := 'I1';
          Series2.Legend.Text := 'Line B';
          Series2.YValues.ValueSource := 'I2';
          Series3.Legend.Text := 'Line C';
          Series3.YValues.ValueSource := 'I3';
        end;                                 //4 Current THD
    4 : begin                                //Phase1 current THD  Phase2 current THD  Phase3 current THD
          Series1.Legend.Text := 'Phase1 Current THD';
          Series1.YValues.ValueSource := 'ThdI1';
          Series2.Legend.Text := 'Phase2 Current THD';
          Series2.YValues.ValueSource := 'ThdI2';
          Series3.Legend.Text := 'Phase3 Current THD';
          Series3.YValues.ValueSource := 'ThdI3';
        end;
    5 : begin                                //5 Sum/Neutral Current  Sum of line Currents Neutal current
          Series1.Legend.Text := 'Sum of line Currents';
          Series1.YValues.ValueSource := 'SumI';
          Series2.Legend.Text := 'Neutal current';
          Series2.YValues.ValueSource := 'INeut';
        end;
    6 : begin                                //6 Active Power 	Phase1 Phase2 Phase3
          Series1.Legend.Text := 'Phase1';
          Series1.YValues.ValueSource := 'Act1';
          Series2.Legend.Text := 'Phase2';
          Series2.YValues.ValueSource := 'Act2';
          Series3.Legend.Text := 'Phase3';
          Series3.YValues.ValueSource := 'Act3';
        end;
    7 : begin                                //7 Reactive Power 	Phase1 Phase2 Phase3
          Series1.Legend.Text := 'Phase1';
          Series1.YValues.ValueSource := 'Rec1';
          Series2.Legend.Text := 'Phase2';
          Series2.YValues.ValueSource := 'Rec2';
          Series3.Legend.Text := 'Phase3';
          Series3.YValues.ValueSource := 'Rec3';
        end;
    8 : begin                                //8 Apperent Power 	Phase1 Phase2 Phase3
          Series1.Legend.Text := 'Phase1';
          Series1.YValues.ValueSource := 'App1';
          Series2.Legend.Text := 'Phase2';
          Series2.YValues.ValueSource := 'App2';
          Series3.Legend.Text := 'Phase3';
          Series3.YValues.ValueSource := 'App3';
        end;
    9 : begin                                //9 Power Factor 	Phase1 Phase2 Phase3
          Series1.Legend.Text := 'Phase1';
          Series1.YValues.ValueSource := 'pf1';
          Series2.Legend.Text := 'Phase2';
          Series2.YValues.ValueSource := 'pf2';
          Series3.Legend.Text := 'Phase3';
          Series3.YValues.ValueSource := 'pf3';
        end;                                 //10 Total Energy  Total Active Energy
    10 : begin                               //Total Reactive Energy  Total Apperent Energy
          Series1.Legend.Text := 'Total Active Energy';
          Series1.YValues.ValueSource := 'TotActEng';
          Series2.Legend.Text := 'Total Reactive Energy';
          Series2.YValues.ValueSource := 'TotRecEng';
          Series3.Legend.Text := 'Total Apperent Energy';
          Series3.YValues.ValueSource := 'TotAppEng';
        end;
  end;

end;


procedure TEDataF.BtnClsClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TEDataF.BtnCSVClick(Sender: TObject);
begin
  if PnCsvTop.Caption = '' then
    PnCsvTop.Caption := '  ' + MainF.SelMenu.MenuPn.LabelCaption + ' (Save to CSV)';

  PnCsv.Visible := True;
end;

procedure TEDataF.BtnOrdChkClick(Sender: TObject);
var
  RecStart, RecEnd: TDateTime;
  FileName, DateS, DateE, TblName : string;
begin
  RecStart := Trunc(DtpS.Date);  // 자정
  RecEnd := Trunc(DtpE.Date) + EncodeTime(23, 59, 59, 0);
  DateS := FormatDateTime('yymmdd', Trunc(DtpS.Date));
  DateE := FormatDateTime('yymmdd', Trunc(DtpE.Date));

  TblName := MainF.SelMenu.MenuPn.Tag_Id;
  with Dm.QryH do
  begin
    Close;
    SQl.Text := 'SELECT * FROM '+ TblName +
                ' WHERE rec >= :RecS and rec <= :RecE  ' +
                ' ORDER BY rec ';
    ParamByName('RecS').AsDateTime := RecStart;
    ParamByName('RecE').AsDateTime := RecEnd;
    Open;
  end;

  FileName := MainF.SelMenu.MenuPn.LabelCaption + FormatDateTime('yymmddHHnnss', now)
              + '_(' + DateS + '_' + DateE + ')' ;
  SaveQueryToCSV(Dm.QryH, FileName);
end;


procedure TEDataF.SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
var
  CSVPath, FullPath, FileNameWithExt : string;
  CSVFile: TextFile;
  RowStr: string;
  i: Integer;
begin
  // 1. 실행 폴더 하위에 "CSV" 폴더 생성
  CSVPath := TPath.Combine(ExtractFilePath(ParamStr(0)), 'CSV');
  if not DirectoryExists(CSVPath) then
    ForceDirectories(CSVPath);

 // 2. 전체 파일 경로 구성, 확장자 자동 추가
  FileNameWithExt := FileNameOnly;
  if not FileNameOnly.ToLower.EndsWith('.csv') then
    FileNameWithExt := FileNameOnly + '.csv';

  FullPath := TPath.Combine(CSVPath, FileNameWithExt);

  // 3. 파일 저장
  AssignFile(CSVFile, FullPath);
  Rewrite(CSVFile);

  try
    // 헤더 출력
    RowStr := '';
    for i := 0 to Query.Fields.Count - 1 do
    begin
      RowStr := RowStr + Query.Fields[i].FieldName;
      if i < Query.Fields.Count - 1 then
        RowStr := RowStr + ',';
    end;
    Writeln(CSVFile, RowStr);

    // 데이터 출력
    Query.First;
    while not Query.Eof do
    begin
      RowStr := '';
      for i := 0 to Query.Fields.Count - 1 do
      begin
        if Query.Fields[i].IsNull then
          RowStr := RowStr + ''
        else if Query.Fields[i].DataType = ftDateTime then
          RowStr := RowStr + FormatDateTime('yyyy-mm-dd hh:nn:ss', Query.Fields[i].AsDateTime)
        else
          RowStr := RowStr + StringReplace(Query.Fields[i].AsString, ',', '', [rfReplaceAll]);

        if i < Query.Fields.Count - 1 then
          RowStr := RowStr + ',';
      end;

      Writeln(CSVFile, RowStr);
      Query.Next;
    end;
  finally
    CloseFile(CSVFile);
  end;

  MainF.LogEvent_Direct(etInfo, 'ElectricData', 'CSV 저장 완료: ', FullPath);
  EdCsv.Text := 'CSV 저장 완료: ' + FullPath;
end;


procedure TEDataF.SetLabalBlank;
begin
  LbCAvg0.Caption:= '';  LbENet0.Caption := '';  LbPTot0.Caption:= '';
  LbVAvg0.Caption:= '';  LbTime0.Caption := '';  LbTime1.Caption:= '';
  LbVan.Caption  := '';  LbVbn.Caption   := '';  LbVcn.Caption  := '';  LbFreq.Caption   := '';
  LbVThda.Caption:= '';  LbVThdb.Caption := '';  LbVThdc.Caption:= '';  LbVThdAvg.Caption:= '';
  LbCavg1.Caption:= '';  LbCa1.Caption   := '';  LbCb1.Caption  := '';  LbCc1.Caption    := '';
  LbCThda.Caption:= '';  LbCThdb.Caption := '';  LbCThdc.Caption:= '';  LbCThdAvg.Caption:= '';
  LbCSumI.Caption:= '';  LbCNeutI.Caption:= '';
  LbPAct1.Caption:= '';  LbPAct2.Caption := '';  LbPAct3.Caption:= '';  LbPActT.Caption  := '';
  LbPApp1.Caption:= '';  LbPApp2.Caption := '';  LbPApp3.Caption:= '';  LbPAppT.Caption  := '';
  LbPRec1.Caption:= '';  LbPRec2.Caption := '';  LbPRec3.Caption:= '';  LbPRecT.Caption  := '';
  LbPPf1.Caption := '';  LbPPf2.Caption  := '';  LbPPf3.Caption := '';  LbPPfT.Caption   := '';

  LbEAct1.Caption:= '';  LbERec1.Caption := '';  LbEApp1.Caption:= '';

  LbVab1.Caption := '';
  LbVavg1.Caption:= '';
  LbVbc1.Caption := '';
  LbVca1.Caption := '';
end;

procedure TEDataF.SpeedButton3Click(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TEDataF.Timer1Timer(Sender: TObject);
var
  i : integer;
  MaxTime, MinTime : tdatetime;
begin
  if CurTbl = '' then exit;

  with Qry1 do
  begin
    Close;
    SQL.Text := 'SELECT * FROM ' + CurTbl +
                ' WHERE rec >= DATE_FORMAT(DATE_SUB(CURDATE(),' +
                ' INTERVAL 1 MONTH), ''%Y-%m-01'') ' +
                'ORDER BY rec ';
//                'ORDER BY rec DESC ';
    Open;
  end;

  QryC.Close;
  QryC.SQL := Qry1.SQL;
  QryC.Open;

  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
end;


procedure TEDataF.Timer5Timer(Sender: TObject);
begin
  LbTime0.Caption := FormatDateTime('HH:mm:ss', Now);
end;

procedure TEDataF.FormShow(Sender: TObject);
begin
  if MainF.CUser.UCls = 'S' then
  begin
    PgDta.Visible := True;
    BtnCSV.Visible:= True;
  end
  else
  begin
    PgDta.Visible := False;
    BtnCSV.Visible:= False;
  end;

  Timer1Timer(timer1);
end;

procedure TEDataF.ImgArrLClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j > 0 then MainF.PanelClick(MenuCGrp[i][j - 1]);

  Label9.Caption := curtbl; //MainF.SelMenu.MenuPn.Tag_Id;
end;

procedure TEDataF.ImgArrRClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j < (MenuPArr[i].SubMenuCnt - 1) then MainF.PanelClick(MenuCGrp[i][j + 1]);

  Label9.Caption := CurTbl; //MainF.SelMenu.MenuPn.Tag_Id;
end;

procedure TEDataF.PgSumClick(Sender: TObject);
var
  iTag : integer;
begin
  CardPanel1.ActiveCardIndex := Tlabel(Sender).Tag;

//나눔스퀘어OTF
//#45208#45588#49828#53272#50612'OTF ExtraBold'
  PgSum.Font.Name:= '나눔스퀘어OTF';
  PgVol.Font.Name:= '나눔스퀘어OTF';
  PgCur.Font.Name:= '나눔스퀘어OTF';
  PgPwr.Font.Name:= '나눔스퀘어OTF';
  PgEng.Font.Name:= '나눔스퀘어OTF';
  PgGrp.Font.Name:= '나눔스퀘어OTF';
  PgDta.Font.Name:= '나눔스퀘어OTF';
  PgSum.Font.Color := clBlack;
  PgVol.Font.Color := clBlack;
  PgCur.Font.Color := clBlack;
  PgPwr.Font.Color := clBlack;
  PgEng.Font.Color := clBlack;
  PgGrp.Font.Color := clBlack;
  PgDta.Font.Color := clBlack;

  iTag := Tlabel(Sender).Tag;

  if iTag = 5 then
    CBoxChart.Visible := True
  else
    CBoxChart.Visible := False;

  case iTag of
   0 :
     begin
       PgSum.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgSum.Font.Color := $12B1FB;
     end;
   1 :
     begin
       PgVol.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgVol.Font.Color := $12B1FB;
       SelectChart(SelIdx[0]);
     end;
   2 :
     begin
       PgCur.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgCur.Font.Color := $12B1FB;
       SelectChart(SelIdx[1]);
     end;
   3 :
     begin
       PgPwr.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgPwr.Font.Color := $12B1FB;
       SelectChart(SelIdx[2]);
     end;
   4 :
     begin
       PgEng.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgEng.Font.Color := $12B1FB;
       SelectChart(SelIdx[3]);
     end;
   5 :
     begin
       PgGrp.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgGrp.Font.Color := $12B1FB;
     end;
   6 :
     begin
       PgDta.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgDta.Font.Color := $12B1FB;
     end;
  end;

end;

procedure TEDataF.Qry1AfterOpen(DataSet: TDataSet);
begin
  Label9.Caption := CurTbl;

  try
    // TTPInp 입력 데이터 매핑
    CSsData.TblName:= CurTbl;
    CSsData.Rec    := Qry1.FieldByName('Rec').AsDateTime;
    CSsData.V1n    := Qry1.FieldByName('V1n').AsFloat;
    CSsData.V2n    := Qry1.FieldByName('V2n').AsFloat;
    CSsData.V3n    := Qry1.FieldByName('V3n').AsFloat;
    CSsData.I1     := Qry1.FieldByName('I1').AsFloat;
    CSsData.I2     := Qry1.FieldByName('I2').AsFloat;
    CSsData.I3     := Qry1.FieldByName('I3').AsFloat;
    CSsData.Act1   := Qry1.FieldByName('Act1').AsFloat;
    CSsData.Act2   := Qry1.FieldByName('Act2').AsFloat;
    CSsData.Act3   := Qry1.FieldByName('Act3').AsFloat;

    Label8.Caption := DateTimeToStr(CSsData.Rec);

    // TTPCal 계산 데이터 매핑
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

    // TTPEtc 추가 데이터 매핑
    CSsData.Freq  := Qry1.FieldByName('Freq').AsFloat;
    CSsData.TotRec:= Qry1.FieldByName('TotRec').AsFloat;
    CSsData.TotApp:= Qry1.FieldByName('TotApp').AsFloat;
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

    Label8.Caption := FloattoStr(CSsData.V3n);

    CalcData.AvgV := (CSsData.V12 + CSsData.V23 + CSsData.V31) /3;
    CalcData.AvgC := (CSsData.I1 + CSsData.I2 + CSsData.I3) /3;
    CalcData.TotP := CSsData.Act1 + CSsData.Act2 + CSsData.Act3;

  except
    on E: Exception do
    begin
      // 에러 로그 (CommonTypes의 TLogEvent 사용)
//      LogEvent.EventType := etError;
//      LogEvent.Message := 'CalcThread Error: ' + E.Message;
//      LogEvent.Timestamp := Now;
      // DtMdl 또는 다른 유닛에서 로그 처리 호출
    end;
  end;

  LbFreq.Caption := Format('%.2f',[CSsData.Freq]);

  LbVAvg0.Caption := Format('%.1f',[CalcData.AvgV]);
  LbCAvg0.Caption := Format('%.3f',[CalcData.AvgC]);
  LbPTot0.Caption := Format('%.3f',[CalcData.TotP]);
  LbTime1.Caption := FormatDateTime('HH:mm:ss', CSsData.Rec);

  LbVab1.Caption  := Format('%.1f',[CSsData.V12]);
  LbVbc1.Caption  := Format('%.1f',[CSsData.V23]);
  LbVca1.Caption  := Format('%.1f',[CSsData.V31]);
  LbVAvg1.Caption := Format('%.1f',[CalcData.AvgV]);

  LbVThda.Caption  := Format('%.1f',[CSsData.ThdV1]);
  LbVThdb.Caption  := Format('%.1f',[CSsData.ThdV2]);
  LbVThdc.Caption  := Format('%.1f',[CSsData.ThdV3]);
  LbVThdAvg.Caption:= Format('%.1f',[CSsData.ThdVAvg]);

  LbVan.Caption    := Format('%.1f',[CSsData.V1n]);
  LbVbn.Caption    := Format('%.1f',[CSsData.V2n]);
  LbVcn.Caption    := Format('%.1f',[CSsData.V3n]);

  LbCa1.Caption    := Format('%.3f',[CSsData.I1]);
  LbCb1.Caption    := Format('%.3f',[CSsData.I2]);
  LbCc1.Caption    := Format('%.3f',[CSsData.I3]);
  LbCAvg1.Caption  := Format('%.3f',[CalcData.AvgC]);

  LbCThda.Caption  := Format('%.3f',[CSsData.ThdI1]);
  LbCThdb.Caption  := Format('%.3f',[CSsData.ThdI1]);
  LbCThdc.Caption  := Format('%.3f',[CSsData.ThdI1]);
  LbCThdAvg.Caption:= Format('%.3f',[CSsData.ThdIAvg]);

  LbCSumI.Caption  := Format('%.3f',[CSsData.SumI]);
  LbCNeutI.Caption := Format('%.3f',[CSsData.INeut]);

  LbPAct1.Caption  := Format('%.3f',[CSsData.Act1]);
  LbPAct2.Caption  := Format('%.3f',[CSsData.Act2]);
  LbPAct3.Caption  := Format('%.3f',[CSsData.Act3]);
  LbPActT.Caption  := Format('%.3f',[CSsData.TotAct]);

  LbPApp1.Caption  := Format('%.3f',[CSsData.App1]);
  LbPApp2.Caption  := Format('%.3f',[CSsData.App2]);
  LbPApp3.Caption  := Format('%.3f',[CSsData.App3]);
  LbPAppT.Caption  := Format('%.3f',[CSsData.TotApp]);

  LbPRec1.Caption  := Format('%.3f',[CSsData.Rec1]);
  LbPRec2.Caption  := Format('%.3f',[CSsData.Rec2]);
  LbPRec3.Caption  := Format('%.3f',[CSsData.Rec3]);
  LbPRecT.Caption  := Format('%.3f',[CSsData.TotRec]);

  LbPPf1.Caption   := Format('%.3f',[CSsData.pf1]);
  LbPPf2.Caption   := Format('%.3f',[CSsData.Pf2]);
  LbPPf3.Caption   := Format('%.3f',[CSsData.Pf3]);
  LbPPfT.Caption   := Format('%.3f',[CSsData.TotPf]);

  LbEAct1.Caption   := Format('%.2f',[CSsData.TotActEng]);
  LbERec1.Caption   := Format('%.2f',[CSsData.TotRecEng]);
  LbEApp1.Caption   := Format('%.2f',[CSsData.TotAppEng]);

//  LbErec1.Caption := Format('%.3f',[CSsData.I1]);
//  LbEdel1.Caption := Format('%.3f',[CSsData.I2]);
//  LbEsum1.Caption := Format('%.3f',[CSsData.I3]);

  (Qry1.FieldByName('Rec') as TDateTimeField).DisplayFormat := 'yy-mm-dd hh:nn';
  Qry1.FieldByName('Rec').DisplayLabel := 'Pickup';
end;

procedure TEDataF.Rb1MClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncMonth(Now, -1);
  DtpE.Date := Now;
end;

procedure TEDataF.Rb1WClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := Now - 7;
  DtpE.Date := Now;
end;

procedure TEDataF.Rb1YClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncYear(Now, -1);
  DtpE.Date := Now;
end;

procedure TEDataF.Rb3MClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncMonth(Now, -3);
  DtpE.Date := Now;
end;

procedure TEDataF.Rb6MClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncMonth(Now, -6);
  DtpE.Date := Now;
end;

procedure TEDataF.RbAllClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := EncodeDate(2025,1,1);
  DtpE.Date := Now;
end;

procedure TEDataF.RbSelClick(Sender: TObject);
begin
  PnDate.Enabled := True;
  DtpS.SetFocus;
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
    PnVol[i].Top  := 65 + i * 45 ;
    PnVol[i].Height := 42;
    PnVol[i].Width := 235;
    PnVol[i].ParentBackground := False;
    PnVol[i].Tag := i;
    PnVol[i].OnClick := PnVolClick;

    LbVol[i].Parent := PnVol[i];
    LbVol[i].Left:= 15;
    LbVol[i].Top := 10;
    LbVol[i].Font.Name := '나눔스퀘어OTF';
    LbVol[i].Font.Size := 16;
    LbVol[i].Font.Style := [fsbold];
    LbVol[i].Tag := i;
    LbVol[i].OnClick := LbVolClick;
  end;

  LbVol[0].Caption := 'Line to Line';
  LbVol[1].Caption := 'Line to Neutral';
  LbVol[2].Caption := 'LN THD %';

  PnVol[0].Color := $00FCF2EB;
  CdPnVol.ActiveCardIndex := 0;
end;

procedure TEDataF.PnVolClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TPanel(Sender).Tag;  // 클릭한 패널의 인덱스
  CdPnVol.ActiveCardIndex := idx;

  for i := Low(PnVol) to High(PnVol) do
  begin
    PnVol[i].Color := clBtnFace;
    LbVol[i].Font.Name := '나눔스퀘어OTF';
  end;

  PnVol[idx].Color := $00FCF2EB;
  LbVol[idx].Font.Name := '나눔스퀘어OTF ExtraBold';

  SelIdx[0] := idx;
  SelectChart(idx);
end;

procedure TEDataF.LbVolClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TLabel(Sender).Tag;  // 클릭한 패널의 인덱스
  CdPnVol.ActiveCardIndex := idx;

  for i := Low(LbVol) to High(LbVol) do
  begin
    PnVol[i].Color := clBtnFace;
    LbVol[i].Font.Name := '나눔스퀘어OTF';
  end;

  PnVol[idx].Color := $00FCF2EB;
  LbVol[idx].Font.Name := '나눔스퀘어OTF ExtraBold';

  SelIdx[0] := idx;
  SelectChart(idx);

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
    PnCur[i].Top  := 65 + i * 45;
    PnCur[i].Height := 42;
    PnCur[i].Width := 235;
    PnCur[i].ParentBackground := False;
    PnCur[i].Tag := i;
    PnCur[i].OnClick := PnCurClick;

    LbCur[i].Parent := PnCur[i];
    LbCur[i].Left:= 15;
    LbCur[i].Top := 10;
    LbCur[i].Font.Name := '나눔스퀘어OTF';
    LbCur[i].Font.Size := 16;
    LbCur[i].Font.Style := [fsbold];
    LbCur[i].Tag := i;
    LbCur[i].OnClick := LbCurClick;
  end;

  LbCur[0].Caption := 'Currnet';
  LbCur[1].Caption := 'THD %';
  LbCur[2].Caption := 'Sum/Neutral';

  PnCur[0].Color := $00FCF2EB;
  CdPnCur.ActiveCardIndex := 0;
end;

procedure TEDataF.PnCsvTopMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ReleaseCapture;
  SendMessage(PnCsv.Handle, WM_SYSCOMMAND, $F012, 0 );
end;

procedure TEDataF.PnCurClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TPanel(Sender).Tag;  // 클릭한 패널의 인덱스
  CdPnCur.ActiveCardIndex := idx;

  for i := Low(PnCur) to High(PnCur) do
  begin
    PnCur[i].Color := clBtnFace;
    LbCur[i].Font.Name := '나눔스퀘어OTF';
  end;

  PnCur[idx].Color := $00FCF2EB;
  LbCur[idx].Font.Name := '나눔스퀘어OTF ExtraBold';

  SelIdx[1] := idx + 3;
  SelectChart(idx + 3);
end;

procedure TEDataF.LbCurClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TLabel(Sender).Tag;  // 클릭한 패널의 인덱스
  CdPnCur.ActiveCardIndex := idx;

  for i := Low(LbCur) to High(LbCur) do
  begin
    PnCur[i].Color := clBtnFace;
    LbCur[i].Font.Name := '나눔스퀘어OTF';
  end;

  PnCur[idx].Color := $00FCF2EB;
  LbCur[idx].Font.Name := '나눔스퀘어OTF ExtraBold';

  SelIdx[1] := idx + 3;
  SelectChart(idx + 3);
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
    PnPwr[i].Top  := 65 + i * 45;
    PnPwr[i].Height := 42;
    PnPwr[i].Width := 235;
    PnPwr[i].ParentBackground := False;
    PnPwr[i].Tag := i;
    PnPwr[i].OnClick := PnPwrClick;

    LbPwr[i].Parent := PnPwr[i];
    LbPwr[i].Left:= 15;
    LbPwr[i].Top := 10;
    LbPwr[i].Font.Name := '나눔스퀘어OTF';
    LbPwr[i].Font.Size := 16;
    LbPwr[i].Font.Style := [fsbold];
    LbPwr[i].Tag := i;
    LbPwr[i].OnClick := LbPwrClick;
  end;

  LbPwr[0].Caption := 'Active';
  LbPwr[1].Caption := 'Reactive';
  LbPwr[2].Caption := 'Apparent';
  LbPwr[3].Caption := 'Power Factor';

  PnPwr[0].Color := $00FCF2EB;
  CdPnPwr.ActiveCardIndex := 0;
end;

procedure TEDataF.PnPwrClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TPanel(Sender).Tag;  // 클릭한 패널의 인덱스
  CdPnPwr.ActiveCardIndex := idx;

  for i := Low(PnPwr) to High(PnPwr) do
  begin
    PnPwr[i].Color := clBtnFace;
    LbPwr[i].Font.Name := '나눔스퀘어OTF';
  end;

  PnPwr[idx].Color := $00FCF2EB;
  LbPwr[idx].Font.Name := '나눔스퀘어OTF ExtraBold';

  SelIdx[2] := idx + 6;
  SelectChart(idx + 6);
end;

procedure TEDataF.LbPwrClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TLabel(Sender).Tag;  // 클릭한 패널의 인덱스
  CdPnPwr.ActiveCardIndex := idx;

  for i := Low(LbPwr) to High(LbPwr) do
  begin
    PnPwr[i].Color := clBtnFace;
    LbPwr[i].Font.Name := '나눔스퀘어OTF';
  end;

  PnPwr[idx].Color := $00FCF2EB;
  LbPwr[idx].Font.Name := '나눔스퀘어OTF ExtraBold';

  SelIdx[2] := idx + 6;
  SelectChart(idx + 6);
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
    PnEng[i].Top  := 65 + i * 45;
    PnEng[i].Height := 42;
    PnEng[i].Width := 235;
    PnEng[i].ParentBackground := False;
    PnEng[i].Tag := i;
    PnEng[i].OnClick := PnEngClick;

    LbEng[i].Parent := PnEng[i];
    LbEng[i].Left:= 15;
    LbEng[i].Top := 10;
    LbEng[i].Font.Name := '나눔스퀘어OTF';
    LbEng[i].Font.Size := 16;
    LbEng[i].Font.Style := [fsbold];
    LbEng[i].Tag := i;
    LbEng[i].OnClick := LbEngClick;
  end;

  LbEng[0].Caption := 'Total Energy';

  PnEng[0].Color := $00FCF2EB;
  CdPnEng.ActiveCardIndex := 0;
end;

procedure TEDataF.PnEngClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TPanel(Sender).Tag;  // 클릭한 패널의 인덱스
  CdPnEng.ActiveCardIndex := idx;

  for i := Low(PnEng) to High(PnEng) do
  begin
    PnEng[i].Color := clBtnFace;
    LbEng[i].Font.Name := '나눔스퀘어OTF';
  end;

  PnEng[idx].Color := $00FCF2EB;
  LbEng[idx].Font.Name := '나눔스퀘어OTF ExtraBold';

  SelIdx[3] := idx + 10;
  SelectChart(idx + 10);
end;

procedure TEDataF.LbEngClick(Sender: TObject);
var
  i, idx: integer;
begin
  idx := TLabel(Sender).Tag;  // 클릭한 패널의 인덱스
  CdPnEng.ActiveCardIndex := idx;

  for i := Low(LbEng) to High(LbEng) do
  begin
    PnEng[i].Color := clBtnFace;
    LbEng[i].Font.Name := '나눔스퀘어OTF';
  end;

  PnEng[idx].Color := $00FCF2EB;
  LbEng[idx].Font.Name := '나눔스퀘어OTF ExtraBold';

  SelIdx[3] := idx + 10;
  SelectChart(idx + 10);
end;

function TEDataF.FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
var
  j: Integer;
begin
  Result := -1;
  for j := 0 to Series.Count - 1 do
  begin
    if Abs(Series.XValue[j] - XVal) < Tolerance then
    begin
      Result := j;
      Exit;
    end;
  end;
end;

procedure TEDataF.DBChart1ClickSeries(Sender: TCustomChart;
  Series: TChartSeries; ValueIndex: Integer; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  XVal, YVal: Double;
  i, idx: Integer;
  S: string;
begin
  PnDisp.Left := DBChart1.Legend.Left + (DBChart1.Legend.Width div 2 - PnDisp.Width div 2);

  XVal := Series.XValue[ValueIndex];
  LbDt.Caption := FormatDateTime('mm-dd HH:nn', Series.XValue[ValueIndex]);

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin
    idx := FindIndexByX(DBChart1.Series[i], XVal);
    if idx <> -1 then
    begin
      YVal := DBChart1.Series[i].YValue[idx];
      case i of
        0 : LbS1.Caption := Format('%.2f', [YVal]);
        1 : LbS2.Caption := Format('%.2f', [YVal]);
        2 : LbS3.Caption := Format('%.2f', [YVal]);
      end;
    end;
  end;

  PnDisp.Visible := True;
  PnDisp.BevelOuter := bvLowered;

  LbS1t.Caption := '---';
  LbS2t.Caption := '---';
  LbS3t.Caption := '---';

end;

procedure TEDataF.DBChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
var
  i, ValueIndex: Integer;
  XVal, YVal: Double;
  FoundX: Boolean;
begin
  FoundX := False;
  PnDisp.Left := DBChart1.Legend.Left + (DBChart1.Legend.Width div 2 - PnDisp.Width div 2);

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin

    if not DBChart1.Series[i].Visible then Continue;

    ValueIndex := DBChart1.Series[i].Clicked(X, Y);

    if ValueIndex <> -1 then
    begin
      // 기준이 될 XVal 저장
      XVal := DBChart1.Series[i].XValue[ValueIndex];
      FoundX := True;
      Break;
    end;
  end;

  if FoundX then
  begin
    // 모든 시리즈에서 해당 XVal에 대응하는 Y값 찾기
    LbS1t.Caption := '---';
    LbS2t.Caption := '---';
    LbS3t.Caption := '---';
    LbDt.Caption := FormatDateTime('mm-dd HH:nn', XVal);

    for i := 0 to DBChart1.SeriesCount - 1 do
    begin

      if not DBChart1.Series[i].Visible then Continue;

      ValueIndex := FindIndexByX(DBChart1.Series[i], XVal); // 아래 함수 사용

      if ValueIndex <> -1 then
        case i of
          0: LbS1.Caption := Format('%.2f', [DBChart1.Series[i].YValue[ValueIndex]]);
          1: LbS2.Caption := Format('%.2f', [DBChart1.Series[i].YValue[ValueIndex]]);
          2: LbS3.Caption := Format('%.2f', [DBChart1.Series[i].YValue[ValueIndex]]);
        end;

    end;
  end
  else
  begin
    // 마우스가 어떤 포인트 위에도 없을 때
    LbDt.Caption := '';    LbS1.Caption := '';    LbS2.Caption := '';    LbS3.Caption := '';
    LbS1t.Caption := '';   LbS2t.Caption := '';   LbS3t.Caption := '';
    PnDisp.BevelOuter := bvNone;
  end;
end;


end.


