unit TempData01;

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
  System.Generics.Collections, System.Generics.Defaults, System.StrUtils;

type
  TTData1F = class(TForm)
    Label1: TLabel;
    LbTimeT: TLabel;
    Panel1: TPanel;
    TCardPn: TCardPanel;
    Card1: TCard;
    ImgTemp1: TImage;
    LbTemp2: TLabel;
    LbFlow1: TLabel;
    LbTemp1Ss: TLabel;
    LbTemp2Ss: TLabel;
    LbFlow1Ss: TLabel;
    LbTemp1: TLabel;
    LbEc: TLabel;
    LbAFlow: TLabel;
    LbTemp2A: TLabel;
    LbTemp1A: TLabel;
    LbEcA: TLabel;
    ImgEcph: TImage;
    PnLegend: TPanel;
    ImgRet: TImage;
    ImgCal: TImage;
    ImgZoomIn: TImage;
    ImgZoomOut: TImage;
    PnDisp: TPanel;
    LbDt: TLabel;
    LbS1: TLabel;
    LbS2: TLabel;
    LbS3: TLabel;
    LbS1T: TLabel;
    LbS2T: TLabel;
    LbS3T: TLabel;
    LbS4T: TLabel;
    LbS4: TLabel;
    LbS5T: TLabel;
    LbS5: TLabel;
    RbT: TRadioButton;
    RbF: TRadioButton;
    RbA: TRadioButton;
    Cdar1: TMonthCalendar;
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
    ImgP22: TImage;
    Image12: TImage;
    ImgArrR: TImage;
    LbEquip: TLabel;
    ImgArrL: TImage;
    Lblbld: TLabel;
    ImgP11: TImage;
    ImgP21: TImage;
    ImgP12: TImage;
    DbN1: TDBNavigator;
    BtnCSV: TBitBtn;
    TimerDisp: TTimer;
    Timer1: TTimer;
    DBChart1: TDBChart;
    PnLeg1: TPanel;
    CbLeg1: TCheckBox;
    LbLeg1: TLabel;
    PnLeg2: TPanel;
    LbLeg2: TLabel;
    CbLeg2: TCheckBox;
    PnLeg3: TPanel;
    LbLeg3: TLabel;
    CbLeg3: TCheckBox;
    PnLeg4: TPanel;
    LbLeg4: TLabel;
    CbLeg4: TCheckBox;
    LbLastData: TLabel;
    LbLastTime: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure RbTClick(Sender: TObject);
    procedure RbFClick(Sender: TObject);
    procedure RbAClick(Sender: TObject);
    procedure ImgP21Click(Sender: TObject);
    procedure ImgArrRClick(Sender: TObject);
    procedure ImgArrLClick(Sender: TObject);
    procedure CbLeg1Click(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure TimerDispTimer(Sender: TObject);
    procedure ImgP11Click(Sender: TObject);
    procedure ImgCalClick(Sender: TObject);
    procedure Cdar1Click(Sender: TObject);
    procedure ImgRetClick(Sender: TObject);
//    procedure PaintBox1Paint(Sender: TObject);
//    procedure PaintBox1MouseDown(Sender: TObject; Button: TMouseButton;
//      Shift: TShiftState; X, Y: Integer);
  private
    { Private declarations }
    Qry1: TUniQuery;
    QryA: TUniQuery;
    QryC: TUniQuery;
    DsC : TUniDataSource;

    MTbl : TMemTableEh;
    MDs  : TUniDataSource;
    LastRec : TDatetime;

    FYMin, FYMax, FYRange: Double; // Y축 범위 저장
    FXMin, FXMax: Double; // 전체 X축 범위 저장

    // ── 캘린더(1일) 전용 6개 ──
    Day1_T1, Day1_T2, Day1_F1, Day1_AF1, Day1_EC, Day1_PH: TLineSeries;

    // ── 일반 모드 전용 22개 (수동 AddXY) ──
    FSeries22: TDictionary<string, TLineSeries>; // key = 필드명(Temp1..Ph)

    FUseCalendarMode: Boolean;
    FActiveFields: TArray<string>; // 현재 화면에 표시할 필드 목록(예: ['Temp1','Temp2'])
    FTimerBusy: Boolean;

    procedure SetLabalBlank;
    procedure StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
    procedure SetDbgColumn;
    procedure GetTempAvr(out a1, a2 : single; TempA1, TempA2: string);
    procedure GetEcPhAvr(out a1, a2 : single);
    procedure Set_Temp(EquipNo: string);
    procedure Set_EcPh(const EquipNo: string);
    procedure SetRbT;
    procedure SetRbF;
    procedure SetRbA;

    procedure CreateCalendarSeries6;      // Day1_* 6개
    procedure EnterCalendarMode(ADay: TDate);
    procedure ExitCalendarMode;

    procedure CreateGeneralSeries22;      // Temp1..Temp10, AFlow1..5, Flow1..5, Ec, Ph
    procedure SetupManualSeries(S: TChartSeries);
    function  S22(const Field: string): TLineSeries; // FSeries22 helper

    procedure HideAllGeneralSeries;
    procedure ShowGeneralFields(const Fields: array of string); overload;
    procedure ShowGeneralFields(const Fields: array of string; const Legends: array of string); overload;

    procedure FillSeriesFromMem(const Fields: array of string); // 초기 대량 채움
    procedure AppendNewDataAndUpdateSeries; // 신규만 AddXY  public
    procedure BindLegend(const Pn: TPanel; const Cb: TCheckBox; const Lb: TLabel; const Field: string);

    function  FindCheckBoxInPanel(APanel: TPanel): TCheckBox;
    procedure LegendAnyClick(Sender: TObject); // 라벨/패널 클릭 → 토글
    procedure SyncLegendChecksFromSeries;
    procedure UpdateLastTimeLabel;

    function  CurrentPlotFields: TArray<string>;
    function  SeriesForField(const Field: string): TChartSeries;
    procedure UpdateCalendarBindings(const EquipNo: string);
    procedure SetupCalChart(const ADay: TDate; const LockFullDay: Boolean = True);

    procedure ApplyLegendT(const Field1, Field2, Cap1, Cap2: string);  // T모드(2개)
    procedure ApplyLegendF(const Field, Cap: string);                   // F모드(1개, PnLeg3)
    procedure ApplyLegendA(const Field, Cap: string);                   // A모드(1개, PnLeg4)

  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetupChart;
    procedure LoadData;
    procedure Disp_TempData(EquipNo: string);
    procedure Set_Equip(EquipNo: string);
    procedure Set_DbgColor(EquipNo: string);
  end;

var
  TData1F: TTData1F;

implementation

{$R *.dfm}
uses
  DtMdl, YjMain;

function IsValidFloat(const Value: Double): Boolean; inline;
begin
  Result := (not IsNan(Value)) and (not IsInfinite(Value));
end;

procedure FieldsForEquip(const EquipNo: string;
  out TempA, TempB, Flow, AFlow: string);
var
  E, TempStart, FlowIdx: Integer;
begin
  E := StrToIntDef(EquipNo, 0);
  if (E < 2) or (E > 6) then
  begin
    TempA := ''; TempB := ''; Flow := ''; AFlow := '';
    Exit;
  end;

  // 02->Temp1,2 / 03->Temp3,4 / ... / 06->Temp9,10
  TempStart := (E - 2) * 2 + 1;
  TempA := 'Temp' + IntToStr(TempStart);
  TempB := 'Temp' + IntToStr(TempStart + 1);

  // 02->Flow1/AFlow1, 03->Flow2/AFlow2, ...
  FlowIdx := E - 1;
  Flow  := 'Flow'  + IntToStr(FlowIdx);
  AFlow := 'AFlow' + IntToStr(FlowIdx);
end;

function ColorForField(const Field: string): TColor;
var
  n: Integer;
begin
  // Temp1,3,5,7,9 → Red / Temp2,4,6,8,10 → Green
  if StartsText('Temp', Field) then
  begin
    n := StrToIntDef(Copy(Field, 5, MaxInt), 0);
    if Odd(n) then
      Exit(clRed)
    else
      Exit(clGreen);
  end;

  // EC → Red, PH → Green
  if SameText(Field, 'Ec') then Exit(clRed);
  if SameText(Field, 'Ph') then Exit(clGreen);

  // Flow1..Flow5 → Blue
  if StartsText('Flow', Field) then
    Exit(clBlue);

  // AFlow1..AFlow5 → 47575
  if StartsText('AFlow', Field) then
    Exit(TColor(47575));

  // 그 외 기본값
  Result := clBlack;
end;

function GetFieldsForEquip(const EquipNo, Mode: string): TArray<string>;
var
  E, TempStart, FlowIdx: Integer;
begin
  // 07(EC/PH)도 일반 모드에서 다룰 수 있게 반환
  if EquipNo = '07' then
  begin
    if SameText(Mode, 'T') then
      Exit(TArray<string>.Create('Ec','Ph'))   // 온도 모드 대신 EC/PH 묶음
    else if SameText(Mode, 'F') then
      Exit(TArray<string>.Create('Ec'))        // 필요시 커스텀
    else if SameText(Mode, 'A') then
      Exit(TArray<string>.Create('Ph'))        // 필요시 커스텀
    else
    begin
      Result := nil;      // ← 빈 배열
      Exit;
    end;
  end;

  E := StrToIntDef(EquipNo, 0);
  if (E < 2) or (E > 6) then
  begin
    Result := nil;        // ← 빈 배열
    Exit;
  end;

  TempStart := (E - 2) * 2 + 1;   // 02→1,2 / 03→3,4 … 06→9,10
  FlowIdx   := E - 1;             // 02→1 / 03→2 … 06→5

  if SameText(Mode, 'T') then
    Result := TArray<string>.Create('Temp'+IntToStr(TempStart), 'Temp'+IntToStr(TempStart+1))
  else if SameText(Mode, 'F') then
    Result := TArray<string>.Create('Flow'+IntToStr(FlowIdx))
  else if SameText(Mode, 'A') then
    Result := TArray<string>.Create('AFlow'+IntToStr(FlowIdx))
  else
    Result := nil;        // ← 빈 배열
end;


procedure TTData1F.CbLeg1Click(Sender: TObject);
var
  CB: TCheckBox;
  S : TLineSeries;
  Count: Integer;
begin
  CB := TCheckBox(Sender);

  // F/A 모드: 항상 체크 고정
  if RbF.Checked or RbA.Checked then
  begin
    CB.Checked := True;
    Exit;
  end;

  // T 모드: 최소 1개 유지
  if RbT.Checked then
  begin
    Count := 0;
    if PnLeg1.Visible and CbLeg1.Checked then Inc(Count);
    if PnLeg2.Visible and CbLeg2.Checked then Inc(Count);
    if Count = 0 then
    begin
      CB.Checked := True; // 마지막 해제 금지
      Exit;
    end;
  end;

  // 실제 시리즈 반영
  S := TLineSeries(Pointer(CB.Tag));
  if not Assigned(S) then Exit;

  DBChart1.AutoRepaint := False;
  try
    S.Visible := CB.Checked;
  finally
    DBChart1.AutoRepaint := True;
  end;
  DBChart1.Repaint;
end;


constructor TTData1F.Create(AOwner: TComponent);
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

  MTbl:= TMemTableEh.Create(Self);
  MDs := TUniDataSource.Create(Self);
  MDs.DataSet := MTbl;

  ImgTemp1.Align := alClient;
  ImgEcPh.Align := alClient;

  Dbg1.DataSource := MDs;
  DbN1.DataSource := MDs;

  PnCSV.Left:= 935;
  PnCSV.Top := 0;
end;

destructor TTData1F.Destroy;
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


procedure TTData1F.FormCreate(Sender: TObject);
begin
  DBChart1.Title.Text.Clear;
  DBChart1.View3D := False;
  DBChart1.Legend.Visible := False;

  SetLabalBlank;

  ImgP11.Top := Image12.Top;   ImgP12.Left := ImgP11.Left;
  ImgP12.Top := Image12.Top;
  ImgP21.Top := Image12.Top;   ImgP22.Left := ImgP21.Left;
  ImgP22.Top := Image12.Top;

  PnLeg1.Top := 67;
  PnLeg2.Top := 90;

  DtpS.Date := Now - 7;
  DtpE.Date := Now;
  Cdar1.Date := Now;

  StartTimerAtSecond(20, TimerDisp);

  // 1) 캘린더 전용 6개
  CreateCalendarSeries6;

  // 2) 일반 모드 22개(수동 AddXY) + 초기 로드
  FSeries22 := TDictionary<string, TLineSeries>.Create;
  CreateGeneralSeries22;

  LoadData; // MTbl 초기 대량 로드(기존 코드)

  // 화면 첫 진입 모드 결정(예: 장비 '02' + 온도)
  FUseCalendarMode := False;
  FActiveFields := ['Temp1','Temp2'];   // 초기 화면에 맞게
  HideAllGeneralSeries;
  ShowGeneralFields(FActiveFields, ['온도1','온도2']);
  FillSeriesFromMem(FActiveFields);

  SetupChart; // 빠른 버전 추천

  if RbT.Checked then SetRbT
  else if RbF.Checked then SetRbF
  else if RbA.Checked then SetRbA;
end;

procedure TTData1F.SetLabalBlank;
begin
  LbDt.Caption := '';
  LbS1.Caption := '';  LbS2.Caption := '';  LbS3.Caption := '';   LbS4.Caption := '';   LbS5.Caption := '';
  LbS1t.Caption:= '';  LbS2t.Caption:= '';  LbS3t.Caption:= '';   LbS4t.Caption:= '';   LbS5t.Caption:= '';

  LbFlow1.Caption := '';  LbAFlow.Caption  := '';  LbFlow1Ss.Caption := '';
  LbTemp1.Caption := '';  LbTemp1A.Caption := '';  LbTemp1Ss.Caption := '';
  LbTemp2.Caption := '';  LbTemp2A.Caption := '';  LbTemp2Ss.Caption := '';

  LbEc.Caption    := '';  LbEcA.Caption  := '';

  LbLastTime.Caption := '';
end;

procedure TTData1F.StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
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
      end);
  end);
end;

procedure TTData1F.CreateCalendarSeries6;
  function NewCal(const AName, YField: string): TLineSeries;
  begin
    Result := TLineSeries.Create(DBChart1);
    Result.ParentChart := DBChart1;
    Result.Title := AName;                 // Day1_* 이름
    Result.Pointer.Visible := False;
    Result.Marks.Visible   := False;
    Result.XValues.DateTime := True;
    Result.XValues.Order    := loAscending;
    Result.XValues.ValueSource := 'Rec';
    Result.YValues.ValueSource := YField; // 'Temp1' 등
    Result.DataSource := QryC;            // ★ 캘린더는 QryC 바인딩
    Result.Visible := False;
    DBChart1.AddSeries(Result);
  end;
begin
  if Assigned(Day1_T1) then Exit; // 중복 생성 방지
  Day1_T1  := NewCal('Day1_T1',  'Temp1');
  Day1_T2  := NewCal('Day1_T2',  'Temp2');
  Day1_F1  := NewCal('Day1_F1',  'Flow1');
  Day1_AF1 := NewCal('Day1_AF1', 'AFlow1');
  Day1_EC  := NewCal('Day1_EC',  'Ec');
  Day1_PH  := NewCal('Day1_PH',  'Ph');
end;

procedure TTData1F.EnterCalendarMode(ADay: TDate);
begin
  FUseCalendarMode := True;

  with QryC do
  begin
    Close;
    SQL.Text := 'SELECT a.rec, a.temp1, a.temp2, b.flow1, b.aflow1, b.ec, b.ph '+
                'FROM t0188001 a LEFT JOIN t0188002 b ON a.rec = b.rec '+
                'WHERE a.rec >= :S AND a.rec < :E ORDER BY a.rec';
    ParamByName('S').AsDateTime := ADay;
    ParamByName('E').AsDateTime := ADay + 1;
    Open;
  end;

  // 캘린더 6개만 표시
  Day1_T1.Visible  := True; Day1_T1.CheckDataSource;
  Day1_T2.Visible  := True; Day1_T2.CheckDataSource;
  Day1_F1.Visible  := True; Day1_F1.CheckDataSource;
  Day1_AF1.Visible := True; Day1_AF1.CheckDataSource;
  Day1_EC.Visible  := True; Day1_EC.CheckDataSource;
  Day1_PH.Visible  := True; Day1_PH.CheckDataSource;

  // 일반 22개 숨김
  HideAllGeneralSeries;

  SetupChart; // 1일치 축
end;

procedure TTData1F.ExitCalendarMode;
begin
  FUseCalendarMode := False;

  // 캘린더 6개 숨김
  Day1_T1.Visible  := False;
  Day1_T2.Visible  := False;
  Day1_F1.Visible  := False;
  Day1_AF1.Visible := False;
  Day1_EC.Visible  := False;
  Day1_PH.Visible  := False;

  // 일반 뷰 즉시 복원: 현재 라디오 규칙으로 재정렬
  if RbT.Checked then
    SetRbT
  else if RbF.Checked then
    SetRbF
  else if RbA.Checked then
    SetRbA;

  // SetRb* 안에서 SetupChart/SyncLegendChecksFromSeries가 호출되므로
  // 여기서 별도 호출 불필요
end;

procedure TTData1F.CreateGeneralSeries22;
const
  Fields: array[0..21] of string = (
    'Temp1','Temp2','Temp3','Temp4','Temp5','Temp6','Temp7','Temp8','Temp9','Temp10',
    'AFlow1','AFlow2','AFlow3','AFlow4','AFlow5',
    'Flow1','Flow2','Flow3','Flow4','Flow5',
    'Ec','Ph'
  );
var
  i: Integer;
  S: TLineSeries;
begin
  for i := 0 to High(Fields) do
  begin
    S := TLineSeries.Create(DBChart1);
    S.ParentChart := DBChart1;
    S.Title := Fields[i];

    // 2D 라인 성능/스타일
    S.Pointer.Visible := False;
    S.Marks.Visible   := False;
    S.ColorEachPoint  := False;

    // ★ 색상 지정
    S.SeriesColor     := ColorForField(Fields[i]);
    S.LinePen.Color   := S.SeriesColor;       // 라인색 보장
    S.Pointer.Brush.Color := S.SeriesColor;   // 포인터 쓰는 경우 대비

    SetupManualSeries(S);     // 수동 AddXY 세팅 (DataSource=nil, DateTime 등)
    FSeries22.Add(Fields[i], S);
    DBChart1.AddSeries(S);
    S.Visible := False;       // 기본 숨김
  end;
end;

procedure TTData1F.SetupManualSeries(S: TChartSeries);
begin
  S.DataSource := nil;               // ★ 수동 AddXY
  S.XValues.DateTime := True;
  S.XValues.Order    := loAscending;
  S.Clear;
end;

function TTData1F.S22(const Field: string): TLineSeries;
begin
  if not FSeries22.TryGetValue(Field, Result) then
    Result := nil;
end;

procedure TTData1F.HideAllGeneralSeries;
var
  P: TPair<string, TLineSeries>;
begin
  for P in FSeries22 do
    P.Value.Visible := False;
end;

procedure TTData1F.ImgArrLClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j > 0 then MainF.PanelClick(MainF.MenuCGrp[i][j - 1]);
end;

procedure TTData1F.ImgArrRClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j < (MainF.MenuPArr[i].SubMenuCnt - 1) then MainF.PanelClick(MainF.MenuCGrp[i][j + 1]);
end;

procedure TTData1F.ImgCalClick(Sender: TObject);
begin
  ImgRet.Visible := True;
  ImgCal.Visible := False;

  CDar1.Top := 560;
  CDar1.Left:= PnLegend.Left;
  CDar1.Visible := True;
end;

procedure TTData1F.ImgP11Click(Sender: TObject);
begin
  ImgP12.BringToFront;
  ImgP21.BringToFront;

  TCardPn.ActiveCardIndex := 0;

  DbN1.Visible  := False;
  BtnCSV.Visible:= False;

  LbLastData.Visible := true;
  LbLastTime.Visible := true;
end;

procedure TTData1F.ImgP21Click(Sender: TObject);
begin
  ImgP11.BringToFront;
  ImgP22.BringToFront;

  TCardPn.ActiveCardIndex := 1;

  DbN1.Visible  := True;
  BtnCSV.Visible:= True;

  LbLastData.Visible := False;
  LbLastTime.Visible := False;

//  LoadData;

  Set_DbgColor(MainF.SelMenu.MenuPn.EquipNo);
end;

procedure TTData1F.ImgRetClick(Sender: TObject);
begin
  ImgCal.Visible := True;
  CDar1.Visible := False;

  ExitCalendarMode;
//  SetupChart;
end;

procedure TTData1F.ShowGeneralFields(const Fields: array of string);
var
  i: Integer;
  S: TLineSeries;
begin
  DBChart1.AutoRepaint := False;
  try
    HideAllGeneralSeries;
    for i := 0 to High(Fields) do
    begin
      S := S22(Fields[i]);
      if S <> nil then
      begin
        // Legend 설정 없이 그냥 보이기만
        S.Visible := True;
        // 수동 AddXY 시리즈이므로 CheckDataSource 불필요
      end;
    end;
  finally
    DBChart1.AutoRepaint := True;
  end;
end;

procedure TTData1F.ShowGeneralFields(const Fields: array of string; const Legends: array of string);
var
  i: Integer;
  S: TLineSeries;
begin
  DBChart1.AutoRepaint := False;
  try
    HideAllGeneralSeries;
    for i := 0 to High(Fields) do
    begin
      S := S22(Fields[i]);
      if S <> nil then
      begin
        if (Length(Legends) > i) and (Legends[i] <> '') then
          S.Title := Legends[i];  // 제공된 레전드로 덮어쓰기
        S.Visible := True;
      end;
    end;
  finally
    DBChart1.AutoRepaint := True;
  end;
end;

procedure TTData1F.FillSeriesFromMem(const Fields: array of string);
var
  bk: TBookmark;
  i: Integer;
  X: TDateTime;
  Y: Double;
  S: TLineSeries;
begin
  if MTbl.IsEmpty then Exit;

  // 오름차순으로 쌓아야 빠름
  bk := MTbl.GetBookmark;
  try
    MTbl.DisableControls;
    DBChart1.AutoRepaint := False;
    try
      MTbl.SortOrder := 'Rec'; // ASC
      MTbl.First;

      // 미리 Clear
      for i := 0 to High(Fields) do
      begin
        S := S22(Fields[i]);
        if S <> nil then S.Clear;
      end;

      while not MTbl.Eof do
      begin
        X := MTbl.FieldByName('Rec').AsDateTime;
        for i := 0 to High(Fields) do
        begin
          if MTbl.FieldByName(Fields[i]).IsNull then Continue;
          Y := MTbl.FieldByName(Fields[i]).AsFloat;
          S := S22(Fields[i]);
          if S <> nil then S.AddXY(X, Y);
        end;
        MTbl.Next;
      end;

      // 뷰 복구(원래가 DESC라면)
      MTbl.SortOrder := '';
      MTbl.SortOrder := 'Rec DESC';
      MTbl.First;
    finally
      DBChart1.AutoRepaint := True;
      MTbl.EnableControls;
    end;
  finally
    MTbl.GotoBookmark(bk);
    MTbl.FreeBookmark(bk);
  end;
end;

procedure TTData1F.AppendNewDataAndUpdateSeries;
var
  X: TDateTime;
  i: Integer;
  Y: Double;
  S: TLineSeries;
  PlotFields: TArray<string>;
begin
  if FUseCalendarMode then Exit;

  with Qry1 do
  begin
    Close;
    SQL.Text :=
      'SELECT a.rec, a.temp1,a.temp2,a.temp3,a.temp4,a.temp5,a.temp6,a.temp7,a.temp8,a.temp9,a.temp10,'+
      '       b.aflow1,b.aflow2,b.aflow3,b.aflow4,b.aflow5,'+
      '       b.flow1,b.flow2,b.flow3,b.flow4,b.flow5, b.ec,b.ph '+
      'FROM t0188001 a LEFT JOIN t0188002 b ON a.rec = b.rec '+
      'WHERE a.rec > :LRec ORDER BY a.rec';
    ParamByName('LRec').AsDateTime := LastRec;
    Open;
  end;

  if Qry1.IsEmpty then
  begin
    UpdateLastTimeLabel;
    Exit;
  end;

  // ★ 현재 보이는(체크된) 시리즈만 그린다
  PlotFields := CurrentPlotFields;

  MTbl.DisableControls;
  DBChart1.AutoRepaint := False;
  try
    Qry1.First;
    while not Qry1.Eof do
    begin
      X := Qry1.FieldByName('Rec').AsDateTime;

      // MTbl에는 전 컬럼 복사(화면 전환 시 빠른 복구용)
      MTbl.Append;
      for i := 0 to Qry1.Fields.Count - 1 do
        if MTbl.FindField(Qry1.Fields[i].FieldName) <> nil then
          MTbl.FieldByName(Qry1.Fields[i].FieldName).Assign(Qry1.Fields[i]);
      MTbl.Post;

      // 보이는 시리즈만 AddXY
      for i := 0 to High(PlotFields) do
      begin
        if not Qry1.FieldByName(PlotFields[i]).IsNull then
        begin
          Y := Qry1.FieldByName(PlotFields[i]).AsFloat;
          S := S22(PlotFields[i]);
          if S <> nil then S.AddXY(X, Y);
        end;
      end;

      LastRec := X;
      Qry1.Next;
    end;
  finally
    DBChart1.AutoRepaint := True;
    MTbl.EnableControls;
  end;

  UpdateLastTimeLabel;
  // 필요 시: SetupChart;
end;

procedure TTData1F.SetupChart;
const
  DAYS_WINDOW = 5;              // 최근 5일 창
  X_PAD_RATIO = 0.15;           // 오른쪽 15% 여유
  Y_PAD_RATIO = 0.10;           // 위/아래 10% 여유
var
  i: Integer;
  S: TChartSeries;
  // Y축 계산용
  YMin, YMax, YRange: Double;
  AnyVisibleWithData: Boolean;

  // 시간창 기준 X 범위
  EndX, StartX: TDateTime;

  function GetLatestRecFast: TDateTime;
  begin
    // 1) LoadData에서 유지하는 LastRec이 있으면 그걸 사용
    if LastRec > 0 then
      Exit(LastRec);

    // 2) MTbl이 정렬 'Rec DESC' 라면 첫 레코드가 최신
    if (MTbl.Active) and (not MTbl.IsEmpty) then
      Exit(MTbl.FieldByName('Rec').AsDateTime);

    // 3) 실패 시 현재 시각
    Result := Now;
  end;

begin
  if not CDar1.Visible then
    ImgRet.Visible := False;

  // ── X축: 최근 N일 ‘시간창’만으로 즉시 결정 (전 시리즈 스캔 불필요) ──
  EndX   := GetLatestRecFast;
  StartX := EndX - DAYS_WINDOW;

  DBChart1.Axes.Bottom.Automatic := False;
  DBChart1.Axes.Bottom.SetMinMax(StartX, EndX + (EndX - StartX) * X_PAD_RATIO);

  // X축 라벨
  DBChart1.Axes.Bottom.LabelStyle := talValue;
  DBChart1.Axes.Bottom.DateTimeFormat := 'mm-dd hh:nn';
  DBChart1.Axes.Bottom.Increment := 1 / (24 * 2); // 30분 간격
  DBChart1.Axes.Bottom.ExactDateTime := True;
  DBChart1.Axes.Bottom.LabelsSeparation := 10;

  // 줌/팬
  DBChart1.AllowZoom := True;
  DBChart1.AllowPanning := pmHorizontal;
  DBChart1.Zoom.Allow := True;
  DBChart1.Zoom.MouseWheel := pmwNormal;

  // 전체 X 범위 저장(줌아웃 상한으로 활용)
  FXMin := StartX;
  FXMax := EndX;

  // ── Y축: '보이는' 시리즈만 최소 순회 ──
  AnyVisibleWithData := False;
  YMin := MaxDouble;
  YMax := -MaxDouble;

  for i := 0 to DBChart1.SeriesCount - 1 do
  begin
    S := DBChart1.Series[i];
    if not S.Visible then
      Continue;

    // 포인트 구성 보장: 보이는 시리즈만 CheckDataSource
    S.CheckDataSource;

    if S.Count = 0 then
      Continue;

    AnyVisibleWithData := True;

    // TeeChart의 내부 캐시를 활용하는 Min/Max 접근(빠름)
    if IsValidFloat(S.YValues.MinValue) and (S.YValues.MinValue < YMin) then
      YMin := S.YValues.MinValue;

    if IsValidFloat(S.YValues.MaxValue) and (S.YValues.MaxValue > YMax) then
      YMax := S.YValues.MaxValue;
  end;

  DBChart1.Axes.Left.Automatic := False;
  if not AnyVisibleWithData then
  begin
    // 보이는 시리즈가 없거나 데이터가 없으면 안전 기본값
    DBChart1.Axes.Left.SetMinMax(0, 1);
    FYMin := 0; FYMax := 1; FYRange := 1;
    Exit;
  end;

  // 여유 포함 Y축 설정
  YRange := YMax - YMin;
  if (not IsValidFloat(YMin)) or (not IsValidFloat(YMax)) or SameValue(YRange, 0.0) then
    DBChart1.Axes.Left.SetMinMax(YMin - 1, YMax + 1)
  else
    DBChart1.Axes.Left.SetMinMax(YMin - YRange * Y_PAD_RATIO, YMax + YRange * Y_PAD_RATIO);

  // Y 전체 범위 저장(줌 리셋 등에서 사용)
  FYMin := YMin;
  FYMax := YMax;
  FYRange := YRange;
end;


procedure TTData1F.LoadData;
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
                    '  b.ec, b.ph ' +                                            //, a.cop, a.scal, a.dtemp, a.dflow, a.deng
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
                    '  b.ec, b.ph ' +                            // , a.cop, a.scal, a.dtemp, a.dflow, a.deng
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

  UpdateLastTimeLabel;

  if MainF.SelMenu.MenuPn.EquipNo <> '01' then
    Disp_TempData(MainF.SelMenu.MenuPn.EquipNo);
end;

procedure TTData1F.RbAClick(Sender: TObject);
begin
  SetRbA;
end;

procedure TTData1F.RbFClick(Sender: TObject);
begin
  SetRbF;
end;

procedure TTData1F.RbTClick(Sender: TObject);
begin
  SetRbT;
end;

procedure TTData1F.SetDbgColumn;
var
  i : integer;
begin
  i := 0;
  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg1.Columns[0].Alignment := taCenter;
  MTbl.FieldByName('Rec').DisplayLabel := '측정시간';

  MTbl.Fields[i + 1].DisplayLabel := Dm.FSensors[i + 1].TAG_NAME;
  MTbl.Fields[i + 2].DisplayLabel := Dm.FSensors[i + 2].TAG_NAME;
  MTbl.Fields[i + 3].DisplayLabel := Dm.FSensors[i + 3].TAG_NAME;
  MTbl.Fields[i + 4].DisplayLabel := '누적유량1';

  MTbl.Fields[i + 5].DisplayLabel := Dm.FSensors[i + 4].TAG_NAME;
  MTbl.Fields[i + 6].DisplayLabel := Dm.FSensors[i + 5].TAG_NAME;
  MTbl.Fields[i + 7].DisplayLabel := Dm.FSensors[i + 6].TAG_NAME;
  MTbl.Fields[i + 8].DisplayLabel :=  '누적유량2';

  MTbl.Fields[i + 9].DisplayLabel := Dm.FSensors[i + 7].TAG_NAME;
  MTbl.Fields[i + 10].DisplayLabel := Dm.FSensors[i + 8].TAG_NAME;
  MTbl.Fields[i + 11].DisplayLabel := Dm.FSensors[i + 9].TAG_NAME;
  MTbl.Fields[i + 12].DisplayLabel :=  '누적유량3';

  MTbl.Fields[i + 13].DisplayLabel := Dm.FSensors[i + 10].TAG_NAME;
  MTbl.Fields[i + 14].DisplayLabel := Dm.FSensors[i + 11].TAG_NAME;
  MTbl.Fields[i + 15].DisplayLabel := Dm.FSensors[i + 12].TAG_NAME;
  MTbl.Fields[i + 16].DisplayLabel :=  '누적유량4';

  MTbl.Fields[i + 17].DisplayLabel := Dm.FSensors[i + 13].TAG_NAME;
  MTbl.Fields[i + 18].DisplayLabel := Dm.FSensors[i + 14].TAG_NAME;
  MTbl.Fields[i + 19].DisplayLabel := Dm.FSensors[i + 15].TAG_NAME;
  MTbl.Fields[i + 20].DisplayLabel :=  '누적유량5';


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

end;

procedure TTData1F.Disp_TempData(EquipNo: string);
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

procedure TTData1F.GetTempAvr(out a1, a2 : single; TempA1, TempA2: string);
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

procedure TTData1F.GetEcPhAvr(out a1, a2 : single);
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

procedure TTData1F.Set_Equip(EquipNo: string);
begin
  if EquipNo = '' then Exit;

  if EquipNo = '07' then
  begin
    ImgTemp1.Visible:= false;
    ImgEcPh.Visible := True;
    ImgEcPh.SendToBack;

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

    LbTemp2.Left := 520;
    LbTemp2A.Left := 695;

    LbEc.Left  := 50;
    LbEcA.Left := 235;

    Set_EcPh(EquipNo);
  end
  else
  begin
    ImgTemp1.Visible:= True;
    ImgEcPh.Visible := false;
    ImgTemp1.SendToBack;

    LbFlow1Ss.Visible := True;
    LbFlow1.Visible := True;
    LbAFlow.Visible := True;

    LbTemp1.Visible := True;
    LbTemp1A.Visible:= True;
    LbEc.Visible  := False;
    LbEcA.Visible := False;

    Set_Temp(EquipNo);
  end;

  if RbT.Checked then
    SetRbT
  else if RbF.Checked then
    SetRbF
  else if RbA.Checked then
    SetRbA;

  Disp_TempData(EquipNo);
end;

procedure TTData1F.Set_DbgColor(EquipNo: string);
var
  i : integer;
begin
  for i :=0  to Dbg1.Columns.Count - 1 do
     Dbg1.Columns[i].Color := clWindow;

//  Dbg1.FindFieldColumn('Scal').Visible:= False;
//  Dbg1.FindFieldColumn('Cop').Visible := False;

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


procedure TTData1F.Set_Temp(EquipNo: string);
var
  TempSensors, FlowSensors: TList<TSensorInfo>;
  FTempA, FTempB, FFlow, FAFlow: string;
begin
  // 1) 센서 라벨 세팅 (화면 라벨)
  TempSensors := GetSortedSensors(EquipNo, 7);
  try
    SetSensorLabels(LbTemp1Ss, LbTemp2Ss, TempSensors);
  finally
    TempSensors.Free;
  end;

  FlowSensors := GetSortedSensors(EquipNo, 4);
  try
    SetSingleSensorLabel(LbFlow1Ss, FlowSensors);
  finally
    FlowSensors.Free;
  end;

  // 2) 장비 → 필드명 매핑
  FieldsForEquip(EquipNo, FTempA, FTempB, FFlow, FAFlow);
  if (FTempA = '') then Exit; // 02~06 외에는 탈출 (07은 Set_EcPh 사용)

  // 3) S22(22개 시리즈 풀)의 Title을 현재 라벨로 업데이트(선택 사항이지만 UX 좋음)
  if S22(FTempA) <> nil then S22(FTempA).Title  := LbTemp1Ss.Caption;
  if S22(FTempB) <> nil then S22(FTempB).Title  := LbTemp2Ss.Caption;
  if S22(FFlow)  <> nil then S22(FFlow).Title   := LbFlow1Ss.Caption;
  if S22(FAFlow) <> nil then S22(FAFlow).Title  := '누적' + LbFlow1Ss.Caption;

  LbLeg1.Caption := StringReplace(LbTemp1Ss.Caption, '센서', '', [rfReplaceAll]); ;
  LbLeg2.Caption := StringReplace(LbTemp2Ss.Caption, '센서', '', [rfReplaceAll]); ;
  LbLeg3.Caption := StringReplace(LbFlow1Ss.Caption, '센서', '', [rfReplaceAll]); ;
  LbLeg4.Caption := StringReplace('누적' + LbFlow1Ss.Caption, '센서', '', [rfReplaceAll]);

  BindLegend(PnLeg1, CbLeg1, LbLeg1, FTempA);
  BindLegend(PnLeg2, CbLeg2, LbLeg2, FTempB);
  BindLegend(PnLeg3, CbLeg3, LbLeg3, FFlow);
  BindLegend(PnLeg4, CbLeg4, LbLeg4, FAFlow);

  // 4) 라디오 버튼 보이기
  RbT.Visible := True;
  RbF.Visible := True;
  RbA.Visible := True;

  // 5) 현재 선택된 모드에 맞춰 화면 표시 & 데이터 채움
  if RbT.Checked then
  begin
    FActiveFields := TArray<string>.Create(FTempA, FTempB);
    HideAllGeneralSeries;
    ShowGeneralFields(FActiveFields, TArray<string>.Create(LbTemp1Ss.Caption, LbTemp2Ss.Caption));
    FillSeriesFromMem(FActiveFields);
  end
  else if RbF.Checked then
  begin
    FActiveFields := TArray<string>.Create(FFlow);
    HideAllGeneralSeries;
    ShowGeneralFields(FActiveFields, TArray<string>.Create(LbFlow1Ss.Caption));
    FillSeriesFromMem(FActiveFields);
  end
  else if RbA.Checked then
  begin
    FActiveFields := TArray<string>.Create(FAFlow);
    HideAllGeneralSeries;
    ShowGeneralFields(FActiveFields, TArray<string>.Create('누적' + LbFlow1Ss.Caption));
    FillSeriesFromMem(FActiveFields);
  end;

  // 6) 축 재계산(빠른 SetupChart 버전 권장)
  SetupChart;
end;

procedure TTData1F.Set_EcPh(const EquipNo: string);
var
  wasEnabled: Boolean;
  EcPhSensors: TList<TSensorInfo>;
  Leg1, Leg2: string;
begin
  // 1) 센서 라벨 세팅 (EC/PH 그룹 예: 11)
  EcPhSensors := GetSortedSensors(EquipNo, 11);
  try
    SetSensorLabels(LbTemp1Ss, LbTemp2Ss, EcPhSensors);  // EC, PH 순서 가정
  finally
    EcPhSensors.Free;
  end;

  // 레전드 캡션(짧게)
  Leg1 := StringReplace(LbTemp1Ss.Caption, '센서', '', [rfReplaceAll]);
  Leg2 := StringReplace(LbTemp2Ss.Caption, '센서', '', [rfReplaceAll]);
  LbLeg1.Caption := Leg1;
  LbLeg2.Caption := Leg2;

  // 레전드 패널/바인딩(모드와 무관)
  PnLeg1.Visible := True;  PnLeg1.Top := 67;
  PnLeg2.Visible := True;  PnLeg2.Top := 90;
  PnLeg3.Visible := False;
  PnLeg4.Visible := False;

  // 바인딩은 항상 'Ec','Ph' 키로 (SeriesForField가 모드별 매핑)
  BindLegend(PnLeg1, CbLeg1, LbLeg1, 'Ec');
  BindLegend(PnLeg2, CbLeg2, LbLeg2, 'Ph');
  CbLeg1.Enabled := True;
  CbLeg2.Enabled := True;

  // 표시할 필드(일반 모드에서 사용)
  FActiveFields := TArray<string>.Create('Ec','Ph');

  // 시리즈 타이틀(모드별로 각각 적용)
  if FUseCalendarMode then
  begin
    if Assigned(Day1_EC) then Day1_EC.Title := LbTemp1Ss.Caption;
    if Assigned(Day1_PH) then Day1_PH.Title := LbTemp2Ss.Caption;
  end
  else
  begin
    if S22('Ec') <> nil then S22('Ec').Title := LbTemp1Ss.Caption;
    if S22('Ph') <> nil then S22('Ph').Title := LbTemp2Ss.Caption;
  end;

  // 라디오 버튼은 EC/PH 화면에선 숨김
  RbT.Visible := False;
  RbF.Visible := False;
  RbA.Visible := False;

  // 혹시 가려지면 맨 앞으로
  LbTemp1Ss.BringToFront;
  LbTemp2Ss.BringToFront;

  // 2) 데이터/시리즈 표시 (모드별로 데이터 소스만 다름)
  wasEnabled := TimerDisp.Enabled;
  TimerDisp.Enabled := False;
  try
    if FUseCalendarMode then
    begin
      // 캘린더: 캘린더 시리즈만
      DBChart1.AutoRepaint := False;
      try
        Day1_T1.Visible  := False;
        Day1_T2.Visible  := False;
        Day1_F1.Visible  := False;
        Day1_AF1.Visible := False;
        Day1_EC.Visible  := True;
        Day1_PH.Visible  := True;

        // 데이터(바인딩) 재확인
        Day1_EC.CheckDataSource;
        Day1_PH.CheckDataSource;
      finally
        DBChart1.AutoRepaint := True;
      end;
    end
    else
    begin
      // 일반: 22개 풀 중에서 표시
      HideAllGeneralSeries;
      ShowGeneralFields(FActiveFields, TArray<string>.Create(Leg1, Leg2));
      FillSeriesFromMem(FActiveFields);
    end;

    // 체크박스 상태 동기화(현재 Visible 반영)
    SyncLegendChecksFromSeries;

    SetupChart;
  finally
    TimerDisp.Enabled := wasEnabled;
  end;
end;

procedure TTData1F.ApplyLegendT(const Field1, Field2, Cap1, Cap2: string);
begin
  // 패널 배치/가시성(공통)
  PnLeg1.Visible := True;  PnLeg1.Top := 67;
  PnLeg2.Visible := True;  PnLeg2.Top := 90;
  PnLeg3.Visible := False;
  PnLeg4.Visible := False;

  // 캡션
  LbLeg1.Caption := Cap1;
  LbLeg2.Caption := Cap2;

  // 바인딩(캘린더/일반 공통: BindLegend가 내부에서 SeriesForField 사용)
  BindLegend(PnLeg1, CbLeg1, LbLeg1, Field1);
  BindLegend(PnLeg2, CbLeg2, LbLeg2, Field2);

  // 체크박스 활성화 규칙
  CbLeg1.Enabled := True;
  CbLeg2.Enabled := True;

  // 시리즈 Visible → 체크박스 동기화(항상 마지막에)
  SyncLegendChecksFromSeries;
end;

procedure TTData1F.ApplyLegendF(const Field, Cap: string);
begin
  PnLeg1.Visible := False;
  PnLeg2.Visible := False;
  PnLeg3.Visible := True;   PnLeg3.Top := 67;
  PnLeg4.Visible := False;

  LbLeg3.Caption := Cap;
  BindLegend(PnLeg3, CbLeg3, LbLeg3, Field);

  // 단일 시리즈 정책: 항상 보이도록 막으려면 Enabled=False 고정
  // CbLeg3.Enabled := False;  // 항상 on 유지
  CbLeg3.Enabled := True;      // 토글 허용하려면 True

  SyncLegendChecksFromSeries;
end;

procedure TTData1F.ApplyLegendA(const Field, Cap: string);
begin
  PnLeg1.Visible := False;
  PnLeg2.Visible := False;
  PnLeg3.Visible := False;
  PnLeg4.Visible := True;  PnLeg4.Top := 67;

  LbLeg4.Caption := Cap;
  BindLegend(PnLeg4, CbLeg4, LbLeg4, Field);

  // CbLeg4.Enabled := False; // 항상 on
  CbLeg4.Enabled := True;     // 토글 허용 시

  SyncLegendChecksFromSeries;
end;

procedure TTData1F.SetRbT;
var
  Fs: TArray<string>;
  wasEnabled: Boolean;
  cap1, cap2: string;
begin
  if FUseCalendarMode then
  begin
    Fs := GetFieldsForEquip(MainF.SelMenu.MenuPn.EquipNo, 'T'); // ['TempX','TempY']

    DBChart1.AutoRepaint := False;
    try
      Day1_T1.Visible  := True;
      Day1_T2.Visible  := True;
      Day1_F1.Visible  := False;
      Day1_AF1.Visible := False;
      Day1_EC.Visible  := False;
      Day1_PH.Visible  := False;
    finally
      DBChart1.AutoRepaint := True;
    end;

    // 레전드 캡션(기존 라벨에서 짧게)
    cap1 := StringReplace(LbTemp1Ss.Caption, '센서', '', [rfReplaceAll]);
    cap2 := StringReplace(LbTemp2Ss.Caption, '센서', '', [rfReplaceAll]);

    // ★ 공통 처리 한 줄
    ApplyLegendT(Fs[0], Fs[1], cap1, cap2);

    // 보이는 캘린더 시리즈만 바인딩 확인
    if Day1_T1.Visible then Day1_T1.CheckDataSource;
    if Day1_T2.Visible then Day1_T2.CheckDataSource;

    // ★ 캘린더 축 세팅 (선택일은 CDar1.Date 그대로 사용)
    SetupCalChart(Trunc(CDar1.Date), True);  // True: 00~24시 고정
    Exit; // 아래 일반 분기 실행 방지
  end
  else
  begin
    wasEnabled := TimerDisp.Enabled;
    TimerDisp.Enabled := False;
    try
      Fs := GetFieldsForEquip(MainF.SelMenu.MenuPn.EquipNo, 'T');
      FActiveFields := Fs;

      HideAllGeneralSeries;
      ShowGeneralFields(Fs, TArray<string>.Create(LbTemp1Ss.Caption, LbTemp2Ss.Caption));
      FillSeriesFromMem(Fs);

      cap1 := StringReplace(LbTemp1Ss.Caption, '센서', '', [rfReplaceAll]);
      cap2 := StringReplace(LbTemp2Ss.Caption, '센서', '', [rfReplaceAll]);

      // ★ 공통 처리 한 줄
      ApplyLegendT(Fs[0], Fs[1], cap1, cap2);
    finally
      TimerDisp.Enabled := wasEnabled;
    end;
  end;

  SetupChart;
end;

procedure TTData1F.SetRbF;
var
  Fs: TArray<string>;
  wasEnabled: Boolean;
  cap: string;
begin
  if FUseCalendarMode then
  begin
    Day1_T1.Visible := False; Day1_T2.Visible := False;
    Day1_F1.Visible := True;  Day1_AF1.Visible:= False;
    Day1_EC.Visible := False; Day1_PH.Visible := False;

    Fs := GetFieldsForEquip(MainF.SelMenu.MenuPn.EquipNo, 'F'); // ['FlowX']
    cap := StringReplace(LbFlow1Ss.Caption, '센서', '', [rfReplaceAll]);
    ApplyLegendF(Fs[0], cap);

    if Day1_F1.Visible then Day1_F1.CheckDataSource;

    // ★ 캘린더 축 세팅 (선택일은 CDar1.Date 그대로 사용)
    SetupCalChart(Trunc(CDar1.Date), True);  // True: 00~24시 고정
    Exit; // 아래 일반 분기 실행 방지
  end
  else
  begin
    wasEnabled := TimerDisp.Enabled;
    TimerDisp.Enabled := False;
    try
      Fs := GetFieldsForEquip(MainF.SelMenu.MenuPn.EquipNo, 'F');
      FActiveFields := Fs;

      HideAllGeneralSeries;
      ShowGeneralFields(Fs, TArray<string>.Create(LbFlow1Ss.Caption));
      FillSeriesFromMem(Fs);

      cap := StringReplace(LbFlow1Ss.Caption, '센서', '', [rfReplaceAll]);
      ApplyLegendF(Fs[0], cap);
    finally
      TimerDisp.Enabled := wasEnabled;
    end;
  end;

  SetupChart;
end;

procedure TTData1F.SetRbA;
var
  Fs: TArray<string>;
  wasEnabled: Boolean;
  cap: string;
begin
  if FUseCalendarMode then
  begin
    Day1_T1.Visible := False; Day1_T2.Visible := False;
    Day1_F1.Visible := False; Day1_AF1.Visible := True;
    Day1_EC.Visible := False; Day1_PH.Visible := False;

    Fs := GetFieldsForEquip(MainF.SelMenu.MenuPn.EquipNo, 'A'); // ['AFlowX']
    cap := StringReplace('누적' + LbFlow1Ss.Caption, '센서', '', [rfReplaceAll]);
    ApplyLegendA(Fs[0], cap);

    if Day1_AF1.Visible then Day1_AF1.CheckDataSource;

    // ★ 캘린더 축 세팅 (선택일은 CDar1.Date 그대로 사용)
    SetupCalChart(Trunc(CDar1.Date), True);  // True: 00~24시 고정
    Exit; // 아래 일반 분기 실행 방지
  end
  else
  begin
    wasEnabled := TimerDisp.Enabled;
    TimerDisp.Enabled := False;
    try
      Fs := GetFieldsForEquip(MainF.SelMenu.MenuPn.EquipNo, 'A');
      FActiveFields := Fs;

      HideAllGeneralSeries;
      ShowGeneralFields(Fs, TArray<string>.Create('누적' + LbFlow1Ss.Caption));
      FillSeriesFromMem(Fs);

      cap := StringReplace('누적' + LbFlow1Ss.Caption, '센서', '', [rfReplaceAll]);
      ApplyLegendA(Fs[0], cap);
    finally
      TimerDisp.Enabled := wasEnabled;
    end;
  end;

  SetupChart;
end;

function TTData1F.SeriesForField(const Field: string): TChartSeries;
begin
  if FUseCalendarMode then
  begin
    if SameText(Field, 'Ec') then Exit(Day1_EC);
    if SameText(Field, 'Ph') then Exit(Day1_PH);
    if SameText(Field, 'Temp1') or SameText(Field, 'Temp2')
      or SameText(Field, 'Temp3') or SameText(Field, 'Temp4')
      or SameText(Field, 'Temp5') or SameText(Field, 'Temp6')
      or SameText(Field, 'Temp7') or SameText(Field, 'Temp8')
      or SameText(Field, 'Temp9') or SameText(Field, 'Temp10') then
    begin
      // 온도는 Day1_T1/Day1_T2 둘 중 하나(현재 장비 기준) ? 편하게 GetFieldsForEquip로 매핑 권장
      // 아래는 예시: 첫/둘째 온도
      if (Field = 'Temp1') or (Field = 'Temp3') or (Field = 'Temp5') or (Field = 'Temp7') or (Field = 'Temp9') then
        Exit(Day1_T1)
      else
        Exit(Day1_T2);
    end;
    if StartsText('Flow', Field) then Exit(Day1_F1);
    if StartsText('AFlow', Field) then Exit(Day1_AF1);
    Exit(nil);
  end;

  // 일반 모드
  Result := S22(Field);
end;

procedure TTData1F.BindLegend(
  const Pn: TPanel; const Cb: TCheckBox; const Lb: TLabel; const Field: string);
var
  S: TChartSeries;
begin
  S := SeriesForField(Field);  // ★ 캘린더/일반 공통
  Cb.Tag    := NativeInt(Pointer(S));
  Cb.OnClick := CbLeg1Click;

  if Assigned(S) then
  begin
    Lb.ParentFont := False;
    Lb.Font.Color := TColor(TCustomSeries(S).SeriesColor);
  end;

  Lb.Cursor := crHandPoint;
  Lb.OnClick := LegendAnyClick;
  // Pn.Visible, Cb.Checked는 만지지 않음!
end;

function TTData1F.FindCheckBoxInPanel(APanel: TPanel): TCheckBox;
var
  i: Integer;
begin
  Result := nil;
  if APanel = nil then Exit;
  for i := 0 to APanel.ControlCount - 1 do
    if APanel.Controls[i] is TCheckBox then
      Exit(TCheckBox(APanel.Controls[i]));
end;

procedure TTData1F.LegendAnyClick(Sender: TObject);
var
  CB: TCheckBox;
begin
  // Label 클릭이면 라벨에 연결된 체크박스 사용
  if Sender is TLabel then
    CB := TCheckBox(TLabel(Sender).FocusControl)
  // Panel 클릭이면 패널 자식 중 체크박스 찾기
  else if Sender is TPanel then
    CB := FindCheckBoxInPanel(TPanel(Sender))
  else
    Exit;

  if not Assigned(CB) then Exit;

  CB.Checked := not CB.Checked;
  // 기존 체크박스 핸들러 재사용 (시리즈 Visible 반영)
  CbLeg1Click(CB);
end;

procedure TTData1F.SyncLegendChecksFromSeries;
  procedure SyncOne(CB: TCheckBox);
  var S: TLineSeries;
  begin
    S := TLineSeries(Pointer(CB.Tag));
    if Assigned(S) then
      CB.Checked := S.Visible;
  end;
begin
  SyncOne(CbLeg1);
  SyncOne(CbLeg2);
  SyncOne(CbLeg3);
  SyncOne(CbLeg4);
end;

procedure TTData1F.Timer1Timer(Sender: TObject);
begin
  LbTimeT.Caption := FormatDateTime('hh:nn:ss', Now);
end;

procedure TTData1F.TimerDispTimer(Sender: TObject);
begin
  // 달력 모드에선 일반 시리즈 갱신을 생략
  if FUseCalendarMode then Exit;

  if FTimerBusy then Exit;
  FTimerBusy := True;
  try
    // 신규만 MTbl에 추가 + 보이는 시리즈(FActiveFields)만 AddXY
    AppendNewDataAndUpdateSeries;

    // 상단 라벨/요약 갱신이 필요하면(선택)
    Disp_TempData(MainF.SelMenu.MenuPn.EquipNo);

    // 축/뷰 재계산이 필요하면(빈도 조절 가능)
    // SetupChart;
  except
    on E: Exception do
      MainF.LogEvent_Direct(etDebug, 'Timer', 'TimerDispTimer', E.Message);
  end;
  FTimerBusy := False;
end;

procedure TTData1F.UpdateLastTimeLabel;
var
  dt: TDateTime;
begin
  // LastRec가 유지되므로 그것을 신뢰
  if LastRec > 0 then
    dt := LastRec
  else if (MTbl.Active) and (not MTbl.IsEmpty) then
    dt := MTbl.FieldByName('Rec').AsDateTime  // (초기 안전용 보강)
  else
    dt := 0;

  if dt > 0 then
    LbLastTime.Caption := FormatDateTime('HH:nn:ss', dt)  // 원하는 포맷으로
  else
    LbLastTime.Caption := '';

  Application.ProcessMessages;
end;

function TTData1F.CurrentPlotFields: TArray<string>;
var
  L: TList<string>;
  fld: string;
  S: TLineSeries;
begin
  L := TList<string>.Create;
  try
    for fld in FActiveFields do
    begin
      S := S22(fld);
      if Assigned(S) and S.Visible then
        L.Add(fld);
    end;
    Result := L.ToArray;
  finally
    L.Free;
  end;
end;


procedure TTData1F.UpdateCalendarBindings(const EquipNo: string);
var
  FTempA, FTempB, FFlow, FAFlow: string;
  TempSensors, FlowSensors: TList<TSensorInfo>;
begin
  if EquipNo = '07' then
  begin
    // EC/PH
    LbTemp1Ss.Caption := 'EC';
    LbTemp2Ss.Caption := 'PH';
    LbFlow1Ss.Visible := False;

    Day1_EC.Title := LbTemp1Ss.Caption;
    Day1_PH.Title := LbTemp2Ss.Caption;
    Day1_EC.YValues.ValueSource := 'Ec';
    Day1_PH.YValues.ValueSource := 'Ph';
    Exit;
  end;

  // 온도/유량 라벨
  TempSensors := GetSortedSensors(EquipNo, 7);
  try
    SetSensorLabels(LbTemp1Ss, LbTemp2Ss, TempSensors);
  finally
    TempSensors.Free;
  end;

  FlowSensors := GetSortedSensors(EquipNo, 4);
  try
    SetSingleSensorLabel(LbFlow1Ss, FlowSensors);
  finally
    FlowSensors.Free;
  end;
  LbFlow1Ss.Visible := True;

  // 필드 매핑 후 Day1_* 연결
  FieldsForEquip(EquipNo, FTempA, FTempB, FFlow, FAFlow);

  Day1_T1.Title  := LbTemp1Ss.Caption;
  Day1_T2.Title  := LbTemp2Ss.Caption;
  Day1_F1.Title  := LbFlow1Ss.Caption;
  Day1_AF1.Title := '누적' + LbFlow1Ss.Caption;

  Day1_T1.YValues.ValueSource  := FTempA;
  Day1_T2.YValues.ValueSource  := FTempB;
  Day1_F1.YValues.ValueSource  := FFlow;
  Day1_AF1.YValues.ValueSource := FAFlow;
end;

procedure TTData1F.CDar1Click(Sender: TObject);
var
  CDate: TDateTime;
  wasEnabled: Boolean;
begin
  ImgRet.Visible := True;

  CDate := Trunc(CDar1.Date);   // 선택한 날짜 00:00
  FUseCalendarMode := True;      // ★ 캘린더 모드 진입 (전역 플래그)

  wasEnabled := TimerDisp.Enabled;
  TimerDisp.Enabled := False;    // 전환 중 타이머 일시정지
  try
    // 1) 하루치 로드 (EC/PH 포함 모든 컬럼을 SELECT)
    with QryC do
    begin
      Close;
      SQL.Text :=
        'SELECT a.rec,'+
        ' a.temp1,a.temp2,a.temp3,a.temp4,a.temp5,a.temp6,a.temp7,a.temp8,a.temp9,a.temp10,'+
        ' b.flow1,b.flow2,b.flow3,b.flow4,b.flow5,'+
        ' b.aflow1,b.aflow2,b.aflow3,b.aflow4,b.aflow5,'+
        ' b.ec,b.ph '+
        'FROM t0188001 a LEFT JOIN t0188002 b ON a.rec = b.rec '+
        'WHERE a.rec >= :SRec AND a.rec < :ERec '+
        'ORDER BY a.rec';
      ParamByName('SRec').AsDateTime := CDate;
      ParamByName('ERec').AsDateTime := CDate + 1;
      Open;
    end;

    // 2) 데이터 없으면 하루 창만 세팅하고 리턴
    if QryC.IsEmpty then
    begin
      // 필요한 경우 메시지 대신 상태 라벨로 표시를 권장
      // ShowMessage('해당일자의 데이터는 없습니다!!');
      // 모든 캘린더 시리즈 숨김
      Day1_T1.Visible := False; Day1_T2.Visible := False;
      Day1_F1.Visible := False; Day1_AF1.Visible := False;
      Day1_EC.Visible := False; Day1_PH.Visible := False;

      SetupCalChart(CDate, True); // 00:00~24:00 고정
      DBChart1.Invalidate;
      Exit;
    end;

    // 3) 바인딩/라벨/타이틀 갱신
    UpdateCalendarBindings(MainF.SelMenu.MenuPn.EquipNo);

    // 4) 현재 화면 상태에 맞게 보이기
    DBChart1.AutoRepaint := False;
    try
      // 기본: 모두 끄고
      Day1_T1.Visible := False; Day1_T2.Visible := False;
      Day1_F1.Visible := False; Day1_AF1.Visible:= False;
      Day1_EC.Visible := False; Day1_PH.Visible := False;

      if MainF.SelMenu.MenuPn.EquipNo = '07' then
      begin
        // EC/PH 화면
        Day1_EC.Visible := True;
        Day1_PH.Visible := True;

        // 레전드/체크박스(필요 시)
        LbLeg1.Caption := LbTemp1Ss.Caption;
        LbLeg2.Caption := LbTemp2Ss.Caption;
        PnLeg1.Visible := True;  PnLeg1.Top := 67;
        PnLeg2.Visible := True;  PnLeg2.Top := 90;
        PnLeg3.Visible := False; PnLeg4.Visible := False;
        BindLegend(PnLeg1, CbLeg1, LbLeg1, 'Ec');
        BindLegend(PnLeg2, CbLeg2, LbLeg2, 'Ph');
      end
      else
      begin
        // 온도/유량/누적: 라디오 상태 반영
        if RbT.Checked then
        begin
          Day1_T1.Visible := True;
          Day1_T2.Visible := True;
          PnLeg1.Visible := True;  PnLeg1.Top := 67;
          PnLeg2.Visible := True;  PnLeg2.Top := 90;
          PnLeg3.Visible := False; PnLeg4.Visible := False;
          LbLeg1.Caption := StringReplace(LbTemp1Ss.Caption, '센서', '', [rfReplaceAll]);
          LbLeg2.Caption := StringReplace(LbTemp2Ss.Caption, '센서', '', [rfReplaceAll]);
          BindLegend(PnLeg1, CbLeg1, LbLeg1, 'Temp'); // BindLegend는 SeriesForField를 쓰는 구조라면 'Temp1','Temp2'로 구체화 필요
          BindLegend(PnLeg2, CbLeg2, LbLeg2, 'Temp'); // → 아래 주석 참고
        end
        else if RbF.Checked then
        begin
          Day1_F1.Visible := True;
          PnLeg1.Visible := False; PnLeg2.Visible := False;
          PnLeg3.Visible := True;  PnLeg3.Top := 67;
          PnLeg4.Visible := False;
          LbLeg3.Caption := StringReplace(LbFlow1Ss.Caption, '센서', '', [rfReplaceAll]);
          BindLegend(PnLeg3, CbLeg3, LbLeg3, 'Flow');
        end
        else if RbA.Checked then
        begin
          Day1_AF1.Visible := True;
          PnLeg1.Visible := False; PnLeg2.Visible := False;
          PnLeg3.Visible := False;
          PnLeg4.Visible := True;  PnLeg4.Top := 67;
          LbLeg4.Caption := StringReplace('누적' + LbFlow1Ss.Caption, '센서', '', [rfReplaceAll]);
          BindLegend(PnLeg4, CbLeg4, LbLeg4, 'AFlow');
        end;
      end;

      // 바인딩 확인(보이는 것만)
      if Day1_T1.Visible  then Day1_T1.CheckDataSource;
      if Day1_T2.Visible  then Day1_T2.CheckDataSource;
      if Day1_F1.Visible  then Day1_F1.CheckDataSource;
      if Day1_AF1.Visible then Day1_AF1.CheckDataSource;
      if Day1_EC.Visible  then Day1_EC.CheckDataSource;
      if Day1_PH.Visible  then Day1_PH.CheckDataSource;
    finally
      DBChart1.AutoRepaint := True;
    end;

    // 5) 하루 축 세팅
    SetupCalChart(CDate, True);
    DBChart1.Invalidate;
  finally
    TimerDisp.Enabled := wasEnabled;
  end;
end;

procedure TTData1F.SetupCalChart(const ADay: TDate; const LockFullDay: Boolean = True);
const
  Y_PAD_RATIO = 0.10;   // 위/아래 10% 여유
  X_PAD_RATIO = 0.15;   // 오른쪽 15% 여유(데이터 기반일 때만)
var
  YMin, YMax, YRange: Double;
  XMin, XMax, XRange: Double;
  S: TChartSeries;
  i: Integer;
  Valid: Boolean;
  DayStart, DayEnd: TDateTime;

  function SafeMin(const A, B: Double): Double;
  begin
    if A < B then Result := A else Result := B;
  end;

  function SafeMax(const A, B: Double): Double;
  begin
    if A > B then Result := A else Result := B;
  end;

begin
  ImgRet.Visible := True; // 리셋 버튼 표시(선택)

  DayStart := Trunc(ADay);        // 00:00:00
  DayEnd   := DayStart + 1;       // 다음날 00:00:00

  YMin :=  MaxDouble;
  YMax := -MaxDouble;
  XMin :=  MaxDouble;
  XMax := -MaxDouble;
  Valid := False;

  // 보이는 시리즈만 스캔 (Day1_*)
  for i := 0 to DBChart1.SeriesCount - 1 do
  begin
    S := DBChart1.Series[i];
    if not S.Visible then Continue;

    S.CheckDataSource;            // 바인딩 최신화

    if S.Count > 0 then
    begin
      if IsValidFloat(S.YValues.MinValue) and IsValidFloat(S.YValues.MaxValue) then
      begin
        Valid := True;
        YMin := SafeMin(YMin, S.YValues.MinValue);
        YMax := SafeMax(YMax, S.YValues.MaxValue);
        XMin := SafeMin(XMin, S.XValues.MinValue);
        XMax := SafeMax(XMax, S.XValues.MaxValue);
      end;
    end;
  end;

  // 데이터 없을 때: 안전 기본값 + 하루창 고정
  if not Valid then
  begin
    DBChart1.Axes.Left.Automatic := False;
    DBChart1.Axes.Left.SetMinMax(0, 1);

    DBChart1.Axes.Bottom.Automatic := False;
    DBChart1.Axes.Bottom.SetMinMax(DayStart, DayEnd);
    DBChart1.Axes.Bottom.LabelStyle := talValue;
    DBChart1.Axes.Bottom.DateTimeFormat := 'mm-dd hh:nn';
    DBChart1.Axes.Bottom.Increment := 1 / (24 * 2); // 30분
    DBChart1.Axes.Bottom.ExactDateTime := True;
    DBChart1.Axes.Bottom.LabelsSeparation := 10;
    Exit;
  end;

  // Y축
  YRange := YMax - YMin;
  DBChart1.Axes.Left.Automatic := False;
  if (not IsValidFloat(YRange)) or (YRange = 0) then
    DBChart1.Axes.Left.SetMinMax(YMin - 1, YMax + 1)
  else
    DBChart1.Axes.Left.SetMinMax(YMin - YRange * Y_PAD_RATIO, YMax + YRange * Y_PAD_RATIO);

  // X축
  DBChart1.Axes.Bottom.Automatic := False;

  if LockFullDay then
  begin
    // 하루 고정(데이터 유무와 상관 없이 00:00~24:00)
    DBChart1.Axes.Bottom.SetMinMax(DayStart, DayEnd);
  end
  else
  begin
    // 데이터 구간에 맞추되, 살짝 우측 여유 + 하루 범위 안으로 클램프(선택)
    XRange := XMax - XMin;
    if (not IsValidFloat(XRange)) or (XRange = 0) then
      DBChart1.Axes.Bottom.SetMinMax(XMin - 1/24, XMax + 1/24) // ±1시간
    else
    begin
      XMax := XMax + XRange * X_PAD_RATIO;
      // 하루 범위로 클램프(옵션)
      if XMin < DayStart then XMin := DayStart;
      if XMax > DayEnd   then XMax := DayEnd;
      DBChart1.Axes.Bottom.SetMinMax(XMin, XMax);
    end;
  end;

  // X축 라벨
  DBChart1.Axes.Bottom.LabelStyle := talValue;
  DBChart1.Axes.Bottom.DateTimeFormat := 'mm-dd hh:nn';
  DBChart1.Axes.Bottom.Increment := 1 / (24 * 2); // 30분
  DBChart1.Axes.Bottom.ExactDateTime := True;
  DBChart1.Axes.Bottom.LabelsSeparation := 10;

  // (선택) 팬/줌 설정
  DBChart1.AllowPanning := pmHorizontal;
  DBChart1.Zoom.Allow := True;
  DBChart1.Zoom.MouseWheel := pmwNormal;
end;


end.
