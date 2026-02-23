unit TempData;

interface

uses
  CommonTypes, TempdataUtils,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, VclTee.TeeGDIPlus, Data.DB,
  DBGridEhGrouping, ToolCtrlsEh, DBGridEhToolCtrls, DynVarsEh, EhLibVCL,
  GridsEh, DBAxisGridsEh, DBGridEh, VCLTee.TeEngine, VCLTee.Series,
  VCLTee.TeeProcs, VCLTee.Chart, VCLTee.DBChart, Vcl.Imaging.pngimage,
  Vcl.ExtCtrls, Vcl.WinXPanels, Vcl.StdCtrls, Vcl.Buttons,
  Uni, UniProvider, MySQLUniProvider, MemDS, DBAccess, Vcl.DBCtrls, Vcl.ComCtrls,
  System.DateUtils, System.IOUtils, Math, MemTableDataEh, MemTableEh, System.Threading,
  System.Generics.Collections, System.Generics.Defaults;

type
  TTDataF = class(TForm)
    BtnCls: TBitBtn;
    BtnCSV: TBitBtn;
    BtnOrdChk: TBitBtn;
    Card1: TCard;
    Card2: TCard;
    DBChart1: TDBChart;
    Dbg1: TDBGridEh;
    DbN1: TDBNavigator;
    DtpE: TDateTimePicker;
    DtpS: TDateTimePicker;
    EdCsv: TEdit;
    Image12: TImage;
    ImgArrL: TImage;
    ImgArrR: TImage;
    ImgEcph: TImage;
    ImgP11: TImage;
    ImgP12: TImage;
    ImgP21: TImage;
    ImgP22: TImage;
    ImgTemp2: TImage;
    Label1: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    LbAFlow: TLabel;
    LbDt: TLabel;
    LbEc: TLabel;
    LbEcA: TLabel;
    LbEquip: TLabel;
    LbFlow1: TLabel;
    LbFlow1Ss: TLabel;
    Lblbld: TLabel;
    LbS1: TLabel;
    LbS1T: TLabel;
    LbS2: TLabel;
    LbS2T: TLabel;
    LbS3: TLabel;
    LbS3T: TLabel;
    LbTemp1: TLabel;
    LbTemp1A: TLabel;
    LbTemp1Ss: TLabel;
    LbTemp2: TLabel;
    LbTemp2A: TLabel;
    LbTemp2Ss: TLabel;
    LbTimeT: TLabel;
    PaintBox1: TPaintBox;
    Panel1: TPanel;
    Panel2: TPanel;
    PnCsv: TPanel;
    PnCsvTop: TPanel;
    PnDate: TPanel;
    PnDisp: TPanel;
    PnLegend: TPanel;
    Rb1M: TRadioButton;
    Rb1W: TRadioButton;
    Rb1Y: TRadioButton;
    Rb3M: TRadioButton;
    Rb6M: TRadioButton;
    RbA: TRadioButton;
    RbAll: TRadioButton;
    RbF: TRadioButton;
    RbSel: TRadioButton;
    RbT: TRadioButton;
    Series1: TLineSeries;
    Series2: TLineSeries;
    Series3: TLineSeries;
    Series4: TLineSeries;
    SpeedButton3: TSpeedButton;
    TCardPn: TCardPanel;
    Timer1: TTimer;
    TimerDisp: TTimer;
    LbS4T: TLabel;
    LbS4: TLabel;
    Image1: TImage;
    ImgTemp1: TImage;
    LbCop: TLabel;
    LbSCal: TLabel;
    RbC: TRadioButton;
    LbS5T: TLabel;
    LbS5: TLabel;
    Series5: TLineSeries;
    ImgRet: TImage;
    ImgCal: TImage;
    Cdar1: TMonthCalendar;
    LbDtemp: TLabel;
    LbDFlow: TLabel;
    LbDEng: TLabel;
    ImgZoomIn: TImage;
    ImgZoomOut: TImage;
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
    procedure CDar1Click(Sender: TObject);
    procedure DbN1Click(Sender: TObject; Button: TNavigateBtn);
    procedure Timer1Timer(Sender: TObject);
    procedure RbAClick(Sender: TObject);
    procedure RbCClick(Sender: TObject);
    procedure ImgRetClick(Sender: TObject);
    procedure ImgCalClick(Sender: TObject);
    procedure ImgZoomInClick(Sender: TObject);
    procedure ImgZoomOutClick(Sender: TObject);
  private
    { Private declarations }
    Qry1: TUniQuery;
    QryA: TUniQuery;
    QryC: TUniQuery;
    DsC : TUniDataSource;
    InitSeriesVisible : Array[0..4] of boolean;
    SeriesIndex : Array[0..4] of SmallInt;

    MTbl : TMemTableEh;
    MDs  : TUniDataSource;
    LastRec : TDatetime;

    FYMin, FYMax, FYRange: Double; // Y축 범위 저장
    FXMin, FXMax: Double; // 전체 X축 범위 저장

    procedure Set_Temp(EquipNo: string);
    procedure Set_EcPh(EquipNo: string);
    procedure SetLabalBlank;
    procedure SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
    function  FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
    procedure SetDbgColumn;
    procedure GetTempAvr(out a1, a2 : single; TempA1, TempA2: string);
    procedure GetEcPhAvr(out a1, a2 : single);

    procedure SetupChartC;     // Calendar에서 날짜 선택시 사용
    procedure StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
    procedure SetRbT;
    procedure SetRbF;
    procedure SetRbA;
    procedure SetRbC;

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
  ImgRet.Visible := true;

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
                '  b.ec, b.ph, a.cop, a.scal, a.dtemp, a.dflow, a.deng ' +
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
    Series4.DataSource := QryC;
    Series5.DataSource := QryC;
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

  ImgTemp1.Align := alClient;
  ImgTemp2.Align := alClient;
  ImgEcPh.Align := alClient;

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
  LbDt.Caption := '';
  LbS1.Caption := '';  LbS2.Caption := '';  LbS3.Caption := '';   LbS4.Caption := '';   LbS5.Caption := '';
  LbS1t.Caption:= '';  LbS2t.Caption:= '';  LbS3t.Caption:= '';   LbS4t.Caption:= '';   LbS5t.Caption:= '';
  SetLabalBlank;

  ImgP11.Top := Image12.Top;   ImgP12.Left := ImgP11.Left;
  ImgP12.Top := Image12.Top;
  ImgP21.Top := Image12.Top;   ImgP22.Left := ImgP21.Left;
  ImgP22.Top := Image12.Top;

  DtpS.Date := Now - 7;
  DtpE.Date := Now;
  Cdar1.Date := Now;

//  TimerDisp.Interval := Dm.CycleInterval;
//  TimerDisp.Interval := 60000;
//  TimerDisp.Enabled := true;
  StartTimerAtSecond(20, TimerDisp);

  InitSeriesVisible[0] := true;
  InitSeriesVisible[1] := true;
  InitSeriesVisible[2] := false;
  InitSeriesVisible[3] := false;
  InitSeriesVisible[4] := false;

  TCardPn.ActiveCardIndex := 0;

  LoadData;
  Series1.DataSource := MTbl;
  Series2.DataSource := MTbl;
  Series3.DataSource := MTbl;
  Series4.DataSource := MTbl;
  Series5.DataSource := MTbl;

//  SetDbgColumn;
end;

procedure TTDataF.StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
var
  NowTime, TargetTime: TDateTime;
  SecNow: Word;
begin
  Timer.Enabled := False;
  Timer.Interval := 60000; // 1분 주기

  if (TargetSecond < 0) or (TargetSecond > 59) then
    raise Exception.Create('TargetSecond must be between 0 and 59');

  NowTime := Now;
  SecNow := SecondOf(NowTime);

  // 대상 초보다 작으면 현재 분 내 정시 초로, 아니면 다음 분
  if SecNow < TargetSecond then
  begin
    TargetTime := RecodeTime(NowTime,
      HourOf(NowTime), MinuteOf(NowTime), TargetSecond, 0);
  end
  else
  begin
    TargetTime := RecodeTime(IncMinute(NowTime, 1),
      HourOf(NowTime), MinuteOf(NowTime) + 1, TargetSecond, 0);
  end;

  // 대기 스레드 실행
  TTask.Run(procedure
  begin
    while Now < TargetTime do
      Sleep(50); // 안정적인 대기

    TThread.Queue(nil,
      procedure
      begin
        Timer.Enabled := True;
//        ShowMessage(Format('Timer started at %s (target %d sec)',
//          [FormatDateTime('hh:nn:ss', Now), TargetSecond]));
      end);
  end);
end;

procedure TTDataF.SetLabalBlank;
begin
  LbFlow1.Caption  := '';
  LbAFlow.Caption  := '';
  LbFlow1Ss.Caption:= '';
  LbTemp1.Caption  := '';
  LbTemp1A.Caption := '';
  LbTemp1Ss.Caption:= '';
  LbTemp2.Caption  := '';
  LbTemp2A.Caption := '';
  LbTemp2Ss.Caption:= '';

  LbEc.Caption   := '';
  LbEcA.Caption  := '';

  LbSCal.Caption := '';
  LbCop.Caption  := '';

  LbDtemp.Caption:= '';
  LbDFlow.Caption:= '';
  LbDeng.Caption := '';
end;

procedure TTDataF.ImgArrLClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j > 0 then MainF.PanelClick(MainF.MenuCGrp[i][j - 1]);
end;

procedure TTDataF.ImgArrRClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j < (MainF.MenuPArr[i].SubMenuCnt - 1) then MainF.PanelClick(MainF.MenuCGrp[i][j + 1]);
end;

procedure TTDataF.ImgCalClick(Sender: TObject);
begin
  ImgRet.Visible := True;
  ImgCal.Visible := False;
  CDar1.Visible  := True;

  Cdar1.Left := 1170;
  Cdar1.Top  := 295;

  PaintBox1.top := 200;
  PnDisp.Top := 275;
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
  SeriesIndex[3] := -1;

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


procedure TTDataF.SetupChart;
var
  YMin, YMax, YRange, YMinR: Double;
  XMin, XMax, XRange: Double;
  i, LastN: Integer;
  Series: TChartSeries;
  ValidDataFound: Boolean;
  LastXValue, StartXValue: Double;
begin
//  DBChart1.AutoRepaint := False; // 성능 개선

  if not CDar1.Visible then
    ImgRet.Visible := False;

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

//    Series.CheckDataSource;

    if (Series.Count > 0) then
    begin
      if IsValidFloat(Series.YValues.MinValue) and IsValidFloat(Series.YValues.MaxValue) then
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
  end;

  if not ValidDataFound then
  begin
    DBChart1.Axes.Left.Automatic := False;
    DBChart1.Axes.Left.SetMinMax(0, 1);

    DBChart1.Axes.Bottom.Automatic := False;
    DBChart1.Axes.Bottom.SetMinMax(Now - 0.01, Now + 0.01);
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

  // X축 범위 설정 (마지막 100개 데이터만 표시)
  XRange := XMax - XMin;
  DBChart1.Axes.Bottom.Automatic := False;

  // 데이터 포인트 제한 (최대 1440 * 5개)
  LastN := 1440 * 5;
  if Series.Count > LastN then
  begin
    // 가장 최근 데이터 포인트 기준으로 범위 설정
    LastXValue := XMax; // 가장 최근 X 값
    StartXValue := Series.XValues[Series.Count - LastN]; // 마지막 100번째 X 값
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

  // 팬(Panning) 활성화
  // 줌 및 팬 설정
  DBChart1.AllowZoom := True;
  DBChart1.AllowPanning := pmHorizontal;
  DBchart1.Zoom.Allow := true;
  DBchart1.Zoom.MouseWheel := pmwNormal;

end;

procedure TTDataF.DBChart1Zoom(Sender: TObject);
begin
  ImgRet.Visible := true;
  DBChart1.Axes.Left.SetMinMax(FYMin - FYRange * 0.10, FYMax + FYRange * 0.10);
end;

procedure TTDataF.SetupChartC;
var
  YMin, YMax, YRange, YMinR: Double;
  XMin, XMax, XRange: Double;
  i: Integer;
  Series: TChartSeries;
  ValidDataFound: Boolean;
begin
  ImgRet.Visible := true;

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

    if (Series.Count > 0) then
    begin
//      YMinR := GetRealMinY(Series);

      if IsValidFloat(Series.YValues.MinValue) and IsValidFloat(Series.YValues.MaxValue) then
      begin
        ValidDataFound := True;
        YMin := Min(YMin, Series.YValues.MinValue);
//        YMin := Min(YMin, YMinR);
        YMax := Max(YMax, Series.YValues.MaxValue);
        XMin := Min(XMin, Series.XValues.MinValue);
        XMax := Max(XMax, Series.XValues.MaxValue);
      end
      else
        MainF.LogEvent_Direct(etError, 'EDataF', 'Invalid chart data in series', Series.Legend.Text);
    end;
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
                '  b.ec, b.ph, a.cop, a.scal, a.dtemp, a.dflow, a.deng ' +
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

procedure TTDataF.ImgZoomInClick(Sender: TObject);
var
  CurrentMin, CurrentMax, CurrentRange, NewRange: Double;
begin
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

procedure TTDataF.ImgZoomOutClick(Sender: TObject);
var
  CurrentMin, CurrentMax, CurrentRange, NewRange: Double;
begin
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

procedure TTDataF.ImgRetClick(Sender: TObject);
begin
  ImgCal.Visible := True;
  CDar1.Visible := False;

  PaintBox1.top := 40;
  PnDisp.Top := 115;

  Series1.DataSource := MTbl;
  Series2.DataSource := MTbl;
  Series3.DataSource := MTbl;
  Series4.DataSource := MTbl;
  Series5.DataSource := MTbl;
  SetupChart;
end;

procedure TTDataF.Set_DbgColor(EquipNo: string);
var
  i : integer;
begin
  for i :=0  to Dbg1.Columns.Count - 1 do
     Dbg1.Columns[i].Color := clWindow;

  Dbg1.FindFieldColumn('Scal').Visible:= False;
  Dbg1.FindFieldColumn('Cop').Visible := False;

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
    ImgTemp1.Visible:= false;
    ImgTemp2.Visible:= false;
    ImgEcPh.Visible := True;

    LbFlow1Ss.Visible := False;
    LbFlow1.Visible := False;
    LbAFlow.Visible := False;

    LbTemp1.Visible := False;
    LbTemp1A.Visible:= False;
    LbEc.Visible  := true;
    LbEcA.Visible := true;

    LbTemp1Ss.Left := 153;
    LbTemp2Ss.Left := 593;
    LbFlow1Ss.Left := 1121;

//    LbTemp1.Left := 215;
    LbTemp2.Left := 520;
    LbFlow1.Left := 1111;

//    LbTemp1A.Left := 277;
    LbTemp2A.Left := 695;
    LbAFlow.Left  := 1190;

    LbEc.Left  := 50;
    LbEcA.Left := 235;

    LbCop.Visible  := False;
    LbSCal.Visible := False;
    LbDTemp.Visible:= False;
    LbDFlow.Visible:= False;
    LbDeng.Visible := False;

    Set_EcPh(EquipNo);
  end
  else if EquipNo = '02' then
  begin
    ImgTemp1.Visible:= True;
    ImgTemp2.Visible:= false;
    ImgEcPh.Visible := false;

    LbTemp1Ss.Left := 85 + 345;
    LbTemp2Ss.Left := 460 + 345;
    LbFlow1Ss.Left := 1170;

    LbTemp1.Left := 40 + 345;
    LbTemp2.Left := 385 + 345;
    LbFlow1.Left := 1070;

    LbTemp1A.Left := 225 + 345;
    LbTemp2A.Left := 565 + 345;
    LbAFlow.Left  := 1110;

    LbFlow1Ss.Visible := True;
    LbFlow1.Visible := True;
    LbAFlow.Visible := True;

    LbTemp1.Visible := True;
    LbTemp1A.Visible:= True;
    LbEc.Visible  := False;
    LbEcA.Visible := False;

    LbCop.Visible := True;
    LbSCal.Visible:= True;
    LbDTemp.Visible:= True;
    LbDFlow.Visible:= True;
    LbDeng.Visible := True;

    Set_Temp(EquipNo);
  end
  else
  begin
    ImgTemp1.Visible:= false;
    ImgTemp2.Visible:= True;
    ImgEcPh.Visible := false;

    LbTemp1Ss.Left := 153;
    LbTemp2Ss.Left := 593;
    LbFlow1Ss.Left := 1121;

    LbTemp1.Left := 105; //215;
    LbTemp2.Left := 520; //633;
    LbFlow1.Left := 1045; //1111;

    LbTemp1A.Left := 290;
    LbTemp2A.Left := 705;
    LbAFlow.Left  := 1085;

    LbFlow1Ss.Visible := True;
    LbFlow1.Visible := True;
    LbAFlow.Visible := True;

    LbTemp1.Visible := True;
    LbTemp1A.Visible:= True;
    LbEc.Visible  := False;
    LbEcA.Visible := False;

    LbCop.Visible := False;
    LbSCal.Visible:= False;
    LbDTemp.Visible:= False;
    LbDFlow.Visible:= False;
    LbDeng.Visible := False;

    Set_Temp(EquipNo);
  end;

  Disp_TempData(EquipNo);
end;

procedure TTDataF.Set_Temp(EquipNo: string);
var
  TempSensors, FlowSensors: TList<TSensorInfo>;
begin
  TempSensors := GetSortedSensors(EquipNo, 7);
  try
    SetSensorLabels(LbTemp1Ss, LbTemp2Ss, TempSensors);
  finally
    TempSensors.Free;
  end;

  FlowSensors := GetSortedSensors(EquipNo, 4);
  try
    SetSingleSensorLabel(LbFlow1Ss, FlowSensors);  // 동일한 TAG_NAME 사용
  finally
    FlowSensors.Free;
  end;

  RbC.Visible := True;

  if EquipNo = '02' then
  begin
    Series1.YValues.ValueSource := 'temp1';
    Series2.YValues.ValueSource := 'temp2';
    Series3.YValues.ValueSource := 'flow1';
    Series4.YValues.ValueSource := 'aflow1';
    Series5.YValues.ValueSource := 'cop';

    RbC.Enabled := True;
  end;

  if EquipNo = '03' then
  begin
    Series1.YValues.ValueSource := 'temp3';
    Series2.YValues.ValueSource := 'temp4';
    Series3.YValues.ValueSource := 'flow2';
    Series4.YValues.ValueSource := 'aflow2';

    RbC.Enabled := False;
  end;

  if EquipNo = '04' then
  begin
    Series1.YValues.ValueSource := 'temp5';
    Series2.YValues.ValueSource := 'temp6';
    Series3.YValues.ValueSource := 'flow3';
    Series4.YValues.ValueSource := 'aflow3';

    RbC.Enabled := False;
  end;

  if EquipNo = '05' then
  begin
    Series1.YValues.ValueSource := 'temp7';
    Series2.YValues.ValueSource := 'temp8';
    Series3.YValues.ValueSource := 'flow4';
    Series4.YValues.ValueSource := 'aflow4';

    RbC.Enabled := False;
  end;

  if EquipNo = '06' then
  begin
    Series1.YValues.ValueSource := 'temp9';
    Series2.YValues.ValueSource := 'temp10';
    Series3.YValues.ValueSource := 'flow5';
    Series4.YValues.ValueSource := 'aflow5';

    RbC.Enabled := False;
  end;

  Series1.Legend.Text := LbTemp1Ss.Caption; //'온도센서9';
  Series2.Legend.Text := LbTemp2Ss.Caption; //'온도센서10';
  Series3.Legend.Text := LbFlow1Ss.Caption; //'유량센서5';
  Series4.Legend.Text := '누적' + LbFlow1Ss.Caption; //'유량센서5';
  Series5.Legend.Text := 'COP'; //'COP';

  RbT.Visible := True;
  RbF.Visible := True;
  RbA.Visible := True;

  if RbT.Checked then
    SetRbT
  else if RbF.Checked then
    SetRbF
  else if RbA.Checked then
    SetRbA
  else if RbC.Checked then
  begin
    if EquipNo = '02' then
      SetRbC
    else
    begin
      RbT.Checked := true;
      SetRbT;
    end;
  end;

end;

procedure TTDataF.Set_EcPh(EquipNo: string);
var
  EcPhSensors: TList<TSensorInfo>;
begin
  EcPhSensors := GetSortedSensors(EquipNo, 11);
  try
    SetSensorLabels(LbTemp1Ss, LbTemp2Ss, EcPhSensors);
  finally
    EcPhSensors.Free;
  end;

  LbTemp2Ss.Caption := LbTemp1Ss.Caption;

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
    Series4.Visible := false;
    Series5.Visible := false;

    InitSeriesVisible[0] := true;
    InitSeriesVisible[1] := true;
    InitSeriesVisible[2] := false;
    InitSeriesVisible[3] := false;
    InitSeriesVisible[4] := false;
  end;

  RbT.Visible := False;
  RbF.Visible := False;
  RbA.Visible := False;
  RbC.Visible := False;

  SetupChart;
end;

procedure TTDataF.SetRbF;
begin
  Series1.Visible := False;   LbS1T.Visible := False;   LbS1.Visible := False;
  Series2.Visible := False;   LbS2T.Visible := False;   LbS2.Visible := False;
  Series3.Visible := True;    LbS3T.Visible := True;    LbS3.Visible := True;
  Series4.Visible := False;   LbS4T.Visible := False;   LbS4.Visible := False;
  Series5.Visible := False;   LbS5T.Visible := False;   LbS5.Visible := False;

  LbS3T.Top := 70;    LbS3.Top := 75;

  InitSeriesVisible[0] := false;
  InitSeriesVisible[1] := false;
  InitSeriesVisible[2] := true;
  InitSeriesVisible[3] := false;
  InitSeriesVisible[4] := false;

  SetupChart;
end;

procedure TTDataF.SetRbT;
begin
  Series1.Visible := True;   LbS1T.Visible := True;    LbS1.Visible := True;
  Series2.Visible := True;   LbS2T.Visible := True;    LbS2.Visible := True;
  Series3.Visible := False;  LbS3T.Visible := False;   LbS3.Visible := False;
  Series4.Visible := False;  LbS4T.Visible := False;   LbS4.Visible := False;
  Series5.Visible := False;  LbS5T.Visible := False;   LbS5.Visible := False;

  LbS1T.Top := 70;    LbS1.Top := 75;
  LbS2T.Top := 90;    LbS2.Top := 95;

  InitSeriesVisible[0] := true;
  InitSeriesVisible[1] := true;
  InitSeriesVisible[2] := false;
  InitSeriesVisible[3] := false;
  InitSeriesVisible[4] := False;

  SetupChart;
end;

procedure TTDataF.SetRbA;
begin
  Series1.Visible := False;  LbS1T.Visible := False;   LbS1.Visible := False;
  Series2.Visible := False;  LbS2T.Visible := False;   LbS2.Visible := False;
  Series3.Visible := False;  LbS3T.Visible := False;   LbS3.Visible := False;
  Series4.Visible := True;   LbS4T.Visible := True;    LbS4.Visible := True;
  Series5.Visible := False;  LbS5T.Visible := False;   LbS5.Visible := False;

  LbS4T.Top := 70;    LbS4.Top := 75;

  InitSeriesVisible[0] := False;
  InitSeriesVisible[1] := False;
  InitSeriesVisible[2] := False;
  InitSeriesVisible[3] := True;
  InitSeriesVisible[4] := false;

  SetupChart;
end;

procedure TTDataF.SetRbC;
begin
  Series1.Visible := False;  LbS1T.Visible := False;   LbS1.Visible := False;
  Series2.Visible := False;  LbS2T.Visible := False;   LbS2.Visible := False;
  Series3.Visible := False;  LbS3T.Visible := False;   LbS3.Visible := False;
  Series4.Visible := False;  LbS4T.Visible := False;   LbS4.Visible := False;
  Series5.Visible := True;   LbS5T.Visible := True;    LbS5.Visible := True;

  LbS5T.Top := 70;    LbS5.Top := 75;

  InitSeriesVisible[0] := False;
  InitSeriesVisible[1] := False;
  InitSeriesVisible[2] := False;
  InitSeriesVisible[3] := False;
  InitSeriesVisible[4] := True;

  SetupChart;
end;

procedure TTDataF.RbFClick(Sender: TObject);
begin
  SetRbF;
end;

procedure TTDataF.RbTClick(Sender: TObject);
begin
  SetRbT;
end;

procedure TTDataF.RbAClick(Sender: TObject);
begin
  SetRbA;
end;

procedure TTDataF.RbCClick(Sender: TObject);
begin
  SetRbC;
end;

procedure TTDataF.SpeedButton3Click(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TTDataF.Timer1Timer(Sender: TObject);
begin
  LbTimeT.Caption := FormatDateTime('hh:nn:ss', Now);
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
                    '  b.ec, b.ph, a.cop, a.scal, a.dtemp, a.dflow, a.deng ' +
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
    SetDbgColumn;

    MTbl.SortOrder := 'Rec DESC';
    MTbl.First;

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
                    '  b.ec, b.ph, a.cop, a.scal, a.dtemp, a.dflow, a.deng ' +
                    'FROM t0188001 a LEFT JOIN t0188002 b ON a.rec = b.rec ' +
                    ' WHERE a.rec > :LRec ' +
                    'ORDER BY a.rec DESC ';
        ParamByName('LRec').AsDateTime := LastRec;
        Open;
      end;

//      Label1.Caption := formatdatetime('yy-mm-dd hh:nn:ss',LastRec);
      if Qry1.RecordCount = 0 then exit;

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
    MTbl.First;
    MainF.LogEvent_Direct(etReport, 'TDataF', 'Temp/Flow New Data Appended', '');
  end;

//  MainF.LogEvent_Direct(etDebug, 'EDataF', 'Loaddata 이후LRec', FormatDateTime('yyyy-mm-dd hh:nn:ss', LastRec));
  Dbg1.Invalidate;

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
    LbFLOW1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow1').AsFloat / 10);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFlow1').AsFloat / 1000);

    GetTempAvr(At1, At2, 'Temp1', 'Temp2');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);

    MTbl.Next;
    LbCop.Caption  := FormatFloat('#,##0.0',MTbl.FieldByName('Cop').AsFloat);
    LbSCal.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('SCal').AsFloat);
    LbDtemp.Caption:= FormatFloat('#,##0.0',MTbl.FieldByName('Dtemp').AsFloat);
    LbDFlow.Caption:= FormatFloat('#,##0',  MTbl.FieldByName('Dflow').AsFloat);
    LbDEng.Caption := FormatFloat('#,##0.00',MTbl.FieldByName('DEng').AsFloat);

    MTbl.First;
  end
  else if EquipNo = '03' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp3').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp4').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow2').AsFloat / 10);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFlow2').AsFloat / 1000);

    GetTempAvr(At1, At2, 'Temp3', 'Temp4');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '04' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp5').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp6').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow3').AsFloat / 10);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFlow3').AsFloat / 1000);

    GetTempAvr(At1, At2, 'Temp5', 'Temp6');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '05' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp7').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp8').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow4').AsFloat / 10);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFlow4').AsFloat / 1000);

    GetTempAvr(At1, At2, 'Temp7', 'Temp8');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '06' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp9').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Temp10').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('Flow5').AsFloat / 10);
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


  for i := 1 to Dbg1.Columns.Count - 3 do
  begin
    if i mod 4 = 0 then
      Dbg1.Columns[i].DisplayFormat := '#,##0'
    else
      Dbg1.Columns[i].DisplayFormat := '#,##0.0';
  end;

  MTbl.Fields[21].DisplayLabel := 'EC';
  MTbl.Fields[22].DisplayLabel := 'PH';
  Dbg1.FindFieldColumn('Ec').DisplayFormat := '#,##0.0';
  Dbg1.FindFieldColumn('Ph').DisplayFormat := '#,##0.0';

//  MTbl.Fields[23].DisplayLabel := 'COP';
//  MTbl.Fields[24].DisplayLabel := '공급열량';
  Dbg1.FindFieldColumn('cop').Visible := False;
  Dbg1.FindFieldColumn('scal').Visible := False;
  Dbg1.FindFieldColumn('dtemp').Visible := False;
  Dbg1.FindFieldColumn('dflow').Visible := False;
  Dbg1.FindFieldColumn('deng').Visible := False;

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
        3 : LbS4.Caption := FormatFloat('#,##0',   YVal);
        4 : LbS5.Caption := FormatFloat('#,##0.0', YVal);
      end;
    end;
  end;

  PnDisp.Visible := True;
//  PnDisp.BevelOuter := bvLowered;

  LbS1t.Caption := '---';
  LbS2t.Caption := '---';
  LbS3t.Caption := '---';
  LbS4t.Caption := '---';
  LbS5t.Caption := '---';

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
    LbS4t.Caption := '---';
    LbS5t.Caption := '---';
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
          3: LbS4.Caption := FormatFloat('#,##0',   DBChart1.Series[i].YValue[ValueIndex]);
          4: LbS5.Caption := FormatFloat('#,##0.0', DBChart1.Series[i].YValue[ValueIndex]);
        end;
    end;
  end
  else
  begin
    // 마우스가 어떤 포인트 위에도 없을 때
    LbDt.Caption := '';
    LbS1.Caption := '';  LbS2.Caption := '';  LbS3.Caption := '';  LbS4.Caption := '';   LbS5.Caption := '';
    LbS1t.Caption:= '';  LbS2t.Caption:= '';  LbS3t.Caption:= '';  LbS4t.Caption:= '';   LbS5t.Caption:= '';
    PnDisp.BevelOuter := bvNone;
  end;
end;

procedure TTDataF.DBChart1Scroll(Sender: TObject);
begin
  ImgRet.Visible := true;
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

procedure TTDataF.DbN1Click(Sender: TObject; Button: TNavigateBtn);
begin
  if Button = nbRefresh then
  begin
    // 수동으로 MemTableEh를 다시 채움
    Mtbl.DisableControls;
    try
      LoadData;
    finally
      Mtbl.EnableControls;
    end;
  end;
end;

end.
