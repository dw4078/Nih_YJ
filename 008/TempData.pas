unit TempData;

interface

uses
  CommonTypes,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, VclTee.TeeGDIPlus, Data.DB,
  DBGridEhGrouping, ToolCtrlsEh, DBGridEhToolCtrls, DynVarsEh, EhLibVCL,
  GridsEh, DBAxisGridsEh, DBGridEh, VCLTee.TeEngine, VCLTee.Series,
  VCLTee.TeeProcs, VCLTee.Chart, VCLTee.DBChart, Vcl.Imaging.pngimage,
  Vcl.ExtCtrls, Vcl.WinXPanels, Vcl.StdCtrls, Vcl.Buttons,
  Uni, UniProvider, MySQLUniProvider, MemDS, DBAccess, Vcl.DBCtrls, Vcl.ComCtrls,
  System.DateUtils, System.IOUtils, Math, MemTableDataEh, MemTableEh;

type
  TTDataF = class(TForm)
    Panel1: TPanel;
    TCardPn: TCardPanel;
    Card1: TCard;
    ImgEcph: TImage;
    ImgTemp: TImage;
    LbTemp2: TLabel;
    LbFlow1: TLabel;
    LbTemp1Ss: TLabel;
    LbTemp2Ss: TLabel;
    LbFlow1Ss: TLabel;
    DBChart1: TDBChart;
    Series1: TLineSeries;
    Card2: TCard;
    Dbg1: TDBGridEh;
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
    Panel2: TPanel;
    DbN1: TDBNavigator;
    BtnCSV: TBitBtn;
    TimerDisp: TTimer;
    LbTemp1: TLabel;
    LbEc: TLabel;
    Image12: TImage;
    ImgArrR: TImage;
    LbEquip: TLabel;
    ImgArrL: TImage;
    Lblbld: TLabel;
    Series2: TLineSeries;
    Series3: TLineSeries;
    LbAFlow: TLabel;
    ImgP11: TImage;
    ImgP21: TImage;
    ImgP12: TImage;
    ImgP22: TImage;
    LbTemp2A: TLabel;
    LbTemp1A: TLabel;
    LbEcA: TLabel;
    PnLegend: TPanel;
    PaintBox1: TPaintBox;
    PnDisp: TPanel;
    LbDt: TLabel;
    LbS1: TLabel;
    LbS2: TLabel;
    LbS3: TLabel;
    LbS1T: TLabel;
    LbS2T: TLabel;
    LbS3T: TLabel;
    RbT: TRadioButton;
    RbF: TRadioButton;
    Cdar1: TMonthCalendar;
    sBtn1: TSpeedButton;
    sBtn2: TSpeedButton;
    sBtn3: TSpeedButton;
    procedure ImgArrLClick(Sender: TObject);
    procedure ImgArrRClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure RbAllClick(Sender: TObject);
    procedure Rb3MClick(Sender: TObject);
    procedure Rb1WClick(Sender: TObject);
    procedure Rb6MClick(Sender: TObject);
    procedure Rb1MClick(Sender: TObject);
    procedure Rb1YClick(Sender: TObject);
    procedure RbSelClick(Sender: TObject);
    procedure BtnOrdChkClick(Sender: TObject);
    procedure BtnCSVClick(Sender: TObject);
    procedure TimerDispTimer(Sender: TObject);
    procedure RbFClick(Sender: TObject);
    procedure RbTClick(Sender: TObject);
    procedure SpeedButton3Click(Sender: TObject);
    procedure BtnClsClick(Sender: TObject);
    procedure PnCsvTopMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure DBChart1ClickSeries(Sender: TCustomChart; Series: TChartSeries;
      ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X,
      Y: Integer);
    procedure DBChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure Dbg1DrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumnEh; State: TGridDrawState);
    procedure PaintBox1Paint(Sender: TObject);
    procedure PaintBox1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure DBChart1AfterDraw(Sender: TObject);
    procedure ImgP11Click(Sender: TObject);
    procedure ImgP21Click(Sender: TObject);
    procedure ImgP22Click(Sender: TObject);
    procedure DBChart1Zoom(Sender: TObject);
    procedure DBChart1Scroll(Sender: TObject);
    procedure sBtn1Click(Sender: TObject);
    procedure CDar1Click(Sender: TObject);
    procedure sBtn2Click(Sender: TObject);
    procedure sBtn3Click(Sender: TObject);
  private
    { Private declarations }
    Qry1: TUniQuery;
    QryA: TUniQuery;
    QryC: TUniQuery;
    DsC : TUniDataSource;
    InitSeriesVisible : Array[0..2] of boolean;
    SeriesIndex : Array[0..2] of SmallInt;

    MTbl : TMemTableEh;
    MDs  : TUniDataSource;
    LastRec : TDatetime;

    procedure Set_Temp(EquipNo: string);
    procedure Set_EcPh(EquipNo: string);
    procedure SetLabalBlank;
    procedure SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
    function  FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
    procedure SetDbgColumn;
    procedure GetTempAvr(out a1, a2 : single; TempA1, TempA2: string);
    procedure GetEcPhAvr(out a1, a2 : single);

    procedure SetupChartC;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Set_Equip(EquipNo: string);
    procedure Set_DbgColor(EquipNo: string);
    procedure Disp_TempData(EquipNo: string);
    procedure SetupChart;

    procedure LoadData;
    procedure CleanMemTbl;
  end;

var
  TDataF: TTDataF;

implementation

{$R *.dfm}
uses
  DtMdl, YjMain;

function SafeDivide(Numerator, Denominator: Double): Double;
begin
  if Abs(Denominator) < 1E-10 then
    Result := 0 // 또는 적절한 기본값
  else
    Result := Numerator / Denominator;
end;

function IsValidFloat(Value: Double): Boolean;
begin
  Result := not (IsNan(Value) or IsInfinite(Value) or (Abs(Value) > 1E100));
end;


procedure TTDataF.CDar1Click(Sender: TObject);
var
  CDate : tDatetime;
begin
  SBtn1.Visible := true;

  CDate := trunc(Cdar1.Date);

  with QryC do
  begin
    close;
    SQL.Text := 'SELECT a.rec,                          ' +
                '  a.temp1, a.temp2, b.flow1, b.aflow1, ' +
                '  a.temp3, a.temp4, b.flow2, b.aflow2, ' +
                '  a.temp5, a.temp6, b.flow3, b.aflow3, ' +
                '  a.temp7, a.temp8, b.flow4, b.aflow4, ' +
                '  a.temp9, a.temp10, b.flow5, b.aflow5,' +
                '  b.ec, b.ph                    ' +
                'FROM t0188001 a LEFT JOIN t0188002 b ON a.rec = b.rec ' +
                ' WHERE a.rec >= :SRec AND a.Rec < :ERec ' +
                'ORDER BY a.rec ';
    ParamByName('SRec').AsDateTime := CDate;
    ParamByName('ERec').AsDateTime := CDate + 1;
    Open;
  end;

  if QryC.RecordCount = 0 then
  begin
    ShowMessage('해당일자의 데이터는 없습니다!!');
    Exit;
  end
  else
  begin
    Series1.DataSource := QryC;
    Series2.DataSource := QryC;
    Series3.DataSource := QryC;
    SetupChartC;
    DBChart1.Invalidate;
  end;
end;

procedure TTDataF.CleanMemTbl;
begin
  MTbl.EmptyTable;
end;


constructor TTDataF.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Qry1 := TUniQuery.Create(Self);  // 역시 Owner는 Self
  Qry1.Connection := Dm.Conn1;

  QryA := TUniQuery.Create(Self);
  QryA.Connection := Dm.Conn1;

  QryC := TUniQuery.Create(Self);
  QryC.Connection := Dm.Conn1;
  DsC := TUniDataSource.Create(Self);
  DsC.DataSet := QryC;

  MTbl := TMemTableEh.Create(Self);
  MDs := TUniDataSource.Create(Self);
  MDs.DataSet := MTbl;

  ImgTemp.Align := alClient;
  ImgEcPh.Align := alClient;
  ImgEcPh.Visible := false;

  Dbg1.DataSource := MDs;
  DbN1.DataSource := MDs;

  PnCSV.Left:= 935;
  PnCSV.Top := 0;
end;


destructor TTDataF.Destroy;
begin
  // 굳이 Free할 필요는 없지만 명시적 해제를 원한다면 다음처럼:
  Qry1.Free;
  QryA.Free;
  QryC.Free;
  DsC.Free;

  MTbl.Free;
  MDs.Free;

  inherited Destroy;
end;

procedure TTDataF.FormCreate(Sender: TObject);
begin
  DBChart1.Title.Text.Clear;
  LbDt.Caption := '';  LbS1.Caption := '';  LbS2.Caption := '';  LbS3.Caption := '';
  LbS1t.Caption:= '';  LbS2t.Caption:= '';  LbS3t.Caption:= '';
  SetLabalBlank;

  ImgP11.Top := Image12.Top;   ImgP12.Left := ImgP11.Left;
  ImgP12.Top := Image12.Top;
  ImgP21.Top := Image12.Top;   ImgP22.Left := ImgP21.Left;
  ImgP22.Top := Image12.Top;

  DtpS.Date := Now - 7;
  DtpE.Date := Now;
  Cdar1.Date := Now;

  TimerDisp.Interval := Dm.CycleInterval;
  TimerDisp.Enabled := true;

  InitSeriesVisible[0] := true;
  InitSeriesVisible[1] := true;
  InitSeriesVisible[2] := false;

  TCardPn.ActiveCardIndex := 0;

  LoadData;
  Series1.DataSource := MTbl;
  Series2.DataSource := MTbl;
  Series3.DataSource := MTbl;

//  SetDbgColumn;
end;

procedure TTDataF.SetLabalBlank;
begin
  LbFlow1.Caption  := '';
  LbAFlow.Caption  := '';
  LbFlow1Ss.Caption:= '';
  LbTemp1.Caption  := '';
  LbTemp1Ss.Caption:= '';
  LbTemp2.Caption  := '';
  LbTemp2Ss.Caption:= '';
end;

procedure TTDataF.ImgArrLClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j > 0 then MainF.PanelClick(MenuCGrp[i][j - 1]);
end;

procedure TTDataF.ImgArrRClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j < (MenuPArr[i].SubMenuCnt - 1) then MainF.PanelClick(MenuCGrp[i][j + 1]);
end;

procedure TTDataF.ImgP11Click(Sender: TObject);
begin
  ImgP12.BringToFront;
  ImgP21.BringToFront;

  TCardPn.ActiveCardIndex := 0;

  DbN1.Visible  := False;
  BtnCSV.Visible:= False;
end;

procedure TTDataF.ImgP21Click(Sender: TObject);
var
  i, j, k : integer;
begin
  ImgP11.BringToFront;
  ImgP22.BringToFront;

  TCardPn.ActiveCardIndex := 1;

  DbN1.Visible  := True;
  BtnCSV.Visible:= True;

//  TimerDispTimer(TimerDisp);
  LoadData;

  Set_DbgColor(MainF.SelMenu.MenuPn.EquipNo);
end;

procedure TTDataF.ImgP22Click(Sender: TObject);
begin
//  ImgP11.Visible := True;
end;

procedure TTDataF.PaintBox1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  i, YPos, Index: Integer;
  RCheck: TRect;
begin
  YPos := 10;
  for i := 0 to DBChart1.SeriesCount - 1 do
  begin
    RCheck := Rect(10, YPos, 26, YPos + 16); // 체크박스 영역
    Index := SeriesIndex[i];

    if PtInRect(RCheck, Point(X, Y)) and (Index <> -1) then
    begin
      DBChart1.Series[Index].Visible := not DBChart1.Series[Index].Visible;
      PaintBox1.Invalidate;
      Break;
    end;

    Inc(YPos, 24);
  end;
end;

procedure TTDataF.PaintBox1Paint(Sender: TObject);
var
  i, j, Y: Integer;
  Series: TChartSeries;
  RColor, RCheck, RText: TRect;
  Txt : String;
begin
  SeriesIndex[0] := -1;
  SeriesIndex[1] := -1;
  SeriesIndex[2] := -1;

  // 1. 전체 배경 지우기
  PaintBox1.Canvas.Brush.Style := bsSolid;
  PaintBox1.Canvas.Brush.Color := PaintBox1.Color;
  PaintBox1.Canvas.FillRect(PaintBox1.ClientRect);

  Y := 10;
  j := 0;
  for i := 0 to DBChart1.SeriesCount - 1 do
  begin
    if InitSeriesVisible[i] = false then
       Continue;

    Series := DBChart1.Series[i];
    SeriesIndex[j] := i;
    inc(j);

    // 체크박스 사각형
    RCheck := Rect(10, Y, 26, Y + 16);
    PaintBox1.Canvas.Brush.Color := clWhite;
    PaintBox1.Canvas.Rectangle(RCheck);


    // 체크된 상태면 ? 그리기
    if Series.Visible then
    begin
      PaintBox1.Canvas.MoveTo(RCheck.Left + 3, RCheck.Top + 8);
      PaintBox1.Canvas.LineTo(RCheck.Left + 7, RCheck.Bottom - 4);
      PaintBox1.Canvas.LineTo(RCheck.Right - 3, RCheck.Top + 4);
    end;

    // 색상 사각형
    PaintBox1.Canvas.Brush.Color := Series.Color;
    RColor := Rect(30, Y + 5, 50, Y + 15 -5);
    PaintBox1.Canvas.FillRect(RColor);

    // 제목 텍스트
    RText := Rect(55, Y, PaintBox1.Width - 5, Y + 16);  // 가용 너비
    Txt := Series.Legend.Text;
    PaintBox1.Canvas.Font.Size := 11;
    PaintBox1.Canvas.Font.Style := [];

    // 투명 배경 설정
    SetBkMode(PaintBox1.Canvas.Handle, TRANSPARENT);

    // "..." 자동 줄임표 처리
    DrawText(PaintBox1.Canvas.Handle, PChar(Txt), -1, RText,
    DT_LEFT or DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS);

    Inc(Y, 24);
  end;
end;

procedure TTDataF.PnCsvTopMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ReleaseCapture;
  SendMessage(PnCsv.Handle, WM_SYSCOMMAND, $F012, 0 );
end;

procedure TTDataF.SetupChart;
var
  YMin, YMax, YRange: Double;
  XMin, XMax, XRange: Double;
  i: Integer;
  Series: TChartSeries;
  ValidDataFound: Boolean;
begin
  sBtn1.Visible := False;

  // 초기화
  YMin := MaxDouble;
  YMax := -MaxDouble;
  XMin := MaxDouble;
  XMax := -MaxDouble;
  ValidDataFound := False;

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin
    Series := DBChart1.Series[i];
    if not Series.Visible then Continue;

    Series.CheckDataSource;

    if (Series.Count > 0) and
       IsValidFloat(Series.YValues.MinValue) and
       IsValidFloat(Series.YValues.MaxValue) then
    begin
      ValidDataFound := True;
      YMin := Min(YMin, Series.YValues.MinValue);
      YMax := Max(YMax, Series.YValues.MaxValue);
      XMin := Min(XMin, Series.XValues.MinValue);
      XMax := Max(XMax, Series.XValues.MaxValue);
    end
    else
      MainF.LogEvent_Direct(etError, 'EDataF', 'Invalid chart data in series', Series.Legend.Text);
  end;

  if not ValidDataFound then
  begin
    DBChart1.Axes.Left.Automatic := False;
    DBChart1.Axes.Left.SetMinMax(0, 1);

    DBChart1.Axes.Bottom.Automatic := False;
    DBChart1.Axes.Bottom.SetMinMax(Now - 0.01, Now + 0.01); // ±15분
    Exit;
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
end;

procedure TTDataF.SetupChartC;
var
  YMin, YMax, YRange: Double;
  XMin, XMax, XRange: Double;
  i: Integer;
  Series: TChartSeries;
  ValidDataFound: Boolean;
begin
  sBtn1.Visible := True;

  // 초기화
  YMin := MaxDouble;
  YMax := -MaxDouble;
  XMin := MaxDouble;
  XMax := -MaxDouble;
  ValidDataFound := False;

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin
    Series := DBChart1.Series[i];
    if not Series.Visible then Continue;

    Series.CheckDataSource;

    if (Series.Count > 0) and
       IsValidFloat(Series.YValues.MinValue) and
       IsValidFloat(Series.YValues.MaxValue) then
    begin
      ValidDataFound := True;
      YMin := Min(YMin, Series.YValues.MinValue);
      YMax := Max(YMax, Series.YValues.MaxValue);
      XMin := Min(XMin, Series.XValues.MinValue);
      XMax := Max(XMax, Series.XValues.MaxValue);
    end
    else
      MainF.LogEvent_Direct(etError, 'EDataF', 'Invalid chart data in series', Series.Legend.Text);
  end;

  if not ValidDataFound then
  begin
    DBChart1.Axes.Left.Automatic := False;
    DBChart1.Axes.Left.SetMinMax(0, 1);

    DBChart1.Axes.Bottom.Automatic := False;
    DBChart1.Axes.Bottom.SetMinMax(Now - 0.01, Now + 0.01); // ±15분
    Exit;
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
end;



procedure TTDataF.Rb1MClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncMonth(Now, -1);
  DtpE.Date := Now;
end;

procedure TTDataF.Rb1WClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := Now - 7;
  DtpE.Date := Now;
end;

procedure TTDataF.Rb1YClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncYear(Now, -1);
  DtpE.Date := Now;
end;

procedure TTDataF.Rb3MClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncMonth(Now, -3);
  DtpE.Date := Now;
end;

procedure TTDataF.Rb6MClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncMonth(Now, -6);
  DtpE.Date := Now;
end;

procedure TTDataF.RbAllClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := EncodeDate(2025,1,1);
  DtpE.Date := Now;
end;

procedure TTDataF.RbSelClick(Sender: TObject);
begin
  PnDate.Enabled := True;
  DtpS.SetFocus;
end;

procedure TTDataF.RbFClick(Sender: TObject);
begin
  Series1.Visible := False;
  Series2.Visible := False;
  Series3.Visible := True;

  InitSeriesVisible[0] := false;
  InitSeriesVisible[1] := false;
  InitSeriesVisible[2] := true;

  SetupChart;
end;

procedure TTDataF.RbTClick(Sender: TObject);
begin
  Series1.Visible := True;
  Series2.Visible := True;
  Series3.Visible := False;

  InitSeriesVisible[0] := true;
  InitSeriesVisible[1] := true;
  InitSeriesVisible[2] := false;

  SetupChart;
end;

procedure TTDataF.BtnClsClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TTDataF.BtnCSVClick(Sender: TObject);
begin
  if PnCsvTop.Caption = '' then
    PnCsvTop.Caption := '  ' + MainF.SelMenu.MenuPn.LabelCaption + ' (Save to CSV)';

  PnCsv.Visible := True;
end;

procedure TTDataF.BtnOrdChkClick(Sender: TObject);
var
  RecStart, RecEnd: TDateTime;
  FileName, DateS, DateE: string;
begin
  RecStart := Trunc(DtpS.Date);  // 자정
  RecEnd := Trunc(DtpE.Date) + EncodeTime(23, 59, 59, 0);
  DateS := FormatDateTime('yymmdd', Trunc(DtpS.Date));
  DateE := FormatDateTime('yymmdd', Trunc(DtpE.Date));

  with Dm.QryH do
  begin
    Close;
      Sql.Text := 'SELECT a.rec,                          ' +
                '  a.temp1, a.temp2, b.flow1, b.aflow1, ' +
                '  a.temp3, a.temp4, b.flow2, b.aflow2, ' +
                '  a.temp5, a.temp6, b.flow3, b.aflow3, ' +
                '  a.temp7, a.temp8, b.flow4, b.aflow4, ' +
                '  a.temp9, a.temp10, b.flow5, b.aflow5,' +
                '  b.ec, b.ph                    ' +
                'FROM t0188001 a LEFT JOIN t0188002 b ' +
                'ON a.rec = b.rec       '               +
                'WHERE a.rec >= :RecS and a.rec <= :RecE  ' +
                'ORDER BY a.rec ';
    ParamByName('RecS').AsDateTime := RecStart;
    ParamByName('RecE').AsDateTime := RecEnd;
    Open;
  end;

  FileName := '온도유량' + FormatDateTime('yymmddHHnnss', now)
              + '_(' + DateS + '_' + DateE + ')' ;
  SaveQueryToCSV(Dm.QryH, FileName);
end;

procedure TTDataF.SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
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

  MainF.LogEvent_Direct(etInfo, 'ElecData', 'CSV 저장 완료: ', FullPath);
  EdCsv.Text := 'CSV 저장 완료: ' + FullPath;
end;

procedure TTDataF.sBtn1Click(Sender: TObject);
begin
  Series1.DataSource := MTbl;
  Series2.DataSource := MTbl;
  Series3.DataSource := MTbl;
  SetupChart;
end;

procedure TTDataF.sBtn2Click(Sender: TObject);
begin
    sBtn3.Left:= sBtn2.Left;
    sBtn3.Top := sBtn2.Top;

    CDar1.Visible := true;
    DbChart1.Left := 64;
    DbChart1.Width:= 1108;

    PnLegend.Left := 1177;
    PnLegend.Width:= 220;

    PaintBox1.Top:= 5;
    PaintBox1.Height:= 80;
    PaintBox1.Width := 218;
    PaintBox1.Left  := 1;
    PnDisp.Top  := 95;
    PnDisp.Left := 1;
    PnDisp.Width:= 218;

    sBtn1.Parent := PnDisp;
    sBtn2.Parent := PnDisp;
    sBtn3.Parent := PnDisp;

    sBtn1.Top := PnDisp.Height - 32 - 1;
    sBtn2.Top := sBtn1.Top;
    sBtn3.Top := sBtn1.Top;

    SBtn1.Left  := 2;
    SBtn2.Left  := 218 - 32;
    SBtn3.Left  := 218 - 32;
    CDar1.Left  := 1;
    CDar1.Top   := 232;

    RbT.Left := RbT.Left + 20;
    RbF.Left := RbF.Left + 20;
    LbDt.Left := LbDt.Left + 20;

    LbS1.Left := LbS1.Left + 20;
    LbS2.Left := LbS2.Left + 20;
    LbS3.Left := LbS3.Left + 20;

    LbS1T.Left := LbS1T.Left + 20;
    LbS2T.Left := LbS2T.Left + 20;
    LbS3T.Left := LbS3T.Left + 20;

    sBtn2.Visible := False;
    sBtn3.Visible := True;
end;

procedure TTDataF.sBtn3Click(Sender: TObject);
begin
    sBtn2.Left:= sBtn3.Left;
    sBtn2.Top := sBtn3.Top;

    CDar1.Visible := False;
    DbChart1.Left := 64;
    DbChart1.Width:= 1121;

    PnLegend.Left := 1190;
    PnLegend.Width:= 180;

    PaintBox1.Top:= 45;
    PaintBox1.Height:= 100;
    PaintBox1.Width := 178;
    PaintBox1.Left  := 1;
    PnDisp.Top := 154;
    PnDisp.Left:= 1;

    sBtn1.Parent := PnLegend;
    sBtn2.Parent := PnLegend;
    sBtn3.Parent := PnLegend;

    sBtn1.Top := PnLegend.Height - 32 - 2;
    sBtn2.Top := sBtn1.Top;
    sBtn3.Top := sBtn1.Top;

    SBtn1.Left := 2;
    SBtn2.Left := 178 - 32;
    SBtn3.Left := 178 - 32;

    RbT.Left := RbT.Left - 20;
    RbF.Left := RbF.Left - 20;
    LbDt.Left := LbDt.Left - 20;

    LbS1.Left := LbS1.Left - 20;
    LbS2.Left := LbS2.Left - 20;
    LbS3.Left := LbS3.Left - 20;

    LbS1T.Left := LbS1T.Left - 20;
    LbS2T.Left := LbS2T.Left - 20;
    LbS3T.Left := LbS3T.Left - 20;

    sBtn2.Visible := True;
    sBtn3.Visible := False;
end;

procedure TTDataF.Set_DbgColor(EquipNo: string);
var
  i : integer;
begin
  for i :=0  to Dbg1.Columns.Count - 1 do
     Dbg1.Columns[i].Color := clWindow;

  i := strtoint(MainF.SelMenu.MenuPn.EquipNo);

  if i = 7 then    // EC/PH
  begin
    Dbg1.Columns[(i-2) * 4 + 1].Color := $80B3BA;
    Dbg1.Columns[(i-2) * 4 + 2].Color := $80B3BA;
  end
  else
  begin
    Dbg1.Columns[(i-2) * 4 + 1].Color := $EAE6C7;
    Dbg1.Columns[(i-2) * 4 + 2].Color := $EAE6C7;
    Dbg1.Columns[(i-2) * 4 + 3].Color := $C7F7FA;
    Dbg1.Columns[(i-2) * 4 + 4].Color := $C7F7FA;
  end;
end;


procedure TTDataF.Set_Equip(EquipNo: string);
begin
  if EquipNo = '' then Exit;

  if EquipNo = '07' then
  begin
    ImgTemp.Visible := False;
    ImgEcph.Visible := True;
    LbFlow1Ss.Visible := False;
    LbFlow1.Visible := False;
    LbAFlow.Visible := False;

    LbTemp1.Visible := False;
    LbTemp1A.Visible:= False;
    LbEc.Visible  := true;
    LbEcA.Visible := true;

    Set_EcPh(EquipNo);
  end
  else
  begin
    ImgTemp.Visible := True;
    ImgEcph.Visible := False;
    LbFlow1Ss.Visible := True;
    LbFlow1.Visible := True;
    LbAFlow.Visible := True;

    LbTemp1.Visible := True;
    LbTemp1A.Visible:= True;
    LbEc.Visible  := False;
    LbEcA.Visible := False;

    Set_Temp(EquipNo);
  end;

//  Application.ProcessMessages;

  Disp_TempData(EquipNo);
end;

procedure TTDataF.Set_Temp(EquipNo: string);
begin

  with Qry1 do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM atag                   ');
    Sql.Add('WHERE SUBSTR(eqcd, 3,2) = :EqCd ');
    Sql.Add('AND TAG_TYPE = 7 ');
    Sql.Add('ORDER BY TAG_SEQ ');
    ParamByName('EqCd').AsString := EquipNo;
    Open;
  end;

  Qry1.First;
  if not Qry1.Eof then
    LbTemp1Ss.Caption := Qry1.FieldByName('TAG_NAME').AsString;

  Qry1.Next;
  if not Qry1.Eof then
    LbTemp2Ss.Caption := Qry1.FieldByName('TAG_NAME').AsString;

  with Qry1 do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM atag                   ');
    Sql.Add('WHERE SUBSTR(eqcd, 3,2) = :EqCd ');
    Sql.Add('AND TAG_TYPE = 4 ');
    Sql.Add('ORDER BY TAG_SEQ ');
    ParamByName('EqCd').AsString := EquipNo;
    Open;
  end;

  Qry1.First;
  if not Qry1.Eof then
    LbFlow1Ss.Caption := Qry1.FieldByName('TAG_NAME').AsString;

  if EquipNo = '02' then
  begin
    Series1.YValues.ValueSource := 'temp1';
    Series2.YValues.ValueSource := 'temp2';
    Series3.YValues.ValueSource := 'flow1';
  end;

  if EquipNo = '03' then
  begin
    Series1.YValues.ValueSource := 'temp3';
    Series2.YValues.ValueSource := 'temp4';
    Series3.YValues.ValueSource := 'flow2';
  end;

  if EquipNo = '04' then
  begin
    Series1.YValues.ValueSource := 'temp5';
    Series2.YValues.ValueSource := 'temp6';
    Series3.YValues.ValueSource := 'flow3';
  end;

  if EquipNo = '05' then
  begin
    Series1.YValues.ValueSource := 'temp7';
    Series2.YValues.ValueSource := 'temp8';
    Series3.YValues.ValueSource := 'flow4';
  end;

  if EquipNo = '06' then
  begin
    Series1.YValues.ValueSource := 'temp9';
    Series2.YValues.ValueSource := 'temp10';
    Series3.YValues.ValueSource := 'flow5';
  end;

  Series1.Legend.Text := LbTemp1Ss.Caption; //'온도센서9';
  Series2.Legend.Text := LbTemp2Ss.Caption; //'온도센서10';
  Series3.Legend.Text := LbFlow1Ss.Caption; //'유량센서5';

  Series1.CheckDataSource;
  Series2.CheckDataSource;
  Series3.CheckDataSource;

  RbT.Visible := True;
  RbF.Visible := True;

  if RbT.Checked then
  begin
    Series1.Visible := True;
    Series2.Visible := True;
    Series3.Visible := False;

    InitSeriesVisible[0] := true;
    InitSeriesVisible[1] := true;
    InitSeriesVisible[2] := false;

  end;

  if RbF.Checked then
  begin
    Series1.Visible := False;
    Series2.Visible := False;
    Series3.Visible := True;

    InitSeriesVisible[0] := false;
    InitSeriesVisible[1] := false;
    InitSeriesVisible[2] := true;
  end;

  SetupChart;
end;

procedure TTDataF.SpeedButton3Click(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TTDataF.TimerDispTimer(Sender: TObject);
var
  i : Integer;
begin
  LoadData;

  for i := 0 to DBChart1.SeriesCount - 1 do
    DBChart1.Series[i].CheckDataSource;
end;

procedure TTDataF.LoadData;
var
  i : Integer;
begin
//  MainF.LogEvent_Direct(etDebug, 'TDataF', 'Loaddata 이전LRec', FormatDateTime('yyyy-mm-dd hh:nn:ss', LastRec));

  if MTbl.IsEmpty then
  begin
    try
      with Qry1 do
      begin
        Close;
        Sql.Text := 'SELECT a.rec,                          ' +
                    '  a.temp1, a.temp2, b.flow1, b.aflow1, ' +
                    '  a.temp3, a.temp4, b.flow2, b.aflow2, ' +
                    '  a.temp5, a.temp6, b.flow3, b.aflow3, ' +
                    '  a.temp7, a.temp8, b.flow4, b.aflow4, ' +
                    '  a.temp9, a.temp10, b.flow5, b.aflow5,' +
                    '  b.ec, b.ph                    ' +
                    'FROM t0188001 a LEFT JOIN t0188002 b ON a.rec = b.rec ' +
                    ' WHERE a.rec >= DATE_FORMAT(DATE_SUB(CURDATE(),' +
                    ' INTERVAL 3 MONTH), ''%Y-%m-01'') ' +
                    'ORDER BY a.rec DESC ';
        Open;
      end;

      if (not Qry1.IsEmpty) and (not Qry1.FieldByName('Rec').IsNull) then
        LastRec := Qry1.FieldByName('Rec').AsDateTime;

    except
      on E: Exception do
      begin
        MainF.LogEvent_Direct(etReport, 'TDataF', 'Qry1.Open 오류', E.Message);
        Exit;
      end;
    end;

    MTbl.LoadFromDataSet(Qry1, -1, lmCopy, True); // 전체 복사
    MTbl.Open;
    MTbl.SortOrder := 'Rec DESC';
    MainF.LogEvent_Direct(etReport, 'TDataF', 'Temp/Flow Query Data Load!!', '');
  end
  else
  begin                   // 신규 데이터 추가
    try
      with Qry1 do
      begin
        Close;
        SQL.Text := 'SELECT a.rec,                          ' +
                    '  a.temp1, a.temp2, b.flow1, b.aflow1, ' +
                    '  a.temp3, a.temp4, b.flow2, b.aflow2, ' +
                    '  a.temp5, a.temp6, b.flow3, b.aflow3, ' +
                    '  a.temp7, a.temp8, b.flow4, b.aflow4, ' +
                    '  a.temp9, a.temp10, b.flow5, b.aflow5,' +
                    '  b.ec, b.ph                    ' +
                    'FROM t0188001 a LEFT JOIN t0188002 b ON a.rec = b.rec ' +
                    ' WHERE a.rec > :LRec ' +
                    'ORDER BY a.rec DESC ';
        ParamByName('LRec').AsDateTime := LastRec;
        Open;
      end;

      if (not Qry1.IsEmpty) and (not Qry1.FieldByName('Rec').IsNull) then
        LastRec := Qry1.FieldByName('Rec').AsDateTime;

    except
      on E: Exception do
      begin
        MainF.LogEvent_Direct(etDebug, 'TDataF', 'Qry1.Open 오류', E.Message);
        Exit;
      end;
    end;

    Qry1.First;
    MTbl.Open;

    MTbl.DisableControls;
    try

      while not Qry1.Eof do
      begin
         MTbl.Append;

        for i := 0 to Qry1.FieldCount - 1 do
          if MTbl.FindField(Qry1.Fields[i].FieldName) <> nil then
            MTbl.FieldByName(Qry1.Fields[i].FieldName).Assign(Qry1.Fields[i]);

        MTbl.Post;

        Qry1.Next;
      end;

    finally
      MTbl.EnableControls;
    end;

    MTbl.SortOrder := 'Rec DESC';
    MainF.LogEvent_Direct(etReport, 'TDataF', 'Temp/Flow New Data Appended', '');
  end;

//  MainF.LogEvent_Direct(etDebug, 'EDataF', 'Loaddata 이후LRec', FormatDateTime('yyyy-mm-dd hh:nn:ss', LastRec));
  Dbg1.Invalidate;
  SetDbgColumn;

  if MainF.SelMenu.MenuPn.EquipNo <> '01' then
    Disp_TempData(MainF.SelMenu.MenuPn.EquipNo);
end;

procedure TTDataF.GetTempAvr(out a1, a2 : single; TempA1, TempA2: string);
begin
  With QryA do
  begin
    Close;
    Sql.Text := 'SELECT AVG(' + TEMPA1 + '), AVG(' + TEMPA2 + ') ' +
                'FROM t0188001 ' +
                'WHERE Rec >= CURDATE() AND Rec < CURDATE() + INTERVAL 1 DAY';
    Open;
  end;
  a1 := QryA.Fields[0].AsFloat;
  a2 := QryA.Fields[1].AsFloat;
end;

procedure TTDataF.GetEcPhAvr(out a1, a2 : single);
begin
  With QryA do
  begin
    Close;
    Sql.Text := 'SELECT AVG(Ec), AVG(Ph) ' +
                'FROM t0188002 ' +
                'WHERE Rec >= CURDATE() AND Rec < CURDATE() + INTERVAL 1 DAY';
    Open;
  end;
  a1 := QryA.Fields[0].AsFloat;
  a2 := QryA.Fields[1].AsFloat;
end;

procedure TTDataF.Disp_TempData(EquipNo: string);
var
  At1, At2 : single;
begin

  if EquipNo = '02' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp1').AsFloat); // Format('%.1f', [Qry2.FieldByName('Temp1').AsFloat]);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp2').AsFloat);
    LbFLOW1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow1').AsFloat);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFlow1').AsFloat / 1000);

    GetTempAvr(At1, At2, 'Temp1', 'Temp2');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '03' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp3').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp4').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow2').AsFloat);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFlow2').AsFloat / 1000);

    GetTempAvr(At1, At2, 'Temp3', 'Temp4');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '04' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp5').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp6').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow3').AsFloat);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFlow3').AsFloat / 1000);

    GetTempAvr(At1, At2, 'Temp5', 'Temp6');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '05' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp7').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp8').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow4').AsFloat);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFlow4').AsFloat / 1000);

    GetTempAvr(At1, At2, 'Temp7', 'Temp8');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '06' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp9').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp10').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow5').AsFloat);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFlow5').AsFloat / 1000);

    GetTempAvr(At1, At2, 'Temp9', 'Temp10');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '07' then
  begin
    LbEc.Caption    := FormatFloat('#,##0.0',MTbl.FieldByName('Ec').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Ph').AsFloat);

    GetEcPhAvr(At1, At2);
    LbEcA.Caption    := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end;

end;

procedure TTDataF.Set_EcPh(EquipNo: string);
begin
  with Qry1 do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM atag                   ');
    Sql.Add('WHERE SUBSTR(eqcd, 3,2) = :EqCd ');
    Sql.Add('AND TAG_TYPE = 11 ');
    Sql.Add('ORDER BY TAG_SEQ ');
    ParamByName('EqCd').AsString := EquipNo;
    Open;
  end;

  Qry1.First;
  if not Qry1.Eof then
  begin
    LbTemp1Ss.Caption := Qry1.FieldByName('TAG_NAME').AsString;
    LbTemp2Ss.Caption := LbTemp1Ss.Caption;
  end;

  if EquipNo = '07' then
  begin
    Series1.YValues.ValueSource := 'Ec';
    Series2.YValues.ValueSource := 'Ph';
    Series3.YValues.ValueSource := 'flow5';
    Series1.Legend.Text := 'EC';
    Series2.Legend.Text := 'PH';

    Series1.Visible := true;
    Series2.Visible := true;
    Series3.Visible := false;

    InitSeriesVisible[0] := true;
    InitSeriesVisible[1] := true;
    InitSeriesVisible[2] := false;
  end;

  RbT.Visible := False;
  RbF.Visible := False;

  Series1.CheckDataSource;
  Series2.CheckDataSource;
  Series3.CheckDataSource;

  SetupChart;
end;

procedure TTDataF.SetDbgColumn;
var
  i : integer;
begin
  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg1.Columns[0].Alignment := taCenter;
  MTbl.FieldByName('Rec').DisplayLabel := '측정시간';

  MTbl.Fields[1].DisplayLabel := Dm.FSensors[3].TAG_NAME;
  MTbl.Fields[2].DisplayLabel := Dm.FSensors[4].TAG_NAME;
  MTbl.Fields[3].DisplayLabel := Dm.FSensors[5].TAG_NAME;
  MTbl.Fields[4].DisplayLabel := '누적유량1';

  MTbl.Fields[5].DisplayLabel := Dm.FSensors[6].TAG_NAME;
  MTbl.Fields[6].DisplayLabel := Dm.FSensors[7].TAG_NAME;
  MTbl.Fields[7].DisplayLabel := Dm.FSensors[8].TAG_NAME;
  MTbl.Fields[8].DisplayLabel :=  '누적유량2';

  MTbl.Fields[9].DisplayLabel := Dm.FSensors[9].TAG_NAME;
  MTbl.Fields[10].DisplayLabel := Dm.FSensors[10].TAG_NAME;
  MTbl.Fields[11].DisplayLabel := Dm.FSensors[11].TAG_NAME;
  MTbl.Fields[12].DisplayLabel :=  '누적유량3';

  MTbl.Fields[13].DisplayLabel := Dm.FSensors[12].TAG_NAME;
  MTbl.Fields[14].DisplayLabel := Dm.FSensors[13].TAG_NAME;
  MTbl.Fields[15].DisplayLabel := Dm.FSensors[14].TAG_NAME;
  MTbl.Fields[16].DisplayLabel :=  '누적유량4';

  MTbl.Fields[17].DisplayLabel := Dm.FSensors[15].TAG_NAME;
  MTbl.Fields[18].DisplayLabel := Dm.FSensors[16].TAG_NAME;
  MTbl.Fields[19].DisplayLabel := Dm.FSensors[17].TAG_NAME;
  MTbl.Fields[20].DisplayLabel :=  '누적유량5';

  MTbl.Fields[21].DisplayLabel := 'EC';
  MTbl.Fields[22].DisplayLabel := 'PH';

  for i := 1 to Dbg1.Columns.Count - 1 do
  begin
    if i mod 4 = 0 then
      Dbg1.Columns[i].DisplayFormat := '#,##0'
    else
      Dbg1.Columns[i].DisplayFormat := '#,##0.0';
  end;

end;


function TTDataF.FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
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

procedure TTDataF.DBChart1AfterDraw(Sender: TObject);
begin
  PaintBox1.Invalidate;
end;

procedure TTDataF.DBChart1ClickSeries(Sender: TCustomChart;
  Series: TChartSeries; ValueIndex: Integer; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  XVal, YVal: Double;
  i, idx: Integer;
  S: string;
begin
  XVal := Series.XValue[ValueIndex];
  LbDt.Caption := FormatDateTime('mm-dd HH:nn', Series.XValue[ValueIndex]);

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin

    if not DBChart1.Series[i].Visible then Continue;

    idx := FindIndexByX(DBChart1.Series[i], XVal);
    if idx <> -1 then
    begin
      YVal := DBChart1.Series[i].YValue[idx];
      case i of
        0 : LbS1.Caption := FormatFloat('#,##0.0', YVal);
        1 : LbS2.Caption := FormatFloat('#,##0.0', YVal);
        2 : LbS3.Caption := FormatFloat('#,##0.0', YVal);
      end;
    end;
  end;

  PnDisp.Visible := True;
  PnDisp.BevelOuter := bvLowered;

  LbS1t.Caption := '---';
  LbS2t.Caption := '---';
  LbS3t.Caption := '---';

end;

procedure TTDataF.DBChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
var
  i, ValueIndex: Integer;
  XVal, YVal: Double;
  FoundX: Boolean;
begin
  FoundX := False;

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
          0: LbS1.Caption := FormatFloat('#,##0.0', DBChart1.Series[i].YValue[ValueIndex]);
          1: LbS2.Caption := FormatFloat('#,##0.0', DBChart1.Series[i].YValue[ValueIndex]);
          2: LbS3.Caption := FormatFloat('#,##0.0', DBChart1.Series[i].YValue[ValueIndex]);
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

procedure TTDataF.DBChart1Scroll(Sender: TObject);
begin
  sBtn1.Visible := true;
end;

procedure TTDataF.DBChart1Zoom(Sender: TObject);
begin
   sBtn1.Visible := true;
end;

procedure TTDataF.Dbg1DrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumnEh; State: TGridDrawState);
var
  CellText: string;
  TextRect: TRect;
  TextHeight, TextTop, TextLeft: Integer;
  Alignment: TAlignment;
//  IsSelected: Boolean;
begin
  // 기본 선택 상태 확인
//  IsSelected := gdSelected in State;

  // 텍스트 준비
  CellText := Column.DisplayText;

  // 캔버스 폰트/스타일 설정 (예: Bold + Red)
//  with Dbg1.Canvas.Font do
//  begin
//    Style := [fsBold];
//    Color := clRed;
//  end;

{  // 배경 색 설정
  if IsSelected then
    Dbg1.Canvas.Brush.Color := clSkyBlue
  else if Column.FieldName = 'Status' then
    Dbg1.Canvas.Brush.Color := clCream
  else
    Dbg1.Canvas.Brush.Color := clWhite;
}
  // 배경 그리기
  Dbg1.Canvas.FillRect(Rect);

  // 텍스트 영역 계산
  TextRect := Rect;
  InflateRect(TextRect, -2, -2); // 좌우 여백

  // 수직 중앙 정렬 계산
  TextHeight := Dbg1.Canvas.TextHeight(CellText);
  TextTop := Rect.Top + (Rect.Height - TextHeight) div 2 + 2;

  // 수평 정렬 결정
  Alignment := Column.Alignment; // 기본은 Column 설정값 사용
  case Alignment of
    taLeftJustify: TextLeft := TextRect.Left + 2;
    taCenter:      TextLeft := TextRect.Left + (TextRect.Width - Dbg1.Canvas.TextWidth(CellText)) div 2;
    taRightJustify:TextLeft := TextRect.Right - Dbg1.Canvas.TextWidth(CellText) - 2 - 1;
  end;

  // 텍스트 출력
  Dbg1.Canvas.TextRect(TextRect, TextLeft, TextTop, CellText);
end;

end.
