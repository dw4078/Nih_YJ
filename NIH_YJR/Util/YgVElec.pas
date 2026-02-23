unit YgVElec;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.WinXPanels,
  Vcl.StdCtrls, MemTableDataEh, Data.DB, MemDS, DBAccess, Uni, MemTableEh,
  System.Generics.Collections, Vcl.Buttons, DBGridEhGrouping, ToolCtrlsEh,
  DBGridEhToolCtrls, DynVarsEh, EhLibVCL, GridsEh, DBAxisGridsEh, DBGridEh,
  System.DateUtils, VCLTee.TeEngine, VCLTee.TeeNumericGauge,
  VCLTee.TeeLinearGauge, VCLTee.TeeCircularGauge, VCLTee.TeeProcs, VCLTee.Chart,
  VCLTee.Series, VCLTee.DBChart, Math, Vcl.DBCtrls;

type
  TEDataF = class(TForm)
    Chart1: TChart;
    Chart2: TChart;
    CircularGauge1: TCircularGauge;
    CircularGauge2: TCircularGauge;
    DBChart1: TDBChart;
    Dbg2: TDBGridEh;
    Dbg3: TDBGridEh;
    Dbn2: TDBNavigator;
    Dbn3: TDBNavigator;
    DS_Peak: TUniDataSource;
    Label1: TLabel;
    Label3: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label15: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    Label23: TLabel;
    Label24: TLabel;
    Label26: TLabel;
    Label27: TLabel;
    Label29: TLabel;
    Label30: TLabel;
    Label32: TLabel;
    Label33: TLabel;
    LbDt: TLabel;
    LbS1: TLabel;
    LbTagName: TLabel;
    LbTimeT: TLabel;
    LbView0: TLabel;
    LbView1: TLabel;
    LbView2: TLabel;
    LbView3: TLabel;
    LbView4: TLabel;
    LbView5: TLabel;
    LbView6: TLabel;
    LbView7: TLabel;
    LbView8: TLabel;
    LbView9: TLabel;
    LbView10: TLabel;
    MCardPn: TCardPanel;
    MT_Peak: TMemTableEh;
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    Panel4: TPanel;
    Panel5: TPanel;
    Panel6: TPanel;
    Panel7: TPanel;
    Panel8: TPanel;
    Panel9: TPanel;
    Panel10: TPanel;
    Panel11: TPanel;
    Qry1: TUniQuery;
    QryC: TUniQuery;
    QryP: TUniQuery;
    sBtn1: TSpeedButton;
    SCard11: TCard;
    SCard12: TCard;
    SCard13: TCard;
    Series1: TFastLineSeries;
    Series2: TFastLineSeries;
    Series3: TFastLineSeries;
    Series4: TFastLineSeries;
    Series5: TFastLineSeries;
    Series6: TFastLineSeries;
    Series7: TFastLineSeries;
    Series8: TFastLineSeries;
    Series9: TFastLineSeries;
    Shape1: TShape;
    Shape2: TShape;
    Timer1: TTimer;
    TimerDisp: TTimer;
    TimerPeak: TTimer;
    PnView: TPanel;
    PnData: TPanel;
    Pn15m: TPanel;
    LbDataAbs: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure TimerDispTimer(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure DBChart1MouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure sBtn1Click(Sender: TObject);
    procedure DBChart1Zoom(Sender: TObject);
    procedure DBChart1Scroll(Sender: TObject);
    procedure TimerPeakTimer(Sender: TObject);
    procedure DBChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure DBChart1ClickSeries(Sender: TCustomChart; Series: TChartSeries;
      ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X,
      Y: Integer);
    procedure PnViewClick(Sender: TObject);
    procedure PnDataClick(Sender: TObject);
    procedure Pn15mClick(Sender: TObject);
  private
    { Private declarations }
    MTbl : Array[1..9] of TMemTableEh;
    MDs  : TUniDataSource;
    DataTbl : Array[1..9] of String;
    LastRec : Array[1..9] of TDatetime;

    LbView : Array[0..10] of TLabel;
    FFollowLive: boolean;

    FTargetSecond: Integer;
    FAlignTimer: TTimer;

    procedure SetDataTable;
    procedure LoadInitialData;
    procedure LoadPeakData;      //--
    procedure LoadPeakDataFull;
    procedure BindSeriesToMemTable;
    function  GetLastRecFromMem: TDateTime;
    procedure RefreshPeakDataIncremental;
    procedure SetupQuarterTimer;


    procedure SetDbgColumn(Dbg:TDBGridEh);
    procedure SetPeakDbgColumn;
    procedure StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
    procedure AlignTimerOnce(Sender: TObject);
    procedure SetupGauge;
    procedure SetupOneGauge(CGauge: TCircularGauge);

    procedure SetupLabel;

    procedure DispData;
    procedure ApplyChartView;
    function  FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
    procedure SetupTimerPeakToQuarter;
    procedure DispLabel(DispDate: tdatetime; dSeq: integer);
    procedure SetDbg3Color;

  public
    { Public declarations }
    CurSeq : integer;

    constructor Create(AOwner: TComponent);override;
    destructor Destroy; override;
    procedure LoadData(Seq: integer; TblName: string);
    procedure DispCurView;
    procedure DispCurLabel;
  end;

var
  EDataF: TEDataF;

implementation

{$R *.dfm}
uses
  DtMdl, CommonTypes, CommonLog;

function FindChildCardPanel(AParent: TWinControl): TCardPanel;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to AParent.ControlCount - 1 do
    if AParent.Controls[i] is TCardPanel then
      Exit(TCardPanel(AParent.Controls[i]));
end;

function NextQuarterAnchor(const AFrom: TDateTime; const ASecond: Integer): TDateTime;
const
  Marks: array[0..3] of Integer = (1, 16, 31, 46); // 분 마킹
var
  h, m, s, ms: Word;
  i: Integer;
  curMS: Integer;
begin
  DecodeTime(AFrom, h, m, s, ms);
  curMS := s * 1000 + ms;

  // 이번 시각대(h) 안에서 다음 마킹 분을 찾기
  for i := 0 to High(Marks) do
  begin
    if (m < Marks[i]) or
       ((m = Marks[i]) and (curMS < ASecond * 1000)) then
    begin
      Result := RecodeTime(AFrom, h, Marks[i], ASecond, 0);
      Exit;
    end;
  end;

  // 없으면 다음 시각대(h+1)의 01:ASecond로
  // (※ 날짜 넘김은 RecodeTime/IncHour 조합으로 처리)
  Result := RecodeTime(IncHour(AFrom, 1), (HourOf(IncHour(AFrom, 1)) mod 24), 1, ASecond, 0);
end;

procedure TEDataF.Timer1Timer(Sender: TObject);
var
  RecStr: string;
  RecTime: TDateTime;
  DiffMin: Double;
  FS: TFormatSettings;
  MissedHour, MissedMin: Integer;
begin
  LbTimeT.Caption := FormatDateTime('HH:mm:ss', Now);
  RecStr := LbView[0].Caption;

  // 변환용 FormatSettings 설정
  FS := TFormatSettings.Create;
  FS.ShortDateFormat := 'yy-mm-dd';
  FS.ShortTimeFormat := 'hh:nn:ss';

  // 문자열 → 날짜 변환 시도
  if TryStrToDateTime(RecStr, RecTime, FS) then
  begin
    DiffMin := Abs(MinuteSpan(Now, RecTime)); // 분 단위 차이 계산

    if DiffMin >= 3 then
    begin
      MissedHour := Trunc(DiffMin) div 60;
      MissedMin  := Trunc(DiffMin) mod 60;

      // "Data 누락: hh:mm 분" 형태로 표시
      LbDataAbs.Caption := Format('Data 누락- %.2d:%.2d 분', [MissedHour, MissedMin]);
    end
    else
      LbDataAbs.Caption := '';  // 정상 시 비움
  end
  else
  begin
    LbDataAbs.Caption := 'Error!! (Rec 형식 오류)';
  end;

end;

constructor TEDataF.Create(AOwner: TComponent);
var
  i : integer;
begin
  inherited Create(AOwner);

  if Qry1.Connection = nil then Qry1.Connection := Dm.Conn1;
  if QryC.Connection = nil then QryC.Connection := Dm.Conn1;
  if QryP.Connection = nil then QryP.Connection := Dm.Conn1;

  for i := 1 to 9 do
    MTbl[i]:= TMemTableEh.Create(Self);

  MDs := TUniDataSource.Create(Self);
  MDs.DataSet := MTbl[1];
  Dbg2.DataSource := MDs;
  Dbn2.DataSource := MDs;
end;

destructor TEDataF.Destroy;
var
  i : integer;
begin

  for i := Low(MTbl) to High(Mtbl) do
    MTbl[i].Free;

  MDs.Free;

  inherited Destroy;
end;


procedure TEDataF.FormCreate(Sender: TObject);
begin
  LbDt.Caption := '';    LbS1.Caption := '';  LbDataAbs.Caption := '';
  Shape1.Pen.Color := clCream;
  Shape2.Pen.Color := clCream;

  // Pan/Zoom 버튼 및 방향 명시적 설정 (horizontal만)
  with DBChart1 do
  begin
    Zoom.MouseButton := mbLeft;      // 왼쪽 드래그: zoom (이건 존재)
    Zoom.Direction := tzdHorizontal; // zoom: horizontal만
    AllowPanning := pmHorizontal;    // pan: horizontal만 (기본 오른쪽 버튼)
    Zoom.Allow := True;
    Panning.MouseWheel := pmwNone;   // 휠은 zoom 전용
    AutoRepaint := True;
  end;

  MCardPn.ActiveCardIndex := 0;
  SetDataTable;
  LoadInitialData;
//  LoadPeakData;

  FFollowLive := True;
  LoadPeakDataFull;     // 최초 1회 전체
//  SetupQuarterTimer;    // 다음 00/15/30/45분에 맞추기
  SetupTimerPeakToQuarter;

  CurSeq := 1;
  StartTimerAtSecond(10, TimerDisp);

  SetupLabel;
  SetupOneGauge(CircularGauge1);
  SetupOneGauge(CircularGauge2);

  DispData;
end;

procedure TEDataF.SetDataTable;
var
  i, j : Integer;
begin
  // 배열 초기화(권장)
  for j := Low(DataTbl) to High(DataTbl) do
    DataTbl[j] := '';

  j := Low(DataTbl); // = 1
  for i := 0 to High(Dm.Sensors) do
  begin
    if Dm.Sensors[i].TAG_TYPE = 2 then
    begin
      DataTbl[j] := Dm.Sensors[i].TBL_NAME;
      if j = High(DataTbl) then
        Break
      else
        Inc(j); // ★ 매칭될 때만 증가
    end;
  end;
end;

procedure TEDataF.LoadInitialData;
var
  i : Integer;
begin
  for i := Low(MTbl) to High(MTbl) do
  begin
    if DataTbl[i] = '' then
      Continue; // 테이블명 없는 슬롯은 스킵

    MTbl[i].DisableControls;
    try
      LoadData(i, DataTbl[i]);
    finally
      MTbl[i].EnableControls;
    end;
  end;

  SetDbgColumn(Dbg2);
end;

procedure TEDataF.LoadPeakData;
var
  i: Integer;
  tagName: string;
  tblSuffix: string;
begin
  // 쿼리 설정
  with QryP do
  begin
    Close;
    SQL.Clear;
    SQL.Add('SELECT peak_rec, peak_power_001, peak_power_002, peak_power_003, ');
    SQL.Add('peak_power_004, peak_power_005, peak_power_006, ');
    SQL.Add('peak_power_007, peak_power_008, peak_power_009 ');
    SQL.Add('FROM peak_power_15min ');
    SQL.Add('WHERE peak_rec >= :start_date ');
    SQL.Add('ORDER BY peak_rec ASC ');
    ParamByName('start_date').AsDateTime := EncodeDate(YearOf(Now), 1, 1);
    Open;
  end;

  // DBChart 설정
  with DBChart1 do
  begin
    // 기존 시리즈 초기화
    for i := 0 to SeriesCount - 1 do
      Series[i].Clear;

    // FSensors에서 TAG_NAME 매핑
    for i := 0 to Length(Dm.FSensors) - 1 do
    begin
      // TBL_NAME의 마지막 3자리 추출 (예: '001')
      tblSuffix := Copy(Dm.FSensors[i].TBL_NAME, Length(Dm.FSensors[i].TBL_NAME) - 2, 3);
      tagName := Dm.FSensors[i].TAG_NAME;

      // Series1 ~ Series9 설정
      case i + 1 of
        1:
          begin
            Series1.DataSource := QryP;
            Series1.XValues.DateTime := True;
            Series1.XValues.ValueSource := 'peak_rec';
            Series1.YValues.ValueSource := 'peak_power_' + tblSuffix;
            Series1.Title := tagName; // 예: '전체전력'
          end;
        2:
          begin
            Series2.DataSource := QryP;
            Series2.XValues.DateTime := True;
            Series2.XValues.ValueSource := 'peak_rec';
            Series2.YValues.ValueSource := 'peak_power_' + tblSuffix;
            Series2.Title := tagName; // 예: '열풍기'
          end;
        3:
          begin
            Series3.DataSource := QryP;
            Series3.XValues.DateTime := True;
            Series3.XValues.ValueSource := 'peak_rec';
            Series3.YValues.ValueSource := 'peak_power_' + tblSuffix;
            Series3.Title := tagName; // 예: '히트펌프'
          end;
        4:
          begin
            Series4.DataSource := QryP;
            Series4.XValues.DateTime := True;
            Series4.XValues.ValueSource := 'peak_rec';
            Series4.YValues.ValueSource := 'peak_power_' + tblSuffix;
            Series4.Title := tagName; // 예: '전력센서4'
          end;
        5:
          begin
            Series5.DataSource := QryP;
            Series5.XValues.DateTime := True;
            Series5.XValues.ValueSource := 'peak_rec';
            Series5.YValues.ValueSource := 'peak_power_' + tblSuffix;
            Series5.Title := tagName; // 예: '전력센서5'
          end;
        6:
          begin
            Series6.DataSource := QryP;
            Series6.XValues.DateTime := True;
            Series6.XValues.ValueSource := 'peak_rec';
            Series6.YValues.ValueSource := 'peak_power_' + tblSuffix;
            Series6.Title := tagName; // 예: '전력센서6'
          end;
        7:
          begin
            Series7.DataSource := QryP;
            Series7.XValues.DateTime := True;
            Series7.XValues.ValueSource := 'peak_rec';
            Series7.YValues.ValueSource := 'peak_power_' + tblSuffix;
            Series7.Title := tagName; // 예: '전력센서7'
          end;
        8:
          begin
            Series8.DataSource := QryP;
            Series8.XValues.DateTime := True;
            Series8.XValues.ValueSource := 'peak_rec';
            Series8.YValues.ValueSource := 'peak_power_' + tblSuffix;
            Series8.Title := tagName; // 예: '전력센서8'
          end;
        9:
          begin
            Series9.DataSource := QryP;
            Series9.XValues.DateTime := True;
            Series9.XValues.ValueSource := 'peak_rec';
            Series9.YValues.ValueSource := 'peak_power_' + tblSuffix;
            Series9.Title := tagName; // 예: '전력센서9'
          end;
      end;
    end;

// horizontal만 설정 (pmBoth 제거)

    TabStop := True; // 마우스 휴 이벤트 수신
    Zoom.Allow := True; // Zoom 활성화
    Zoom.Animated := True; // 부드러운 Zoom
     // horizontal만 설정
    Zoom.MouseButton := mbLeft;
    Zoom.Direction := tzdHorizontal;
    AllowPanning := pmHorizontal;  // pmBoth 대신 horizontal

    // X축 날짜 표시 설정
    Axes.Bottom.LabelStyle := talValue;
    Axes.Bottom.DateTimeFormat := 'mm-dd hh:nn';
    Axes.Bottom.Increment := 1 / (24 * 2);
    Axes.Bottom.ExactDateTime := True;
    Axes.Bottom.LabelsSeparation := 10;

    // (선택) 확대 애니메이션/마우스 박스 줌 등
    //DBChart1.Zoom.Animated := True;

  end;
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
  i : Integer;
  XVal : Double;
  FoundX: Boolean;
  FormatStr : string;
begin
  FoundX := False;
  FormatStr := '#,##0.0 W';

  XVal := DBChart1.Series[CurSeq - 1].XValue[ValueIndex];

  DispLabel(XVal, CurSeq);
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
  FormatStr := '#,##0.0 W';

// 지연 방지: Shift 없고, pan/zoom 중이 아니면만 호출
  if (ssLeft in Shift) or (ssRight in Shift) or DBChart1.Zoomed then
  begin
    // pan/zoom 중: hover 무시 (lag 줄임)
    if LbDt.Caption <> '' then
    begin
      LbDt.Caption := '';
      LbS1.Caption := '';
    end;
    Exit;
  end;

  ValueIndex := DBChart1.Series[CurSeq - 1].Clicked(X, Y);

  if ValueIndex <> -1 then
  begin
    XVal := DBChart1.Series[CurSeq - 1].XValue[ValueIndex];
    LbDt.Caption := FormatDateTime('mm-dd HH:nn', XVal);
    LbS1.Caption := FormatFloat(FormatStr, DBChart1.Series[CurSeq - 1].YValue[ValueIndex]);
    LbS1.Font.Color := DBChart1.Series[CurSeq - 1].Color;
  end
  else
  begin
    LbDt.Caption := '';
    LbS1.Caption := '';
    DispCurLabel;
  end;

end;

procedure TEDataF.DBChart1MouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);

const
  ZoomStep = 110; // 110% 확대 (= 약 10% 확대), 축소는 역수
begin
  // Shift/Ctrl 무시: 항상 horizontal
  DBChart1.Zoom.Direction := tzdHorizontal;

  if WheelDelta > 0 then
    DBChart1.ZoomPercent(ZoomStep)          // 앞으로 스크롤 → 확대
  else
    DBChart1.ZoomPercent(10000 div ZoomStep); // 뒤로 스크롤 → 축소

  Handled := True;
end;

procedure TEDataF.DBChart1Scroll(Sender: TObject);
begin
  sBtn1.Visible := true;
end;

procedure TEDataF.DBChart1Zoom(Sender: TObject);
begin
  sBtn1.Visible := true;
end;

procedure TEDataF.sBtn1Click(Sender: TObject);
begin
  DBChart1.AutoRepaint := False; // 지연 방지

  try
    while DBChart1.Zoomed do
      DBChart1.UndoZoom;

    DBChart1.Axes.Bottom.Automatic := True;
    DBChart1.Axes.Left.Automatic := True;
    ApplyChartView; // 축 재설정
  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;

  sBtn1.Visible := False;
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
        CommonLog.FileLog(etReport, 'EDataF', 'Qry1.Open 오류', E.Message);
        Exit;
      end;
    end;

    i := Qry1.RecordCount;
    MemTable.SortOrder := 'Rec DESC';  // 먼저 정렬 지정
    MemTable.LoadFromDataSet(Qry1, -1, lmCopy, True); // Open 자동됨
    MemTable.First;

//    CommonLog.FileLog(etReport, 'EDataF', 'Electric Query Data Load!!', TblName);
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
        CommonLog.FileLog(etReport, 'EDataF', 'Qry1.Open 오류', E.Message);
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
    CommonLog.FileLog(etReport, 'EDataF', 'Electric New Data Appended', '');
  end;

  LastRec[Seq] := LRec;
//  Dbg2.Invalidate;
//  DispData(Seq);
end;

procedure TEDataF.DispData;
begin
  with QryC do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT ''t0102001'' AS TblName, t.* FROM t0102001 t ');
    Sql.Add('WHERE t.Rec = (SELECT MAX(Rec) FROM t0102001)          ');
    Sql.Add('UNION ALL                                              ');
    Sql.Add('SELECT ''t0102002'' AS TblName, t.* FROM t0102002 t ');
    Sql.Add('WHERE t.Rec = (SELECT MAX(Rec) FROM t0102002)          ');
    Sql.Add('UNION ALL                                              ');
    Sql.Add('SELECT ''t0102003'' AS TblName, t.* FROM t0102003 t ');
    Sql.Add('WHERE t.Rec = (SELECT MAX(Rec) FROM t0102003)          ');
    Sql.Add('UNION ALL                                              ');
    Sql.Add('SELECT ''t0102004'' AS TblName, t.* FROM t0102004 t ');
    Sql.Add('WHERE t.Rec = (SELECT MAX(Rec) FROM t0102004)          ');
    Sql.Add('UNION ALL                                              ');
    Sql.Add('SELECT ''t0102005'' AS TblName, t.* FROM t0102005 t ');
    Sql.Add('WHERE t.Rec = (SELECT MAX(Rec) FROM t0102005)          ');
    Sql.Add('UNION ALL                                              ');
    Sql.Add('SELECT ''t0102006'' AS TblName, t.* FROM t0102006 t ');
    Sql.Add('WHERE t.Rec = (SELECT MAX(Rec) FROM t0102006)          ');
    Sql.Add('UNION ALL                                              ');
    Sql.Add('SELECT ''t0102007'' AS TblName, t.* FROM t0102007 t ');
    Sql.Add('WHERE t.Rec = (SELECT MAX(Rec) FROM t0102007)          ');
    Sql.Add('UNION ALL                                              ');
    Sql.Add('SELECT ''t0102008'' AS TblName, t.* FROM t0102008 t ');
    Sql.Add('WHERE t.Rec = (SELECT MAX(Rec) FROM t0102008)          ');
    Sql.Add('UNION ALL                                              ');
    Sql.Add('SELECT ''t0102009'' AS TblName, t.* FROM t0102009 t ');
    Sql.Add('WHERE t.Rec = (SELECT MAX(Rec) FROM t0102009)          ');
    Open;
  end;

  if QryC.RecordCount > 0 then DispCurView;

end;

procedure TEDataF.DispLabel(DispDate: tdatetime; dSeq: integer);
var
  DispTbl, ChartTitle : string;
  i : integer;
  MemTable : TMemTableEh;
begin
  MemTable := Mtbl[dSeq];
  MemTable.First;

  for i := 0 to 10 do
    LbView[i].Font.Color := DBChart1.Series[CurSeq - 1].Color;

  if MemTable.Locate('Rec',DispDate, []) then
  begin
    LbView[00].Caption := FormatDateTime('yy-mm-dd hh:nn:ss', MemTable.fieldByname('Rec').AsDatetime);
    LbView[01].Caption := FormatFloat('#,##0.0', MemTable.fieldByname('SumI').AsFloat);
    LbView[02].Caption := FormatFloat('#,##0.00',MemTable.fieldByname('TotAct').AsFloat / 1000);
    LbView[03].Caption := FormatFloat('#,##0.0', MemTable.fieldByname('AvgVLN').AsFloat);
    LbView[04].Caption := FormatFloat('#,##0.0', MemTable.fieldByname('TotPF').AsFloat * 100);
    LbView[05].Caption := FormatFloat('#,##0.0', MemTable.fieldByname('TotAct').AsFloat);
    LbView[06].Caption := FormatFloat('#,##0.0', MemTable.fieldByname('TotRec').AsFloat);
    LbView[07].Caption := FormatFloat('#,##0.0', MemTable.fieldByname('TotApp').AsFloat);
    LbView[08].Caption := FormatFloat('#,##0.0', MemTable.fieldByname('TotActEng').AsFloat);
    LbView[09].Caption := FormatFloat('#,##0.0', MemTable.fieldByname('TotRecEng').AsFloat);
    LbView[10].Caption := FormatFloat('#,##0.0', MemTable.fieldByname('TotAppEng').AsFloat);
  end;

end;


procedure TEDataF.DispCurView;
var
  ChartTitle : string;
  i : integer;
begin
  DispCurLabel;

  ChartTitle := '15분 평균전력  (' + Dm.FSensors[CurSeq -1].TAG_NAME + ')';

  with DBChart1 do
  begin
    for i := 0 to SeriesCount - 1 do
      Series[i].Visible:= False;

    Series[CurSeq - 1].Visible:= True;
    Legend.Visible := False;
    Title.Text.Clear;
    Title.Text.Add(ChartTitle);
  end;

  ApplyChartView;
  SetDbg3Color;
end;

procedure TEDataF.DispCurLabel;
var
  DispTbl : string;
  i : integer;
begin
  Case CurSeq of
    1: DispTbl := 't0102001';
    2: DispTbl := 't0102002';
    3: DispTbl := 't0102003';
    4: DispTbl := 't0102004';
    5: DispTbl := 't0102005';
    6: DispTbl := 't0102006';
    7: DispTbl := 't0102007';
    8: DispTbl := 't0102008';
    9: DispTbl := 't0102009';
  End;

  MDs.DataSet := MTbl[CurSeq];
  SetDbgColumn(Dbg2);

  for i := 0 to 10 do
  begin
    LbView[i].Caption := '';
    LbView[i].Font.Color := clNavy;
  end;

  CircularGauge1.Value := 0.0;

  QryC.First;
  if QryC.Locate('TblName',DispTbl, []) then
  begin
    LbView[00].Caption := FormatDateTime('yy-mm-dd hh:nn:ss', QryC.fieldByname('Rec').AsDatetime);
    LbView[01].Caption := FormatFloat('#,##0.0', QryC.fieldByname('SumI').AsFloat);
    LbView[02].Caption := FormatFloat('#,##0.00',QryC.fieldByname('TotAct').AsFloat / 1000);
    LbView[03].Caption := FormatFloat('#,##0.0', QryC.fieldByname('AvgVLN').AsFloat);
    LbView[04].Caption := FormatFloat('#,##0.0', QryC.fieldByname('TotPF').AsFloat * 100);
    LbView[05].Caption := FormatFloat('#,##0.0', QryC.fieldByname('TotAct').AsFloat);
    LbView[06].Caption := FormatFloat('#,##0.0', QryC.fieldByname('TotRec').AsFloat);
    LbView[07].Caption := FormatFloat('#,##0.0', QryC.fieldByname('TotApp').AsFloat);
    LbView[08].Caption := FormatFloat('#,##0.0', QryC.fieldByname('TotActEng').AsFloat);
    LbView[09].Caption := FormatFloat('#,##0.0', QryC.fieldByname('TotRecEng').AsFloat);
    LbView[10].Caption := FormatFloat('#,##0.0', QryC.fieldByname('TotAppEng').AsFloat);

    CircularGauge1.Value := QryC.fieldByname('SumI').AsFloat;
    CircularGauge2.Value := QryC.fieldByname('TotAct').AsFloat / 1000;
  end;

  LbTagName.Caption := Dm.FSensors[CurSeq -1].TAG_NAME;

end;



procedure TEDataF.ApplyChartView;
const
  VIEW_DAYS        = 3.0;   // 기본 가시 폭: 3일
  RIGHT_PAD_P_FEW  = 0.50;  // 적은 데이터일 때 오른쪽 여유(가로폭의 50%)
  TARGET_COUNT     = 96 * 3; // 15분 × 3일 = 288
var
  S     : TChartSeries;
  Cnt   : Integer;
  MinX  : Double;
  MaxX  : Double;
  ViewMax : Double;
  PadX  : Double;
  MinY, MaxY, PadY : Double;
begin
  if (CurSeq <= 0) or (CurSeq > DBChart1.SeriesCount) then Exit;
  S := DBChart1.Series[CurSeq - 1];
  if (S = nil) or (S.Count = 0) then Exit;

  Cnt  := S.Count;
  MinX := S.XValues.MinValue;
  MaxX := S.XValues.MaxValue;

  // X축: 데이터가 3일치보다 적으면 "무조건 왼쪽부터 시작"
  DBChart1.BottomAxis.Automatic := False;
  DBChart1.BottomAxis.AutomaticMinimum := False;
  DBChart1.BottomAxis.AutomaticMaximum := False;

  if Cnt < TARGET_COUNT then
  begin
    PadX := VIEW_DAYS * RIGHT_PAD_P_FEW;  // 오른쪽 넉넉한 여유
    ViewMax := MinX + VIEW_DAYS + PadX;   // ← 최소는 항상 MinX로 고정
    DBChart1.BottomAxis.SetMinMax(MinX, ViewMax);
  end
  else
  begin
    // 충분하면 최근 3일(원하시는 기존 로직 유지 가능)
    PadX := VIEW_DAYS * 0.10;
    DBChart1.BottomAxis.SetMinMax(MaxX - VIEW_DAYS, MaxX + PadX);
  end;

  // Y축 상단 10% 여유
  MinY := S.YValues.MinValue;
  MaxY := S.YValues.MaxValue;
  DBChart1.LeftAxis.Automatic := False;
  DBChart1.LeftAxis.AutomaticMinimum := True;
  DBChart1.LeftAxis.AutomaticMaximum := False;
  PadY := IfThen(MaxY > MinY, (MaxY - MinY) * 0.10, 0.10);
  DBChart1.LeftAxis.Maximum := MaxY + PadY;

  // 팬/휠 동작(선택)
//  DBChart1.AllowPanning := pmHorizontal;
//  DBChart1.Panning.MouseWheel := pmwNormal;

  // 보기용 약간의 픽셀 여백
  DBChart1.Axes.Left.MaximumOffset := 6;
  DBChart1.Axes.Bottom.MaximumOffset := 6;

  DBChart1.Zoom.Direction := tzdHorizontal;
  DBChart1.AllowPanning := pmHorizontal;

  // 지연 최소화 (기존 유지)
  TThread.ForceQueue(nil, procedure begin DBChart1.Repaint; end);
end;


procedure TEDataF.SetDbgColumn(Dbg:TDBGridEh);
var
  i : integer;
begin
  Dbg.AutoFitColWidths := False;
  Dbg.Columns[0].Alignment := taCenter;
  Dbg.Columns[1].Width := 150;

  Dbg.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg.Columns[0].Alignment := taCenter;
  Dbg.Columns[0].Title.Font.Size := 10;
  Dbg.Columns[0].Title.Font.Style:= [fsBold];
  Dbg.Columns[0].Title.Alignment := taCenter;


  Dbg.Columns[1].DisplayFormat := '#,##0.0'; // TotAct
  Dbg.Columns[2].DisplayFormat := '#,##0.0'; // TotRec
  Dbg.Columns[3].DisplayFormat := '#,##0.0'; // TotApp
  Dbg.Columns[4].DisplayFormat := '#,##0.000'; // TotPF
  Dbg.Columns[5].DisplayFormat := '#,##0.0'; // SumI
  Dbg.Columns[6].DisplayFormat := '#,##0.0'; // AvgVLN
  Dbg.Columns[7].DisplayFormat := '#,##0.00'; // TotActEng
  Dbg.Columns[8].DisplayFormat := '#,##0.00'; // TotRecEng
  Dbg.Columns[9].DisplayFormat := '#,##0.00'; // TotAppEng

  Dbg.Columns[0].Title.Font.Size := 10;
  for i := 1 to 9 do
  begin
    Dbg.Columns[i].Width := 120;
    Dbg.Columns[i].Title.Font.Size := 10;
    Dbg.Columns[i].Title.Font.Style:= [fsBold];
    Dbg.Columns[i].Title.Alignment := taCenter;
  end;

  Dbg.Columns[0].Title.Caption := '즉정시각';
  Dbg.Columns[1].Title.Caption := '유효전력';
  Dbg.Columns[2].Title.Caption := '무효전력';
  Dbg.Columns[3].Title.Caption := '피상전력';
  Dbg.Columns[4].Title.Caption := '합산역률';
  Dbg.Columns[5].Title.Caption := '합산전류';
  Dbg.Columns[6].Title.Caption := '평균전압';
  Dbg.Columns[7].Title.Caption := '유효전력량';
  Dbg.Columns[8].Title.Caption := '무효전력량';
  Dbg.Columns[9].Title.Caption := '피상전력량';

end;

procedure TEDataF.SetPeakDbgColumn;
var
  i : integer;
begin
  Dbg3.AutoFitColWidths := False;
  Dbg3.Columns[0].Alignment := taCenter;
  Dbg3.Columns[1].Width := 150;

  Dbg3.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg3.Columns[0].Alignment := taCenter;

  Dbg3.Columns[0].Title.Font.Size := 10;
  Dbg3.Columns[0].Title.Font.Style:= [fsBold];
  Dbg3.Columns[0].Title.Caption := '즉정시각';
  Dbg3.Columns[0].Title.Alignment := taCenter;

  Dbg3.Columns[1].DisplayFormat := '#,##0.00'; // TotAct
  Dbg3.Columns[2].DisplayFormat := '#,##0.00'; // TotRec
  Dbg3.Columns[3].DisplayFormat := '#,##0.00'; // TotApp
  Dbg3.Columns[4].DisplayFormat := '#,##0.00'; // TotPF
  Dbg3.Columns[5].DisplayFormat := '#,##0.00'; // SumI
  Dbg3.Columns[6].DisplayFormat := '#,##0.00'; // AvgVLN
  Dbg3.Columns[7].DisplayFormat := '#,##0.00'; // TotActEng
  Dbg3.Columns[8].DisplayFormat := '#,##0.00'; // TotRecEng
  Dbg3.Columns[9].DisplayFormat := '#,##0.00'; // TotAppEng

  Dbg3.Columns[0].Title.Font.Size := 10;
  for i := 1 to 9 do
  begin
    Dbg3.Columns[i].Width := 150;
    Dbg3.Columns[i].Title.Font.Size := 10;
    Dbg3.Columns[i].Title.Font.Style:= [fsBold];
    Dbg3.Columns[i].Title.Caption := Dm.FSensors[i-1].TAG_NAME;
    Dbg3.Columns[i].Title.Alignment := taCenter;
  end;

end;


procedure TEDataF.StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
var
  nowT, targetT, baseT: TDateTime;  // ← inc 대신 baseT 사용
  msUntil: Cardinal;
begin
  if (TargetSecond < 0) or (TargetSecond > 59) then
    raise Exception.Create('TargetSecond must be 0..59');

  FTargetSecond := TargetSecond;
  Timer.Enabled := False;

  nowT := Now;
  if SecondOf(nowT) < TargetSecond then
    targetT := RecodeTime(nowT, HourOf(nowT), MinuteOf(nowT), TargetSecond, 0)
  else
  begin
    baseT   := IncMinute(nowT, 1);
    targetT := RecodeTime(baseT, HourOf(baseT), MinuteOf(baseT), TargetSecond, 0);
  end;

  msUntil := MilliSecondsBetween(Now, targetT);
  if msUntil = 0 then msUntil := 1;

  FreeAndNil(FAlignTimer);
  FAlignTimer := TTimer.Create(Self);
  FAlignTimer.Interval := msUntil;
  FAlignTimer.OnTimer  := AlignTimerOnce;
  FAlignTimer.Enabled  := True;
end;


procedure TEDataF.AlignTimerOnce(Sender: TObject);
var
  nextT, baseT: TDateTime;
begin
  FAlignTimer.Enabled := False;
  FreeAndNil(FAlignTimer);

  baseT := IncMinute(Now, 1);
  nextT := RecodeTime(baseT, HourOf(baseT), MinuteOf(baseT), FTargetSecond, 0);

  TimerDisp.Interval := MilliSecondsBetween(Now, nextT);
  if TimerDisp.Interval = 0 then TimerDisp.Interval := 1;

  TimerDisp.Enabled := True;
end;


procedure TEDataF.TimerDispTimer(Sender: TObject);
var
  Tmr: TTimer;
  nextT, baseT: TDateTime;
begin
  Tmr := TTimer(Sender);

  // 부트스트랩 틱: 주기를 60초로 맞추고(필요하면 작업은 스킵)
  if Tmr.Tag = 1 then
  begin
    Tmr.Tag := 0;
    Tmr.Interval := 60000;   // 이후엔 정확히 60초 간격
    Exit;
  end;

  if not TimerDisp.Enabled then Exit;

  LoadData(CurSeq, DataTbl[CurSeq] );
  Dispdata;

  if not sBtn1.Visible then
    ApplyChartView;

  // 램프를 파란색으로 켬
  Shape1.Brush.Color := clGreen; //clLime;

  TThread.CreateAnonymousThread(
    procedure
    begin
      Sleep(500);
      TThread.Synchronize(nil,
        procedure
        begin
          Shape1.Brush.Color := clCream; // 원래 색
        end
      );
    end
  ).Start;

//   RetargetMainTimer; // 매번 다음 목표 시각으로 재정렬
// ★ 같은 베이스에서 시/분을 뽑는다
  baseT := IncMinute(Now, 1);
  nextT := RecodeTime(baseT, HourOf(baseT), MinuteOf(baseT), FTargetSecond, 0);

  TimerDisp.Interval := MilliSecondsBetween(Now, nextT);
  if TimerDisp.Interval = 0 then TimerDisp.Interval := 1;

end;


procedure TEDataF.SetupGauge;
begin
end;

procedure TEDataF.SetupLabel;
begin
  LbView[0] := LbView0;
  LbView[1] := LbView1;
  LbView[2] := LbView2;
  LbView[3] := LbView3;
  LbView[4] := LbView4;
  LbView[5] := LbView5;
  LbView[6] := LbView6;
  LbView[7] := LbView7;
  LbView[8] := LbView8;
  LbView[9] := LbView9;
  LbView[10]:= LbView10;
end;

procedure TEDataF.SetupOneGauge(CGauge: TCircularGauge);
var
  G: TCircularGauge;
begin
  G := CGauge;// 이미 올려둔 시리즈가 있다면 캐스팅해서 쓰세요.

  // 눈금(스케일) 숫자 색상
  G.Axis.LabelsFont.Color := clBlack;

  // (선택) 숫자 회전/배치 조정
  G.RotateLabels := False;   // 모두 수평으로
  G.LabelsInside := True;    // 눈금을 안쪽에

  // 테두리 완전히 숨기기
  G.Frame.Visible := False;

{  // 또는 각 링의 그라데이션/색 제어

  with G.Frame do
  begin
    InnerBrush.Gradient.Visible  := False;
    MiddleBrush.Gradient.Visible := False;
    OuterBrush.Gradient.Visible  := False;

    InnerBrush.BackColor  := $E0E0E0;
    MiddleBrush.BackColor := $C0C0C0;
    OuterBrush.BackColor  := $E0E0E0;
  end;
}
end;

procedure TEDataF.LoadPeakDataFull;
begin
  // MemTableEh를 비우고 스키마 준비
  if not MT_Peak.Active then
  begin
    MT_Peak.FieldDefs.Clear;
    MT_Peak.FieldDefs.Add('peak_rec', ftDateTime);
    MT_Peak.FieldDefs.Add('peak_power_001', ftFloat);
    MT_Peak.FieldDefs.Add('peak_power_002', ftFloat);
    MT_Peak.FieldDefs.Add('peak_power_003', ftFloat);
    MT_Peak.FieldDefs.Add('peak_power_004', ftFloat);
    MT_Peak.FieldDefs.Add('peak_power_005', ftFloat);
    MT_Peak.FieldDefs.Add('peak_power_006', ftFloat);
    MT_Peak.FieldDefs.Add('peak_power_007', ftFloat);
    MT_Peak.FieldDefs.Add('peak_power_008', ftFloat);
    MT_Peak.FieldDefs.Add('peak_power_009', ftFloat);
    MT_Peak.CreateDataSet;
    MT_Peak.Open;

    // 정렬: peak_rec 기준 오름차순
//    MT_Peak.IndexFieldNames := 'peak_rec';
    MT_Peak.SortOrder := 'peak_rec DESC';
  end
  else
    MT_Peak.EmptyTable;

  // 초기 쿼리
  with QryP do
  begin
    Close;
    SQL.Clear;
    SQL.Add('SELECT peak_rec, peak_power_001, peak_power_002, peak_power_003, ');
    SQL.Add('       peak_power_004, peak_power_005, peak_power_006, ');
    SQL.Add('       peak_power_007, peak_power_008, peak_power_009 ');
    SQL.Add('FROM peak_power_15min ');
    SQL.Add('WHERE peak_rec >= :start_date ');
    SQL.Add('ORDER BY peak_rec ASC ');
    ParamByName('start_date').AsDateTime := EncodeDate(YearOf(Now), 1, 1);
    Open;
  end;

  // 한번에 복사(빠르고 깔끔) ? Append 모드도 가능하지만 처음은 교체
  MT_Peak.LoadFromDataSet(QryP, -1, lmCopy, True);

  // 바인딩 & 뷰 적용
  BindSeriesToMemTable;
  if FFollowLive then
    ApplyChartView;

  DS_Peak.DataSet := MT_Peak;
  DBg3.DataSource := DS_Peak;
  SetPeakDbgColumn;

  DBChart1.Repaint;
end;


procedure TEDataF.Pn15mClick(Sender: TObject);
begin
  PnView.Color := clScrollBar;
  PnData.Color := clScrollBar;
  Pn15m.Color := $00FCF2EB;

  MCardPn.ActiveCardIndex := 2;
end;

procedure TEDataF.PnDataClick(Sender: TObject);
begin
  PnView.Color := clScrollBar;
  PnData.Color := $00FCF2EB;
  Pn15m.Color := clScrollBar;

  MCardPn.ActiveCardIndex := 1;
end;

procedure TEDataF.PnViewClick(Sender: TObject);
begin
  PnView.Color := $00FCF2EB;
  PnData.Color := clScrollBar;
  Pn15m.Color := clScrollBar;

  MCardPn.ActiveCardIndex := 0;
end;

procedure TEDataF.SetDbg3Color;
var
  i: Integer;
begin
  for i := 0 to Dbg3.Columns.Count - 1 do
    Dbg3.Columns[i].Color := clWindow;

  Dbg3.Columns[CurSeq].Color := $C7F7FA;
end;

procedure TEDataF.BindSeriesToMemTable;
const
  FIELD_PREFIX = 'peak_power_'; // + '001'..'009'
var
  i: Integer;
  suffix: string;
  S: TChartSeries;
begin
  // 각 시리즈를 같은 MemTableEh에 바인딩, X=peak_rec, Y=peak_power_00X
  for i := 1 to 9 do
  begin
    suffix := Format('%.3d', [i]); // 001..009
    case i of
      1: S := Series1;
      2: S := Series2;
      3: S := Series3;
      4: S := Series4;
      5: S := Series5;
      6: S := Series6;
      7: S := Series7;
      8: S := Series8;
      9: S := Series9;
    end;

    S.DataSource := MT_Peak;
    S.XValues.DateTime := True;
    S.XValues.ValueSource := 'peak_rec';
    S.YValues.ValueSource := FIELD_PREFIX + suffix;

    // 보기 옵션(펜 굵기 등)
    S.Marks.Visible := False;
    TFastLineSeries(S).LinePen.Width := 2;
  end;

  // 축 포맷
  with DBChart1.Axes.Bottom do
  begin
    LabelStyle := talValue;
    DateTimeFormat := 'mm-dd hh:nn';
    Increment := 1/(24*2); // 30분 간격
    ExactDateTime := True;
    LabelsSeparation := 10;
  end;

  DBChart1.Legend.Visible := False;
  DBChart1.Zoom.Allow := True;
  DBChart1.AllowPanning := pmBoth;
end;

function TEDataF.GetLastRecFromMem: TDateTime;
begin
  if (not MT_Peak.Active) or MT_Peak.IsEmpty then
    Exit(EncodeDate(YearOf(Now), 1, 1)); // 비었으면 연초부터
  // IndexFieldNames = 'peak_rec' 이므로 Last로 이동 후 읽기
  MT_Peak.First;
  Result := MT_Peak.FieldByName('peak_rec').AsDateTime;
end;

procedure TEDataF.RefreshPeakDataIncremental;
var
  last_rec: TDateTime;
  i: integer;
  FieldMap: TDictionary<string, TField>;
  Field: TField;
begin
  last_rec := GetLastRecFromMem;

  // 새 데이터만 조회
  with QryP do
  begin
    Close;
    SQL.Clear;
    SQL.Add('SELECT peak_rec, peak_power_001, peak_power_002, peak_power_003, ');
    SQL.Add('       peak_power_004, peak_power_005, peak_power_006, ');
    SQL.Add('       peak_power_007, peak_power_008, peak_power_009 ');
    SQL.Add('FROM peak_power_15min ');
    SQL.Add('WHERE peak_rec > :last_rec ');
    SQL.Add('ORDER BY peak_rec ASC ');
    ParamByName('last_rec').AsDateTime := last_rec;
    Open;
  end;

  if not QryP.IsEmpty then
  begin
    // 깜빡임 최소화
    DBChart1.AutoRepaint := False;
    try
      // 델타만 Append ? 중복 없이 빠르게 합쳐짐
//      MT_Peak.LoadFromDataSet(QryP, lmAppend);
//      MT_Peak.LoadFromDataSet(Qry1, -1, lmAppend, True); // Open 자동됨

      FieldMap := TDictionary<string, TField>.Create;
      try
        if QryP.RecordCount > 0 then
        begin
          for i := 0 to MT_Peak.FieldCount - 1 do
            FieldMap.Add(MT_Peak.Fields[i].FieldName, MT_Peak.Fields[i]);
        end;

        while not QryP.Eof do
        begin
          MT_Peak.Append;
          for i := 0 to QryP.FieldCount - 1 do
            if FieldMap.TryGetValue(QryP.Fields[i].FieldName, Field) then
              Field.Assign(QryP.Fields[i]);
          MT_Peak.Post;
          QryP.Next;
        end;
      finally
        FieldMap.Free;
      end;

      MT_Peak.SortOrder := 'Rec DESC';

      // 차트에 데이터 변경 알리기
      // (대부분은 DataSource 연결 시 자동 반영되지만, 안전하게)
      Series1.CheckDataSource;
      Series2.CheckDataSource;
      Series3.CheckDataSource;
      Series4.CheckDataSource;
      Series5.CheckDataSource;
      Series6.CheckDataSource;
      Series7.CheckDataSource;
      Series8.CheckDataSource;
      Series9.CheckDataSource;

      if FFollowLive and (not DBChart1.Zoomed) then
        ApplyChartView;
    finally
      DBChart1.AutoRepaint := True;
      DBChart1.Repaint;
    end;
  end;
end;

procedure TEDataF.TimerPeakTimer(Sender: TObject);
var
  target, baseT: TDateTime;
  msUntil: Cardinal;
  oldColor: TColor;
begin
  TimerPeak.Enabled := False;
  try
    // 램프를 파란색으로 켬
    oldColor := Shape1.Brush.Color;   // ← 현재 색 저장
    Shape2.Brush.Color := clBlue;

    // 1초 뒤 원래 색으로 복귀
    TThread.CreateAnonymousThread(
      procedure
      var keepColor: TColor;
      begin
        keepColor := oldColor;
        Sleep(500);
        TThread.Synchronize(nil,
          procedure
          begin
            // 폼/컨트롤 파괴 중 가드
            if (not (csDestroying in Self.ComponentState)) and Assigned(Shape1) then
              Shape2.Brush.Color := keepColor;   // ← Shape1로 복구 (오타 수정)
          end
        );
      end
    ).Start;

    // 실제 작업
    RefreshPeakDataIncremental;
  finally
    // 다음 01/16/31/46분의 30초로 재정렬
    target := NextQuarterAnchor(Now, 30);
    if target <= Now then                    // ← 드문 레이스 가드
      target := NextQuarterAnchor(IncSecond(Now, 1), 30);

    msUntil := MilliSecondsBetween(Now, target);
    if msUntil = 0 then msUntil := 1;

    TimerPeak.Interval := msUntil;
    TimerPeak.Enabled  := True;
  end;
end;

{
procedure TEDataF.TimerPeakTimer(Sender: TObject);
begin
  TimerPeak.Enabled := False;
  try
    RefreshPeakDataIncremental;
  finally
    // 다음부터는 정확히 15분 간격으로 반복
    TimerPeak.Interval := 15 * 60 * 1000;
    TimerPeak.Enabled := True;
  end;
end;
}

procedure TEDataF.SetupQuarterTimer;
var
  nowT, baseT, nextQ: TDateTime;
  m: Integer;
  ms: Integer;
begin
  nowT := Now;

  // 초/밀리초를 0으로 만든 기준 시간
  baseT := RecodeSecond(nowT, 0);

  // 현재 분에서 15로 나눈 나머지
  m := MinuteOf(nowT) mod 15;

  if m = 0 then
    nextQ := IncMinute(baseT, 15)     // 정각/15/30/45일 때 → 다음 15분
  else
    nextQ := IncMinute(baseT, 15 - m); // 나머지만큼 보정해서 다음 15분

  ms := MillisecondsBetween(nowT, nextQ);
  if ms < 200 then
    ms := 200; // 최소 보정

  TimerPeak.Enabled := False;
  TimerPeak.Interval := ms;
  TimerPeak.OnTimer := TimerPeakTimer;
  TimerPeak.Enabled := True;
end;

procedure TEDataF.SetupTimerPeakToQuarter;
var
  target: TDateTime;
  msUntil: Cardinal;
begin
  TimerPeak.Enabled := False;
  target  := NextQuarterAnchor(Now, 30);
  msUntil := MilliSecondsBetween(Now, target);
  if msUntil = 0 then msUntil := 1;
  TimerPeak.Interval := msUntil;
  TimerPeak.Enabled  := True;
end;


end.
