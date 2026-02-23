unit TempData03;

interface

uses
  CommonTypes, TempdataUtils,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, VclTee.TeeGDIPlus,
  Data.DB,
  DBGridEhGrouping, ToolCtrlsEh, DBGridEhToolCtrls, DynVarsEh, EhLibVCL,
  GridsEh, DBAxisGridsEh, DBGridEh, VclTee.TeEngine, VclTee.Series,
  VclTee.TeeProcs, VclTee.Chart, VclTee.DBChart, Vcl.Imaging.pngimage,
  Vcl.ExtCtrls, Vcl.WinXPanels, Vcl.StdCtrls, Vcl.Buttons,
  Uni, UniProvider, MySQLUniProvider, MemDS, DBAccess, Vcl.DBCtrls,
  Vcl.ComCtrls,
  System.DateUtils, System.IOUtils, Math, MemTableDataEh, MemTableEh,
  System.Threading,
  System.Generics.Collections, System.Generics.Defaults, System.StrUtils,
  System.Diagnostics;

const
  SQL_SELECT_22 = 'SELECT a.Rec,' + '  a.TEMP1, a.TEMP2, b.FLOW1, b.AFLOW1,' +
    '  a.TEMP3, a.TEMP4, b.FLOW2, b.AFLOW2,' +
    '  a.TEMP5, a.TEMP6, b.FLOW3, b.AFLOW3,' +
    '  a.TEMP7, a.TEMP8, b.FLOW4, b.AFLOW4,' +
    '  a.TEMP9, a.TEMP10, b.FLOW5, b.AFLOW5,' + '  b.EC, b.PH ' +
    'FROM t0188001 a LEFT JOIN t0188002 b ON a.Rec = b.Rec ';

  FIELD_NAMES: array[0..21] of string = (
    'TEMP1','TEMP2','TEMP3','TEMP4','TEMP5','TEMP6','TEMP7','TEMP8','TEMP9','TEMP10',
    'FLOW1','FLOW2','FLOW3','FLOW4','FLOW5',
    'AFLOW1','AFLOW2','AFLOW3','AFLOW4','AFLOW5','EC','PH'
  );

  X_PAD_RATIO = 0.15;  // 오른쪽 15% 여유
  Y_PAD_RATIO = 0.10;  // 위/아래 10% 여유

type
  TSeriesInfo = record
    Series: TFastLineSeries;
    Visible: Boolean;
  end;

  TEquipInfo = record
    T1, T2, F1, A1 : string;
  end;

  TTData3F = class(TForm)
    LbTimeT: TLabel;
    Panel1: TPanel;
    CardPn: TCardPanel;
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
    RbT: TRadioButton;
    RbF: TRadioButton;
    RbA: TRadioButton;
    Cdar1: TMonthCalendar;
    Card2: TCard;
    Dbg1: TDBGridEh;
    PnCsv: TPanel;
    Label4: TLabel;
    PnCsvTop: TPanel;
    sBtn3: TSpeedButton;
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
    BtnOutput: TBitBtn;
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
    LbTemp11: TLabel;
    LbEc1: TLabel;
    LbEcA1: TLabel;
    LbTemp1A1: TLabel;
    LbTemp21: TLabel;
    LbTemp2A1: TLabel;
    LbFlow11: TLabel;
    LbAFlow1: TLabel;
    procedure FormCreate(Sender: TObject);
    // procedure ImgCalClick(Sender: TObject);
    procedure Cdar1Click(Sender: TObject);
    procedure ImgP21Click(Sender: TObject);
    procedure ImgP11Click(Sender: TObject);
    procedure ImgArrLClick(Sender: TObject);
    procedure ImgArrRClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure BtnCSVClick(Sender: TObject);
    procedure BtnOutputClick(Sender: TObject);
    procedure BtnClsClick(Sender: TObject);
    procedure sBtn3Click(Sender: TObject);
    procedure ImgCalClick(Sender: TObject);
    procedure ImgRetClick(Sender: TObject);
    procedure TimerDispTimer(Sender: TObject);
    procedure RbTClick(Sender: TObject);
    procedure RbFClick(Sender: TObject);
    procedure RbAClick(Sender: TObject);
    procedure CbLeg1Click(Sender: TObject);
    procedure DBChart1GetAxisLabel(Sender: TChartAxis; Series: TChartSeries;
      ValueIndex: Integer; var LabelText: string);
    procedure ImgZoomOutClick(Sender: TObject);
    procedure ImgZoomInClick(Sender: TObject);
    procedure DBChart1Zoom(Sender: TObject);
    procedure DBChart1Scroll(Sender: TObject);
    procedure DBChart1ClickSeries(Sender: TCustomChart; Series: TChartSeries;
      ValueIndex: Integer; Button: TMouseButton; Shift: TShiftState; X,
      Y: Integer);
    procedure DBChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure Rb1MClick(Sender: TObject);
    procedure Rb1WClick(Sender: TObject);
    procedure Rb1YClick(Sender: TObject);
    procedure Rb3MClick(Sender: TObject);
    procedure Rb6MClick(Sender: TObject);
    procedure RbAllClick(Sender: TObject);
    procedure RbSelClick(Sender: TObject);
    // procedure RbTClick(Sender: TObject);

  private
    { Private declarations }
    QryN: TUniQuery;
    QryA: TUniQuery;
    QryC: TUniQuery;
    DsC: TUniDataSource;

    MTblN: TMemTableEh;
    MDsN: TUniDataSource;
    MTblC: TMemTableEh;
    MDsC: TUniDataSource;
    LastRec: TDatetime;

    FYMin, FYMax, FYRange: Double; // Y축 범위 저장
    FXMin, FXMax: Double; // 전체 X축 범위 저장

    S22: TDictionary<string, TSeriesInfo>; // 22개 DB 바인딩 시리즈
    DS4: Array[0..3] of TFastLineSeries;

    Eq6: TDictionary<string, TEquipInfo>;
    SeriesColor: array[0..3] of TColor;
    F1DayMode : boolean;

    procedure LoadInitialData;
    procedure AppendQryToMTblN(Q: TDataSet);
    procedure AppendIncrementsAllSeries;

    procedure SetLabalBlank;
    procedure StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
    procedure SetDbgColumn(DSet: TDataSet);
    procedure SetDbgColor(EquipNo: string);

    procedure CreateS22_DB;
    procedure CreateDay4_DB;
    procedure CreateEq6;
    procedure BindDaySeriesToField(S: TFastLineSeries; DS: TDataSet; const YField: string);

    procedure BuildMTblNSchemaFrom(Q: TDataSet);
    procedure LoadCalendarDay(ADate: TDatetime);
    procedure SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
    function  FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
    procedure AppendQryToMTblC(Q: TDataSet);
    procedure BindDay4ForEquip(const EquipNo: string);
    procedure BuildMTblCSchemaFrom(Q: TDataSet);
    procedure SetS22Visible(AVisible: Boolean);
//    procedure GetTempAvr(out a1, a2 : single; TempA1, TempA2: string);
    procedure GetEcPhAvr(out a1, a2 : single);
    procedure Set_Temp(EquipNo: string);
    procedure Set_EcPh(EquipNo: string);
    procedure RefreshSeriesData(const SeriesName: string);
    procedure UpdateSeriesVisibility;
    procedure FieldsForEquip(const EquipNo: string; out TempA, TempB, Flow, AFlow: string);
    function  AddOne(const FieldName, TitleText: string): TFastLineSeries;

    function  FindSeriesCI(const AKey: string): TChartSeries;
    procedure SetRbT(EquipNo: string);
    procedure SetRbA(EquipNo: string);
    procedure SetRbF(EquipNo: string);

    procedure BindLegend(const Pn: TPanel; const Cb: TCheckBox; const Lb: TLabel; const Field: string);
    function  GetSensorSeq(FieldName : string): Integer;
    procedure LegendAnyClick(Sender: TObject); // 라벨/패널 클릭 → 토글
    function  FindCheckBoxInPanel(APanel: TPanel): TCheckBox;

    procedure ApplyLegendT;           // T모드(2개)
    procedure ApplyLegendF;           // F모드(1개, PnLeg3)
    procedure ApplyLegendA;           // A모드(1개, PnLeg4)
    procedure SyncLegendChecksFromSeries;

    procedure CalculateTempAverage(out a1, a2: Single; TempA1, TempA2: string; StartDate, EndDate: TDateTime);
    procedure GetTempAvr(out a1, a2: Single; TempA1, TempA2: string); overload;
    procedure GetTempAvr(out a1, a2: Single; TempA1, TempA2: string; ADate: TDateTime); overload;
    procedure Disp_Data_Cl(EquipNo: string; MTbl: TMemTableEh; ADate: TDateTime);

  public
    { Public declarations }
    CurEquipNo: string;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Set_Equip(EquipNo: string);
    procedure Disp_Data(EquipNo: string);
    procedure SetupChart;
    procedure SetupChartC;
  end;

var
  TData3F: TTData3F;

implementation

{$R *.dfm}

uses
  DtMdl, YjMain;

{ Common Function/Procedure }

function IsValidFloat(Value: Double): Boolean;
begin
  Result := not(IsNan(Value) or IsInfinite(Value) or (Abs(Value) > 1E100));
end;


{ TTData3F }

constructor TTData3F.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  QryN := TUniQuery.Create(Self); // 역시 Owner는 Self
  QryN.Connection := Dm.Conn1;

  QryA := TUniQuery.Create(Self);
  QryA.Connection := Dm.Conn1;

  QryC := TUniQuery.Create(Self);
  QryC.Connection := Dm.Conn1;
  DsC := TUniDataSource.Create(Self);
  DsC.DataSet := QryC;

  // 메모 테이블 + 그리드 바인딩
  MTblN := TMemTableEh.Create(Self);
  MDsN := TUniDataSource.Create(Self);
  MDsN.DataSet := MTblN;
  Dbg1.DataSource := MDsN;
  DbN1.DataSource := MDsN;

  MTblC := TMemTableEh.Create(Self);
  MDsC := TUniDataSource.Create(Self);
  MDsC.DataSet := MTblC;


 // 색상 배열 초기화
  SeriesColor[0] := clRed;
  SeriesColor[1] := clBlue;
  SeriesColor[2] := clGreen;
  SeriesColor[3] := TColor(47575);

  // 시리즈 컨테이너
  S22 := TDictionary<string, TSeriesInfo>.Create;
  Eq6 := TDictionary<string, TEquipInfo>.Create;

  // UI 초기 정렬 등 기존 코드
  ImgTemp1.Align := alClient;
  ImgEcph.Align := alClient;

  PnCsv.Left := 935;
  PnCsv.Top := 0;

end;

destructor TTData3F.Destroy;
begin
  // 굳이 Free할 필요는 없지만 명시적 해제를 원한다면 다음처럼:
  QryN.Free;
  QryA.Free;
  QryC.Free;
  DsC.Free;

  MTblC.Free;
  MDsC.Free;
  MTblN.Free;
  MDsN.Free;

  S22.Free;
  Eq6.Free;

  inherited Destroy;
end;

procedure TTData3F.FormCreate(Sender: TObject);
begin
  DBChart1.Title.Text.Clear;
  DBChart1.View3D := False;
  DBChart1.Legend.Visible := False;

//  Timer1.Interval := 5000; // 5초로 변경

  SetLabalBlank;

  LbTemp1Ss.Font.Color := SeriesColor[0];
  LbTemp2Ss.Font.Color := SeriesColor[1];
  LbFlow1Ss.Font.Color := SeriesColor[2];

  PnLeg1.Top := 67;
  PnLeg2.Top := 90;

  DtpS.Date := Now - 7;
  DtpE.Date := Now;
  Cdar1.Date := Now;

  DBChart1.RemoveAllSeries;
  CreateS22_DB;     // 22개(DB 바인딩)
  CreateDay4_DB;    // 1일 4개
  CreateEq6;

  LastRec := 0;
  CurEquipNo := '02';
  F1DayMode := False;

  LoadInitialData;
  Set_Temp(CurEquipNo);
  RbTClick(RbT);   //  SetupChart; 포함

  TimerDisp.Enabled := False;
  StartTimerAtSecond(25, TimerDisp);

  CardPn.ActiveCardIndex := 0;
end;

procedure TTData3F.SetLabalBlank;
begin
  LbDt.Caption := '';
  LbS1.Caption := '';
  LbS2.Caption := '';
  LbS3.Caption := '';
  LbS4.Caption := '';
  LbS1T.Caption := '';
  LbS2T.Caption := '';
  LbS3T.Caption := '';
  LbS4T.Caption := '';

  LbFlow1.Caption  := '';    LbFlow11.Caption  := '';
  LbAFlow.Caption  := '';    LbAFlow1.Caption  := '';
  LbFlow1Ss.Caption:= '';
  LbTemp1.Caption  := '';    LbTemp11.Caption  := '';
  LbTemp1A.Caption := '';    LbTemp1A1.Caption := '';
  LbTemp1Ss.Caption:= '';
  LbTemp2.Caption  := '';    LbTemp21.Caption  := '';
  LbTemp2A.Caption := '';    LbTemp2A1.Caption := '';
  LbTemp2Ss.Caption:= '';

  LbEc.Caption := '';        LbEc1.Caption := '';
  LbEcA.Caption := '';       LbEcA1.Caption := '';

  LbLastTime.Caption := '';

  LbFlow11.Top := LbFlow1.Top;    LbFlow11.Left := LbFlow1.Left;
  LbAFlow1.Top := LbAFlow.Top;    LbAFlow1.Left := LbAFlow.Left;
  LbTemp11.Top := LbTemp1.Top;    LbTemp11.Left := LbTemp1.Left;
  LbTemp1A1.Top:= LbTemp1A.Top;   LbTemp1A1.Left:= LbTemp1A.Left;
  LbTemp21.Top := LbTemp2.Top;    LbTemp21.Left := LbTemp2.Left;
  LbTemp2A1.Top:= LbTemp2A.Top;   LbTemp2A1.Left:= LbTemp2A.Left;
  LbEc1.Top    := LbEc.Top;       LbEc1.Left    := LbEc.Left;
  LbEcA1.Top   := LbEcA.Top;      LbEcA1.Left   := LbEcA.Left;

  LbFlow11.Visible := False;      LbFlow11.BringtoFront;
  LbAFlow1.Visible := False;      LbAFlow1.BringtoFront;
  LbTemp11.Visible := False;      LbTemp11.BringtoFront;
  LbTemp1A1.Visible:= False;      LbTemp1A1.BringtoFront;
  LbTemp21.Visible := False;      LbTemp21.BringtoFront;
  LbTemp2A1.Visible:= False;      LbTemp2A1.BringtoFront;
  LbEc1.Visible    := False;      LbEc1.BringtoFront;
  LbEcA1.Visible   := False;      LbEcA1.BringtoFront;
end;

function TTData3F.FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;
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

procedure TTData3F.DBChart1ClickSeries(Sender: TCustomChart;
  Series: TChartSeries; ValueIndex: Integer; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  XVal, YVal: Double;
  i, idx: Integer;
  MTbl_Sel : TMemTableEh;
begin
  if F1DayMode then MTbl_Sel  := MTblC
  else MTbl_Sel  := MTblN;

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
        0,2,4,6,8,20,22: LbS1.Caption := FormatFloat('#,##0.0 ℃', YVal);
        1,3,5,7,9,21,23: LbS2.Caption := FormatFloat('#,##0.0 ℃', YVal);
              10..14,24: LbS3.Caption := FormatFloat('#,##0.0 ℓ',  YVal);
              15..19,25: LbS4.Caption := FormatFloat('#,##0.0 ton',YVal/1000);
      end;

      if FindRecordByDateTime(MTbl_Sel, 'Rec', XVal) then
        Disp_Data_Cl(CurEquipNo, Mtbl_Sel, XVal)
      else
      begin
        LbTemp1.Visible := True;    LbTemp11.Visible := False;
        LbTemp2.Visible := True;    LbTemp21.Visible := False;
        LbFLOW1.Visible := True;    LbFLOW11.Visible := False;
        LbAFLOW.Visible := True;    LbAFLOW1.Visible := False;
        LbTemp1A.Visible:= True;    LbTemp1A1.Visible:= False;
        LbTemp2A.Visible:= True;    LbTemp2A1.Visible:= False;
      end;

    end;
  end;

  PnDisp.Visible := True;
//  PnDisp.BevelOuter := bvLowered;

  LbS1t.Caption := '---';
  LbS2t.Caption := '---';
  LbS3t.Caption := '---';
  LbS4t.Caption := '---';

end;

procedure TTData3F.DBChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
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
    LbDt.Caption := FormatDateTime('mm-dd HH:nn', XVal);

    for i := 0 to DBChart1.SeriesCount - 1 do
    begin

      if not DBChart1.Series[i].Visible then Continue;

      ValueIndex := FindIndexByX(DBChart1.Series[i], XVal); // 아래 함수 사용
      YVal := DBChart1.Series[i].YValue[ValueIndex];

      if ValueIndex <> -1 then
      begin
        case i of
          0,2,4,6,8,20,22: LbS1.Caption := FormatFloat('#,##0.0 ℃', YVal);
          1,3,5,7,9,21,23: LbS2.Caption := FormatFloat('#,##0.0 ℃', YVal);
                10..14,24: LbS3.Caption := FormatFloat('#,##0.0 ℓ',  YVal);
                15..19,25: LbS4.Caption := FormatFloat('#,##0.0 ton',YVal/1000);
        end;
      end;

    end;
  end
  else
  begin
    // 마우스가 어떤 포인트 위에도 없을 때
    LbDt.Caption := '';
    LbS1.Caption := '';  LbS2.Caption := '';  LbS3.Caption := '';  LbS4.Caption := '';
    LbS1t.Caption:= '';  LbS2t.Caption:= '';  LbS3t.Caption:= '';  LbS4t.Caption:= '';
    PnDisp.BevelOuter := bvNone;

    LbTemp11.Visible := False;
    LbTemp21.Visible := False;
    LbFLOW11.Visible := False;
    LbAFLOW1.Visible := False;
    LbTemp1A1.Visible:= False;
    LbTemp2A1.Visible:= False;

    LbEc1.Visible    := False;
    LbEcA1.Visible   := False;

    if CurEquipNo = '07' then
    begin
      LbTemp1.Visible := False;
      LbFLOW1.Visible := False;
      LbAFLOW.Visible := False;
      LbTemp1A.Visible:= False;

      LbTemp2.Visible := True;
      LbTemp2A.Visible:= True;
      LbEc.Visible    := True;
      LbEcA.Visible   := True;
    end
    else
    begin
      LbTemp1.Visible := True;
      LbTemp2.Visible := True;
      LbFLOW1.Visible := True;
      LbAFLOW.Visible := True;
      LbTemp1A.Visible:= True;
      LbTemp2A.Visible:= True;
    end;
  end;
end;

procedure TTData3F.DBChart1GetAxisLabel(Sender: TChartAxis;
  Series: TChartSeries; ValueIndex: Integer; var LabelText: string);
var
  V: Double;
  s : string;
begin
  if RbA.Checked = false then
    Exit;

  // Y축일 경우에만
  if Sender = DBChart1.LeftAxis then
  begin
    s := StringReplace(LabelText, ',', '', [rfReplaceAll]);
    V := StrToFloatDef(s, 0);
    LabelText := FormatFloat('0.#', V / 1000);  // 1000으로 나눈 값 표시
  end;

end;

procedure TTData3F.DBChart1Scroll(Sender: TObject);
begin
  ImgRet.Visible := true;
end;

procedure TTData3F.DBChart1Zoom(Sender: TObject);
begin
  ImgRet.Visible := true;
  DBChart1.Axes.Left.SetMinMax(FYMin - FYRange * 0.10, FYMax + FYRange * 0.10);
end;

function TTData3F.AddOne(const FieldName, TitleText: string): TFastLineSeries;
var
  S: TFastLineSeries;
  Seq : Integer;
begin
  S := TFastLineSeries.Create(DBChart1);
  S.ParentChart := DBChart1;
  S.Title := TitleText;         // 화면용 제목

  Seq := GetSensorSeq(S.Title);
  S.Color := SeriesColor[Seq];

  S.TreatNulls := tnSkip;
  S.Marks.Visible := False;
  S.Pen.Width := 2;
  DBChart1.AddSeries(S);
  Result := S;
end;

function TTData3F.GetSensorSeq(FieldName : string): Integer;
begin
  Result := 0;

  if (FieldName = 'TEMP1') or (FieldName = 'TEMP3') or (FieldName = 'TEMP5') or
     (FieldName = 'TEMP7') or (FieldName = 'TEMP9') or (FieldName = 'EC') then
     Result := 0
  else
  if (FieldName = 'TEMP2') or (FieldName = 'TEMP4') or (FieldName = 'TEMP6') or
     (FieldName = 'TEMP8') or (FieldName = 'TEMP10') or (FieldName = 'PH')then
     Result := 1
  else
  if (FieldName = 'FLOW1') or (FieldName = 'FLOW2') or (FieldName = 'FLOW3') or
     (FieldName = 'FLOW4') or (FieldName = 'FLOW5') then
     Result := 2
  else
  if (FieldName = 'AFLOW1') or (FieldName = 'AFLOW2') or (FieldName = 'AFLOW3') or
     (FieldName = 'AFLOW4') or (FieldName = 'AFLOW5') then
     Result := 3;

end;

procedure TTData3F.CreateS22_DB;
var
  i: Integer;
  si: TSeriesInfo;
begin
  S22.Clear;
  for i := Low(FIELD_NAMES) to High(FIELD_NAMES) do
  begin
    si.Series := AddOne(FIELD_NAMES[i], FIELD_NAMES[i]); // 타이틀은 일단 동일
    si.Visible := (FIELD_NAMES[i] = 'TEMP1') or (FIELD_NAMES[i] = 'TEMP2');
    S22.Add(FIELD_NAMES[i], si);
  end;
end;

procedure TTData3F.CreateEq6;
var
  Eq: TEquipInfo;
begin
  Eq6.Clear;

  Eq.T1 := 'TEMP1';   Eq.T2 := 'TEMP2';
  Eq.F1 := 'FLOW1';   Eq.A1 := 'AFLOW1';   Eq6.Add('02', Eq);

  Eq.T1 := 'TEMP3';   Eq.T2 := 'TEMP4';
  Eq.F1 := 'FLOW2';   Eq.A1 := 'AFLOW2';   Eq6.Add('03', Eq);

  Eq.T1 := 'TEMP5';   Eq.T2 := 'TEMP6';
  Eq.F1 := 'FLOW3';   Eq.A1 := 'AFLOW3';   Eq6.Add('04', Eq);

  Eq.T1 := 'TEMP7';   Eq.T2 := 'TEMP8';
  Eq.F1 := 'FLOW4';   Eq.A1 := 'AFLOW4';   Eq6.Add('05', Eq);

  Eq.T1 := 'TEMP9';   Eq.T2 := 'TEMP10';
  Eq.F1 := 'FLOW5';   Eq.A1 := 'AFLOW5';   Eq6.Add('06', Eq);

  Eq.T1 := 'EC';      Eq.T2 := 'PH';
  Eq.F1 := '';        Eq.A1 := '';         Eq6.Add('07', Eq);
end;

procedure TTData3F.CreateDay4_DB;

  function NewDaySeries(AColor: TColor): TFastLineSeries;
  var
    S: TFastLineSeries;
  begin
    S := TFastLineSeries.Create(DBChart1);
    S.ParentChart := DBChart1;
    S.Title := '';                 // ← '' (빈 문자열)이어야 합니다. (현재 ''' 오타)
    S.DataSource := MTblC;          // 달력 모드 테이블 바인딩
    S.XValues.ValueSource := 'Rec';
    S.XValues.DateTime := True;
    S.TreatNulls := tnSkip;
    S.Marks.Visible := False;
    S.Pen.Width := 2;
    S.Visible := False;

    S.SeriesColor := AColor;
    S.Pen.Color := AColor;
//    S.Pointer.Brush.Color := AColor;
//    S.Pointer.Pen.Color := AColor;

    DBChart1.AddSeries(S);
    Result := S;
  end;
var
  i : integer;
begin
  for i := 0 to 3 do
    Ds4[i] := NewDaySeries(SeriesColor[i]);
end;

procedure TTData3F.BindDaySeriesToField(S: TFastLineSeries; DS: TDataSet; const YField: string);
begin
  if (S = nil) or (DS = nil) then Exit;
  if not DS.Active then DS.Open;
  if DS.FindField('Rec') = nil then Exit;        // X 필드 존재 확인
  if DS.FindField(YField) = nil then Exit;       // Y 필드 존재 확인

  DBChart1.AutoRepaint := False;
  S.BeginUpdate;
  try
    S.DataSource := nil;                          // 끊고
    // X는 이미 NewDaySeries에서 'Rec'
    S.MandatoryValueList.ValueSource := YField;   // = S.YValues.ValueSource
    S.DataSource := DS;                           // 다시 연결
    S.CheckDataSource;                            // 즉시 리로드
  finally
    S.EndUpdate;
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;
end;

function SeedSeriesFromMem_AddXY(const Series: TChartSeries;
  const XField, YField: string; DS: TDataSet): Integer;
var
  xF, yF: TField;
  bm: TBookmark;
begin
  Result := 0;

  xF := DS.FindField(XField); if xF = nil then xF := DS.FindField(UpperCase(XField));
  yF := DS.FindField(YField); if yF = nil then yF := DS.FindField(UpperCase(YField));
  if (xF = nil) or (yF = nil) then
    raise Exception.CreateFmt('MemTable에 필드가 없습니다: %s / %s', [XField, YField]);

  Series.BeginUpdate;
  try
    Series.Clear;
    Series.XValues.DateTime := True;
    Series.YValues.Order    := loNone;   // 정렬/재정렬 방지로 빠름
    Series.TreatNulls       := tnSkip;

    bm := DS.GetBookmark;
    DS.DisableControls;
    try
      DS.First;
      while not DS.Eof do
      begin
        if not xF.IsNull and not yF.IsNull then
        begin
          Series.AddXY(xF.AsDateTime, yF.AsFloat);
          Inc(Result);
        end;
        DS.Next;
      end;
    finally
      if bm <> nil then
      begin
        DS.GotoBookmark(bm);
        DS.FreeBookmark(bm);
      end;
      DS.EnableControls;
    end;
  finally
    Series.EndUpdate;
  end;
end;

procedure TTData3F.LoadInitialData;
var
  d0, d1: TDateTime;
  key: string;
  si: TSeriesInfo;
  cnt, totalPts: Integer;
begin
  d1 := Now;
  d0 := StartOfTheMonth(IncMonth(d1, -3));

  // 0) MTblN 채우기
  QryN.Close;
  QryN.SQL.Text := SQL_SELECT_22 + ' WHERE a.Rec BETWEEN :S AND :E ORDER BY a.Rec';
  QryN.ParamByName('S').AsDateTime := d0;
  QryN.ParamByName('E').AsDateTime := d1;
  QryN.Open;

  BuildMTblNSchemaFrom(QryN);
  MTblN.DisableControls;
  try
    MTblN.EmptyTable;
    AppendQryToMTblN(QryN);
  finally
    MTblN.EnableControls;
  end;

  // 1) 시드 로드(모든 시리즈 1회 채움) + 비바인딩 전환
  totalPts := 0;
  DBChart1.AutoRepaint := False;
  try
    for key in S22.Keys do
    begin
      si := S22.Items[key];

      // 완전 수동 시드
      cnt := SeedSeriesFromMem_AddXY(si.Series, 'Rec', key, MTblN);
      totalPts := totalPts + cnt;

      // 우선 모두 숨김 (Active는 건드리지 않기)
      si.Series.Visible := False;
      si.Visible := False;
      S22.Items[key] := si;
    end;
  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;

  // 2) 시드 결과 확인(디버그)
  //   totalPts=0이면 쿼리/필드명/기간이 문제일 가능성 큼
  //   ShowMessage(Format('Seeded points (all series) = %d', [totalPts]));

  // 4) 리페인트/축 자동 계산
  DBChart1.BottomAxis.Automatic := True;
  DBChart1.LeftAxis.Automatic := True;
  DBChart1.Repaint;

  // 5) LastRec 등 유지
  if not MTblN.IsEmpty then
  begin
    MTblN.Last;
    LastRec := MTblN.FieldByName('Rec').AsDateTime;
    LbLastTime.Caption := FormatDateTime('hh:nn:ss', LastRec);
  end
  else
    LastRec := 0;

  MTblN.SortOrder := 'Rec DESC';
  MTblN.First;
  SetDbgColumn(MTblN);
end;

procedure TTData3F.Disp_Data(EquipNo: string);
var
  At1, At2 : single;
begin
  LbTemp1.Visible := True;    LbTemp11.Visible := False;
  LbTemp2.Visible := True;    LbTemp21.Visible := False;
  LbFLOW1.Visible := True;    LbFLOW11.Visible := False;
  LbAFLOW.Visible := True;    LbAFLOW1.Visible := False;
  LbTemp1A.Visible:= True;    LbTemp1A1.Visible:= False;
  LbTemp2A.Visible:= True;    LbTemp2A1.Visible:= False;

  LbEc.Visible    := False;    LbEc1.Visible    := False;
  LbEcA.Visible   := False;    LbEcA1.Visible   := False;

  Application.ProcessMessages;

  if EquipNo = '02' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP1').AsFloat); // Format('%.1f', [Qry2.FieldByName('TEMP1').AsFloat]);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP2').AsFloat);
    LbFLOW1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('FLOW1').AsFloat / 10);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('AFLOW1').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP1', 'TEMP2');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '03' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP3').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP4').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('FLOW2').AsFloat / 10);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('AFLOW2').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP3', 'TEMP4');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '04' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP5').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP6').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('FLOW3').AsFloat / 10);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('AFLOW3').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP5', 'TEMP6');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '05' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP7').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP8').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('FLOW4').AsFloat / 10);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('AFLOW4').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP7', 'TEMP8');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '06' then
  begin
    LbTemp1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP9').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('TEMP10').AsFloat);
    LbFlow1.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('FLOW5').AsFloat / 10);
    LbAFLOW.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('AFLOW5').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP9', 'TEMP10');
    LbTemp1A.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '07' then
  begin
    LbTemp1.Visible := False;
    LbTemp1A.Visible:= False;

    LbFLOW1.Visible := False;
    LbAFLOW.Visible := False;

    LbEc.Visible:= True;
    LbEcA.Visible:= True;

    Application.ProcessMessages;

    LbEc.Caption    := FormatFloat('#,##0.0',MTblN.FieldByName('EC').AsFloat);
    LbTemp2.Caption := FormatFloat('#,##0.0',MTblN.FieldByName('PH').AsFloat);

    GetEcPhAvr(At1, At2);
    LbEcA.Caption    := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A.Caption := FormatFloat('#,##0.0',At2);
  end;

end;

procedure TTData3F.Disp_Data_Cl(EquipNo: string; MTbl: TMemTableEh; ADate: TDateTime);
var
  At1, At2 : single;
begin
  LbTemp1.Visible := False;   LbTemp11.Visible := True;
  LbTemp2.Visible := False;   LbTemp21.Visible := True;
  LbFLOW1.Visible := False;   LbFLOW11.Visible := True;
  LbAFLOW.Visible := False;   LbAFLOW1.Visible := True;
  LbTemp1A.Visible:= False;   LbTemp1A1.Visible:= True;
  LbTemp2A.Visible:= False;   LbTemp2A1.Visible:= True;

  LbEc.Visible    := False;   LbEc1.Visible    := False;
  LbEcA.Visible   := False;   LbEcA1.Visible   := False;

  if EquipNo = '02' then
  begin
    LbTemp11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP1').AsFloat); // Format('%.1f', [Qry2.FieldByName('TEMP1').AsFloat]);
    LbTemp21.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP2').AsFloat);
    LbFLOW11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('FLOW1').AsFloat / 10);
    LbAFLOW1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFLOW1').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP1', 'TEMP2', ADate);
    LbTemp1A1.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A1.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '03' then
  begin
    LbTemp11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP3').AsFloat);
    LbTemp21.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP4').AsFloat);
    LbFlow11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('FLOW2').AsFloat / 10);
    LbAFLOW1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFLOW2').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP3', 'TEMP4', ADate);
    LbTemp1A1.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A1.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '04' then
  begin
    LbTemp11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP5').AsFloat);
    LbTemp21.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP6').AsFloat);
    LbFlow11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('FLOW3').AsFloat / 10);
    LbAFLOW1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFLOW3').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP5', 'TEMP6', ADate);
    LbTemp1A1.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A1.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '05' then
  begin
    LbTemp11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP7').AsFloat);
    LbTemp21.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP8').AsFloat);
    LbFlow11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('FLOW4').AsFloat / 10);
    LbAFLOW1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFLOW4').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP7', 'TEMP8', ADate);
    LbTemp1A1.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A1.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '06' then
  begin
    LbTemp11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP9').AsFloat);
    LbTemp21.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('TEMP10').AsFloat);
    LbFlow11.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('FLOW5').AsFloat / 10);
    LbAFLOW1.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('AFLOW5').AsFloat / 1000);

    GetTempAvr(At1, At2, 'TEMP9', 'TEMP10', ADate);
    LbTemp1A1.Caption := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A1.Caption := FormatFloat('#,##0.0',At2);
  end
  else if EquipNo = '07' then
  begin
    LbTemp1.Visible := False;
    LbTemp2.Visible := False;
    LbFLOW1.Visible := False;
    LbAFLOW.Visible := False;
    LbTemp1A.Visible:= False;
    LbTemp2A.Visible:= False;

    LbEc1.Visible    := True;
    LbEcA1.Visible   := True;
    LbTemp21.Visible := True;
    LbTemp2A1.Visible:= True;

    LbEc1.Caption    := FormatFloat('#,##0.0',MTbl.FieldByName('EC').AsFloat);
    LbTemp21.Caption := FormatFloat('#,##0.0',MTbl.FieldByName('PH').AsFloat);

    GetEcPhAvr(At1, At2);
    LbEcA1.Caption    := FormatFloat('#,##0.0',At1);   // 일일 평균
    LbTemp2A1.Caption := FormatFloat('#,##0.0',At2);
  end;

end;


procedure EnsureInChart(Chart: TCustomChart; S: TChartSeries);
begin
  if (S = nil) then
    raise Exception.Create('Series is nil');

  if S.ParentChart <> Chart then
    Chart.AddSeries(S);
end;

// 모든 시리즈 숨기기(Active는 건드리지 않음)
procedure HideAllSeries(Chart: TCustomChart);
var
  i: Integer;
begin
  for i := 0 to Chart.SeriesCount - 1 do
    Chart.Series[i].Visible := False;
end;

procedure TTData3F.Rb1MClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncMonth(Now, -1);
  DtpE.Date := Now;
end;

procedure TTData3F.Rb1WClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := Now - 7;
  DtpE.Date := Now;
end;

procedure TTData3F.Rb1YClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncYear(Now, -1);
  DtpE.Date := Now;
end;

procedure TTData3F.Rb3MClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncMonth(Now, -3);
  DtpE.Date := Now;
end;

procedure TTData3F.Rb6MClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := IncMonth(Now, -6);
  DtpE.Date := Now;
end;

procedure TTData3F.RbAllClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  DtpS.Date := EncodeDate(2025,1,1);
  DtpE.Date := Now;
end;

procedure TTData3F.RbSelClick(Sender: TObject);
begin
  PnDate.Enabled := True;
  DtpS.SetFocus;
end;

procedure TTData3F.RbAClick(Sender: TObject);
begin
  SetRbA(CurEquipNo);
end;

procedure TTData3F.RbFClick(Sender: TObject);
begin
  SetRbF(CurEquipNo);
end;

procedure TTData3F.RbTClick(Sender: TObject);
begin
  SetRbT(CurEquipNo);
end;

procedure TTData3F.SetRbT(EquipNo: string);
var
  S1, S2: TFastLineSeries;
  T1, T2 : string;
  SeriesInfo : TSeriesInfo;
  i : integer;
begin
  for SeriesInfo in S22.Values do
    SeriesInfo.Series.Visible := False;

  for i := Low(Ds4) to High(Ds4) do
    Ds4[i].Visible := False;

  if F1DayMode then
  begin
    Ds4[0].Visible := True;
    Ds4[1].Visible := True;
    CbLeg1.Checked := True;
    CbLeg2.Checked := True;
    ApplyLegendT;

    SetupChartC;
    Exit;
  end;

  T1 := Eq6[EquipNo].T1;
  T2 := Eq6[EquipNo].T2;

  S1 := S22[T1].Series;
  S2 := S22[T2].Series;

  S1.Visible := True;
  S2.Visible := True;

  ApplyLegendT;

  SetupChart;
end;

procedure TTData3F.SetRbF(EquipNo: string);
var
  S1 : TFastLineSeries;
  F1 : string;
  SeriesInfo : TSeriesInfo;
  i : integer;
begin
  for SeriesInfo in S22.Values do
    SeriesInfo.Series.Visible := False;

  for i := Low(Ds4) to High(Ds4) do
    Ds4[i].Visible := False;

  if F1DayMode then
  begin
    Ds4[2].Visible := True;
    CbLeg3.Checked := True;
    ApplyLegendF;

    SetupChartC;
    Exit;
  end;

  F1 := Eq6[EquipNo].F1;
  S1 := S22[F1].Series;

  S1.Visible := True;

  ApplyLegendF;

  SetupChart;
end;

procedure TTData3F.SetRbA(EquipNo: string);
var
  S1 : TFastLineSeries;
  A1 : string;
  SeriesInfo : TSeriesInfo;
  i : integer;
begin
  for SeriesInfo in S22.Values do
    SeriesInfo.Series.Visible := False;

  for i := Low(Ds4) to High(Ds4) do
    Ds4[i].Visible := False;

  if F1DayMode then
  begin
    Ds4[3].Visible := True;
    CbLeg4.Checked := True;

    ApplyLegendA;

    SetupChartC;
    Exit;
  end;

  A1 := Eq6[EquipNo].A1;
  S1 := S22[A1].Series;

  S1.Visible := True;
  ApplyLegendA;

  SetupChart;
end;

procedure TTData3F.ApplyLegendT;
begin
  // 패널 배치/가시성(공통)
  PnLeg1.Visible := True;  PnLeg1.Top := 67;
  PnLeg2.Visible := True;  PnLeg2.Top := 90;
  PnLeg3.Visible := False;
  PnLeg4.Visible := False;

  // 체크박스 활성화 규칙
  CbLeg1.Enabled := True;
  CbLeg2.Enabled := True;

  // 시리즈 Visible → 체크박스 동기화(항상 마지막에)
  if F1DayMode = False then
    SyncLegendChecksFromSeries;
end;

procedure TTData3F.ApplyLegendF;
begin
  PnLeg1.Visible := False;
  PnLeg2.Visible := False;
  PnLeg3.Visible := True;   PnLeg3.Top := 67;
  PnLeg4.Visible := False;

  // 단일 시리즈 정책: 항상 보이도록 막으려면 Enabled=False 고정
  // CbLeg3.Enabled := False;  // 항상 on 유지
  CbLeg3.Enabled := True;      // 토글 허용하려면 True

  if F1DayMode = False then
    SyncLegendChecksFromSeries;
end;

procedure TTData3F.ApplyLegendA;
begin
  PnLeg1.Visible := False;
  PnLeg2.Visible := False;
  PnLeg3.Visible := False;
  PnLeg4.Visible := True;  PnLeg4.Top := 67;

  // CbLeg4.Enabled := False; // 항상 on
  CbLeg4.Enabled := True;     // 토글 허용 시

  if F1DayMode = False then
    SyncLegendChecksFromSeries;
end;

procedure TTData3F.SyncLegendChecksFromSeries;
  procedure SyncOne(CB: TCheckBox);
  var S: TFastLineSeries;
  begin
    S := TFastLineSeries(Pointer(CB.Tag));
    if Assigned(S) then
      CB.Checked := S.Visible;
  end;
begin
  SyncOne(CbLeg1);
  SyncOne(CbLeg2);
  SyncOne(CbLeg3);
  SyncOne(CbLeg4);
end;


procedure TTData3F.AppendQryToMTblN(Q: TDataSet);
var
  i: Integer;
  F: TField;
begin
  Q.First;
  while not Q.Eof do
  begin
    MTblN.Append;
    for i := 0 to Q.Fields.Count - 1 do
    begin
      F := Q.Fields[i];
      MTblN.FieldByName(F.FieldName).Assign(F);
    end;
    MTblN.Post;
    Q.Next;
  end;

  Q.Close;  // 리소스 반환
end;

procedure TTData3F.AppendIncrementsAllSeries;
var
  r: TDateTime;
  SeriesInfo: TSeriesInfo;
  fld: TField;
  i: Integer;
begin
  if LastRec = 0 then
    Exit;

  QryA.Close;
  QryA.SQL.Text := SQL_SELECT_22 + ' WHERE a.Rec > :LR ' + ' ORDER BY a.Rec';
  QryA.ParamByName('LR').AsDateTime := LastRec;
  QryA.Open;

  if QryA.IsEmpty then
    Exit;

  DBChart1.AutoRepaint := False;

  MTblN.DisableControls;
  if F1DayMode and (DateOf(Cdar1.Date) = DateOf(Now)) then
    MTblC.DisableControls;

  Dbg1.DataSource := nil;

  try

    for SeriesInfo in S22.Values do
    begin
//      SeriesInfo.Series.DataSource := nil;  // ★ 바운드 해제
      SeriesInfo.Series.BeginUpdate;
      SeriesInfo.Series.XValues.DateTime := True; // 시간축이면
    end;

    QryA.First;

    while not QryA.Eof do
    begin
      r := QryA.FieldByName('rec').AsDateTime;
      if not MTblN.Locate('rec', r, []) then
      begin
        MTblN.Append;
        for i := 0 to QryA.Fields.Count - 1 do
          MTblN.FieldByName(QryA.Fields[i].FieldName).Assign(QryA.Fields[i]);
        MTblN.Post;

        // 달력 모드가 현재 선택 날짜가 오늘이면 MTblC도 새 데이터 반영
        if F1DayMode and (DateOf(Cdar1.Date) = DateOf(Now)) then
        begin
          MTblC.Append;
          for i := 0 to QryA.Fields.Count - 1 do
            MTblC.FieldByName(QryA.Fields[i].FieldName).Assign(QryA.Fields[i]);
          MTblC.Post;
        end;
      end;

      for SeriesInfo in S22.Values do
      begin
        fld := QryA.FindField(SeriesInfo.Series.Title);
        if Assigned(fld) and not fld.IsNull then
          SeriesInfo.Series.AddXY(r, fld.AsFloat);
      end;
      LastRec := r;
      QryA.Next;
    end;

    for SeriesInfo in S22.Values do
      SeriesInfo.Series.EndUpdate;

  finally
    Dbg1.DataSource := MDsN;
    MTblN.EnableControls;

    if F1DayMode and (DateOf(Cdar1.Date) = DateOf(Now)) then
    begin
      MTblC.EnableControls;

      if Assigned(Ds4[0]) then Ds4[0].CheckDataSource;
      if Assigned(Ds4[1]) then Ds4[1].CheckDataSource;
      if Assigned(Ds4[2]) then Ds4[2].CheckDataSource;
      if Assigned(Ds4[3]) then Ds4[3].CheckDataSource;
    end;

    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;

  if CardPn.ActiveCardIndex = 1 then
  begin
    SetDbgColumn(MTblN);
    SetDbgColor(CurEquipNo);
  end;

  LbLastTime.Caption := FormatDateTime('hh:nn:ss', LastRec);
  MTblN.First;
  Disp_Data(CurEquipNo);

end;

procedure TTData3F.BtnClsClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TTData3F.sBtn3Click(Sender: TObject);
begin
  BtnClsClick(sBtn3);
end;

procedure TTData3F.BtnCSVClick(Sender: TObject);
begin
  if PnCsvTop.Caption = '' then
    PnCsvTop.Caption := '  ' + MainF.SelMenu.MenuPn.LabelCaption +
      ' (Save to CSV)';

  PnCsv.Visible := True;
end;

procedure TTData3F.BtnOutputClick(Sender: TObject);
var
  RecStart, RecEnd: TDatetime;
  FileName, DateS, DateE: string;
begin
  RecStart := Trunc(DtpS.Date); // 자정
  RecEnd := Trunc(DtpE.Date) + EncodeTime(23, 59, 59, 0);
  DateS := FormatDateTime('yymmdd', Trunc(DtpS.Date));
  DateE := FormatDateTime('yymmdd', Trunc(DtpE.Date));

  with Dm.QryH do
  begin
    Close;
    SQL.Text := SQL_SELECT_22 + 'WHERE a.Rec >= :RecS and a.Rec <= :RecE  ' +
      'ORDER BY a.Rec ';
    ParamByName('RecS').AsDateTime := RecStart;
    ParamByName('RecE').AsDateTime := RecEnd;
    Open;
  end;

  FileName := '온도유량' + FormatDateTime('yymmddHHnnss', Now) + '_(' + DateS + '_'
    + DateE + ')';
  SaveQueryToCSV(Dm.QryH, FileName);
end;

procedure TTData3F.BuildMTblNSchemaFrom(Q: TDataSet);
var
  i: Integer;
begin
  MTblN.Close;
  MTblN.FieldDefs.Clear;
  for i := 0 to Q.FieldDefs.Count - 1 do
    MTblN.FieldDefs.Add(Q.FieldDefs[i].Name, Q.FieldDefs[i].DataType,
      Q.FieldDefs[i].Size);
  MTblN.CreateDataSet;
  MTblN.Open;
end;

procedure TTData3F.BuildMTblCSchemaFrom(Q: TDataSet);
var
  i: Integer;
begin
  if (not MTblC.Active) or (MTblC.FieldDefs.Count = 0) then
  begin
    MTblC.Close;
    MTblC.FieldDefs.Clear;
    for i := 0 to Q.FieldDefs.Count - 1 do
      MTblC.FieldDefs.Add(Q.FieldDefs[i].Name, Q.FieldDefs[i].DataType,
        Q.FieldDefs[i].Size);
    MTblC.CreateDataSet;
    MTblC.Open;
  end;
end;

procedure TTData3F.ImgArrLClick(Sender: TObject);
var
  i, j: Integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j > 0 then
    MainF.PanelClick(MainF.MenuCGrp[i][j - 1]);
end;

procedure TTData3F.ImgArrRClick(Sender: TObject);
var
  i, j: Integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j < (MainF.MenuPArr[i].SubMenuCnt - 1) then
    MainF.PanelClick(MainF.MenuCGrp[i][j + 1]);
end;

procedure TTData3F.ImgCalClick(Sender: TObject);
begin
  ImgRet.Visible := True;
  ImgCal.Visible := False;

  Cdar1.Top := 560;
  Cdar1.Left := PnLegend.Left;
  Cdar1.Visible := True;
end;

procedure TTData3F.ImgP11Click(Sender: TObject);
begin
  ImgP12.BringToFront;
  ImgP21.BringToFront;

  CardPn.ActiveCardIndex := 0;

  DbN1.Visible := False;
  BtnCSV.Visible := False;

  LbLastData.Visible := True;
  LbLastTime.Visible := True;
end;

procedure TTData3F.ImgP21Click(Sender: TObject);
begin
  ImgP11.BringToFront;
  ImgP22.BringToFront;

  CardPn.ActiveCardIndex := 1;

  LbLastData.Visible := False;
  LbLastTime.Visible := False;

  DbN1.Visible := True;
  BtnCSV.Visible := True;

  // LoadData;

  if CardPn.ActiveCardIndex = 1 then
  begin
    SetDbgColumn(MTblN);
    SetDbgColor(CurEquipNo);
  end;
//  SetDbgColor(MainF.SelMenu.MenuPn.EquipNo);
end;

procedure TTData3F.ImgRetClick(Sender: TObject);
begin
  ImgCal.Visible:= True;
  ImgRet.Visible:= False;
  Cdar1.Visible := False;

  // 22개 본문 시리즈 복원
  if F1DayMode then
  begin
    F1DayMode := False;

    if RbT.Checked then SetRbT(CurEquipNo)
    else if RbF.Checked then SetRbF(CurEquipNo)
    else if RbA.Checked then SetRbA(CurEquipNo);
  end;

  SetupChart;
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
procedure TTData3F.ImgZoomInClick(Sender: TObject);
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
procedure TTData3F.ImgZoomOutClick(Sender: TObject);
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

procedure TTData3F.SetDbgColor(EquipNo: string);
var
  i: Integer;
begin
  for i := 0 to Dbg1.Columns.Count - 1 do
    Dbg1.Columns[i].Color := clWindow;

  i := strtoint(MainF.SelMenu.MenuPn.EquipNo);

  if i = 7 then // EC/PH
  begin
    Dbg1.Columns[(i - 2) * 4 + 1].Color := $80B3BA;
    Dbg1.Columns[(i - 2) * 4 + 2].Color := $80B3BA;
  end
  else
  begin
    Dbg1.Columns[(i - 2) * 4 + 1].Color := $EAE6C7;
    Dbg1.Columns[(i - 2) * 4 + 2].Color := $EAE6C7;
    Dbg1.Columns[(i - 2) * 4 + 3].Color := $C7F7FA;
    Dbg1.Columns[(i - 2) * 4 + 4].Color := $C7F7FA;
  end;
end;

procedure TTData3F.SetDbgColumn(DSet: TDataSet);
var
  i: Integer;
begin
  i := 0;
  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg1.Columns[0].Alignment := taCenter;
  DSet.FieldByName('Rec').DisplayLabel := '측정시각';

  DSet.Fields[i + 1].DisplayLabel := Dm.FSensors[i + 3].TAG_NAME;
  DSet.Fields[i + 2].DisplayLabel := Dm.FSensors[i + 4].TAG_NAME;
  DSet.Fields[i + 3].DisplayLabel := Dm.FSensors[i + 5].TAG_NAME;
  DSet.Fields[i + 4].DisplayLabel := '누적유량1';

  DSet.Fields[i + 5].DisplayLabel := Dm.FSensors[i + 6].TAG_NAME;
  DSet.Fields[i + 6].DisplayLabel := Dm.FSensors[i + 7].TAG_NAME;
  DSet.Fields[i + 7].DisplayLabel := Dm.FSensors[i + 8].TAG_NAME;
  DSet.Fields[i + 8].DisplayLabel := '누적유량2';

  DSet.Fields[i + 9].DisplayLabel := Dm.FSensors[i + 9].TAG_NAME;
  DSet.Fields[i + 10].DisplayLabel := Dm.FSensors[i + 10].TAG_NAME;
  DSet.Fields[i + 11].DisplayLabel := Dm.FSensors[i + 11].TAG_NAME;
  DSet.Fields[i + 12].DisplayLabel := '누적유량3';

  DSet.Fields[i + 13].DisplayLabel := Dm.FSensors[i + 12].TAG_NAME;
  DSet.Fields[i + 14].DisplayLabel := Dm.FSensors[i + 13].TAG_NAME;
  DSet.Fields[i + 15].DisplayLabel := Dm.FSensors[i + 14].TAG_NAME;
  DSet.Fields[i + 16].DisplayLabel := '누적유량4';

  DSet.Fields[i + 17].DisplayLabel := Dm.FSensors[i + 15].TAG_NAME;
  DSet.Fields[i + 18].DisplayLabel := Dm.FSensors[i + 16].TAG_NAME;
  DSet.Fields[i + 19].DisplayLabel := Dm.FSensors[i + 17].TAG_NAME;
  DSet.Fields[i + 20].DisplayLabel := '누적유량5';

  for i := 1 to Dbg1.Columns.Count - 3 do
  begin
    if i mod 4 = 0 then
      Dbg1.Columns[i].DisplayFormat := '#,##0'
    else
      Dbg1.Columns[i].DisplayFormat := '#,##0.0';
  end;

  DSet.Fields[21].DisplayLabel := 'EC';
  DSet.Fields[22].DisplayLabel := 'PH';
  Dbg1.FindFieldColumn('Ec').DisplayFormat := '#,##0.0';
  Dbg1.FindFieldColumn('Ph').DisplayFormat := '#,##0.0';
end;

procedure TTData3F.StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
var
  NowTime, TargetTime: TDatetime;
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
    TargetTime := RecodeTime(NowTime, HourOf(NowTime), MinuteOf(NowTime),
      TargetSecond, 0);
  end
  else
  begin
    TargetTime := RecodeTime(IncMinute(NowTime, 1), HourOf(NowTime),
      MinuteOf(NowTime) + 1, TargetSecond, 0);
  end;

  // 대기 스레드 실행
  TTask.Run(
    procedure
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

procedure TTData3F.Timer1Timer(Sender: TObject);
var
  NewTime: string;
begin
  NewTime := FormatDateTime('hh:nn:ss', Now);
  if LbTimeT.Caption <> NewTime then
    LbTimeT.Caption := NewTime;
end;

procedure TTData3F.TimerDispTimer(Sender: TObject);
begin

  AppendIncrementsAllSeries;

end;

procedure TTData3F.Cdar1Click(Sender: TObject);
begin
  LoadCalendarDay(Cdar1.Date);

  F1DayMode := True;
  if RbT.Checked then SetRbT(CurEquipNo)
  else if RbF.Checked then SetRbF(CurEquipNo)
  else if RbA.Checked then SetRbA(CurEquipNo);

end;

procedure TTData3F.LoadCalendarDay(ADate: TDatetime);
var
  d0, d1: TDatetime;
begin
  d0 := StartOfTheDay(ADate);
  d1 := EndOfTheDay(ADate);

  QryC.Close;
  QryC.SQL.Text := SQL_SELECT_22 + ' WHERE a.Rec BETWEEN :D0 AND :D1 ' +
    ' ORDER BY a.Rec'; // ASC 권장
  QryC.ParamByName('D0').AsDateTime := d0;
  QryC.ParamByName('D1').AsDateTime := d1;
  QryC.Open;

  // 달력 테이블 준비 + 다른 날짜면 리셋
  BuildMTblCSchemaFrom(QryC);

  MTblC.DisableControls;
  try
    MTblC.EmptyTable;
    AppendQryToMTblC(QryC);
  finally
    MTblC.EnableControls;
  end;

  // 시리즈 컬럼 매핑 (EquipNo 별)
  BindDay4ForEquip(CurEquipNo);

  // 축/범위 세팅
  // Setup1DayChart(ADate, True); // 00~24 고정
end;

procedure TTData3F.Set_Equip(EquipNo: string);
begin
  if EquipNo = '' then
    Exit;

  F1DayMode := False;           // 1DayMode Exit;
  CDar1.Visible := False;
  ImgRet.Visible := False;
  ImgCal.Visible := True;

  if EquipNo = '07' then
  begin
    ImgTemp1.Visible := False;
    ImgEcph.Visible  := True;
    ImgEcph.SendToBack;

    LbFlow1Ss.Visible:= False;
    LbFlow1.Visible  := False;
    LbAFlow.Visible  := False;

    LbTemp1.Visible := False;
    LbTemp1A.Visible:= False;

    LbEc.Visible  := True;
    LbEcA.Visible := True;

    LbTemp1Ss.Left := 153;
    LbTemp2Ss.Left := 593;
    LbFlow1Ss.Left := 1121;

    LbTemp2.Left := 520;     LbTemp21.Left := 520;
    LbTemp2A.Left:= 695;     LbTemp2A1.Left:= 695;

    LbEc.Left  := 50;        LbEc1.Left  := 50;
    LbEcA.Left := 235;       LbEcA1.Left := 235;

    Set_EcPh(EquipNo);
  end
  else
  begin
    ImgTemp1.Visible := True;
    ImgEcph.Visible := False;
    ImgTemp1.SendToBack;

    LbFlow1Ss.Visible := True;
    LbFlow1.Visible := True;
    LbAFlow.Visible := True;

    LbTemp1.Visible := True;
    LbTemp1A.Visible:= True;
    LbEc.Visible    := False;
    LbEcA.Visible   := False;

    Set_Temp(EquipNo);

    if RbT.Checked then  SetRbT(EquipNo)
    else if RbF.Checked then SetRbF(EquipNo)
    else if RbA.Checked then SetRbA(EquipNo);

  end;

  CurEquipNo := EquipNo;

  if CardPn.ActiveCardIndex = 1 then
    SetDbgColor(EquipNo);

  Disp_Data(EquipNo);
end;

procedure TTData3F.Set_Temp(EquipNo: string);
var
  TempSensors, FlowSensors: TList<TSensorInfo>;
  FTempA, FTempB, FFlow, FAFlow : string;
begin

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

  FieldsForEquip(EquipNo, FTempA, FTempB, FFlow, FAFlow);
  if FTempA = '' then Exit;

  LbLeg1.Caption := LbTemp1Ss.Caption;
  LbLeg2.Caption := LbTemp2Ss.Caption;
  LbLeg3.Caption := LbFlow1Ss.Caption;
  LbLeg4.Caption := StringReplace('누적' + LbFlow1Ss.Caption, '센서', '', [rfReplaceAll]);

  RbT.Visible := True;
  RbF.Visible := True;
  RbA.Visible := True;

  BindLegend(PnLeg1, CbLeg1, LbLeg1, FTempA);
  BindLegend(PnLeg2, CbLeg2, LbLeg2, FTempB);
  BindLegend(PnLeg3, CbLeg3, LbLeg3, FFlow);
  BindLegend(PnLeg4, CbLeg4, LbLeg4, FAFlow);

  if CurEquipNo <> EquipNo then
    SetupChart;
end;

procedure TTData3F.Set_EcPh(EquipNo: string);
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

  LbLeg1.Caption := LbTemp1Ss.Caption;
  LbLeg2.Caption := LbTemp2Ss.Caption;

  // 레전드 패널/바인딩(모드와 무관)
  PnLeg1.Visible := True;  PnLeg1.Top := 67;
  PnLeg2.Visible := True;  PnLeg2.Top := 90;
  PnLeg3.Visible := False;
  PnLeg4.Visible := False;

  // 바인딩은 항상 'Ec','Ph' 키로 (SeriesForField가 모드별 매핑)
  BindLegend(PnLeg1, CbLeg1, LbLeg1, 'EC');
  BindLegend(PnLeg2, CbLeg2, LbLeg2, 'PH');
  CbLeg1.Enabled := True;
  CbLeg2.Enabled := True;

  // 라디오 버튼은 EC/PH 화면에선 숨김
  RbT.Visible := False;
  RbF.Visible := False;
  RbA.Visible := False;

  SetRbT(EquipNo);

   if CurEquipNo <> EquipNo then
    SetupChart;
end;


procedure TTData3F.SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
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
end;

procedure TTData3F.AppendQryToMTblC(Q: TDataSet);
var
  i: Integer;
  F: TField;
  r: TDatetime;
begin
  while not Q.Eof do
  begin
    r := Q.FieldByName('rec').AsDateTime;
    // 중복 방지: 이미 같은 Rec 이 있으면 Skip
    if not MTblC.Locate('rec', r, []) then
    begin
      MTblC.Append;
      for i := 0 to Q.Fields.Count - 1 do
      begin
        F := Q.Fields[i];
        MTblC.FieldByName(F.FieldName).Assign(F);
      end;
      MTblC.Post;
    end;
    Q.Next;
  end;
  MTblC.SortOrder := 'rec'; // 오름차순(시계열 그리기 안전)
end;

procedure TTData3F.BindDay4ForEquip(const EquipNo: string);
var
  i : Integer;
begin
  // 02~06: (Temp1,2) (Temp3,4) ... (Temp9,10), Flow1..5
  for I := Low(Ds4) to High(Ds4) do
    Ds4[i].Visible := False;

  BindDaySeriesToField(DS4[0], MTblC, Eq6[EquipNo].T1);
  BindDaySeriesToField(DS4[1], MTblC, Eq6[EquipNo].T2);

  if EquipNo = '07' then
  begin
    Ds4[0].Visible := True;
    Ds4[1].Visible := True;
  end
  else
  begin
    BindDaySeriesToField(DS4[2], MTblC, Eq6[EquipNo].F1);
    BindDaySeriesToField(DS4[3], MTblC, Eq6[EquipNo].A1);

    if RbT.Checked then
    begin
      Ds4[0].Visible := True;
      Ds4[1].Visible := True;
    end
    else if RbF.Checked then
      Ds4[2].Visible := True
    else if RbA.Checked then
      Ds4[3].Visible := True
  end;
end;

procedure TTData3F.SetS22Visible(AVisible: Boolean);
var
  kv: TPair<string, TSeriesInfo>;
begin
  for kv in S22 do
    kv.Value.Series.Active := AVisible;
end;

procedure TTData3F.RefreshSeriesData(const SeriesName: string);
var
  SeriesInfo: TSeriesInfo;
begin
  if S22.ContainsKey(SeriesName) then
  begin
    SeriesInfo := S22[SeriesName];
    if SeriesInfo.Visible and SeriesInfo.Series.Active then
    begin
      SeriesInfo.Series.Clear;
      MTblN.First;
      while not MTblN.Eof do
      begin
        if (MTblN.FieldByName('rec').AsDateTime >= FXMin) and
           (not MTblN.FieldByName(SeriesName).IsNull) then
        begin
          SeriesInfo.Series.AddXY(MTblN.FieldByName('rec').AsDateTime,
                                  MTblN.FieldByName(SeriesName).AsFloat);
        end;
        MTblN.Next;
      end;
    end;
    S22[SeriesName] := SeriesInfo;
  end;
end;


procedure TTData3F.SetupChart;
const
  DAYS_WINDOW = 5;              // 최근 5일 창
//  X_PAD_RATIO = 0.15;           // 오른쪽 15% 여유
//  Y_PAD_RATIO = 0.10;           // 위/아래 10% 여유
var
  i: Integer;
  S: TChartSeries;
  YMin, YMax, YRange: Double;
  AnyVisibleWithData: Boolean;
  EndX, StartX: TDateTime;
  sw: TStopwatch;
  function GetLatestRecFast: TDateTime;
  begin
    if LastRec > 0 then
      Exit(LastRec);
    if (MTblN.Active) and (not MTblN.IsEmpty) then
      Exit(MTblN.FieldByName('Rec').AsDateTime);
    Result := Now;
  end;
begin
  sw := TStopwatch.StartNew;
  if not Cdar1.Visible then
    ImgRet.Visible := False;

  EndX := GetLatestRecFast;
  StartX := EndX - DAYS_WINDOW;

  DBChart1.Axes.Bottom.Automatic := False;
  DBChart1.Axes.Bottom.SetMinMax(StartX, EndX + (EndX - StartX) * X_PAD_RATIO);
  DBChart1.Axes.Bottom.LabelStyle := talValue;
  DBChart1.Axes.Bottom.DateTimeFormat := 'mm-dd hh:nn';
  DBChart1.Axes.Bottom.Increment := 1 / (24 * 2);
  DBChart1.Axes.Bottom.ExactDateTime := True;
  DBChart1.Axes.Bottom.LabelsSeparation := 10;
  DBChart1.AllowZoom := True;
  DBChart1.AllowPanning := pmHorizontal;
  DBChart1.Zoom.Allow := True;
  DBChart1.Zoom.MouseWheel := pmwNormal;

  FXMin := StartX;
  FXMax := EndX;

  AnyVisibleWithData := False;

  YMin := MaxDouble;
  YMax := -MaxDouble;

  DBChart1.AutoRepaint := False;

  try
    for i := 0 to DBChart1.SeriesCount - 1 do
    begin
      S := DBChart1.Series[i];

      if not S.Visible or not S.Active then
        Continue;

      if S.Count = 0 then
        Continue;

      AnyVisibleWithData := True;

      if IsValidFloat(S.YValues.MinValue) and (S.YValues.MinValue < YMin) then
        YMin := S.YValues.MinValue;

      if IsValidFloat(S.YValues.MaxValue) and (S.YValues.MaxValue > YMax) then
        YMax := S.YValues.MaxValue;

    end;

    DBChart1.Axes.Left.Automatic := False;

    if not AnyVisibleWithData then
    begin
      DBChart1.Axes.Left.SetMinMax(0, 1);
      FYMin := 0; FYMax := 1; FYRange := 1;
    end
    else
    begin
      YRange := YMax - YMin;
      if (not IsValidFloat(YMin)) or (not IsValidFloat(YMax)) or SameValue(YRange, 0.0) then
        DBChart1.Axes.Left.SetMinMax(YMin - 1, YMax + 1)
      else
        DBChart1.Axes.Left.SetMinMax(YMin - YRange * Y_PAD_RATIO, YMax + YRange * Y_PAD_RATIO);
      FYMin := YMin;
      FYMax := YMax;
      FYRange := YRange;
    end;

  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;

end;

procedure TTData3F.SetupChartC;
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


procedure TTData3F.UpdateSeriesVisibility;
var
  SeriesInfo: TSeriesInfo;
  SeriesName1, SeriesName2, SeriesName3, SeriesName4: string;
  FTempA, FTempB, FFlow, FAFlow : string;
begin
  SeriesName1 := ''; SeriesName2 := ''; SeriesName3 := ''; SeriesName4 := '';
  for SeriesInfo in S22.Values do
  begin
    SeriesInfo.Series.Visible := False;
    SeriesInfo.Series.Active := False;
    S22[SeriesInfo.Series.Title] := SeriesInfo;
  end;
  // FieldsForEquip 호출로 클래스 필드 갱신
  FieldsForEquip(CurEquipNo, FTempA, FTempB, FFlow, FAFlow);
  if CurEquipNo = '07' then
  begin
    if RbT.Checked then
    begin
      SeriesName1 := 'ec';
      SeriesName2 := 'ph';
    end;
  end
  else
  begin
    SeriesName1 := FTempA;
    SeriesName2 := FTempB;
    SeriesName3 := FFlow;
    SeriesName4 := FAFlow;
    if RbF.Checked then
    begin
      SeriesName1 := ''; SeriesName2 := ''; SeriesName4 := '';
      SeriesName3 := FFlow;
    end
    else if RbA.Checked then
    begin
      SeriesName1 := ''; SeriesName2 := ''; SeriesName3 := '';
      SeriesName4 := FAFlow;
    end
    else // RbT.Checked or default
    begin
      SeriesName3 := ''; SeriesName4 := '';
      SeriesName1 := FTempA;
      SeriesName2 := FTempB;
    end;
  end;
  DBChart1.AutoRepaint := False;
  try
    if SeriesName1 <> '' then
    begin
      if S22.ContainsKey(SeriesName1) then
      begin
        SeriesInfo := S22[SeriesName1];
        SeriesInfo.Series.Visible := CbLeg1.Checked;
        SeriesInfo.Series.Active := CbLeg1.Checked;
        if SeriesInfo.Series.Visible then
          RefreshSeriesData(SeriesName1);
        S22[SeriesName1] := SeriesInfo;
        LbLeg1.Caption := StringReplace(SeriesInfo.Series.Title, '센서', '', [rfReplaceAll]);
      end;
    end
    else
    begin
      LbLeg1.Caption := '';
      CbLeg1.Checked := False;
    end;
    if SeriesName2 <> '' then
    begin
      if S22.ContainsKey(SeriesName2) then
      begin
        SeriesInfo := S22[SeriesName2];
        SeriesInfo.Series.Visible := CbLeg2.Checked;
        SeriesInfo.Series.Active := CbLeg2.Checked;
        if SeriesInfo.Series.Visible then
          RefreshSeriesData(SeriesName2);
        S22[SeriesName2] := SeriesInfo;
        LbLeg2.Caption := StringReplace(SeriesInfo.Series.Title, '센서', '', [rfReplaceAll]);
      end;
    end
    else
    begin
      LbLeg2.Caption := '';
      CbLeg2.Checked := False;
    end;
    if SeriesName3 <> '' then
    begin
      if S22.ContainsKey(SeriesName3) then
      begin
        SeriesInfo := S22[SeriesName3];
        SeriesInfo.Series.Visible := CbLeg3.Checked;
        SeriesInfo.Series.Active := CbLeg3.Checked;
        if SeriesInfo.Series.Visible then
          RefreshSeriesData(SeriesName3);
        S22[SeriesName3] := SeriesInfo;
        LbLeg3.Caption := StringReplace(SeriesInfo.Series.Title, '센서', '', [rfReplaceAll]);
      end;
    end
    else
    begin
      LbLeg3.Caption := '';
      CbLeg3.Checked := False;
    end;
    if SeriesName4 <> '' then
    begin
      if S22.ContainsKey(SeriesName4) then
      begin
        SeriesInfo := S22[SeriesName4];
        SeriesInfo.Series.Visible := CbLeg4.Checked;
        SeriesInfo.Series.Active := CbLeg4.Checked;
        if SeriesInfo.Series.Visible then
          RefreshSeriesData(SeriesName4);
        S22[SeriesName4] := SeriesInfo;
        LbLeg4.Caption := StringReplace(SeriesInfo.Series.Title, '센서', '', [rfReplaceAll]);
      end;
    end
    else
    begin
      LbLeg4.Caption := '';
      CbLeg4.Checked := False;
    end;
  finally
    DBChart1.AutoRepaint := True;
    DBChart1.Repaint;
  end;
end;

procedure TTData3F.CalculateTempAverage(out a1, a2: Single; TempA1, TempA2: string; StartDate, EndDate: TDateTime);
begin
  try
    with QryC do
    begin
      Close;
      SQL.Text := 'SELECT AVG(' + TempA1 + '), AVG(' + TempA2 + ') ' +
                  'FROM t0188001 ' +
                  'WHERE Rec >= :StartDate AND Rec < :EndDate';
      ParamByName('StartDate').AsDateTime := StartDate;
      ParamByName('EndDate').AsDateTime := EndDate;
      Open;
    end;
    a1 := QryC.Fields[0].AsFloat;
    a2 := QryC.Fields[1].AsFloat;
  except
    on E: Exception do
    begin
      a1 := 0;
      a2 := 0;
//      Dm.FileLogger.LogEvent('CalculateTempAverage 오류: ' + E.Message, etError);
    end;
  end;
end;

procedure TTData3F.GetTempAvr(out a1, a2: Single; TempA1, TempA2: string);
begin
  CalculateTempAverage(a1, a2, TempA1, TempA2, Trunc(Now), Trunc(Now) + 1);
end;

procedure TTData3F.GetTempAvr(out a1, a2: Single; TempA1, TempA2: string; ADate: TDateTime);
begin
  if ADate = 0 then
  begin
    a1 := 0;
    a2 := 0;
//    Dm.FileLogger.LogEvent('GetTempAvr: 유효하지 않은 날짜', etError);
    Exit;
  end;
  CalculateTempAverage(a1, a2, TempA1, TempA2, Trunc(ADate), Trunc(ADate) + 1);
end;

procedure TTData3F.GetEcPhAvr(out a1, a2 : single);
begin
  With QryC do
  begin
    Close;
    Sql.Text := 'SELECT AVG(Ec), AVG(Ph) ' +
                'FROM t0188002 ' +
                'WHERE Rec >= CURDATE() AND Rec < CURDATE() + INTERVAL 1 DAY';
    Open;
  end;
  a1 := QryC.Fields[0].AsFloat;
  a2 := QryC.Fields[1].AsFloat;
end;


procedure TTData3F.BindLegend(
  const Pn: TPanel; const Cb: TCheckBox; const Lb: TLabel; const Field: string);
var
  S: TChartSeries;
  Seq : Integer;
begin
  S := S22[Field].Series;
  Cb.Tag    := NativeInt(Pointer(S));
  Cb.OnClick := CbLeg1Click;

  Seq := GetSensorSeq(Field);
  S.Color := SeriesColor[Seq];

  if Assigned(S) then
  begin
    Lb.ParentFont := False;
    Lb.Font.Color := SeriesColor[Seq];
  end;

  Lb.Cursor := crHandPoint;
  Lb.OnClick := LegendAnyClick;
  // Pn.Visible, Cb.Checked는 만지지 않음!
end;

procedure TTData3F.LegendAnyClick(Sender: TObject);
var
  CB: TCheckBox;
begin
  // Label 클릭이면 라벨에 연결된 체크박스 사용

  if Sender is TLabel then
    CB := FindCheckBoxInPanel(TPanel(TLabel(Sender).Parent))
  else if Sender is TPanel then
    CB := FindCheckBoxInPanel(TPanel(Sender))
  else
    Exit;

  if not Assigned(CB) then Exit;

  CB.Checked := not CB.Checked;
  // 기존 체크박스 핸들러 재사용 (시리즈 Visible 반영)
  CbLeg1Click(CB);
end;

function TTData3F.FindCheckBoxInPanel(APanel: TPanel): TCheckBox;
var
  i: Integer;
begin
  Result := nil;
  if APanel = nil then Exit;
  for i := 0 to APanel.ControlCount - 1 do
    if APanel.Controls[i] is TCheckBox then
      Exit(TCheckBox(APanel.Controls[i]));
end;

procedure TTData3F.CbLeg1Click(Sender: TObject);
var
  CB: TCheckBox;
  S : TFastLineSeries;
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

   if F1DayMode then
  begin
    if CB = CbLeg1 then
       Ds4[0].Visible := CbLeg1.Checked;

    if CB = CbLeg2 then
       Ds4[1].Visible := CbLeg2.Checked;

    if CB = CbLeg3 then
       Ds4[2].Visible := CbLeg3.Checked;

    if CB = CbLeg4 then
       Ds4[3].Visible := CbLeg4.Checked;
  end
  else
  begin
    // 실제 시리즈 반영
    S := TFastLineSeries(Pointer(CB.Tag));
    if not Assigned(S) then Exit;

    DBChart1.AutoRepaint := False;
    try
      S.Visible := CB.Checked;
    finally
      DBChart1.AutoRepaint := True;
    end;
    DBChart1.Repaint;

  end;

end;

procedure TTData3F.FieldsForEquip(const EquipNo: string; out TempA, TempB, Flow, AFlow: string);
var
  E, TempStart, FlowIdx: Integer;
begin
  E := StrToIntDef(EquipNo, 0);
  if (E < 2) or (E > 6) then
  begin
    TempA := ''; TempB := ''; Flow := ''; AFlow := '';
    Exit;
  end;
  TempStart := (E - 2) * 2 + 1;
  TempA := 'TEMP' + IntToStr(TempStart);
  TempB := 'TEMP' + IntToStr(TempStart + 1);
  FlowIdx := E - 1;
  Flow := 'FLOW' + IntToStr(FlowIdx);
  AFlow := 'AFLOW' + IntToStr(FlowIdx);
end;

function TTData3F.FindSeriesCI(const AKey: string): TChartSeries;
var
  kv: TPair<string, TSeriesInfo>;
begin
  Result := nil;
  for kv in S22 do
    if SameText(kv.Key, AKey) then
      Exit(kv.Value.Series);
end;


end.
