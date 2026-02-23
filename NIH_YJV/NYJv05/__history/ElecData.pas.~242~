unit ElecData;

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
  Vcl.Buttons, IOUtils, System.DateUtils, MemTableDataEh, MemTableEh, System.Threading ;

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
    CardPn: TCardPanel;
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
    TimerDisp: TTimer;
    Timer1: TTimer;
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
    Image12: TImage;
    ImgArrR: TImage;
    LblSensor: TLabel;
    ImgArrL: TImage;
    Series1: TFastLineSeries;
    Series2: TFastLineSeries;
    Series3: TFastLineSeries;
    CBoxChart: TComboBox;
    Dbg1: TDBGridEh;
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
    LbCo2: TLabel;
    LbToe: TLabel;
    LbPf10: TLabel;
    DbN1: TDBNavigator;
    BtnCSV: TBitBtn;
    Qry2: TUniQuery;
    LbTimeT: TLabel;
    LbVnA: TLabel;
    ImgRet: TImage;
    ImgZoomOut: TImage;
    ImgZoomIn: TImage;
    procedure ImgArrLClick(Sender: TObject);
    procedure ImgArrRClick(Sender: TObject);
    procedure PgSumClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure TimerDispTimer(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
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
    procedure DBChart1AfterDraw(Sender: TObject);
    procedure CboxSeries1Click(Sender: TObject);
    procedure Dbg1DrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumnEh; State: TGridDrawState);
    procedure PaintBox1Paint(Sender: TObject);
    procedure PaintBox1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure DBChart1Zoom(Sender: TObject);
    procedure DBChart1Scroll(Sender: TObject);
    procedure DbN1Click(Sender: TObject; Button: TNavigateBtn);
    procedure ImgRetClick(Sender: TObject);
    procedure ImgZoomInClick(Sender: TObject);
    procedure ImgZoomOutClick(Sender: TObject);
  private
    { Private declarations }
    Qry1: TUniQuery;

    MTbl : Array[1..3] of TMemTableEh;
    MDs  : Array[1..3] of TUniDataSource;
    DataTbl : Array[1..3] of String;
    LastRec : Array[1..3] of TDatetime;
    CurSeq : integer;

    PnVol : Array[0..2] of TPanel;
    LbVol : Array[0..2] of TLabel;
    PnCur : Array[0..2] of TPanel;
    LbCur : Array[0..2] of TLabel;
    PnPwr : Array[0..3] of TPanel;
    LbPwr : Array[0..3] of TLabel;
    PnEng : Array[0..0] of TPanel;
    LbEng : Array[0..0] of TLabel;
    SelIdx: Array[0..3] of Integer;
    ChartNo : integer;

    InitSeriesVisible : Array[0..2] of boolean;
    SeriesIndex : Array[0..2] of SmallInt;

    FYMin, FYMax, FYRange: Double; // Y축 범위 저장
    FXMin, FXMax: Double; // 전체 X축 범위 저장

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
    procedure SelectChart(idx: integer);
    procedure SetLabelFont;
    procedure SetDbgColumn;

    procedure DispData(Seq: integer);
    procedure SetDataTable;
    procedure UpdateChart;
    procedure StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
    procedure AlignTimerOnce(Sender: TObject);

    procedure LoadInitialData;
    procedure BindSeriesFromDataset(const AData: TDataSet; const ASeries: TFastLineSeries;
      const XFieldName, YFieldName: string; const WrapUpdates: Boolean = True);
    procedure Bind3Series(Seq: integer; Fld1, Fld2, Fld3: string);

  public
    CSsData : TTPElec;
    CurTbl : string;
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetupChart;

    procedure LoadData(Seq: integer; TblName: string);
    procedure SelectData(Seq: integer; TblName: string);
    Procedure CleanMemTbl;

  end;

var
  EDataF: TEDataF;
  CalcData : TCalcData;

implementation

{$R *.dfm}
uses DtMdl, YjMain;
//var
//  Series1, Series2, Series3: TLineSeries;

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


constructor TEDataF.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Qry1 := TUniQuery.Create(Self);       // 역시 Owner는 Self
  Qry1.Connection := Dm.Conn1;

  MTbl[1] := TMemTableEh.Create(Self);
  MTbl[2] := TMemTableEh.Create(Self);
  MTbl[3] := TMemTableEh.Create(Self);

  MDs[1] := TUniDataSource.Create(Self);
  MDs[2] := TUniDataSource.Create(Self);
  MDs[3] := TUniDataSource.Create(Self);

  MDs[1].DataSet := MTbl[1];
  MDs[2].DataSet := MTbl[2];
  MDs[3].DataSet := MTbl[3];

  SelIdx[0] := 0;
  SelIdx[1] := 3;
  SelIdx[2] := 6;
  SelIdx[3] := 10;
  ChartNo := 0;

  PnCSV.Left:= 980;
  PnCSV.Top := 280;

  SetLabelFont;

end;

procedure TEDataF.SetLabelFont;
begin
// 나눔스퀘어, 아주굵게, 48
{    LbCa1: TLabel;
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
    LbVbc1: TLabel;
    LbVca1: TLabel;
}

//    LbENet0.Font.Name := '나눔스퀘어 ExtraBold';
//    LbENet0.Font.Size := 40;
//    LbPTot0.Font.Style := [fsBold];
//    LbENet0.Top := LbENet0.Top + 10;

end;

destructor TEDataF.Destroy;
var
  i : integer;
begin
  // 굳이 Free할 필요는 없지만 명시적 해제를 원한다면 다음처럼:
  Qry1.Free;

  for i := 1 to High(MTbl) do
  begin
    MTbl[i].Free;
    MDs[i].Free;
  end;

  inherited Destroy;
end;

procedure TEDataF.CleanMemTbl;
var
  i : integer;
begin
  for i := Low(MTbl) to High(MTbl) do
    MTbl[i].EmptyTable;
end;

procedure TEDataF.FormCreate(Sender: TObject);
begin
  if Qry1.Connection = nil then Qry1.Connection := Dm.Conn1;

  DBChart1.Title.Text.Clear;
  LbDt.Caption := '';    LbS1.Caption := '';   LbS2.Caption := '';  LbS3.Caption := '';
  LbS1t.Caption:= '';    LbS2t.Caption:= '';   LbS3t.Caption:= '';

  SetLabalBlank;

  LbTime0.Caption := FormatDateTime('HH:mm:ss', Now);
  if CurTbl = '' then
    CurTbl := MainF.SelMenu.MenuPn.Tag_Id;

//  TimerDispTimer(TimerDisp);
//  TimerDisp.Interval := Dm.CycleInterval;
//  TimerDisp.Interval := 60000;
//  TimerDisp.Enabled  := true;
  StartTimerAtSecond(30, TimerDisp);

  SetDataTable;
  LoadInitialData;

  CardPn.ActiveCardIndex := 0;
  MkVolMenu;
  MkCurMenu;
  MkPwrMenu;
  MkEngMenu;

  DtpS.Date := IncMonth(Now, -1);
  DtpE.Date := Now;

//  SelectChart(0);
end;

procedure TEDataF.AlignTimerOnce(Sender: TObject);
var
  Timer: TTimer;
begin
  Timer := TTimer(Sender);
  Timer.Enabled := False;
  try
    if Timer.Tag <> 0 then
    begin
      TTimer(Pointer(Timer.Tag)).Enabled := True; // Target 타이머 활성화
    end;
  finally
    Timer.Free; // 1회용 타이머 해제
  end;
end;

procedure TEDataF.StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
var
  nowT, targetT: TDateTime;
  msUntil: Cardinal;
  alignTimer: TTimer;
begin
  if (TargetSecond < 0) or (TargetSecond > 59) then
    raise Exception.Create('TargetSecond must be 0..59');

  Timer.Enabled  := False;
  Timer.Interval := 60*1000; // 이후 매분 반복

  nowT := Now;
  if SecondOf(nowT) < TargetSecond then
    targetT := RecodeTime(nowT, HourOf(nowT), MinuteOf(nowT), TargetSecond, 0)
  else
  begin
    nowT    := IncMinute(nowT, 1);
    targetT := RecodeTime(nowT, HourOf(nowT), MinuteOf(nowT), TargetSecond, 0);
  end;

  msUntil := MilliSecondsBetween(Now, targetT);
  if msUntil = 0 then msUntil := 1;

  alignTimer := TTimer.Create(Self);
  alignTimer.Interval := msUntil;
  alignTimer.Tag := NativeInt(Timer); // Target 타이머를 Tag에 저장
  alignTimer.OnTimer := AlignTimerOnce; // 객체 메서드 연결
  alignTimer.Enabled := True;
end;

procedure TEDataF.SetDataTable;
var
  i, j : Integer;
begin
   j := 1;

  for i := 0 to High(Dm.Sensors) do
  begin
    if Dm.Sensors[i].TAG_TYPE = 2 then
        DataTbl[j] := Dm.Sensors[i].TBL_NAME;
    inc(j);
    if j > length(DataTbl) then break;

  end;

end;

procedure TEDataF.SelectData(Seq: integer; TblName: string);
begin
  Series1.DataSource := nil;
  Series2.DataSource := nil;
  Series3.DataSource := nil;

  CurSeq := Seq;
  Dbg1.DataSource := MDs[CurSeq];
  DbN1.DataSource := MDs[CurSeq];
  SetDbgColumn;

  DispData(Seq);
  CBoxChartClick(CBoxChart);

end;

procedure TEDataF.SelectChart(idx: integer);
begin
  CBoxChart.ItemIndex := idx;
  CBoxChartClick(CBoxChart);
end;

function GetRealMinY(Series: TChartSeries): Double;
var
  i: Integer;
  v: Double;
  Found: Boolean;
begin
  Result := MaxDouble;
  Found := False;

  for i := 0 to Series.Count - 1 do
  begin
    v := Series.YValue[i];
    if not IsNaN(v) and not SameValue(v, 0.0) then
    begin
      if not Found or (v < Result) then
      begin
        Result := v;
        Found := True;
      end;
    end;
  end;

  if not Found then
    Result := NaN; // 또는 적절한 기본값 지정
end;


procedure TEDataF.SetupChart;
var
  YMin, YMax, YRange, YMinR: Double;
  XMin, XMax, XRange: Double;
  i, LastN: Integer;
  Series: TChartSeries;
  ValidDataFound: Boolean;
  LastXValue, StartXValue: Double;
begin
//  DBChart1.AutoRepaint := False; // 성능 개선

  // 모든 시리즈의 X, Y 최소/최대 값 계산
  YMin := MaxDouble;
  YMax := -MaxDouble;
  XMin := MaxDouble;
  XMax := -MaxDouble;
  ValidDataFound := False;

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin
    Series := DBChart1.Series[i];
    if not Series.Visible then Continue;

    if Series.Count > 0 then
    begin
      if IsValidFloat(Series.YValues.MinValue) and IsValidFloat(Series.YValues.MaxValue) then
      begin
        ValidDataFound := True;
        XMin := Min(XMin, Series.XValues.MinValue);
        XMax := Max(XMax, Series.XValues.MaxValue);
      end;
    end;
  end;

  case CBoxChart.ItemIndex of
   0 : begin
        YMin := 235;
        YMax := 205;
       end;
   1 : begin
        YMin := 400;
        YMax := 360;
       end;
   2 : begin
        YMin := 7;
        YMax := -1;
       end;
   3 : begin
        YMin := 50;
        YMax := -5;
       end;
   4 : begin
        YMin := 105;
        YMax := -5;
       end;
   5 : begin
        YMin := 105;
        YMax := -5;
       end;
6,7,8: begin
        YMin := 12000;
        YMax := -2000;
       end;
   9 : begin
        YMin := 2;
        YMax := -1;
       end;
//  10 : begin
//        YMin := 50000;
//        YMax := 0;
//       end;
    else
    begin
      for i := 0 to DBChart1.SeriesCount - 1 do
      begin
        Series := DBChart1.Series[i];
        if not Series.Visible then Continue;

        if Series.Count > 0 then
        begin
          YMinR := GetRealMinY(Series);
          if IsValidFloat(Series.YValues.MinValue) and IsValidFloat(Series.YValues.MaxValue) then
          begin
            ValidDataFound := True;
            YMin := Min(YMin, YMinR);
            YMax := Max(YMax, Series.YValues.MaxValue);
          end
          else
            MainF.LogEvent_Direct(etWarning, 'EDataF', 'Invalid chart data in series', Series.Legend.Text);
        end;
      end;
    end;
  end;

  if not ValidDataFound then
  begin
    // 데이터가 없을 경우 기본 축 범위 설정 (현재 시간 중심)
    DBChart1.Axes.Left.Automatic := False;
    DBChart1.Axes.Left.SetMinMax(0, 1);

    DBChart1.Axes.Bottom.Automatic := False;
    DBChart1.Axes.Bottom.SetMinMax(Now - 0.01, Now + 0.01); // 대략 ±15분
    Exit;
  end;

  // Y축 범위 설정

  YRange := YMax - YMin;
  DBChart1.Axes.Left.Automatic := False;
  if YRange = 0 then
    DBChart1.Axes.Left.SetMinMax(YMin - 1, YMax + 1)
  else
    DBChart1.Axes.Left.SetMinMax(YMin - YRange * 0.10, YMax + YRange * 0.10);

  // Y축 및 X축 전체 범위 저장
  FYMin := YMin;
  FYMax := YMax;
  FYRange := YRange;
  FXMin := XMin;
  FXMax := XMax;

  // X축 범위 설정 (마지막 1440 * 5개 데이터만 표시)
  XRange := XMax - XMin;
  DBChart1.Axes.Bottom.Automatic := False;

  LastN := 1440 * 5; // 최대 1440 * 5개 데이터 포인트
  if Series.Count > LastN then
  begin
    LastXValue := XMax; // 가장 최근 X 값
    StartXValue := Series.XValues[Series.Count - LastN]; // 마지막 1440 * 5번째 X 값
    DBChart1.Axes.Bottom.SetMinMax(StartXValue, LastXValue + (LastXValue - StartXValue) * 0.15);
  end
  else
  begin
    if XRange = 0 then
      DBChart1.Axes.Bottom.SetMinMax(XMin - 1 / 24, XMax + 1 / 24)
    else
      DBChart1.Axes.Bottom.SetMinMax(XMin, XMax + XRange * 0.15);
  end;

  // X축 날짜 표시 설정
  DBChart1.Axes.Bottom.LabelStyle := talValue;
  DBChart1.Axes.Bottom.DateTimeFormat := 'mm-dd hh:nn';
  DBChart1.Axes.Bottom.Increment := 1 / (24 * 2); // 30분 간격
  DBChart1.Axes.Bottom.ExactDateTime := True;
  DBChart1.Axes.Bottom.LabelsSeparation := 10;

  // 줌 및 팬 설정
//  DBChart1.AllowPanning := pmHorizontal;
  DBChart1.Zoom.Allow := True;
  DBChart1.Zoom.MouseWheel := pmwNormal;
end;


{
procedure TEDataF.SetupChart;
const
  KEEP_POINTS = 1440 * 5;     // 한 화면에 유지할 최대 포인트 수(최근 N개) - 필요시 조정
  Y_PAD_RATIO = 0.10;         // 위/아래 10% 여유
  X_PAD_RATIO = 0.15;         // 오른쪽 15% 여유
var
  i: Integer;
  S: TChartSeries;
  AnyVisible: Boolean;
  // 전역 범위
  YMin, YMax, XMin, XMax, YRange, XRange: Double;
  // X 윈도우용
  VisibleRef: TChartSeries;
  SpanCount: Integer;
  StartX, LastX: Double;
begin
  // 차트 레벨 배치
  DBChart1.AutoRepaint := False;
  try
    // 초기화
    AnyVisible := False;
    YMin :=  MaxDouble;
    YMax := -MaxDouble;
    XMin :=  MaxDouble;
    XMax := -MaxDouble;
    VisibleRef := nil;

    // 1) 보이는 시리즈만 스캔(값 있는 것)
    for i := 0 to DBChart1.SeriesCount - 1 do
    begin
      S := DBChart1.Series[i];
      if not S.Visible then
        Continue;
      if S.Count = 0 then
        Continue;

      AnyVisible := True;

      // 전역 Y/X 범위 갱신
      YMin := Min(YMin, S.YValues.MinValue);
      YMax := Max(YMax, S.YValues.MaxValue);
      XMin := Min(XMin, S.XValues.MinValue);
      XMax := Max(XMax, S.XValues.MaxValue);

      // X 윈도우 기준이 될 "첫 번째 가시 시리즈" 저장
      if not Assigned(VisibleRef) then
        VisibleRef := S;
    end;

    // 2) 가시 데이터가 없으면 폴백
    if (not AnyVisible) or (YMin = MaxDouble) or (YMax = -MaxDouble) then
    begin
      DBChart1.Axes.Left.Automatic := False;
      DBChart1.Axes.Left.SetMinMax(0, 1);

      DBChart1.Axes.Bottom.Automatic := False;
      DBChart1.Axes.Bottom.SetMinMax(Now - (1/24), Now + (1/24)); // ±1시간
      Exit;
    end;

    // 3) Y축 설정 (패딩 포함)
    YRange := YMax - YMin;
    DBChart1.Axes.Left.Automatic := False;
    if YRange <= 0 then
      DBChart1.Axes.Left.SetMinMax(YMin - 1, YMax + 1)
    else
      DBChart1.Axes.Left.SetMinMax(YMin - YRange * Y_PAD_RATIO,
                                   YMax + YRange * Y_PAD_RATIO);

    // 4) X축 설정
    DBChart1.Axes.Bottom.Automatic := False;

    // 4-1) 기준 시리즈를 찾았으면 최근 N포인트 창으로
    if Assigned(VisibleRef) and (VisibleRef.Count > 0) then
    begin
      SpanCount := Min(KEEP_POINTS, VisibleRef.Count);
      LastX  := VisibleRef.XValues.Last;                            // 최신 X
      StartX := VisibleRef.XValues.Value[VisibleRef.Count - SpanCount];

      DBChart1.Axes.Bottom.SetMinMax(StartX, LastX + (LastX - StartX) * X_PAD_RATIO);
    end
    else
    begin
      // 4-2) 폴백: 전역 XMin/XMax 기반
      XRange := XMax - XMin;
      if XRange <= 0 then
        DBChart1.Axes.Bottom.SetMinMax(XMin - (1/24), XMax + (1/24))
      else
        DBChart1.Axes.Bottom.SetMinMax(XMin, XMax + XRange * X_PAD_RATIO);
    end;

    // 5) X축 포맷(시간축 전제)
    with DBChart1.Axes.Bottom do
    begin
      LabelStyle       := talValue;
      DateTimeFormat   := 'mm-dd hh:nn';
      Increment        := 1 / (24 * 2); // 30분 간격
      ExactDateTime    := True;
      LabelsSeparation := 10;
    end;

    // 6) 줌/팬
    DBChart1.AllowPanning       := pmHorizontal;
    DBChart1.Zoom.Allow         := True;
    DBChart1.Zoom.MouseWheel    := pmwNormal;

  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;
end;
}


procedure TEDataF.CBoxChartClick(Sender: TObject);
var
  GItem : integer;
begin
  ImgRet.Visible := False;
  GItem := CBoxChart.ItemIndex;

  if GItem = 5 then Series3.Visible := False
  else Series3.Visible := True;

  InitSeriesVisible[0] := true;
  InitSeriesVisible[1] := true;
  InitSeriesVisible[2] := true;

  case GItem of
    0 : begin                                 // 1 Line A to Neutral  Voltage
          Bind3Series(CurSeq, 'V1n', 'V2n', 'V3n');
          Series1.Legend.Text := 'Line A to Neutral';
          Series2.Legend.Text := 'Line B to Neutral';
          Series3.Legend.Text := 'Line C to Neutral';
        end;
    1 : begin                                 // 0 Line to Line Voltage    AB BC CA
          Bind3Series(CurSeq, 'V12', 'V23', 'V31');
          Series1.Legend.Text := 'Line A to B';
          Series2.Legend.Text := 'Line B to C';
          Series3.Legend.Text := 'Line C to A';
        end;
    2 : begin                                 //2 Line to Neutral THD  	Phase1 THD  Phase2 THD  Phase3 THD
          Bind3Series(CurSeq, 'ThdV1', 'ThdV2', 'ThdV3');
          Series1.Legend.Text := 'Phase1 THD';
          Series2.Legend.Text := 'Phase2 THD';
          Series3.Legend.Text := 'Phase3 THD';
        end;
    3 : begin                                 //3 Current   A B C
          Bind3Series(CurSeq, 'I1', 'I2', 'I3');
          Series1.Legend.Text := 'Line A';
          Series2.Legend.Text := 'Line B';
          Series3.Legend.Text := 'Line C';
        end;                                  //4 Current THD
    4 : begin                                 //Phase1 current THD  Phase2 current THD  Phase3 current THD
          Bind3Series(CurSeq, 'ThdI1', 'ThdI2', 'ThdI3');
          Series1.Legend.Text := 'Phase1 Current THD';
          Series2.Legend.Text := 'Phase2 Current THD';
          Series3.Legend.Text := 'Phase3 Current THD';
        end;
    5 : begin                                 //5 Sum/Neutral Current  Sum of line Currents Neutal current
          Bind3Series(CurSeq, 'SumI', 'INeut', '' );
          Series1.Legend.Text := 'Sum of line Currents';
          Series2.Legend.Text := 'Neutal current';
//          Series1.YValues.ValueSource := 'SumI';
//          Series2.YValues.ValueSource := 'INeut';
          InitSeriesVisible[2] := false;

        end;
    6 : begin                                 //6 Active Power 	Phase1 Phase2 Phase3
          Bind3Series(CurSeq, 'Act3', 'Act2', 'Act3');
          Series1.Legend.Text := 'Phase1';
          Series2.Legend.Text := 'Phase2';
          Series3.Legend.Text := 'Phase3';
        end;
    7 : begin                                 //7 Reactive Power 	Phase1 Phase2 Phase3
          Bind3Series(CurSeq, 'Rec1', 'Rec2', 'Rec3');
          Series1.Legend.Text := 'Phase1';
          Series2.Legend.Text := 'Phase2';
          Series3.Legend.Text := 'Phase3';
        end;
    8 : begin                                 //8 Apperent Power 	Phase1 Phase2 Phase3
          Bind3Series(CurSeq, 'App1', 'App2', 'App3');
          Series1.Legend.Text := 'Phase1';
          Series2.Legend.Text := 'Phase2';
          Series3.Legend.Text := 'Phase3';
        end;
    9 : begin                                 //9 Power Factor 	Phase1 Phase2 Phase3
          Bind3Series(CurSeq, 'pf1', 'pf2', 'pf2');
          Series1.Legend.Text := 'Phase1';
          Series2.Legend.Text := 'Phase2';
          Series3.Legend.Text := 'Phase3';
        end;                                 //10 Total Energy  Total Active Energy
    10 : begin                               //Total Reactive Energy  Total Apperent Energy
          Bind3Series(CurSeq, 'TotActEng', 'TotRecEng', 'TotAppEng');
          Series1.Legend.Text := 'Total Active Energy';
          Series2.Legend.Text := 'Total Reactive Energy';
          Series3.Legend.Text := 'Total Apperent Energy';
        end;
  end;

  SetupChart;
end;


procedure TEDataF.CboxSeries1Click(Sender: TObject);
var
  index : integer;
  visibleCount: integer;
begin
  index := tCheckBox(Sender).Tag;

  // Visible 상태인 시리즈 개수 확인
  visibleCount := 0;
  if DBChart1.Series[0].Visible then Inc(visibleCount);
  if DBChart1.Series[1].Visible then Inc(visibleCount);
  if DBChart1.Series[2].Visible then Inc(visibleCount);

  // 현재 체크박스가 해제하려는 경우, Visible 시리즈가 1개뿐이면 변경하지 않음
  if DBChart1.Series[index - 1].Visible and (visibleCount <= 1) then
  begin
//    ShowMessage('최소 하나 이상의 시리즈는 표시되어야 합니다.');
    TCheckBox(Sender).Checked := True; // 체크박스 상태를 원래대로 유지
    Exit;
  end;

  DBChart1.Series[Index-1].Visible := not DBChart1.Series[Index-1].Visible;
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

procedure TEDataF.ImgZoomInClick(Sender: TObject);
var
  CurrentMin, CurrentMax, CurrentRange, NewRange: Double;
begin
  ImgRet.Visible := True;

  // 현재 X축 범위 가져오기
  CurrentMin := DBChart1.Axes.Bottom.Minimum;
  CurrentMax := DBChart1.Axes.Bottom.Maximum;
  CurrentRange := CurrentMax - CurrentMin;

  // 줌인: 범위를 90%로 축소 (더 좁게)
  NewRange := CurrentRange * 0.9;
  CurrentMin := CurrentMin + (CurrentRange - NewRange) / 2;
  CurrentMax := CurrentMin + NewRange;

  // X축 범위 설정
  DBChart1.Axes.Bottom.SetMinMax(CurrentMin, CurrentMax);

  // Y축 범위 고정
  DBChart1.Axes.Left.SetMinMax(FYMin - FYRange * 0.10, FYMax + FYRange * 0.10);
end;

procedure TEDataF.ImgZoomOutClick(Sender: TObject);
var
  CurrentMin, CurrentMax, CurrentRange, NewRange: Double;
begin
  ImgRet.Visible := True;

  // 현재 X축 범위 가져오기
  CurrentMin := DBChart1.Axes.Bottom.Minimum;
  CurrentMax := DBChart1.Axes.Bottom.Maximum;
  CurrentRange := CurrentMax - CurrentMin;

  // 줌아웃: 범위를 110%로 확장 (더 넓게)
  NewRange := CurrentRange * 1.1;
  CurrentMin := CurrentMin - (NewRange - CurrentRange) / 2;
  CurrentMax := CurrentMin + NewRange;

  // 전체 데이터 범위 초과 방지
  if CurrentMin < FXMin then
    CurrentMin := FXMin;
  if CurrentMax > FXMax then
    CurrentMax := FXMax;

  // X축 범위 설정
  DBChart1.Axes.Bottom.SetMinMax(CurrentMin, CurrentMax);

  // Y축 범위 고정
  DBChart1.Axes.Left.SetMinMax(FYMin - FYRange * 0.10, FYMax + FYRange * 0.10);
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

  MainF.LogEvent_Direct(etInfo, 'ElecData', 'CSV 저장 완료: ', FullPath);
  EdCsv.Text := 'CSV 저장 완료: ' + FullPath;
end;


procedure TEDataF.SetLabalBlank;
begin
  LbCAvg0.Caption:= '';  LbENet0.Caption := '';  LbPTot0.Caption:= '';  LbPf10.Caption:= '';
  LbVAvg0.Caption:= '';  LbTime1.Caption := '';  LbCo2.Caption  := '';  LbToe.Caption := '';
  LbVan.Caption  := '';  LbVbn.Caption   := '';  LbVcn.Caption  := '';  LbVnA.Caption := '';
  LbFreq.Caption := '';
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

procedure TEDataF.ImgRetClick(Sender: TObject);
begin
  CBoxChartClick(ImgRet);
end;



procedure TEDataF.SpeedButton3Click(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TEDataF.TimerDispTimer(Sender: TObject);
var
  Tmr: TTimer;
begin
  Tmr := TTimer(Sender);

  // 부트스트랩 틱: 주기를 60초로 맞추고(필요하면 작업은 스킵)
  if Tmr.Tag = 1 then
  begin
    Tmr.Tag := 0;
    Tmr.Interval := 60000;   // 이후엔 정확히 60초 간격
    Exit;                    // 첫 틱의 본 작업을 건너뛰려면 유지, 아니면 지우세요
  end;

  if not TimerDisp.Enabled then Exit;

  LoadData(CurSeq, DataTbl[CurSeq] );
  UpdateChart;
end;

procedure TEDataF.UpdateChart;
var
  i : Integer;
begin
  for i := 0 to DBChart1.SeriesCount - 1 do
    DBChart1.Series[i].CheckDataSource;

//  DBChart1.Invalidate;
end;


procedure TEDataF.LoadData(Seq: integer; TblName: string);
var
  MemTable:TMemTableEh;
  LRec : TDateTime;
  i : Integer;
  FieldMap: TDictionary<string, TField>;
  Field: TField;
begin
  MemTable := MTbl[Seq];
  LRec := LastRec[Seq];
//  MainF.LogEvent_Direct(etDebug, 'EDataF', format('%d %s',[Seq,'Loaddata 이전LRec']), FormatDateTime('yyyy-mm-dd hh:nn:ss', LastRec[Seq]));

  if MemTable.IsEmpty then
  begin
    try
      with Qry1 do
      begin
        Close;
        SQL.Text := 'SELECT * FROM ' + TblName +
                    ' WHERE rec >= DATE_FORMAT(DATE_SUB(CURDATE(),' +
                    ' INTERVAL 3 MONTH), ''%Y-%m-01'') ' +
                    'ORDER BY rec DESC ';
        Open;
      end;

      if (not Qry1.IsEmpty) and (not Qry1.FieldByName('Rec').IsNull) then
        LRec := Qry1.FieldByName('Rec').AsDateTime;

    except
      on E: Exception do
      begin
        MainF.LogEvent_Direct(etReport, 'EDataF', 'Qry1.Open 오류', E.Message);
        Exit;
      end;
    end;

    MemTable.SortOrder := 'Rec DESC';  // 먼저 정렬 지정
    MemTable.LoadFromDataSet(Qry1, -1, lmCopy, True); // Open 자동됨
    MemTable.First;

    MainF.LogEvent_Direct(etReport, 'EDataF', 'Electric Query Data Load!!', TblName);
  end
  else
  begin                   // 신규 데이터 추가
    try
      with Qry1 do
      begin
        Close;
        SQL.Text := 'SELECT * FROM ' + TblName +
                    ' WHERE rec > :LRec ' +
                    'ORDER BY rec DESC ';
        ParamByName('LRec').AsDateTime := LRec;
        Open;
      end;

      if (not Qry1.IsEmpty) and (not Qry1.FieldByName('Rec').IsNull) then
        LRec := Qry1.FieldByName('Rec').AsDateTime;

    except
      on E: Exception do
      begin
        MainF.LogEvent_Direct(etReport, 'EDataF', 'Qry1.Open 오류', E.Message);
        Exit;
      end;
    end;

    Qry1.First;
    MemTable.Open;

    FieldMap := TDictionary<string, TField>.Create;
    try
      if Qry1.RecordCount > 0 then
      begin
        for i := 0 to MemTable.FieldCount - 1 do
          FieldMap.Add(MemTable.Fields[i].FieldName, MemTable.Fields[i]);
      end;

      while not Qry1.Eof do
      begin
        MemTable.Append;
        for i := 0 to Qry1.FieldCount - 1 do
          if FieldMap.TryGetValue(Qry1.Fields[i].FieldName, Field) then
            Field.Assign(Qry1.Fields[i]);
        MemTable.Post;
        Qry1.Next;
      end;
    finally
      FieldMap.Free;
    end;

    MemTable.SortOrder := 'Rec DESC';
    MainF.LogEvent_Direct(etReport, 'EDataF', 'Electric New Data Appended', '');
  end;

  LastRec[Seq] := LRec;
  Dbg1.Invalidate;
  DispData(Seq);
end;


procedure TEDataF.Timer1Timer(Sender: TObject);
begin
  LbTime0.Caption := FormatDateTime('HH:mm:ss', Now);
  LbTimeT.Caption := FormatDateTime('HH:mm:ss', Now);
  MainF.LbTime.Caption := LbTime0.Caption;
end;

procedure TEDataF.FormShow(Sender: TObject);
begin
  if MainF.CUser.UCls = 'S' then
  begin
    PgDta.Visible := True;
//    BtnCSV.Visible:= True;
  end
  else
  begin
    PgDta.Visible := False;
    BtnCSV.Visible:= False;
  end;

//  TimerDispTimer(TimerDisp);
end;

procedure TEDataF.ImgArrLClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j > 0 then MainF.PanelClick(MainF.MenuCGrp[i][j - 1]);

  Label9.Caption := curtbl; //MainF.SelMenu.MenuPn.Tag_Id;
end;

procedure TEDataF.ImgArrRClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j < (MainF.MenuPArr[i].SubMenuCnt - 1) then MainF.PanelClick(MainF.MenuCGrp[i][j + 1]);

  Label9.Caption := CurTbl; //MainF.SelMenu.MenuPn.Tag_Id;
end;


procedure TEDataF.PaintBox1MouseDown(Sender: TObject; Button: TMouseButton;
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

procedure TEDataF.PaintBox1Paint(Sender: TObject);
var
  i, j,  Y: Integer;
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


    // 체크된 상태면 ✔ 그리기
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


procedure TEDataF.PgSumClick(Sender: TObject);
var
  iTag : integer;
begin
  CardPn.ActiveCardIndex := Tlabel(Sender).Tag;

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
  begin
    CBoxChart.Visible := True;
    Selectchart(ChartNo);
  end
  else
    CBoxChart.Visible := False;

  DbN1.Visible  := False;
  BtnCSV.Visible:= False;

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
       ChartNo := SelIdx[0];     // 0
     end;
   2 :
     begin
       PgCur.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgCur.Font.Color := $12B1FB;
       ChartNo := SelIdx[1];     // 3
     end;
   3 :
     begin
       PgPwr.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgPwr.Font.Color := $12B1FB;
       ChartNo := SelIdx[2];    //  6
     end;
   4 :
     begin
       PgEng.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgEng.Font.Color := $12B1FB;
       ChartNo := SelIdx[3];    // 10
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
       DbN1.Visible  := True;
       BtnCSV.Visible:= True;
     end;
  end;

end;

procedure TEDataF.DispData(Seq: integer);
var
  MemTable : TMemTableEh;
begin
  MemTable := MTbl[Seq];
  MemTable.First;
//  Label9.Caption := CurTbl;

  try
    // TTPInp 입력 데이터 매핑
    CSsData.TblName:= CurTbl;
    CSsData.Rec    := MemTable.FieldByName('Rec').AsDateTime;
    CSsData.V1n    := MemTable.FieldByName('V1n').AsFloat;
    CSsData.V2n    := MemTable.FieldByName('V2n').AsFloat;
    CSsData.V3n    := MemTable.FieldByName('V3n').AsFloat;
    CSsData.I1     := MemTable.FieldByName('I1').AsFloat;
    CSsData.I2     := MemTable.FieldByName('I2').AsFloat;
    CSsData.I3     := MemTable.FieldByName('I3').AsFloat;
    CSsData.Act1   := MemTable.FieldByName('Act1').AsFloat;
    CSsData.Act2   := MemTable.FieldByName('Act2').AsFloat;
    CSsData.Act3   := MemTable.FieldByName('Act3').AsFloat;

    // TTPCal 계산 데이터 매핑
    CSsData.Rec1  := MemTable.FieldByName('Rec1').AsFloat;
    CSsData.Rec2  := MemTable.FieldByName('Rec2').AsFloat;
    CSsData.Rec3  := MemTable.FieldByName('Rec3').AsFloat;
    CSsData.TotRec:= MemTable.FieldByName('TotRec').AsFloat;
    CSsData.App1  := MemTable.FieldByName('App1').AsFloat;
    CSsData.App2  := MemTable.FieldByName('App2').AsFloat;
    CSsData.App3  := MemTable.FieldByName('App3').AsFloat;
    CSsData.TotApp:= MemTable.FieldByName('TotApp').AsFloat;
    CSsData.Pf1 := MemTable.FieldByName('Pf1').AsFloat;
    CSsData.Pf2 := MemTable.FieldByName('Pf2').AsFloat;
    CSsData.Pf3 := MemTable.FieldByName('Pf3').AsFloat;
    CSsData.TotPF := MemTable.FieldByName('TotPF').AsFloat;
    CSsData.Ang1 := MemTable.FieldByName('Ang1').AsFloat;
    CSsData.Ang2 := MemTable.FieldByName('Ang2').AsFloat;
    CSsData.Ang3 := MemTable.FieldByName('Ang3').AsFloat;
    CSsData.TotAng := MemTable.FieldByName('TotAng').AsFloat;
    CSsData.V12 := MemTable.FieldByName('V12').AsFloat;
    CSsData.V23 := MemTable.FieldByName('V23').AsFloat;
    CSsData.V31 := MemTable.FieldByName('V31').AsFloat;
    CSsData.TotAct := MemTable.FieldByName('TotAct').AsFloat;
    CSsData.SumI := MemTable.FieldByName('SumI').AsFloat;
    CSsData.AvgVLN:= MemTable.FieldByName('AvgVLN').AsFloat;
    CSsData.AvgVLL:= MemTable.FieldByName('AvgVLL').AsFloat;
    CSsData.AvgI  := MemTable.FieldByName('AvgI').AsFloat;
    CSsData.INeut := MemTable.FieldByName('INeut').AsFloat;

    // TTPEtc 추가 데이터 매핑
    CSsData.Freq  := MemTable.FieldByName('Freq').AsFloat;
    CSsData.TotRec:= MemTable.FieldByName('TotRec').AsFloat;
    CSsData.TotApp:= MemTable.FieldByName('TotApp').AsFloat;
    CSsData.ThdV1 := MemTable.FieldByName('ThdV1').AsFloat;
    CSsData.ThdV2 := MemTable.FieldByName('ThdV2').AsFloat;
    CSsData.ThdV3 := MemTable.FieldByName('ThdV3').AsFloat;
    CSsData.ThdI1 := MemTable.FieldByName('ThdI1').AsFloat;
    CSsData.ThdI2 := MemTable.FieldByName('ThdI2').AsFloat;
    CSsData.ThdI3 := MemTable.FieldByName('ThdI3').AsFloat;
    CSsData.ThdVAvg := MemTable.FieldByName('ThdVAvg').AsFloat;
    CSsData.ThdIAvg := MemTable.FieldByName('ThdIAvg').AsFloat;
    CSsData.TotActEng := MemTable.FieldByName('TotActEng').AsFloat;
    CSsData.TotRecEng := MemTable.FieldByName('TotRecEng').AsFloat;
    CSsData.TotAppEng := MemTable.FieldByName('TotAppEng').AsFloat;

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

  LbVAvg0.Caption := FormatFloat('#,##0.0', CSsData.AvgVLN); // 소수점 1자리, 천 단위 콤마
  LbCAvg0.Caption := FormatFloat('#,##0.0', CalcData.AvgC); // 소수점 3자리, 천 단위 콤마
  LbPTot0.Caption := FormatFloat('#,##0.0', CalcData.TotP / 1000); // 소수점 3자리, 천 단위 콤마
  LbENet0.Caption := FormatFloat('#,##0',CSsData.TotActEng);

  LbCo2.Caption   := FormatFloat('#,##0.0',CSsData.TotActEng / 1000 * 0.4747);
  LbToe.Caption   := FormatFloat('#,##0.0',CSsData.TotActEng / 1000 * 0.229);
  LbPf10.Caption  := FormatFloat('#,##0.000',CSsData.pf1);

  LbTime1.Caption := FormatDateTime('HH:mm (yy-mm-dd)', CSsData.Rec);

  LbVab1.Caption  := FormatFloat('#,##0.0',CSsData.V12);
  LbVbc1.Caption  := FormatFloat('#,##0.0',CSsData.V23);
  LbVca1.Caption  := FormatFloat('#,##0.0',CSsData.V31);
  LbVAvg1.Caption := FormatFloat('#,##0.0',CalcData.AvgV);

  LbVThda.Caption  := FormatFloat('#,##0.0',CSsData.ThdV1);
  LbVThdb.Caption  := FormatFloat('#,##0.0',CSsData.ThdV2);
  LbVThdc.Caption  := FormatFloat('#,##0.0',CSsData.ThdV3);
  LbVThdAvg.Caption:= FormatFloat('#,##0.0',CSsData.ThdVAvg);

  LbVan.Caption    := FormatFloat('#,##0.0',CSsData.V1n);
  LbVbn.Caption    := FormatFloat('#,##0.0',CSsData.V2n);
  LbVcn.Caption    := FormatFloat('#,##0.0',CSsData.V3n);
  LbVnA.Caption    := FormatFloat('#,##0.0',CSsData.AvgVLN);

  LbCa1.Caption    := FormatFloat('#,##0.0',CSsData.I1);
  LbCb1.Caption    := FormatFloat('#,##0.0',CSsData.I2);
  LbCc1.Caption    := FormatFloat('#,##0.0',CSsData.I3);
  LbCAvg1.Caption  := FormatFloat('#,##0.0',CalcData.AvgC);

  LbCThda.Caption  := FormatFloat('#,##0.0',CSsData.ThdI1);
  LbCThdb.Caption  := FormatFloat('#,##0.0',CSsData.ThdI2);
  LbCThdc.Caption  := FormatFloat('#,##0.0',CSsData.ThdI3);
  LbCThdAvg.Caption:= FormatFloat('#,##0.0',CSsData.ThdIAvg);

  LbCSumI.Caption  := FormatFloat('#,##0.0',CSsData.SumI);
  LbCNeutI.Caption := FormatFloat('#,##0.0',CSsData.INeut);

  LbPAct1.Caption  := FormatFloat('#,##0.0',CSsData.Act1 / 1000);
  LbPAct2.Caption  := FormatFloat('#,##0.0',CSsData.Act2 / 1000);
  LbPAct3.Caption  := FormatFloat('#,##0.0',CSsData.Act3 / 1000);
  LbPActT.Caption  := FormatFloat('#,##0.0',CSsData.TotAct / 1000);

  LbPApp1.Caption  := FormatFloat('#,##0.0',CSsData.App1 / 1000);
  LbPApp2.Caption  := FormatFloat('#,##0.0',CSsData.App2 / 1000);
  LbPApp3.Caption  := FormatFloat('#,##0.0',CSsData.App3 / 1000);
  LbPAppT.Caption  := FormatFloat('#,##0.0',CSsData.TotApp / 1000);

  LbPRec1.Caption  := FormatFloat('#,##0.0',CSsData.Rec1 / 1000);
  LbPRec2.Caption  := FormatFloat('#,##0.0',CSsData.Rec2 / 1000);
  LbPRec3.Caption  := FormatFloat('#,##0.0',CSsData.Rec3 / 1000);
  LbPRecT.Caption  := FormatFloat('#,##0.0',CSsData.TotRec / 1000);

  LbPPf1.Caption   := FormatFloat('#,##0.000',CSsData.pf1);
  LbPPf2.Caption   := FormatFloat('#,##0.000',CSsData.Pf2);
  LbPPf3.Caption   := FormatFloat('#,##0.000',CSsData.Pf3);
  LbPPfT.Caption   := FormatFloat('#,##0.000',CSsData.TotPf);

  LbEAct1.Caption  := FormatFloat('#,##0.0',CSsData.TotActEng);
  LbERec1.Caption  := FormatFloat('#,##0.0',CSsData.TotRecEng);
  LbEApp1.Caption  := FormatFloat('#,##0.0',CSsData.TotAppEng);

  MemTable.FieldByName('Rec').DisplayLabel := '측정시간';
end;

procedure TEDataF.SetDbgColumn;
begin
  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg1.Columns[0].Alignment := taCenter;

  Dbg1.Columns[1].DisplayFormat := '#,##0.0'; // V1n
  Dbg1.Columns[2].DisplayFormat := '#,##0.0'; // V2n
  Dbg1.Columns[3].DisplayFormat := '#,##0.0'; // V3n

  Dbg1.Columns[4].DisplayFormat := '#,##0.0'; // I1
  Dbg1.Columns[5].DisplayFormat := '#,##0.0'; // I2
  Dbg1.Columns[6].DisplayFormat := '#,##0.0'; // I3

  Dbg1.Columns[7].DisplayFormat := '#,##0.0'; // Act1
  Dbg1.Columns[8].DisplayFormat := '#,##0.0'; // Act2
  Dbg1.Columns[9].DisplayFormat := '#,##0.0'; // Act3'

  Dbg1.Columns[10].DisplayFormat := '#,##0.0'; // Rec1
  Dbg1.Columns[11].DisplayFormat := '#,##0.0'; // Rec2
  Dbg1.Columns[12].DisplayFormat := '#,##0.0'; // Rec3

  Dbg1.Columns[13].DisplayFormat := '#,##0.0'; // App1
  Dbg1.Columns[14].DisplayFormat := '#,##0.0'; // App2
  Dbg1.Columns[15].DisplayFormat := '#,##0.0'; // App3

  Dbg1.Columns[16].DisplayFormat := '#,##0.0'; // pf1;
  Dbg1.Columns[17].DisplayFormat := '#,##0.0'; // Pf2;
  Dbg1.Columns[18].DisplayFormat := '#,##0.0'; // Pf3;

  Dbg1.Columns[19].DisplayFormat := '#,##0.0'; // Ang1
  Dbg1.Columns[20].DisplayFormat := '#,##0.0'; // Ang2
  Dbg1.Columns[21].DisplayFormat := '#,##0.0'; // Ang3

  Dbg1.Columns[22].DisplayFormat := '#,##0.0'; // V12
  Dbg1.Columns[23].DisplayFormat := '#,##0.0'; // V23
  Dbg1.Columns[24].DisplayFormat := '#,##0.0'; // V31

  Dbg1.Columns[25].DisplayFormat := '#,##0.00'; // Freq
  Dbg1.Columns[26].DisplayFormat := '#,##0.0'; // TotRec
  Dbg1.Columns[27].DisplayFormat := '#,##0.0'; // TotApp
  Dbg1.Columns[28].DisplayFormat := '#,##0.0'; // TotPF
  Dbg1.Columns[29].DisplayFormat := '#,##0.0'; // SumI
  Dbg1.Columns[30].DisplayFormat := '#,##0.0'; // AvgVLN
  Dbg1.Columns[31].DisplayFormat := '#,##0.0'; // AvgVLL
  Dbg1.Columns[32].DisplayFormat := '#,##0.0'; // AvgI
  Dbg1.Columns[33].DisplayFormat := '#,##0.0'; // INeut
  Dbg1.Columns[34].DisplayFormat := '#,##0.0'; // ThdV1
  Dbg1.Columns[35].DisplayFormat := '#,##0.0'; // ThdV2
  Dbg1.Columns[36].DisplayFormat := '#,##0.0'; // ThdV3
  Dbg1.Columns[37].DisplayFormat := '#,##0.0'; // ThdI1
  Dbg1.Columns[38].DisplayFormat := '#,##0.0'; // ThdI2
  Dbg1.Columns[39].DisplayFormat := '#,##0.0'; // ThdI3
  Dbg1.Columns[40].DisplayFormat := '#,##0.0'; // ThdVAvg
  Dbg1.Columns[41].DisplayFormat := '#,##0.0'; // ThdIAvg
  Dbg1.Columns[42].DisplayFormat := '#,##0.00'; // TotActEng
  Dbg1.Columns[43].DisplayFormat := '#,##0.00'; // TotRecEng
  Dbg1.Columns[44].DisplayFormat := '#,##0.00'; // TotAppEng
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

  LbVol[0].Caption := 'Line to Neutral';
  LbVol[1].Caption := 'Line to Line';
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
  ChartNo := SelIdx[0];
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
  ChartNo := SelIdx[0];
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

  LbCur[0].Caption := 'Current';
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
  ChartNo := SelIdx[1];
//  SelectChart(idx + 3);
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
  ChartNo := SelIdx[1];
//  SelectChart(idx + 3);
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
  ChartNo := SelIdx[2];
//  SelectChart(idx + 6);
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
  ChartNo := SelIdx[2];
//  SelectChart(idx + 6);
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
  ChartNo := SelIdx[3];
//  SelectChart(idx + 10);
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
  ChartNo := SelIdx[3];
//  SelectChart(idx + 10);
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

procedure TEDataF.DBChart1AfterDraw(Sender: TObject);
begin
  PaintBox1.Invalidate;
end;

procedure TEDataF.DBChart1ClickSeries(Sender: TCustomChart;
  Series: TChartSeries; ValueIndex: Integer; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  XVal, YVal: Double;
  i, idx: Integer;
  FormatStr : string;
begin
  XVal := Series.XValue[ValueIndex];
  LbDt.Caption := FormatDateTime('mm-dd HH:nn', Series.XValue[ValueIndex]);

  case CBoxChart.ItemIndex of
    0, 1 : FormatStr := '#,##0.0 V';
    2, 4 : FormatStr := '#,##0.0 %';
    3, 5 : FormatStr := '#,##0.0 A';
       6 : FormatStr := '#,##0.0 kW';
       7 : FormatStr := '#,##0.0 kvar';
       8 : FormatStr := '#,##0.0 kVA';
       9 : FormatStr := '#,##0.0';
      10 : FormatStr := '#,##0.0 kWh';
  end;

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin

    idx := FindIndexByX(DBChart1.Series[i], XVal);

    if idx <> -1 then
    begin
      YVal := DBChart1.Series[i].YValue[idx];
      case i of
        0 : LbS1.Caption := FormatFloat(FormatStr, YVal);
        1 : LbS2.Caption := FormatFloat(FormatStr, YVal);
        2 : LbS3.Caption := FormatFloat(FormatStr, YVal);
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
  XVal : Double;
  FoundX: Boolean;
  FormatStr : string;
begin
  FoundX := False;

  case CBoxChart.ItemIndex of
    0, 1 : FormatStr := '#,##0.0 V';
    2, 4 : FormatStr := '#,##0.0 %';
    3, 5 : FormatStr := '#,##0.0 A';
       6 : FormatStr := '#,##0.0 kW';
       7 : FormatStr := '#,##0.0 kvar';
       8 : FormatStr := '#,##0.0 kVA';
       9 : FormatStr := '#,##0.0';
      10 : FormatStr := '#,##0.0 kWh';
  end;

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

      if InitSeriesVisible[0] = false then LbS1t.Caption := '';
      if InitSeriesVisible[1] = false then LbS2t.Caption := '';
      if InitSeriesVisible[2] = false then LbS3t.Caption := '';

      ValueIndex := FindIndexByX(DBChart1.Series[i], XVal); // 아래 함수 사용

      if ValueIndex <> -1 then
        case i of
          0: LbS1.Caption := FormatFloat(FormatStr, DBChart1.Series[i].YValue[ValueIndex]);
          1: LbS2.Caption := FormatFloat(FormatStr, DBChart1.Series[i].YValue[ValueIndex]);
          2: LbS3.Caption := FormatFloat(FormatStr, DBChart1.Series[i].YValue[ValueIndex]);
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


procedure TEDataF.DBChart1Scroll(Sender: TObject);
begin
  ImgRet.Visible := true;
end;

procedure TEDataF.DBChart1Zoom(Sender: TObject);
begin
  ImgRet.Visible := true;
//  DBChart1.Axes.Left.SetMinMax(FYMin - FYRange * 0.10, FYMax + FYRange * 0.10);
end;

procedure TEDataF.Dbg1DrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumnEh; State: TGridDrawState);
var
  CellText: string;
  TextRect: TRect;
  TextHeight, TextTop, TextLeft: Integer;
  Alignment: TAlignment;
begin
  CellText := Column.DisplayText;

  Dbg1.Canvas.FillRect(Rect);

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

  Dbg1.Canvas.TextRect(TextRect, TextLeft, TextTop, CellText);
end;

procedure TEDataF.DbN1Click(Sender: TObject; Button: TNavigateBtn);
begin
  if Button = nbRefresh then
  begin
    // 수동으로 MemTableEh를 다시 채움
    Mtbl[CurSeq].DisableControls;
    try
      LoadData(CurSeq, CurTbl);
    finally
      Mtbl[CurSeq].EnableControls;
    end;
  end;

end;


procedure TEDataF.LoadInitialData;
var
  i : integer;
begin
  for I := Low(MTbl) to High(Mtbl) do
  begin
    Mtbl[i].DisableControls;
    try
      LoadData(i, DataTbl[i]);
    finally
      Mtbl[i].EnableControls;
    end;
  end;
end;

procedure TEDataF.BindSeriesFromDataset(
  const AData: TDataSet;
  const ASeries: TFastLineSeries;
  const XFieldName, YFieldName: string;
  const WrapUpdates: Boolean = True
);
var
  FRec, FY: TField;
begin
  if (AData = nil) or (ASeries = nil) or (not AData.Active) then Exit;

  FRec := AData.FieldByName(XFieldName);
  FY   := AData.FieldByName(YFieldName);
  if (FRec = nil) or (FY = nil) then Exit;

  if WrapUpdates then ASeries.BeginUpdate;

  try
    ASeries.Clear;
    ASeries.DataSource := nil;
    ASeries.YValues.ValueSource := '';
    ASeries.XValues.ValueSource := '';

    // 이번 시리즈의 정보 기록 (디버깅/범례용)
    ASeries.Title     := YFieldName;

    ASeries.XValues.DateTime := True;
    ASeries.XValues.Order    := loAscending;
    ASeries.TreatNulls       := tnIgnore;
    ASeries.DrawAllPoints    := False;

    AData.DisableControls;
    try
      AData.Last;
      while not AData.Bof do
      begin
        if not FY.IsNull then
          ASeries.AddXY(FRec.AsDateTime, FY.AsFloat);
        AData.Prior;
      end;
    finally
      AData.First;
      AData.EnableControls;
    end;
  finally
    if WrapUpdates then ASeries.EndUpdate;
  end;
end;

procedure TEDataF.Bind3Series(Seq: integer; Fld1, Fld2, Fld3: string);
begin
  DBChart1.AutoRepaint := False;
  try
    Series1.BeginUpdate; Series2.BeginUpdate; Series3.BeginUpdate;
    try
      BindSeriesFromDataset(MTbl[seq], Series1, 'Rec', Fld1, False);
      BindSeriesFromDataset(MTbl[seq], Series2, 'Rec', Fld2, False);
      BindSeriesFromDataset(MTbl[seq], Series3, 'Rec', Fld3, False);
    finally
      Series1.EndUpdate; Series2.EndUpdate; Series3.EndUpdate;
    end;
  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;
end;

end.


