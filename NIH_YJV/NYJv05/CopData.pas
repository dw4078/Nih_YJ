unit CopData;

interface

uses
  uEnergyBars,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, VclTee.TeeGDIPlus,
  Data.DB, Vcl.ExtCtrls, Vcl.ComCtrls, VCLTee.TeEngine, VCLTee.TeeProcs,
  VCLTee.Chart, VCLTee.DBChart, Vcl.Imaging.pngimage, Vcl.WinXPanels,
  MemTableDataEh, MemTableEh, DBAccess, Uni, MemDS, DBGridEhGrouping,
  ToolCtrlsEh, DBGridEhToolCtrls, DynVarsEh, Vcl.DBCtrls, Vcl.Buttons, EhLibVCL,
  GridsEh, DBAxisGridsEh, DBGridEh, System.DateUtils, VCLTee.Series, Math,
  System.Threading, System.IOUtils, Vcl.Grids;

type
  TCopF = class(TForm)
    BtnCls: TBitBtn;
    BtnCSV: TBitBtn;
    BtnOutput: TBitBtn;
    Card1: TCard;
    Card3: TCard;
    CardPn: TCardPanel;
    Cdar1: TMonthCalendar;
    DbChart1: TDBChart;
    Dbg1: TDBGridEh;
    DbN1: TDBNavigator;
    EdCsv: TEdit;
    ImgCal: TImage;
    ImgCop1: TImage;
    ImgRet: TImage;
    ImgZoomIn: TImage;
    ImgZoomOut: TImage;
    LbCop: TLabel;
    LbDEng: TLabel;
    LbDFlow: TLabel;
    LbDt: TLabel;
    LbDTemp: TLabel;
    LbDTime: TLabel;
    LbLastData: TLabel;
    LbLastTime: TLabel;
    LbRec: TLabel;
    LbS1: TLabel;
    LbS1T: TLabel;
    LbSCal: TLabel;
    LbTimeT: TLabel;
    Panel1: TPanel;
    Panel2: TPanel;
    PgDta: TLabel;
    PgCop: TLabel;
    PnCsv: TPanel;
    PnCsvTop: TPanel;
    PnDisp: TPanel;
    PnLegend: TPanel;
    Rb60: TRadioButton;
    Rb10: TRadioButton;
    sBtn3: TSpeedButton;
    Timer1: TTimer;
    TimerDisp: TTimer;
    SL10: TFastLineSeries;
    SL1D: TFastLineSeries;
    SB60: TBarSeries;
    SB1D: TBarSeries;
    Timer1H: TTimer;
    LbCop1: TLabel;
    LbDTime1: TLabel;
    LbRec1: TLabel;
    LbSCal1: TLabel;
    LbDTemp1: TLabel;
    LbDFlow1: TLabel;
    LbDEng1: TLabel;
    PgEng: TLabel;
    Card2: TCard;
    GroupBox1: TGroupBox;
    Rb001: TRadioButton;
    Rb002: TRadioButton;
    RB003: TRadioButton;
    GroupBox2: TGroupBox;
    RbD: TRadioButton;
    RbW: TRadioButton;
    RbM: TRadioButton;
    PnPow: TPanel;
    PnEng: TPanel;
    QryE: TUniQuery;
    DsE: TUniDataSource;
    DBChart2: TDBChart;
    Series1: TBarSeries;
    Dbg2: TDBGridEh;
    DbN2: TDBNavigator;
    PnCsvMid: TPanel;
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
    Label4: TLabel;
    LbDayT: TLabel;
    LbPowT: TLabel;
    LbEngT: TLabel;
    LbDay: TLabel;
    LbPow: TLabel;
    LbEng: TLabel;
    LbPowU: TLabel;
    LbEngU: TLabel;
    LbDayU: TLabel;
    RbH: TRadioButton;
    PnCmp: TPanel;
    Chart1: TChart;
    procedure FormCreate(Sender: TObject);
    procedure PgCopClick(Sender: TObject);
    procedure Rb10Click(Sender: TObject);
    procedure Rb60Click(Sender: TObject);
    procedure ImgZoomOutClick(Sender: TObject);
    procedure ImgZoomInClick(Sender: TObject);
    procedure ImgRetClick(Sender: TObject);
    procedure DbChart1Zoom(Sender: TObject);
    procedure DbChart1Scroll(Sender: TObject);
    procedure DbChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure DbChart1ClickSeries(Sender: TCustomChart; Series: TChartSeries;
      ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X,
      Y: Integer);
    procedure ImgCalClick(Sender: TObject);
    procedure TimerDispTimer(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure Cdar1Click(Sender: TObject);
    procedure Timer1HTimer(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnCSVClick(Sender: TObject);
    procedure sBtn3Click(Sender: TObject);
    procedure BtnClsClick(Sender: TObject);
    procedure BtnOutputClick(Sender: TObject);
    procedure RbAllClick(Sender: TObject);
    procedure PnPowClick(Sender: TObject);
    procedure DBChart2MouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure Rb001Click(Sender: TObject);
    procedure RbDClick(Sender: TObject);
    procedure DBChart2ClickSeries(Sender: TCustomChart; Series: TChartSeries;
      ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X,
      Y: Integer);
    procedure DBChart2MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure Chart1ClickSeries(Sender: TCustomChart; Series: TChartSeries;
      ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X,
      Y: Integer);
    procedure Chart1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
  private
    { Private declarations }
    QryN: TUniQuery;
    QryC: TUniQuery;

    MTblB: TMemTableEh;
    MTblL: TMemTableEh;
    MTblB1D: TMemTableEh;
    MTblL1D: TMemTableEh;
    MDsB: TUniDataSource;
    MDsL: TUniDataSource;
    MDsB1D: TUniDataSource;
    MDsL1D: TUniDataSource;
    LastRec10, LastRec60 : TDatetime;

    FYMin, FYMax, FYRange: Double; // Y축 범위 저장
    FXMin, FXMax: Double; // 전체 X축 범위 저장
    F1DayMode : boolean;
    CompMode : boolean;

    procedure LoadInitialData;

    procedure SetLabalBlank;
    procedure StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
    procedure StartTimerAtMinute(TargetMinute: Integer; Timer: TTimer);
    procedure AlignTimerOnce(Sender: TObject);
    procedure InitChart;
    procedure BuildMTblSchemaFrom(Q: TDataSet; M:TMemTableEh);
    procedure AppendQryToMTbl(Q: TDataSet; M:TMemTableEh);
    procedure SetupChart10(SL: TFastLineSeries);
    procedure SetupChart60(SB: TBarSeries);
    procedure SetupChart10_1D(SL: TFastLineSeries);
    procedure SetupChart60_1D(SB: TBarSeries);
    procedure DispData10;
    procedure DispData60;
    procedure AppendIncrements10;
    procedure SetDbgColumn10;
    procedure SetDbgColumn60;
    procedure LoadCalendarDay(ADate: TDatetime);
    function  FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
    procedure LoadHourCop(ADate: TDatetime);
    procedure SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
    procedure GetPowData(TblName, DWM : string);
    procedure BindBarSeries(const IsEnergy: Boolean; const Mode: Char);
    procedure SetupBarChart;

    procedure SetDbgCol_EngD;
    procedure SetDbgCol_EngW;
    procedure SavePowtoCSV;
    procedure ClearPowLabels;
    procedure PnCsvRb_Enable(Tf: boolean);

  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  CopF: TCopF;

implementation

{$R *.dfm}
uses
  DtMdl, YjMain;

const
  DAYS_WINDOW = 5;     // 최근 5일
  X_PAD_RATIO = 0.15;  // X축 오른쪽 여유
  Y_PAD_RATIO = 0.10;  // Y축 상/하 여유
  EPS        = 1e-6;   // SameValue 비교용

{ =============== 내부 유틸 =============== }

function MondayOfLocal(const D: TDate): TDate;
var
  w: Integer;
begin
  // 1=Mon .. 7=Sun
  w := DayOfTheWeek(D);
  Result := IncDay(D, -(w-1));
end;

function AnchorOfChart(Chart: TChart): TDate;
begin
  Result := 0;
  if Chart.Tag <> 0 then
    Result := TDate(Chart.Tag)
  else
    Result := Date;
end;

function LabelToDate_Daily(const L: string; Anchor: TDate): TDate;
begin
  if L = '금일' then Result := Anchor else
  if L = '전일' then Result := IncDay(Anchor, -1) else
  if L = '전주' then Result := IncDay(Anchor, -7) else
  if L = '전월' then Result := IncMonth(Anchor, -1) else
  if L = '전년' then Result := IncYear(Anchor, -1) else
    Result := 0;
end;

function LabelToDate_Weekly(const L: string; Anchor: TDate): TDate;
var base: TDate;
begin
  base := MondayOfLocal(Anchor);
  if L = '금주' then Result := base else
  if L = '전주' then Result := IncDay(base, -7) else
  if L = '전월동주' then Result := MondayOfLocal(IncMonth(Anchor, -1)) else
  if L = '전년동주' then Result := MondayOfLocal(IncYear(Anchor, -1)) else
    Result := 0;
end;

function LabelToDate_Monthly(const L: string; Anchor: TDate): TDate;
var first: TDate;
begin
  first := EncodeDate(YearOf(Anchor), MonthOf(Anchor), 1);
  if L = '금월' then Result := first else
  if L = '전월' then Result := IncMonth(first, -1) else
  if L = '전년동월' then Result := IncYear(first, -1) else
    Result := 0;
end;

function GetLastRecFromDataSet(ds: TDataSet; const FieldName: string = 'Rec'): TDateTime;
var
  bm: TBookmark;
  hadBookmark: Boolean;
begin
  Result := Now;
  if (ds = nil) or (not ds.Active) or ds.IsEmpty then Exit;

  hadBookmark := ds.BookmarkValid(ds.Bookmark);
  if hadBookmark then bm := ds.Bookmark;

  ds.DisableControls;
  try
    ds.Last;  // 쿼리에서 ORDER BY Rec ASC가 되어 있으면 정확
    Result := ds.FieldByName(FieldName).AsDateTime;
  finally
    if hadBookmark then ds.Bookmark := bm;
    ds.EnableControls;
  end;
end;

function GetLatestRecAnyOrder(ds: TDataSet; const FieldName: string = 'Rec'): TDateTime;
var
  bm: TBookmark;
  hadBm: Boolean;
  dtFirst, dtLast: TDateTime;
begin
  Result := 0;
  if (ds = nil) or (not ds.Active) or ds.IsEmpty then Exit;

  hadBm := ds.BookmarkValid(ds.Bookmark);
  if hadBm then bm := ds.Bookmark;

  ds.DisableControls;
  try
    // First의 Rec
    ds.First;
    dtFirst := ds.FieldByName(FieldName).AsDateTime;

    // Last의 Rec
    ds.Last;
    dtLast := ds.FieldByName(FieldName).AsDateTime;

    // 둘 중 최신값
    if dtLast > dtFirst then Result := dtLast else Result := dtFirst;

    if hadBm then ds.Bookmark := bm;
  finally
    ds.EnableControls;
  end;
end;


{ =============== TCopF =============== }

constructor TCopF.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  QryN := TUniQuery.Create(Self); // 역시 Owner는 Self
  QryN.Connection := Dm.Conn1;

  QryC := TUniQuery.Create(Self);
  QryC.Connection := Dm.Conn1;

  // 메모 테이블 + 그리드 바인딩
  MTblB := TMemTableEh.Create(Self);
  MDsB := TUniDataSource.Create(Self);
  MDsB.DataSet := MTblB;

  MTblL := TMemTableEh.Create(Self);
  MDsL := TUniDataSource.Create(Self);
  MDsL.DataSet := MTblL;

  MTblL1D := TMemTableEh.Create(Self);
  MDsL1D := TUniDataSource.Create(Self);
  MDsL1D.DataSet := MTblL1D;

  MTblB1D := TMemTableEh.Create(Self);
  MDsB1D := TUniDataSource.Create(Self);
  MDsB1D.DataSet := MTblB1D;

  Dbg1.DataSource := MDsL;
  DbN1.DataSource := MDsL;
  // UI 초기 정렬 등 기존 코드
  ImgCop1.Align := alClient;

  PnCsv.Left := 935;
  PnCsv.Top := 0;

end;

destructor TCopF.Destroy;
begin
  // 굳이 Free할 필요는 없지만 명시적 해제를 원한다면 다음처럼:
  QryN.Free;
  QryC.Free;

  MTblB.Free;
  MTblL.Free;
  MTblB1D.Free;
  MTblL1D.Free;
  MDsB.Free;
  MDsL.Free;
  MDsB1D.Free;
  MDsL1D.Free;

  inherited Destroy;
end;

procedure TCopF.FormCreate(Sender: TObject);
begin
  if QryE.Connection = nil then QryE.Connection := Dm.Conn1;
  DsE.DataSet := QryE;

  SetLabalBlank;

  LastRec10 := 0;   LastRec60 := 0;
  DtpS.Date := Now - 7;
  DtpE.Date := Now;
  Cdar1.Date:= Now;
  F1DayMode := False;
  CompMode := False;

  Dbg1.Align := alClient;
  Dbg2.Align := alClient;
  Dbn2.Left := Dbn1.Left;
  Dbn2.Top  := Dbn1.Top;

  Chart1.Height := DbChart2.Height;
  Chart1.Width  := DbChart2.Width;
  Chart1.Left   := DbChart2.Left;
  Chart1.Top    := DbChart2.Top;
  Chart1.Visible:= False;

  PgCopClick(PgCop);

  LoadInitialData;
  InitChart;
  Rb10Click(Rb10);

  StartTimerAtSecond(20, TimerDisp);
  StartTimerAtMinute(5, Timer1H);

  CardPn.ActiveCardIndex := 0;
  GetPowData('t0102003', 'H');
  PnPowClick(PnPow);
end;

procedure TCopF.FormDestroy(Sender: TObject);
begin
  TimerDisp.Enabled := False;
  Timer1H.Enabled   := False;
end;

procedure TCopF.GetPowData(tblName, DWM: string);
begin
  // 차트 시리즈 바인딩 완전 해제
  Series1.DataSource := nil;
  Series1.XValues.ValueSource := '';
  Series1.YValues.ValueSource := '';
  // 필요시 시리즈 데이터도 비우려면:
  // Series1.Clear;

  // 그리드도 잠시 분리 (Persistent Columns 있으면 Open 후 자동 재구성 권장)
  Dbg2.DataSource := nil;
  DbN2.DataSource := nil;

  try
    if DWM = 'H' then
    begin
      with QryE do
      begin
        Close;
        SQL.Text :=
          'SELECT hour     AS day, ' +
          ' valid_samples  AS data_cnt, ' +
          ' e_kwh, p_avg_kw_60m AS p_avg_kw, p_avg_kw_obs FROM ' +
          tblName + '_hour ' +
          'WHERE hour >= MAKEDATE(YEAR(CURDATE()), 1) ' +
          'ORDER BY hour';
        Open;   // <-- 여기서 예외나면 아래가 실행되지 않음
      end;
    end
    else if DWM = 'D' then
    begin
      with QryE do
      begin
        Close;
        SQL.Text :=
          'SELECT day, ' +
          ' valid_samples  AS data_cnt, ' +
          ' e_kwh, p_avg_kw_24h AS p_avg_kw, p_avg_kw_obs FROM ' +
          tblName + '_day ' +
          'WHERE day >= MAKEDATE(YEAR(CURDATE()), 1) ' +
          'ORDER BY day';
        Open;   // <-- 여기서 예외나면 아래가 실행되지 않음
      end;
    end
    else if DWM = 'W' then    // else-if 로 분기 명확화
    begin
      with QryE do
      begin
        Close;
        SQL.Text :=
          'SELECT week_start AS day, ' +
          '  COUNT(*)           AS data_cnt, ' +
          '  SUM(e_kwh)         AS e_kwh, ' +
          '  SUM(e_kwh)/(7*24)  AS p_avg_kw, ' +
          '  MAX(p_max_kw)      AS p_peak_kw ' +
          'FROM ( ' +
          '  SELECT DATE_SUB(day, INTERVAL WEEKDAY(day) DAY) AS week_start, ' +
          '         e_kwh, p_max_kw ' +
          'FROM ' + tblName + '_day ' +
          '  WHERE  day >= MAKEDATE(YEAR(CURDATE()), 1) ' +
          ') t ' +
          'GROUP BY week_start ' +
          'ORDER BY week_start';
        Open;
      end;
    end
    else if DWM = 'M' then
    begin
      with QryE do
      begin
        Close;
        SQL.Text :=
          'SELECT m_first AS day, ' +                     // ← DATE 타입
          '  COUNT(*)       AS data_cnt, ' +
          '  SUM(e_kwh)     AS e_kwh, ' +
          '  SUM(e_kwh) / (MIN(month_days) * 24) AS p_avg_kw, ' +
          '  MAX(p_max_kw)  AS p_peak_kw ' +
          'FROM ( ' +
          '  SELECT DATE_SUB(day, INTERVAL DAY(day)-1 DAY) AS m_first, ' +   // 그 달의 1일 (DATE)
          '    e_kwh, p_max_kw, ' +
          '    DAY(LAST_DAY(day))  AS month_days ' +      // 해당 달 총 일수
          'FROM ' + tblName + '_day ' +
          '  WHERE  day >= MAKEDATE(YEAR(CURDATE()), 1) ' +
          ') t ' +
          'GROUP BY m_first ' +
          'ORDER BY m_first';
        Open;
      end;
    end;

    // 여기까지 왔다면 Open 성공
    Dbg2.DataSource := DsE;
    DbN2.DataSource := DsE;

  except
    on E: Exception do begin
      // 실제 오류 원인을 바로 확인
      ShowMessage('GetPowData('+DWM+') SQL 오류: ' + sLineBreak + E.Message);
      Exit;
    end;
  end;
end;

procedure TCopF.Rb001Click(Sender: TObject);
var
  iTag : integer;
  TblName : string;
begin
  iTag := TRadiobutton(Sender).Tag;
  case iTag of
    0 : TblName := 't0102001';
    1 : TblName := 't0102002';
    2 : TblName := 't0102003';
  end;

  if CompMode then
  begin
    TEnergyBars.ClearChart(Chart1);

    if RbD.Checked then
      TEnergyBars.FillBars_Daily(Dm.Conn1, Chart1, TblName + '_day')
    else if RbW.Checked then
      TEnergyBars.FillBars_Weekly(Dm.Conn1, Chart1, TblName + '_day')
    else if RbM.Checked then
      TEnergyBars.FillBars_Monthly(Dm.Conn1, Chart1, TblName + '_day');

    exit;
  end;


  if (iTag >= 0) and (iTag <= 2) then
  begin
    if RbH.Checked then GetPowData(tblName, 'H')
    else if RbD.Checked then GetPowData(tblName, 'D')
    else if RbW.Checked then GetPowData(tblName, 'W')
    else if RbM.Checked then GetPowData(tblName, 'M');
  end;

  if (PnPow.Color = $00FCF2EB)  then
    PnPowClick(PnPow)
  else
    PnPowClick(PnEng);
end;


procedure TCopF.RbDClick(Sender: TObject);
var
  iTag : integer;
  TblName : string;
begin
  iTag := TRadiobutton(Sender).Tag;

  if Rb001.Checked then TblName := 't0102001'
  else if Rb002.Checked then TblName := 't0102002'
  else if Rb003.Checked then TblName := 't0102003';

  if CompMode then
  begin
    TEnergyBars.ClearChart(Chart1);

    case iTag of
      12 : TEnergyBars.FillBars_Daily(Dm.Conn1, Chart1, TblName + '_day');
      13 : TEnergyBars.FillBars_Weekly(Dm.Conn1, Chart1, TblName + '_day');
      14 : TEnergyBars.FillBars_Monthly(Dm.Conn1, Chart1, TblName + '_day');
    end;

    exit;
  end;

  case iTag of
    11 : GetPowData(tblName, 'H');
    12 : GetPowData(tblName, 'D');
    13 : GetPowData(tblName, 'W');
    14 : GetPowData(tblName, 'M');
  end;

  if (PnPow.Color = $00FCF2EB)  then
    PnPowClick(PnPow)
  else
    PnPowClick(PnEng);
end;

procedure TCopF.PnPowClick(Sender: TObject);
var
  Pn: TPanel;
  Mode: Char;
  isEnergy: Boolean;
  TblName : string;
begin
  CompMode := False;
  PgDta.Visible := True;
  Pn := TPanel(Sender);

  // 패널 색/폰트 처리
  PnPow.Color := clBtnFace;
  PnPow.Font.Name := '나눔스퀘어OTF';
  PnEng.Color := clBtnFace;
  PnEng.Font.Name := '나눔스퀘어OTF';
  PnCmp.Color := clBtnFace;
  PnCmp.Font.Name := '나눔스퀘어OTF';

  Pn.Color := $00FCF2EB;
  Pn.Font.Name := '나눔스퀘어OTF ExtraBold';

  if Pn = PnCmp then
  begin
    if CompMode then  Exit; // 연속해서 누른 경우

    PgDta.Visible := False;
    CompMode := True;       // Chart1 사용

    Chart1.Tag := Trunc(Date);  // 기준일자

    Chart1.Visible := True;
    Chart1.Title.Text.Clear;
    Chart1.Title.Text.Add('평균전력/에너지 비고');
    DBChart2.Visible := False;
    RbH.Visible := False;

    if Rb001.Checked then TblName := 't0102001_day'
    else if Rb002.Checked then TblName := 't0102002_day'
    else TblName := 't0102003_day';


    if RbH.Checked or RbD.Checked then
    begin
      RbD.Checked := true;

      TEnergyBars.ClearChart(Chart1);
      TEnergyBars.FillBars_Daily(Dm.Conn1, Chart1, TblName);
    end
    else if RbW.Checked then
    begin
      TEnergyBars.ClearChart(Chart1);
      TEnergyBars.FillBars_Weekly(Dm.Conn1, Chart1, TblName);
    end
    else if RbM.Checked then
    begin
      TEnergyBars.ClearChart(Chart1);
      TEnergyBars.FillBars_Monthly(Dm.Conn1, Chart1, TblName);
    end;

  end
  else
  begin
    DBChart2.Visible := True;
    Chart1.Visible   := False;
    RbH.Visible := True;

    Dbg2.DataSource := DsE;
    DbN2.DataSource := DsE;

    // 현재 모드 결정
    if RbH.Checked then Mode := 'H'
    else if RbD.Checked then Mode := 'D'
    else if RbW.Checked then Mode := 'W'
    else Mode := 'M';

    // 패널에 따라 에너지/전력 선택
    isEnergy := (Pn = PnEng);

    // ★ 직전에 Comp 모드였다면, 또는 안전하게 항상, 현재 라디오 상태로 데이터 재조회
    if Rb001.Checked then TblName := 't0102001'
    else if Rb002.Checked then TblName := 't0102002'
    else TblName := 't0102003';

    GetPowData(TblName, Mode);      // ← 반드시 재오픈

    // 이후 기존 로직
    BindBarSeries(isEnergy, Mode);
    Series1.CheckDataSource;        // ← 바인딩 후 강제 갱신
    SetupBarChart;
    if RbH.Checked or RbD.Checked  then SetDbgCol_EngD else SetDbgCol_EngW;


{    // 모드에 맞춰 올바른 Y필드로 바인딩
    BindBarSeries(isEnergy, Mode);

    // 축/막대/라벨 등 세팅
    SetupBarChart;

    if RbH.Checked or RbD.Checked  then SetDbgCol_EngD
    else SetDbgCol_EngW; }
  end;

end;


procedure TCopF.BindBarSeries(const IsEnergy: Boolean; const Mode: Char);
var
  yField: string;
begin
  Series1.Marks.Visible := False;

  // 모드별 Y필드 결정
  if IsEnergy then
    yField := 'e_kwh'
  else
  begin
    case UpCase(Mode) of
      'D': yField := 'p_avg_kw_obs';   // 일별: 관측시간 평균
      'W', 'M': yField := 'p_avg_kw'; // 주/월: 24h 기준 평균
    else
      yField := 'p_avg_kw_obs';
    end;
  end;

  // 안전장치: 해당 필드가 실제 있을 때만 바인딩, 아니면 메시지 + 대체
  if QryE.FindField(yField) = nil then
  begin
    ShowMessage(Format('결과셋에 "%s" 필드가 없습니다. 에너지(e_kwh)로 대체합니다.', [yField]));
    yField := 'e_kwh';
  end;

  // 데이터 바인딩
  Series1.DataSource := QryE;
  Series1.XValues.ValueSource := 'day';
  Series1.XValues.DateTime := True;
  Series1.YValues.ValueSource := yField;

  If IsEnergy Then
    DBChart2.Title.Text.Text := 'Energy (kWh)'
  else
    DBChart2.Title.Text.Text :=  'Avg Power (kW)';

  // 차트 상호작용 기본값
  DbChart2.AllowZoom := True;
  DBChart2.Zoom.Direction := tzdBoth;
  DBChart2.ZoomWheel := pmwNormal;
  DbChart2.AllowPanning := pmBoth;
  DbChart2.BottomAxis.Automatic := True;
  DbChart2.LeftAxis.Automatic   := True;

  Series1.AutoBarSize := True;
end;


procedure TCopF.SetupBarChart;
var
  ds: TDataSet; bm: TBookmark;
  EndX, StartX: TDateTime;
  XPad, YPad, yMin, yMax, yVal, rng: Double;
  i, cnt, needBars: Integer;
  Mode: Char;
  endMonthFirst : tdatetime;
begin
  if not Assigned(Series1) then Exit;
  if (Series1.Count = 0) or (QryE.IsEmpty) then Exit;

  if RbH.Checked then Mode := 'H'
  else if RbD.Checked then Mode := 'D'
  else if RbW.Checked then Mode := 'W'
  else if RbM.Checked then Mode := 'M';

  Series1.AutoBarSize := False;

  // 1) 모드별 표시 개수
  case UpCase(Mode) of
    'H': needBars := 48;   // 시간: 48시간
    'D': needBars := 30;   // 일간: 30일
    'W': needBars := 15;   // 주간: 15주
    'M': needBars := 12;   // 월간: 12개월
  else
    needBars := 30;
  end;

  // 2) 최신 X
  ds := QryE;
  ds.DisableControls;
  try
    bm := ds.GetBookmark;
    try
      ds.Last;
      EndX := ds.FieldByName('day').AsDateTime;   // D/W/M 모두 AS day 로 통일 권장
    finally
      ds.GotoBookmark(bm);
      ds.FreeBookmark(bm);
    end;
  finally
    ds.EnableControls;
  end;

  // 3) 창 시작 계산 (오른쪽 끝 정렬)
  case UpCase(Mode) of
    'H': StartX := IncHour(EndX, -(needBars-1));            // N시간
    'D': StartX := IncDay(EndX, -(needBars-1));             // N일
    'W': StartX := IncDay(EndX, -(needBars*7 - 1));         // N주 = 7*N일
    'M': begin
           // N개월: EndX가 월 첫날이 아닐 수 있으니 월 기준으로 잡기
           // EndX가 속한 월의 1일을 구해 그로부터 (N-1)개월 전으로
           endMonthFirst := EncodeDate(YearOf(EndX), MonthOf(EndX), 1);
           StartX := IncMonth(endMonthFirst, -(needBars-1));
         end;
  end;

  // 4) X 우측 패딩
  XPad := (EndX - StartX) * 0.10;

  // 5) Y 전체 범위
  yMin := MaxDouble; yMax := -MaxDouble;
  cnt := Series1.Count;
  for i := 0 to cnt - 1 do
  begin
    yVal := Series1.YValue[i];
    if IsNaN(yVal) then Continue;
    if yVal < yMin then yMin := yVal;
    if yVal > yMax then yMax := yVal;
  end;

  if (yMin = MaxDouble) or (yMax = -MaxDouble) then
  begin
    yMin := 0;
    yMax := 1;
  end
  else if SameValue(yMin, yMax) then
  begin
    yMin := yMin - 1;
    yMax := yMax + 1;
  end;

  if (Mode = 'W') or  (Mode = 'M') then
  begin
    if yMin > 0 then yMin := 0;
  end;;

  rng := yMax - yMin; YPad := rng * 0.10;

  // 6) 축 적용
  DBChart2.BottomAxis.Automatic := False;
  DBChart2.LeftAxis.Automatic   := False;
  DBChart2.BottomAxis.SetMinMax(StartX, EndX + XPad);
  DBChart2.LeftAxis.SetMinMax(yMin - YPad, yMax + YPad);

  // 7) 라벨/증분/막대폭
  DBChart2.BottomAxis.LabelStyle     := talValue;
  DBChart2.BottomAxis.ExactDateTime  := True;
  case UpCase(Mode) of
    'H': begin
           DBChart2.BottomAxis.DateTimeFormat := 'mm-dd HH:mm';
           DBChart2.BottomAxis.Increment := 1.0 / 24 ;        // 1시간 간격
           Series1.BarWidthPercent := 70;
         end;
    'D': begin
           DBChart2.BottomAxis.DateTimeFormat := 'mm-dd';
           DBChart2.BottomAxis.Increment := 1.0;        // 1일 간격
           Series1.BarWidthPercent := 90;
         end;
    'W': begin
           DBChart2.BottomAxis.DateTimeFormat := 'mm-dd';
           DBChart2.BottomAxis.Increment := 7.0;        // 1주 간격
           Series1.BarWidthPercent := 50;
         end;
    'M': begin
           DBChart2.BottomAxis.DateTimeFormat := 'yy-mm';
           {$IF Declared(DateTimeStep)}
             DBChart2.BottomAxis.Increment := DateTimeStep[dtOneMonth];
           {$ELSE}
             DBChart2.BottomAxis.Increment := 30.0;     // 근사
           {$IFEND}
           Series1.BarWidthPercent := 15;
         end;
  end;

  // 막대 폭: 표시 개수 적을수록 넓게
//  Series1.BarWidthPercent := EnsureRange(Round(900 / Max(needBars,1)), 40, 90);

  DBChart2.Repaint;
end;

procedure TCopF.SetLabalBlank;
begin
  LbCop.Caption  := '';  LbDEng.Caption := '';  LbDFlow.Caption:= '';
  LbDt.Caption   := '';  LbDTemp.Caption:= '';  LbDTime.Caption:= '';
  LbRec.Caption  := '';  LbS1.Caption   := '';  LbS1T.Caption  := '';
  LbSCal.Caption := '';  LbTimeT.Caption:= '';
  LbLastTime.Caption := '';

  //Eng
  ClearPowLabels;

  LbCop1.top  := LbCop.top;      LbCop1.Left  := LbCop.Left;
  LbDTime1.top:= LbDTime.top;    LbDTime1.Left:= LbDTime.Left;
  LbRec1.top  := LbRec.top;      LbRec1.Left  := LbRec.Left;
  LbSCal1.top := LbSCal.top;     LbSCal1.Left := LbSCal.Left;
  LbDTemp1.top:= LbDTemp.top;    LbDTemp1.Left:= LbDTemp.Left;
  LbDFlow1.top:= LbDFlow.top;    LbDFlow1.Left:= LbDFlow.Left;
  LbDEng1.top := LbDEng.top;     LbDEng1.Left := LbDEng.Left;

  LbCop1.BringToFront;           LbCop1.Visible := False;
  LbDTime1.BringToFront;         LbDTime1.Visible := False;
  LbRec1.BringToFront;           LbRec1.Visible := False;
  LbSCal1.BringToFront;          LbSCal1.Visible := False;
  LbDTemp1.BringToFront;         LbDTemp1.Visible := False;
  LbDFlow1.BringToFront;         LbDFlow1.Visible := False;
  LbDEng1.BringToFront;          LbDEng1.Visible := False;

end;

procedure TCopF.ClearPowLabels;
begin
  LbDayT.Caption := '';   LbDay.Caption := '';   LbDayU.Caption := '';
  LbPowT.Caption := '';   LbPow.Caption := '';   LbPowU.Caption := '';
  LbEngT.Caption := '';   LbEng.Caption := '';   LbEngU.Caption := '';
end;

procedure TCopF.AlignTimerOnce(Sender: TObject);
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

procedure TCopF.StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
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

procedure TCopF.StartTimerAtMinute(TargetMinute: Integer; Timer: TTimer);
var
  nowT, targetT: TDateTime;
  msUntil: Cardinal;
  alignTimer: TTimer;
begin
  if (TargetMinute < 0) or (TargetMinute > 59) then
    raise Exception.Create('TargetMinute must be 0..59');

  nowT := Now;
  if MinuteOf(nowT) < TargetMinute then
    targetT := RecodeTime(nowT, HourOf(nowT), TargetMinute, 0, 0)
  else
    targetT := RecodeTime(IncHour(nowT, 1), HourOf(IncHour(nowT, 1)), TargetMinute, 0, 0);

  msUntil := MilliSecondsBetween(nowT, targetT);
  if msUntil = 0 then msUntil := 1;

  Timer.Enabled := False;
  Timer.Interval := 60*60*1000; // 이후 매시간 반복

  alignTimer := TTimer.Create(Self);
  alignTimer.Interval := msUntil;
  alignTimer.Tag := NativeInt(Timer); // Target 타이머를 Tag에 저장
  alignTimer.OnTimer := AlignTimerOnce; // AlignTimerOnce 사용
  alignTimer.Enabled := True;
end;

function TCopF.FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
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

function FindRecordByDateTime(Table: TDataSet; FieldName: string; TargetDate: TDateTime): Boolean;
var
  Tolerance: Double;
begin
  Result := False;
  Tolerance := 1 / (24 * 3600 * 1000); // 1밀리초 허용 오차
  Table.First;
  while not Table.Eof do
  begin
    if Abs(Table.FieldByName(FieldName).AsDateTime - TargetDate) < Tolerance then
    begin
      Result := True;
      Exit;
    end;
    Table.Next;
  end;
end;

procedure TCopF.DbChart1ClickSeries(Sender: TCustomChart; Series: TChartSeries;
  ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  XVal, YVal: Double;
  i, idx: Integer;
  MTbl_Sel : TMemTableEh;
begin
  if Series = SL1D then MTbl_Sel  := MTblL1D
  else if Series = SB1D then MTbl_Sel  := MTblB1D
  else if Series = SL10 then MTbl_Sel  := MTblL
  else if Series = SB60 then MTbl_Sel  := MTblB;

  XVal := Series.XValue[ValueIndex];
  LbDt.Caption := FormatDateTime('mm-dd HH:nn', Series.XValue[ValueIndex]);

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin

    if not DBChart1.Series[i].Visible then Continue;

    idx := FindIndexByX(DBChart1.Series[i], XVal);
    if idx <> -1 then
    begin
      YVal := DBChart1.Series[i].YValue[idx];
      LbS1.Caption := FormatFloat('#,##0.0', YVal);

      if FindRecordByDateTime(MTbl_Sel, 'Rec', XVal) then
      begin
        LbCop1.Visible  := True;   LbCop.Visible  := False;
        LbDTime1.Visible:= True;   LbDTime.Visible:= False;
        LbRec1.Visible  := True;   LbRec.Visible  := False;
        LbSCal1.Visible := True;   LbSCal.Visible := False;
        LbDTemp1.Visible:= True;   LbDTemp.Visible:= False;
        LbDFlow1.Visible:= True;   LbDFlow.Visible:= False;
        LbDEng1.Visible := True;   LbDEng.Visible := False;

        LbCop1.Caption  := FormatFloat('#,##0.0',MTbl_Sel.FieldByName('COP').AsFloat);
        LbSCal1.Caption := FormatFloat('#,##0.0',MTbl_Sel.FieldByName('SCAL').AsFloat);
        LbDEng1.Caption := FormatFloat('#,##0.0',MTbl_Sel.FieldByName('DENG').AsFloat);
        LbDFlow1.Caption:= FormatFloat('#,##0.0',MTbl_Sel.FieldByName('DFLOW').AsFloat);
        LbDTemp1.Caption:= FormatFloat('#,##0.0',MTbl_Sel.FieldByName('DTEMP').AsFloat);
        LbDTime1.Caption:= FormatFloat('#,##0.0',MTbl_Sel.FieldByName('DTIME').AsFloat);
        LbRec1.Caption  := FormatDateTime('yy-mm-dd hh:nn:ss', MTbl_Sel.FieldByName('Rec').AsDatetime);
      end
      else
      begin
        LbCop1.Visible  := False;   LbCop.Visible  := True;
        LbDTime1.Visible:= False;   LbDTime.Visible:= True;
        LbRec1.Visible  := False;   LbRec.Visible  := True;
        LbSCal1.Visible := False;   LbSCal.Visible := True;
        LbDTemp1.Visible:= False;   LbDTemp.Visible:= True;
        LbDFlow1.Visible:= False;   LbDFlow.Visible:= True;
        LbDEng1.Visible := False;   LbDEng.Visible := True;
      end;
    end;
  end;

  PnDisp.Visible := True;
  LbS1t.Caption := '---';

end;

procedure TCopF.DbChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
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
    LbS1t.Caption := '---';
    LbDt.Caption := FormatDateTime('mm-dd HH:nn', XVal);

    for i := 0 to DBChart1.SeriesCount - 1 do
    begin
      if not DBChart1.Series[i].Visible then Continue;

      ValueIndex := FindIndexByX(DBChart1.Series[i], XVal); // 아래 함수 사용

      if ValueIndex <> -1 then
        LbS1.Caption := FormatFloat('#,##0.0', DBChart1.Series[i].YValue[ValueIndex]);
    end;

  end
  else
  begin
    // 마우스가 어떤 포인트 위에도 없을 때
    LbDt.Caption := '';
    LbS1.Caption := '';
    LbS1t.Caption:= '';
    PnDisp.BevelOuter := bvNone;

    LbCop1.Visible  := False;   LbCop.Visible  := True;
    LbDTime1.Visible:= False;   LbDTime.Visible:= True;
    LbRec1.Visible  := False;   LbRec.Visible  := True;
    LbSCal1.Visible := False;   LbSCal.Visible := True;
    LbDTemp1.Visible:= False;   LbDTemp.Visible:= True;
    LbDFlow1.Visible:= False;   LbDFlow.Visible:= True;
    LbDEng1.Visible := False;   LbDEng.Visible := True;

  end;
end;


procedure TCopF.DBChart2ClickSeries(Sender: TCustomChart; Series: TChartSeries;
  ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  XVal, YVal: Double;
  i, idx: Integer;
  MTbl_Sel : TMemTableEh;
begin
  LbDayT.Caption := '날짜';
  LbPowT.Caption := '사용전력';
  LbEngT.Caption := '사용에너지';

  XVal := Series.XValue[ValueIndex];
  LbDay.Caption := FormatDateTime('yy-mm-dd', XVal);

  if RbD.Checked then LbDayU.Caption := '(일간)';
  if RbW.Checked then LbDayU.Caption := '(주간)';
  if RbM.Checked then LbDayU.Caption := '(월간)';

  QryE.First;
  if QryE.Locate('day', Xval, [])then
  begin
    LbPow.Caption  := FormatFloat('#,##0.00',QryE.FieldByName('p_avg_kw').AsFloat);
    LbEng.Caption  := FormatFloat('#,##0.00',QryE.FieldByName('e_kwh').AsFloat);
    LbPowU.Caption := 'kW';
    LbEngU.Caption := 'kWh';
  end;

end;

procedure TCopF.DBChart2MouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
var
  Series: TChartSeries;
  ValueIndex: Integer;
begin
  // 차트의 모든 시리즈를 확인
  for Series in DBChart2.SeriesList do
  begin
    ValueIndex := Series.GetCursorValueIndex;
    if ValueIndex >= 0 then
    begin
      // 마우스가 시리즈 위에 있으면 라벨을 유지하거나 업데이트
      Exit; // 시리즈 위에 있으므로 라벨을 지우지 않고 종료
    end;
  end;

  ClearPowLabels;
end;


procedure TCopF.DBChart2MouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
 if WheelDelta > 0 then
    DbChart2.ZoomPercent(110)   // 줌인
  else
    DbChart2.ZoomPercent(90);   // 줌아웃
  Handled := True;
end;


procedure TCopF.DbChart1Scroll(Sender: TObject);
begin
  ImgRet.Visible := true;
end;

procedure TCopF.DbChart1Zoom(Sender: TObject);
begin
  ImgRet.Visible := true;
end;

procedure GetVisibleSeriesRangeWithPad(
  Chart: TDBChart;
  out XMin, XMax, YMin, YMax: Double;
  out HasData: Boolean);
var
  i: Integer;
  S: TChartSeries;
  vxMin, vxMax, vyMin, vyMax, xRange, yRange: Double;
begin
  XMin :=  MaxDouble;  XMax := -MaxDouble;
  YMin :=  MaxDouble;  YMax := -MaxDouble;
  HasData := False;

  for i := 0 to Chart.SeriesCount - 1 do
  begin
    S := Chart.Series[i];
    if (S = nil) or (not S.Active) or (not S.Visible) or (S.Count = 0) then
      Continue;

    vxMin := S.XValues.MinValue;
    vxMax := S.XValues.MaxValue;
    vyMin := S.YValues.MinValue;
    vyMax := S.YValues.MaxValue;

    if vxMin < XMin then XMin := vxMin;
    if vxMax > XMax then XMax := vxMax;
    if vyMin < YMin then YMin := vyMin;
    if vyMax > YMax then YMax := vyMax;

    HasData := True;
  end;

  if HasData then
  begin
    xRange := XMax - XMin;
    yRange := YMax - YMin;

    // X: 우측만 15% 여유
    if xRange > 0 then
      XMax := XMax + xRange * X_PAD_RATIO;

    // Y: 위/아래 각각 10% 여유
    if yRange > 0 then
    begin
      YMin := YMin - yRange * Y_PAD_RATIO;
      YMax := YMax + yRange * Y_PAD_RATIO;
    end
    else
    begin
      // yRange=0 보호(수평선 등)
      YMin := YMin - 1;
      YMax := YMax + 1;
    end;
  end;
end;

// 허용 구간 안으로 "폭을 유지"하며 대칭 보정
procedure ClampSymmetric(var AMin, AMax: Double; const AllowedMin, AllowedMax: Double);
var
  W: Double;
begin
  W := AMax - AMin;
  if W <= 0 then Exit;

  if AMin < AllowedMin then
  begin
    AMin := AllowedMin;
    AMax := AMin + W;
  end;
  if AMax > AllowedMax then
  begin
    AMax := AllowedMax;
    AMin := AMax - W;
  end;
end;



// === 줌인 ===
procedure TCopF.ImgCalClick(Sender: TObject);
begin
  ImgRet.Visible := True;
  ImgCal.Visible := False;

  Cdar1.Top := 560;
  Cdar1.Left := PnLegend.Left;
  Cdar1.Visible := True;
end;

procedure TCopF.Cdar1Click(Sender: TObject);
begin
  F1DayMode := True;
  LoadCalendarDay(Cdar1.Date);

  SL10.Visible := False;
  SB60.Visible := False;
  SL1D.Visible := False;
  SB1D.Visible := False;

  if Rb10.Checked then begin
    Dbg1.DataSource := MDsL1D;
    DbN1.DataSource := MDsL1D;

    SL1D.CheckDataSource;
    SL1D.Visible := True;
    SetupChart10_1D(SL1D);

    SetDbgColumn10; //(MTblL1D);
  end
  else if Rb60.Checked then begin
    Dbg1.DataSource := MDsB1D;
    DbN1.DataSource := MDsB1D;

    SB1D.CheckDataSource;
    SB1D.Visible := True;
    SetupChart60_1D(SB1D);

    SetDbgColumn60; //(MTblB1D);
  end

end;


procedure TCopF.Chart1ClickSeries(Sender: TCustomChart; Series: TChartSeries;
  ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  xv, yv: Double;
  lbl: string;
  anchor, d: TDate;
begin
  if TEnergyBars.TryGetPoint(Series, ValueIndex, xv, yv, lbl) then
  begin
    anchor := AnchorOfChart(Chart1);

    if RbD.Checked then
      d := LabelToDate_Daily(lbl, anchor)
    else if RbW.Checked then
      d := LabelToDate_Weekly(lbl, anchor)
    else // RbM
      d := LabelToDate_Monthly(lbl, anchor);


    LbDayT.Caption := '날짜';

    if (d <> 0) then
    begin
      if RbW.Checked then
        LbDay.Caption := FormatDateTime('yy-mm-dd', d) + ' ~ ' +
                         FormatDateTime('yy-mm-dd', IncDay(d, 6))
      else if RbM.Checked then
        LbDay.Caption := FormatDateTime('yy-mm-dd', d) + ' ~ ' +
                         FormatDateTime('yy-mm-dd', IncDay(IncMonth(d,1), -1))
      else
        LbDay.Caption := FormatDateTime('yy-mm-dd', d);
    end
    else
      LbDay.Caption := lbl; // 혹시 매핑 실패 시 라벨 그대로
//    LbDay.Caption := FormatDateTime('yy-mm-dd', xv);


    if Series.Title = '평균전력' then
    begin
      LbPowT.Caption := '평균전력';
      LbEngT.Caption := '';
      LbPow.Caption  := FormatFloat('#,##0.00', yv);
      LbEng.Caption  := '';
    end;

    if Series.Title = '에너지' then
    begin
      LbPowT.Caption := '';
      LbEngT.Caption := '에너지';
      LbPow.Caption  := '';
      LbEng.Caption  := FormatFloat('#,##0.00', yv);
    end;

    if RbD.Checked then LbdayU.Caption := '(일간)'
    else if RbW.Checked then LbdayU.Caption := '(주간)'
    else if RbM.Checked then LbdayU.Caption := '(월간)';

    // 원하는 방식으로 전달/표시
//    ShowMessage(Format('[%s] Index=%d  X=%.3f  Y=%.3f  Label=%s',
//      [Series.Title, ValueIndex, xv, yv, lbl]));
    // 또는 호출자/로그/외부 콜백 등으로 넘기기
  end;
end;

procedure TCopF.Chart1MouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
var
  Series: TChartSeries;
  ValueIndex: Integer;
begin
  // 차트의 모든 시리즈를 확인
  for Series in Chart1.SeriesList do
  begin
    ValueIndex := Series.GetCursorValueIndex;
    if ValueIndex >= 0 then
    begin
      // 마우스가 시리즈 위에 있으면 라벨을 유지하거나 업데이트
      Exit; // 시리즈 위에 있으므로 라벨을 지우지 않고 종료
    end;
  end;

  ClearPowLabels;
end;

procedure TCopF.ImgRetClick(Sender: TObject);
var
  i : integer;
begin
  ImgCal.Visible:= True;
  ImgRet.Visible:= False;
  Cdar1.Visible := False;

  SL10.Visible := False;
  SB60.Visible := False;
  SL1D.Visible := False;
  SB1D.Visible := False;

  // 22개 본문 시리즈 복원
  if F1DayMode then
    F1DayMode := False;

  if Rb10.Checked then
  begin
    Dbg1.DataSource := MDsL;
    DbN1.DataSource := MDsL;

    SL10.Visible := True;
    SetupChart10(SL10);

    SetDbgColumn10; //(MTblL);
    DispData10;
  end
  else if Rb60.Checked then
  begin
    Dbg1.DataSource := MDsB;
    DbN1.DataSource := MDsB;

    SB60.Visible := True;
    SetupChart60(SB60);

    DispData60;
    SetDbgColumn60; //(MTblB);
  end;
end;

procedure TCopF.ImgZoomInClick(Sender: TObject);
const
  FACTOR = 0.90; // 90%로 좁힘(줌인)
var
  curMin, curMax, curRange, newRange, half, center: Double;
  allowXMin, allowXMax, allowYMin, allowYMax: Double;
  hasData: Boolean;
begin
  ImgRet.Visible := True;

  // 현재 X 범위
  curMin := DBChart1.Axes.Bottom.Minimum;
  curMax := DBChart1.Axes.Bottom.Maximum;
  curRange := curMax - curMin;
  if curRange <= 0 then Exit;

  // 보이는 시리즈 전체 범위를 패딩 포함으로 계산(허용 구간)
  GetVisibleSeriesRangeWithPad(DBChart1, allowXMin, allowXMax, allowYMin, allowYMax, hasData);
  if (not hasData) or (allowXMax <= allowXMin) then Exit;

  // 중심 기준으로 새 범위 계산
  center   := (curMin + curMax) / 2;
  newRange := curRange * FACTOR;
  if newRange <= 0 then Exit;

  half   := newRange / 2;
  curMin := center - half;
  curMax := center + half;

  // 허용 구간 내에서 대칭 클램프
  ClampSymmetric(curMin, curMax, allowXMin, allowXMax);

  DBChart1.Axes.Bottom.Automatic := False;
  DBChart1.Axes.Bottom.SetMinMax(curMin, curMax);

  // Y축은 헤드룸 포함 허용 구간을 그대로 고정(원하시면 생략 가능)
  DBChart1.Axes.Left.Automatic := False;
  DBChart1.Axes.Left.SetMinMax(allowYMin, allowYMax);
end;

// === 줌아웃 ===
procedure TCopF.ImgZoomOutClick(Sender: TObject);
const
  FACTOR = 1.10; // 110%로 넓힘(줌아웃)
var
  curMin, curMax, curRange, newRange, half, center: Double;
  allowXMin, allowXMax, allowYMin, allowYMax, allowXRange: Double;
  hasData: Boolean;
begin
  ImgRet.Visible := True;

  // 현재 X 범위
  curMin := DBChart1.Axes.Bottom.Minimum;
  curMax := DBChart1.Axes.Bottom.Maximum;
  curRange := curMax - curMin;
  if curRange <= 0 then Exit;

  // 보이는 시리즈 전체 범위를 패딩 포함으로 계산(허용 구간)
  GetVisibleSeriesRangeWithPad(DBChart1, allowXMin, allowXMax, allowYMin, allowYMax, hasData);
  if (not hasData) or (allowXMax <= allowXMin) then Exit;

  allowXRange := allowXMax - allowXMin;

  // 새 범위
  newRange := curRange * FACTOR;

  // 새 범위가 허용 범위를 넘으면 곧바로 "헤드룸 포함 전체"로 복귀
  if (allowXRange > 0) and (newRange >= allowXRange) then
  begin
    DBChart1.Axes.Bottom.Automatic := False;
    DBChart1.Axes.Bottom.SetMinMax(allowXMin, allowXMax);

    DBChart1.Axes.Left.Automatic := False;
    DBChart1.Axes.Left.SetMinMax(allowYMin, allowYMax);
    Exit;
  end;

  // 중심 기준으로 새 범위 배치
  center := (curMin + curMax) / 2;
  half   := newRange / 2;
  curMin := center - half;
  curMax := center + half;

  // 허용 구간 내로 대칭 클램프
  ClampSymmetric(curMin, curMax, allowXMin, allowXMax);

  DBChart1.Axes.Bottom.Automatic := False;
  DBChart1.Axes.Bottom.SetMinMax(curMin, curMax);

  // Y축은 헤드룸 포함 허용 구간을 그대로 고정(원하시면 생략 가능)
  DBChart1.Axes.Left.Automatic := False;
  DBChart1.Axes.Left.SetMinMax(allowYMin, allowYMax);
end;

procedure TCopF.InitChart;
begin
  // ── 줌/팬(휠로 X축만 줌) ─────────────────────────────────────────
  DBChart1.Zoom.Allow      := True;
  DBChart1.Zoom.MouseWheel := pmwNormal;
  DBChart1.Zoom.Direction  := tzdHorizontal;   // X만 줌
  DBChart1.AllowPanning    := pmHorizontal;    // 수평만 패닝

  // ── 공통 외형 ─────────────────────────────────────────────────────
  DBChart1.View3D        := False;
  DBChart1.Legend.Visible:= False;
  DBChart1.Title.Text.Clear;

  // ── SL10 (Line) ───────────────────────────────────────────────────
  SL10.DataSource := MTblL;
  SL10.XValues.ValueSource := 'Rec';
  SL10.XValues.DateTime    := True;
  SL10.MandatoryValueList.ValueSource := 'COP';
  SL10.TreatNulls := tnSkip;
  SL10.Marks.Visible := False;
  SL10.SeriesColor := clGreen;
  SL10.Pen.Width   := 2;

  // ── SL1D (Line) ───────────────────────────────────────────────────
  SL1D.DataSource := MTblL1D;
  SL1D.XValues.ValueSource := 'Rec';
  SL1D.XValues.DateTime    := True;
  SL1D.MandatoryValueList.ValueSource := 'COP';
  SL1D.TreatNulls := tnSkip;
  SL1D.Marks.Visible := False;
  SL1D.SeriesColor := clGreen;
  SL1D.Pen.Width   := 2;

  // ── SB60 (Bar) ────────────────────────────────────────────────────
  SB60.DataSource := MTblB;
  SB60.XValues.ValueSource := 'Rec';
  SB60.XValues.DateTime    := True;
  SB60.MandatoryValueList.ValueSource := 'COP';
  SB60.TreatNulls := tnSkip;
  SB60.Marks.Visible := False;
  SB60.SeriesColor := clGreen;
  SB60.Pen.Width   := 2;
  SB60.ColorEachPoint := False; // 한 색상 유지
  SB60.MultiBar := mbNone;
  SB60.BarWidthPercent := 120; // 70;   // 필요 시 조정
//  SB60.XValues.Order := loAscending;

  // ── SB1D (Bar) ────────────────────────────────────────────────────
  SB1D.DataSource := MTblB1D;
  SB1D.XValues.ValueSource := 'Rec';
  SB1D.XValues.DateTime    := True;
  SB1D.MandatoryValueList.ValueSource := 'COP';
  SB1D.TreatNulls := tnSkip;
  SB1D.Marks.Visible := False;
  SB1D.SeriesColor := clGreen;
  SB1D.Pen.Width   := 2;
  SB1D.ColorEachPoint := False; // 한 색상 유지
  SB1D.MultiBar := mbNone;
  SB1D.BarWidthPercent := 80; // 70;   // 필요 시 조정

  // 바인딩 직후 1회 갱신(안전)
  SL10.CheckDataSource;
  SB60.CheckDataSource;
//  SL1D.CheckDataSource;
//  SB1D.CheckDataSource;
end;

procedure TCopF.PgCopClick(Sender: TObject);
var
  iTag : integer;
begin
  if Tlabel(Sender).Tag <= 2 then
  begin

  CardPn.ActiveCardIndex := Tlabel(Sender).Tag;

  PgCop.Font.Name:= '나눔스퀘어OTF';
  PgDta.Font.Name:= '나눔스퀘어OTF';
  PgCop.Font.Color := clBlack;
  PgEng.Font.Color := clBlack;
  PgDta.Font.Color := clBlack;
  end;

  iTag := Tlabel(Sender).Tag;

  LbLastData.Visible:= False;
  LbLastTime.Visible:= False;

  case iTag of
   0 :
     begin
       PgCop.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgCop.Font.Color := ClGreen;
       LbLastData.Visible:= True;
       LbLastTime.Visible:= True;

       Dbn1.Top  := 150;     Dbn2.Top  := 150;
       BtnCSV.Visible := False;
       Dbg1.Visible := True;
       Dbn1.Visible := True;
       Dbg2.Visible := False;
       Dbn2.Visible := False;
     end;
   1 :
     begin
       PgEng.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgEng.Font.Color := ClGreen;
       LbLastData.Visible:= True;
       LbLastTime.Visible:= True;

       Dbn1.Top  := 150;     Dbn2.Top  := 150;
       BtnCSV.Visible := False;
       Dbg1.Visible := False;
       Dbn1.Visible := False;
       Dbg2.Visible := True;
       Dbn2.Visible := True;
     end;
   2 :
     begin
       PgDta.Font.Name := '나눔스퀘어OTF ExtraBold';
       PgDta.Font.Color := ClGreen;
       Dbn1.Top  := 15;     Dbn2.Top  := 15;
       BtnCSV.Visible := True;

       if Dbn1.Visible and
         ((Dbg1.DataSource = MDsL1D) or (Dbg1.DataSource = MDsB1D)) then
       begin
         PnCsvRb_Enable(False);
         DtpS.Date := CDar1.Date;
         DtpE.Date := CDar1.Date;
         RbSel.Checked := true;
       end;

       if Dbg2.Visible then
       begin
         if RbH.Checked then
         begin
           PnCsvRb_Enable(True);
           Rb6M.Checked := True;
         end
         else
         begin
           PnCsvRb_Enable(False);
           RbAll.Checked := True;
         end;

       end;
     end;
  end;

end;

procedure TCopF.Rb10Click(Sender: TObject);
begin
  SL10.Visible := False;
  SL1D.Visible := False;
  SB60.Visible := False;
  SB1D.Visible := False;

  if F1DayMode then
  begin
    Dbg1.DataSource := MDsL1D;
    DbN1.DataSource := MDsL1D;

    SL1D.CheckDataSource;
    SL1D.Visible := True;
    SetupChart10_1D(SL1D);

    SetDbgColumn10; //(MTblL1D);
  end
  else
  begin
    Dbg1.DataSource := MDsL;
    DbN1.DataSource := MDsL;

    SL10.Visible := True;
    SetupChart10(SL10);

    SetDbgColumn10; //(MTblL);
    DispData10;
  end;

end;

procedure TCopF.Rb60Click(Sender: TObject);
begin
  SL10.Visible := False;
  SL1D.Visible := False;
  SB60.Visible := False;
  SB1D.Visible := False;

  if F1DayMode then
  begin
    Dbg1.DataSource := MDsB1D;
    DbN1.DataSource := MDsB1D;

    SB1D.CheckDataSource;
    SB1D.Visible := True;
    SetupChart60_1D(SB1D);

    SetDbgColumn60; //(MTblB1D);
  end
  else
  begin
    Dbg1.DataSource := MDsB;
    DbN1.DataSource := MDsB;

    SB60.Visible := True;
    SetupChart60(SB60);

    DispData60;
    SetDbgColumn60; //(MTblB);
  end;

end;

procedure TCopF.RbAllClick(Sender: TObject);
var
  i : integer;
begin
  i := TRadioButton(Sender).Tag;

  PnDate.Enabled := False;
  if i < 6 then
    DtpE.Date := Now;

  case i of
    0: DtpS.Date := EncodeDate(2025,1,1);  //All
    1: DtpS.Date := Now - 7;               // 1w
    2: DtpS.Date := IncMonth(Now, -1);     // 1M
    3: DtpS.Date := IncMonth(Now, -3);     // 3M
    4: DtpS.Date := IncMonth(Now, -6);     // 6M
    5: DtpS.Date := IncYear(Now, -1);      // 1Y
    6: DtpS.SetFocus;                      // Open
  end;
end;


procedure TCopF.sBtn3Click(Sender: TObject);
begin
  BtnClsClick(sBtn3);
end;

procedure TCopF.LoadInitialData;
var
  d0, d1: TDateTime;
  key: string;
  cnt, totalPts: Integer;
begin
  d1 := Now;
  d0 := EncodeDate(YearOf(d1), 1, 1);  // 올해 1월 1일

  // 0) MTblB 채우기
  QryN.Close;
  QryN.SQL.Text :=
    'SELECT CAST(Rec AS DATETIME(0)) AS Rec, Rec_Prev, DTIME, ' +
    ' DTEMP, DFLOW, DENG, SCAL, COP, COP_ROW ' +
    'FROM thourcop WHERE Rec BETWEEN :S AND :E ORDER BY Rec';

  QryN.ParamByName('S').AsDateTime := d0;
  QryN.ParamByName('E').AsDateTime := d1;
  QryN.Open;

  BuildMTblSchemaFrom(QryN, MTblB);
  MTblB.DisableControls;
  try
    MTblB.EmptyTable;
    AppendQryToMTbl(QryN, MTblB);
  finally
    MTblB.EnableControls;
  end;

  if not MTblB.IsEmpty then
  begin
    MTblB.First;
    LastRec60 := MTblB.FieldByName('Rec').AsDateTime;
//    LbLastTime.Caption := FormatDateTime('hh:nn:ss', LastRec60);
  end
  else
    LastRec60 := 0;

  MTblB.SortOrder := 'Rec DESC';
  MTblB.First;
//  Dbg1.DataSource := MDsB;

  d1 := Now;
  d0 := StartOfTheMonth(IncMonth(d1, -3));

  // 0) MTblL 채우기
  QryN.Close;
  QryN.SQL.Text :=
    'SELECT Rec, DTIME, DTEMP, DFLOW, DENG, SCAL, COP FROM t0188001 ' +
    'WHERE Rec BETWEEN :S AND :E ' +
    ' AND DTIME IS NOT NULL AND DTEMP IS NOT NULL ' +
    'ORDER BY Rec';

  QryN.ParamByName('S').AsDateTime := d0;
  QryN.ParamByName('E').AsDateTime := d1;
  QryN.Open;

  BuildMTblSchemaFrom(QryN, MTblL);
  MTblL.DisableControls;
  try
    MTblL.EmptyTable;
    AppendQryToMTbl(QryN, MTblL);
  finally
    MTblL.EnableControls;
  end;

  if not MTblL.IsEmpty then
  begin
    MTblL.Last;
    LastRec10 := MTblL.FieldByName('Rec').AsDateTime;
    LbLastTime.Caption := FormatDateTime('hh:nn:ss', LastRec10);
  end
  else
    LastRec10 := 0;

  MTblL.SortOrder := 'Rec DESC';
  Dbg1.DataSource := MDsL;
  SetDbgColumn10; //(MTblL);
  DispData10;

  SL10.CheckDataSource;

end;

procedure TCopF.BtnClsClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TCopF.BtnCSVClick(Sender: TObject);
begin
  if PnCsvTop.Caption = '' then
    PnCsvTop.Caption := '  ' + MainF.SelMenu.MenuPn.LabelCaption +
      ' (Save to CSV)';

  PnCsv.BringToFront;
  PnCsv.Visible := true;
end;

procedure TCopF.PnCsvRb_Enable(Tf: boolean);
begin
  RbSel.Enabled := Tf;

  RbAll.Enabled := Tf;
  Rb1W.Enabled := Tf;
  Rb1M.Enabled := Tf;
  Rb3M.Enabled := Tf;
  Rb6M.Enabled := Tf;
  Rb1Y.Enabled := Tf;

  DtpS.Enabled := Tf;
  DtpE.Enabled := Tf;

end;


procedure TCopF.BtnOutputClick(Sender: TObject);
var
  RecStart, RecEnd: TDatetime;
  FileName, DateS, DateE: string;
begin
  RecStart := Trunc(DtpS.Date); // 자정
  RecEnd := Trunc(DtpE.Date) + EncodeTime(23, 59, 59, 0);
  DateS := FormatDateTime('yymmdd', Trunc(DtpS.Date));
  DateE := FormatDateTime('yymmdd', Trunc(DtpE.Date));

  if Dbg1.Visible then
  begin

    if Dbg1.DataSource = MDsL then
    begin
      with Dm.QryH do
      begin
        Close;
        SQL.Text :=
          'SELECT Rec, DTIME, DTEMP, DFLOW, DENG, SCAL, COP ' +
          ' FROM t0188001 ' +
          'WHERE Rec >= :RecS AND Rec <= :RecE ' +
          'ORDER BY Rec ';
        ParamByName('RecS').AsDateTime := RecStart;
        ParamByName('RecE').AsDateTime := RecEnd;
        Open;
      end;
      FileName := 'Cop_' + FormatDateTime('yymmddHHnnss', Now)
                + '_(' + DateS + '_' + DateE + ')';
    end
    else if Dbg1.DataSource = MDsL1D then
    begin
      with Dm.QryH do
      begin
        Close;
        SQL.Text :=
          'SELECT Rec, DTIME, DTEMP, DFLOW, DENG, SCAL, COP ' +
          ' FROM t0188001 ' +
          'WHERE Rec >= :RecS AND Rec <= :RecE ' +
          'ORDER BY Rec ';
        ParamByName('RecS').AsDateTime := RecStart;
        ParamByName('RecE').AsDateTime := RecEnd;
        Open;
      end;
      FileName := 'CopDay_' + FormatDateTime('yymmddHHnnss', Now)
                + '_(' + DateS + ')';
    end
    else if Dbg1.DataSource = MDsB then
    begin
      with Dm.QryH do
      begin
        Close;
        SQL.Text :=
          'SELECT Rec, Rec_Prev, DTIME, DTEMP, DFLOW, DENG, SCAL, COP ' +
          ' FROM t0188001 ' +
          'WHERE Rec >= :RecS AND Rec <= :RecE ' +
          'ORDER BY Rec ';
        ParamByName('RecS').AsDateTime := RecStart;
        ParamByName('RecE').AsDateTime := RecEnd;
        Open;
      end;
      FileName := 'Cop1H_' + FormatDateTime('yymmddHHnnss', Now)
                + '_(' + DateS + '-' + DateE + ')';
    end
    else if Dbg1.DataSource = MDsB1D then
    begin
      with Dm.QryH do
      begin
        Close;
        SQL.Text :=
          'SELECT Rec, Rec_Prev, DTIME, DTEMP, DFLOW, DENG, SCAL, COP ' +
          ' FROM t0188001 ' +
          'WHERE Rec >= :RecS AND Rec <= :RecE ' +
          'ORDER BY Rec ';
        ParamByName('RecS').AsDateTime := RecStart;
        ParamByName('RecE').AsDateTime := RecEnd;
        Open;
      end;
      FileName := 'Cop1HDay_' + FormatDateTime('yymmddHHnnss', Now)
                + '_(' + DateS + ')';
    end;

    SaveQueryToCSV(Dm.QryH, FileName);

  end;

end;


procedure TCopF.SavePowToCSV;
var
  RecStart, RecEnd: TDatetime;
  FileName, DateS, DateE: string;
begin
  QryE.First;
  RecStart := QryE.FieldByName('day').AsDateTime;

  QryE.Last;
  RecEnd := QryE.FieldByName('day').AsDateTime;

  DateS := FormatDateTime('yymmdd', RecStart);
  DateE := FormatDateTime('yymmdd', RecEnd );

  if Rb001.Checked then FileName := Rb001.caption
  else if Rb002.Checked then FileName := Rb002.caption
  else if Rb003.Checked then FileName := Rb003.caption;

  if RbD.Checked then FileName := FileName + '전력(일간)_'
  else if RbW.Checked then FileName := FileName + '전력(주간)_'
  else if RbM.Checked then FileName := FileName + '전력(월간)_';

  FileName := FileName + FormatDateTime('yymmddHHnnss', Now)
            + '_(' + DateS + '-' + DateE + ')';

  SaveQueryToCSV(QryE, FileName);

end;

procedure TCopF.SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
var
  CSVPath, FullPath, FileNameWithExt: string;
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
          RowStr := RowStr + FormatDateTime('yyyy-mm-dd hh:nn:ss',
            Query.Fields[i].AsDateTime)
        else
          RowStr := RowStr + StringReplace(Query.Fields[i].AsString, ',', '',
            [rfReplaceAll]);

        if i < Query.Fields.Count - 1 then
          RowStr := RowStr + ',';
      end;

      Writeln(CSVFile, RowStr);
      Query.Next;
    end;
  finally
    CloseFile(CSVFile);
  end;

  EdCsv.Text := 'CSV 저장 완료: ' + FullPath;
  Showmessage('CSV 저장 완료: ' + FullPath);
end;

procedure TCopF.BuildMTblSchemaFrom(Q: TDataSet; M:TMemTableEh);
var
  i: Integer;
begin
  M.Close;
  M.FieldDefs.Clear;
  for i := 0 to Q.FieldDefs.Count - 1 do
    M.FieldDefs.Add(Q.FieldDefs[i].Name, Q.FieldDefs[i].DataType,
      Q.FieldDefs[i].Size);
  M.CreateDataSet;
  M.Open;
end;

procedure TCopF.AppendQryToMTbl(Q: TDataSet; M:TMemTableEh);
var
  i: Integer;
  F: TField;
begin
  Q.First;
  while not Q.Eof do
  begin
    M.Append;
    for i := 0 to Q.Fields.Count - 1 do
    begin
      F := Q.Fields[i];
      M.FieldByName(F.FieldName).Assign(F);
    end;
    M.Post;
    Q.Next;
  end;

  Q.Close;  // 리소스 반환
end;

procedure TCopF.SetupChart10(SL: TFastLineSeries);
var
  StartX, EndX: TDateTime;
  YMin, YMax, YRange: Double;
begin
  if (SL = nil) or (not MTblL.Active) or MTblL.IsEmpty then Exit;

//  SL.CheckDataSource; // 바인딩 즉시 동기

  // X축 범위: 최근 5일
//  EndX   := GetLastRecFromDataSet(MTblL, 'Rec');  // 마지막 Rec 안전 추출
  EndX   := GetLatestRecAnyOrder(MTblL, 'Rec');
  StartX := EndX - DAYS_WINDOW;

  DBChart1.AutoRepaint := False;
  try
    with DBChart1.BottomAxis do
    begin
      Automatic      := False;
      SetMinMax(StartX, EndX + (EndX - StartX) * X_PAD_RATIO);
      LabelStyle     := talValue;
      DateTimeFormat := 'mm-dd hh:nn';
      Increment      := 1/(24*2);   // 30분
      ExactDateTime  := True;
      LabelsSeparation := 10;
    end;

    // Y축 범위: COP 기준
    DBChart1.LeftAxis.Automatic := False;

    if SL.Count = 0 then
      DBChart1.LeftAxis.SetMinMax(0, 1)
    else
    begin
      YMin   := SL.YValues.MinValue;
      YMax   := SL.YValues.MaxValue;
      YRange := YMax - YMin;

      if SameValue(YRange, 0.0, EPS) then
        DBChart1.LeftAxis.SetMinMax(YMin - 1, YMax + 1)
      else
        DBChart1.LeftAxis.SetMinMax(
          YMin - YRange * Y_PAD_RATIO,
          YMax + YRange * Y_PAD_RATIO
        );
    end;
  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;
end;

procedure TCopF.SetupChart60(SB: TBarSeries);
var
  StartX, EndX: TDateTime;
  YMin, YMax, YRange: Double;
begin
  if (SB60 = nil) or (not MTblB.Active) or MTblB.IsEmpty then Exit;

//  SB60.CheckDataSource; // 바인딩 즉시 동기

//  EndX   := GetLastRecFromDataSet(MTblB, 'Rec');
  EndX   := GetLatestRecAnyOrder(MTblB, 'Rec');
  StartX := EndX - DAYS_WINDOW;

  DBChart1.AutoRepaint := False;
  try
    // X축: 1시간 눈금
    with DBChart1.BottomAxis do
    begin
      Automatic      := False;
      SetMinMax(StartX, EndX + (EndX - StartX) * X_PAD_RATIO);
      LabelStyle     := talValue;
      DateTimeFormat := 'mm-dd hh';
      Increment      := 1/24;       // 1시간
      ExactDateTime  := True;
      LabelsSeparation := 10;
    end;

    // Y축: 시리즈 값 기반 패딩
    DBChart1.LeftAxis.Automatic := False;

    if SB60.Count = 0 then
      DBChart1.LeftAxis.SetMinMax(0, 1)
    else
    begin
      YMin   := SB60.MandatoryValueList.MinValue;
      YMax   := SB60.MandatoryValueList.MaxValue;
      YRange := YMax - YMin;

      if SameValue(YRange, 0.0, EPS) then
        DBChart1.LeftAxis.SetMinMax(YMin - 1, YMax + 1)
      else
        DBChart1.LeftAxis.SetMinMax(
          YMin - YRange * Y_PAD_RATIO,
          YMax + YRange * Y_PAD_RATIO
        );
    end;
  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;
end;

procedure TCopF.SetupChart10_1D(SL: TFastLineSeries);
var
  DayStart, DayEnd: TDateTime;
  XRange, XPad, X1, X2: TDateTime;
  YMin, YMax, YRange: Double;
begin
  // MTblL1D = 하루치 데이터셋 (SL은 SL1D 등 MTblL1D에 바인딩되어 있다고 가정)
  if (SL = nil) or (not MTblL1D.Active) or MTblL1D.IsEmpty then Exit;

  // 하루 경계
  DayStart := StartOfTheDay(Cdar1.Date);
  DayEnd   := EndOfTheDay(Cdar1.Date);

  DBChart1.AutoRepaint := False;
  try
    // === X축: 하루 구간 기준 좌/우 동일 패딩 + 하루 경계로 클램프 ===
    XRange := DayEnd - DayStart;
    XPad   := XRange * X_PAD_RATIO;

    X1 := DayStart - XPad;
    X2 := DayEnd   + XPad;

    if X1 < DayStart then X1 := DayStart;
    if X2 > DayEnd   then X2 := DayEnd;

    with DBChart1.BottomAxis do
    begin
      Automatic      := False;
      SetMinMax(X1, X2);
      LabelStyle     := talValue;
      DateTimeFormat := 'mm-dd hh:nn';
      Increment      := 1/(24*2);      // 30분 눈금
      ExactDateTime  := True;
      LabelsSeparation := 10;
    end;

    // === Y축: 시리즈 값 기준 상/하 동일 패딩 ===
    DBChart1.LeftAxis.Automatic := False;
    if SL.Count = 0 then
      DBChart1.LeftAxis.SetMinMax(0, 1)
    else
    begin
      YMin   := SL.YValues.MinValue;
      YMax   := SL.YValues.MaxValue;
      YRange := YMax - YMin;

      if SameValue(YRange, 0.0, EPS) then
        DBChart1.LeftAxis.SetMinMax(YMin - 1, YMax + 1)
      else
        DBChart1.LeftAxis.SetMinMax(
          YMin - YRange * Y_PAD_RATIO,
          YMax + YRange * Y_PAD_RATIO
        );
    end;

  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;
end;

procedure TCopF.SetupChart60_1D(SB: TBarSeries);
var
  DayStart, DayEnd: TDateTime;
  XRange, XPad, X1, X2: TDateTime;
  YMin, YMax, YRange: Double;
begin
  // SB는 SB1D (BarSeries), 데이터셋은 '하루치'만 담긴 테이블(예: MTblB 또는 별도 DS)이라고 가정
  if (SB = nil) or (not MTblB1D.Active) or MTblB.IsEmpty then Exit;

  // 바 간격/폭 계산을 위해 X 오름차순 정렬 권장 (데이터셋 정렬과 무관)
  SB.XValues.Order := loAscending;

  // 선택한 날짜의 하루 경계
  DayStart := StartOfTheDay(Cdar1.Date);
  DayEnd   := EndOfTheDay(Cdar1.Date);

  DBChart1.AutoRepaint := False;
  try
    // === X축: 하루 구간 기준 좌/우 동일 패딩 + 하루 경계로 클램프 ===
    XRange := DayEnd - DayStart;
    XPad   := XRange * X_PAD_RATIO;

    X1 := DayStart - XPad;
    X2 := DayEnd   + XPad;

    if X1 < DayStart then X1 := DayStart;
    if X2 > DayEnd   then X2 := DayEnd;

    with DBChart1.BottomAxis do
    begin
      Automatic      := False;
      SetMinMax(X1, X2);
      LabelStyle     := talValue;
      DateTimeFormat := 'mm-dd hh';
      Increment      := 1/24;        // ★ 1시간 눈금
      ExactDateTime  := True;
      LabelsSeparation := 10;
    end;

    // === Y축: 시리즈 값 기준 상/하 동일 패딩 ===
    DBChart1.LeftAxis.Automatic := False;
    if SB.Count = 0 then
      DBChart1.LeftAxis.SetMinMax(0, 1)
    else
    begin
      YMin   := SB.MandatoryValueList.MinValue;
      YMax   := SB.MandatoryValueList.MaxValue;
      YRange := YMax - YMin;

      if SameValue(YRange, 0.0, EPS) then
        DBChart1.LeftAxis.SetMinMax(YMin - 1, YMax + 1)
      else
        DBChart1.LeftAxis.SetMinMax(
          YMin - YRange * Y_PAD_RATIO,
          YMax + YRange * Y_PAD_RATIO
        );
    end;

  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;
end;


procedure TCopF.Timer1HTimer(Sender: TObject);
begin
  if F1DayMode then
  begin
    LoadHourCop(CDar1.Date);

    if Rb60.Checked then begin
      SB1D.CheckDataSource;
      SetupChart60_1D(SB1D);
    end
  end;
end;

procedure TCopF.Timer1Timer(Sender: TObject);
var
  NewTime: string;
begin
  NewTime := FormatDateTime('hh:nn:ss', Now);
  if LbTimeT.Caption <> NewTime then
    LbTimeT.Caption := NewTime;
end;

procedure TCopF.TimerDispTimer(Sender: TObject);
begin
  AppendIncrements10;
  DispData10;
end;

procedure TCopF.DispData10;
begin
  if not MTblL.Active then Exit;

//  MTblL.First;
  MTblL.First;
  MTblL.Next;

  LbCop.Caption  := FormatFloat('#,##0.0',MTblL.FieldByName('COP').AsFloat);
  LbSCal.Caption := FormatFloat('#,##0.0',MTblL.FieldByName('SCAL').AsFloat);
  LbDEng.Caption := FormatFloat('#,##0.0',MTblL.FieldByName('DENG').AsFloat);
  LbDFlow.Caption:= FormatFloat('#,##0.0',MTblL.FieldByName('DFLOW').AsFloat);
  LbDTemp.Caption:= FormatFloat('#,##0.0',MTblL.FieldByName('DTEMP').AsFloat);
  LbDTime.Caption:= FormatFloat('#,##0.0',MTblL.FieldByName('DTIME').AsFloat);
  LbRec.Caption  := FormatDateTime('hh:nn:ss', MTblL.FieldByName('Rec').AsDatetime);

  MTblL.First;
  Application.ProcessMessages;
end;

procedure TCopF.DispData60;
begin
  if not MTblB.Active then Exit;

  MTblB.First;

  LbCop.Caption  := FormatFloat('#,##0.0',MTblB.FieldByName('COP').AsFloat);
  LbSCal.Caption := FormatFloat('#,##0.0',MTblB.FieldByName('SCAL').AsFloat);
  LbDEng.Caption := FormatFloat('#,##0.0',MTblB.FieldByName('DENG').AsFloat);
  LbDFlow.Caption:= FormatFloat('#,##0.0',MTblB.FieldByName('DFLOW').AsFloat);
  LbDTemp.Caption:= FormatFloat('#,##0.0',MTblB.FieldByName('DTEMP').AsFloat);
  LbDTime.Caption:= FormatFloat('#,##0.0',MTblB.FieldByName('DTIME').AsFloat);
  LbRec.Caption  := FormatDateTime('hh:nn:ss', MTblB.FieldByName('Rec').AsDatetime);

  Application.ProcessMessages;
end;



procedure TCopF.AppendIncrements10;
var
  r: TDateTime;
  fld: TField;
  i: Integer;
begin
  if LastRec10 = 0 then
    Exit;

  QryN.Close;
  QryN.SQL.Text :=
    'SELECT Rec, DTIME, DTEMP, DFLOW, DENG, SCAL, COP FROM t0188001 ' +
    'WHERE Rec > :LR AND DTIME IS NOT NULL AND DTEMP IS NOT NULL ' +
    'ORDER BY Rec';
  Qryn.ParamByName('LR').AsDateTime := LastRec10;
  Qryn.Open;

  if Qryn.IsEmpty then
    Exit;

  DBChart1.AutoRepaint := False;

  MTblL.DisableControls;
  if F1DayMode and (DateOf(CDar1.Date) = DateOf(Now)) then
    MTblL1D.DisableControls;

//  Dbg1.DataSource := nil;

  try

    SL10.BeginUpdate;
    SL10.XValues.DateTime := True; // 시간축이면

    QryN.First;

    while not QryN.Eof do
    begin
      r := QryN.FieldByName('Rec').AsDateTime;
      if not MTblL.Locate('Rec', r, []) then
      begin
        MTblL.Append;
        for i := 0 to QryN.Fields.Count - 1 do
          MTblL.FieldByName(QryN.Fields[i].FieldName).Assign(QryN.Fields[i]);
        MTblL.Post;

        // 달력 모드가 현재 선택 날짜가 오늘이면 MTblL1D도 새 데이터 반영
        if F1DayMode and (DateOf(CDar1.Date) = DateOf(Now)) then
        begin
          MTblL1D.Append;
          for i := 0 to QryN.Fields.Count - 1 do
            MTblL1D.FieldByName(QryN.Fields[i].FieldName).Assign(QryN.Fields[i]);
          MTblL1D.Post;
        end;
      end;

      LastRec10 := r;
      QryN.Next;
    end;

    SL10.EndUpdate;

  finally
    MTblL.EnableControls;

    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;

  MTblL.SortOrder := 'Rec DESC';
  MTblL.First;

  LbLastTime.Caption := FormatDateTime('hh:nn:ss', LastRec10);

  if F1DayMode then
  begin
    MTblL1D.EnableControls;
    SetDbgColumn10; //(MTblL1D);
  end
  else
    SetDbgColumn10; //(MTblL);


end;

procedure TCopF.SetDbgColumn10; //(DSet: TDataSet);
var
  Col: TColumnEh;
  i : integer;
begin
  Dbg1.Columns.Clear;   // ← 동일하게 초기화

  Col := Dbg1.Columns.Add;  Col.FieldName := 'Rec';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'DTIME';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'DTEMP';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'DFLOW';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'DENG';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'SCAL';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'COP';

  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg1.Columns[1].DisplayFormat := '#,##0.0';
  Dbg1.Columns[2].DisplayFormat := '#,##0.00';
  Dbg1.Columns[3].DisplayFormat := '#,##0.00';
  Dbg1.Columns[4].DisplayFormat := '#,##0.00';
  Dbg1.Columns[5].DisplayFormat := '#,##0.00';
  Dbg1.Columns[6].DisplayFormat := '#,##0.00';

  Dbg1.Columns[0].Title.Caption := '측정시각';
  Dbg1.Columns[1].Title.Caption := '경과시간(분)';
  Dbg1.Columns[2].Title.Caption := 'Δ 온도';
  Dbg1.Columns[3].Title.Caption := 'Δ 유량';
  Dbg1.Columns[4].Title.Caption := 'Δ 에너지';
  Dbg1.Columns[5].Title.Caption := '공급열량';
  Dbg1.Columns[6].Title.Caption := 'COP';

  for i := 0 to Dbg1.Columns.Count - 1 do
  begin
    Dbg1.Columns[i].Title.Alignment := taCenter;
    Dbg1.Columns[i].Width := 110;
  end;
  Dbg1.Columns[0].Width := 160;

  Dbg1.Columns[0].Alignment := taCenter;
  Dbg1.Columns[1].Alignment := taCenter;
end;


procedure TCopF.SetDbgColumn60; //(DSet: TDataSet);
var
  Col: TColumnEh;
  i : integer;
begin
  Dbg1.Columns.Clear;   // ← 동일하게 초기화

  Col := Dbg1.Columns.Add;  Col.FieldName := 'Rec';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'Rec_Prev';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'DTIME';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'DTEMP';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'DFLOW';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'DENG';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'SCAL';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'COP';
  Col := Dbg1.Columns.Add;  Col.FieldName := 'COP_ROW';

  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg1.Columns[1].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg1.Columns[2].DisplayFormat := '#,##0.0';
  Dbg1.Columns[3].DisplayFormat := '#,##0.00';
  Dbg1.Columns[4].DisplayFormat := '#,##0.00';
  Dbg1.Columns[5].DisplayFormat := '#,##0.00';
  Dbg1.Columns[6].DisplayFormat := '#,##0.00';
  Dbg1.Columns[7].DisplayFormat := '#,##0.00';

  Dbg1.Columns[0].Title.Caption := '측정시각';
  Dbg1.Columns[1].Title.Caption := '시작시각';
  Dbg1.Columns[2].Title.Caption := '경과시간(분)';
  Dbg1.Columns[3].Title.Caption := 'Δ 온도';
  Dbg1.Columns[4].Title.Caption := 'Δ 유량';
  Dbg1.Columns[5].Title.Caption := 'Δ 에너지';
  Dbg1.Columns[6].Title.Caption := '공급열량';
  Dbg1.Columns[7].Title.Caption := 'COP';

  for i := 0 to Dbg1.Columns.Count - 1 do
  begin
    Dbg1.Columns[i].Title.Alignment := taCenter;
    Dbg1.Columns[i].Width := 110;
  end;
  Dbg1.Columns[0].Width := 160;
  Dbg1.Columns[1].Width := 160;

  Dbg1.Columns[0].Alignment := taCenter;
  Dbg1.Columns[1].Alignment := taCenter;
  Dbg1.Columns[2].Alignment := taCenter;

  Dbg1.Columns[8].Visible := False;
end;

procedure TCopF.SetDbgCol_EngD;
var
  Col: TColumnEh;
  i : integer;
begin
  Dbg2.Columns.Clear;   // ← 동일하게 초기화

  Col := Dbg2.Columns.Add;  Col.FieldName := 'day';
  Col := Dbg2.Columns.Add;  Col.FieldName := 'data_cnt';
  Col := Dbg2.Columns.Add;  Col.FieldName := 'e_kwh';
  Col := Dbg2.Columns.Add;  Col.FieldName := 'p_avg_kw';

  if RbH.Checked then
    Dbg2.Columns[0].DisplayFormat := 'yy-mm-dd HH:mm '
  else
    Dbg2.Columns[0].DisplayFormat := 'yy-mm-dd ';

  Dbg2.Columns[1].DisplayFormat := '#,##0';
  Dbg2.Columns[2].DisplayFormat := '#,##0.00 ';
  Dbg2.Columns[3].DisplayFormat := '#,##0.00 ';

  Dbg2.Columns[0].Title.Caption := '날짜';
  Dbg2.Columns[1].Title.Caption := '유효 데이터수';
  Dbg2.Columns[2].Title.Caption := '에너지';
  Dbg2.Columns[3].Title.Caption := '평균전력';

  for i := 0 to Dbg2.Columns.Count - 1 do
  begin
    Dbg2.Columns[i].Title.Alignment := taCenter;
    Dbg2.Columns[i].Width := 145;
  end;

  Dbg2.Columns[0].Alignment := taCenter;
  Dbg2.Columns[1].Alignment := taCenter;
end;

procedure TCopF.SetDbgCol_EngW;
var
  Col: TColumnEh;
  i : integer;
begin
  Dbg2.Columns.Clear;   // ← 동일하게 초기화

  Col := Dbg2.Columns.Add;  Col.FieldName := 'day';
  Col := Dbg2.Columns.Add;  Col.FieldName := 'data_cnt';
  Col := Dbg2.Columns.Add;  Col.FieldName := 'e_kwh';
  Col := Dbg2.Columns.Add;  Col.FieldName := 'p_avg_kw';
  Col := Dbg2.Columns.Add;  Col.FieldName := 'p_peak_kw';

  Dbg2.Columns[0].DisplayFormat := 'yy-mm-dd ';
  Dbg2.Columns[1].DisplayFormat := '#,##0';
  Dbg2.Columns[2].DisplayFormat := '#,##0.00 ';
  Dbg2.Columns[3].DisplayFormat := '#,##0.00 ';
  Dbg2.Columns[4].DisplayFormat := '#,##0.00 ';

  Dbg2.Columns[0].Title.Caption := '날짜';
  Dbg2.Columns[1].Title.Caption := '유효 데이터수';
  Dbg2.Columns[2].Title.Caption := '에너지';
  Dbg2.Columns[3].Title.Caption := '평균전력';
  Dbg2.Columns[4].Title.Caption := 'Peak전력';

  for i := 0 to Dbg2.Columns.Count - 1 do
  begin
    Dbg2.Columns[i].Title.Alignment := taCenter;
    Dbg2.Columns[i].Width := 145;
  end;

  Dbg2.Columns[0].Alignment := taCenter;
  Dbg2.Columns[1].Alignment := taCenter;
end;


procedure TCopF.LoadCalendarDay(ADate: TDatetime);
var
  d0, d1: TDatetime;
begin
  d0 := StartOfTheDay(ADate);
  d1 := EndOfTheDay(ADate);

  QryC.Close;
  QryC.SQL.Text :=
    'SELECT Rec, DTIME, DTEMP, DFLOW, DENG, SCAL, COP FROM t0188001 ' +
    'WHERE Rec BETWEEN :D0 AND :D1 ' +
    ' AND DTIME IS NOT NULL AND DTEMP IS NOT NULL ' +
    'ORDER BY Rec';
  QryC.ParamByName('D0').AsDateTime := d0;
  QryC.ParamByName('D1').AsDateTime := d1;
  QryC.Open;

  // 달력 테이블 준비 + 다른 날짜면 리셋
  BuildMTblSchemaFrom(QryC, MTblL1D);

  MTblL1D.DisableControls;
  try
    MTblL1D.EmptyTable;
    AppendQryToMTbl(QryC, MTblL1D);
  finally
    MTblL1D.EnableControls;
  end;

  MTblL1D.SortOrder := 'Rec DESC';
  MTblL1D.First;
  SetDbgColumn10; //(MTblL1D);

//  Dbg1.DataSource := MDsL1D;

  LoadHourCop(ADate);

end;

procedure TCopF.LoadHourCop(ADate: TDatetime);
var
  d0, d1: TDatetime;
begin
  d0 := StartOfTheDay(ADate);
  d1 := EndOfTheDay(ADate);

  QryC.Close;
  QryC.SQL.Text :=
    'SELECT * FROM thourcop ' +
    ' WHERE Rec BETWEEN :D0 AND :D1 ' +
    ' ORDER BY Rec';
  QryC.ParamByName('D0').AsDateTime := d0;
  QryC.ParamByName('D1').AsDateTime := d1;
  QryC.Open;

  BuildMTblSchemaFrom(QryC, MTblB1D);

  MTblB1D.DisableControls;
  try
    MTblB1D.EmptyTable;
    AppendQryToMTbl(QryC, MTblB1D);
  finally
    MTblB1D.EnableControls;
  end;

  MTblB1D.SortOrder := 'Rec DESC';
  MTblB1D.First;
  SetDbgColumn60; //(MTblB1D);

end;




end.
