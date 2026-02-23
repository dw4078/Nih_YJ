unit TempData02;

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

const
  SQL_SELECT_22 =
    'SELECT a.rec,' +
    '  a.temp1, a.temp2, b.flow1, b.aflow1,' +
    '  a.temp3, a.temp4, b.flow2, b.aflow2,' +
    '  a.temp5, a.temp6, b.flow3, b.aflow3,' +
    '  a.temp7, a.temp8, b.flow4, b.aflow4,' +
    '  a.temp9, a.temp10, b.flow5, b.aflow5,' +
    '  b.ec, b.ph ' +
    'FROM t0188001 a LEFT JOIN t0188002 b ON a.rec = b.rec ';

type
  TTData2F = class(TForm)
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
    procedure FormCreate(Sender: TObject);
//    procedure TimerDispTimer(Sender: TObject);
//    procedure ImgCalClick(Sender: TObject);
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
    procedure RbTClick(Sender: TObject);
  private
    { Private declarations }

    QryN: TUniQuery;
    QryA: TUniQuery;
    QryC: TUniQuery;
    DsC : TUniDataSource;

    MTblN : TMemTableEh;
    MDsN  : TUniDataSource;
    MTblC : TMemTableEh;
    MDsC  : TUniDataSource;
    LastRec : TDatetime;

    FYMin, FYMax, FYRange: Double; // Y축 범위 저장
    FXMin, FXMax: Double; // 전체 X축 범위 저장

    S22: TDictionary<string, TLineSeries>; // 22개 DB 바인딩 시리즈
    Day1_T1, Day1_T2, Day1_F1, Day1_AF1: TLineSeries;

    FCurDay: TDateTime;
    FTimerBusy: Boolean;
    FUseCalendarMode: Boolean;
    FActiveFields: TArray<string>; // 현재 화면에 표시할 필드 목록(예: ['Temp1','Temp2'])

    procedure SetLabalBlank;
    procedure StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
    procedure SetDbgColumn(DSet : TDataSet);

    procedure CreateS22_DB;
    procedure CreateDay4_DB;
//    procedure FillSeriesDay6ForDate(const ADate: TDateTime);
    procedure InitialLoad_Normal;
    procedure BuildMTblNSchemaFrom(Q: TDataSet);
    procedure BuildMTblCSchemaFrom(Q: TDataSet);
    procedure LoadCalendarDay(ADate: TDateTime);
    procedure AppendNew_Normal;
    procedure SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
    procedure AppendQryToMTblC(Q: TDataSet);
    procedure BindDay4ForEquip(const EquipNo: string);
    procedure ApplyDayRadioFilter;         // 라디오 버튼 상태에 맞춰 Day1_* 가시성 제어 + S22 숨김
    procedure SetS22Visible(AVisible: Boolean);
    procedure RadioFilterChanged(Sender: TObject);

  public
    { Public declarations }
    CurEquipNo : string;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
//    procedure SetupChart;
//    procedure LoadData;
//    procedure Disp_TempData(EquipNo: string);
    procedure Set_Equip(EquipNo: string);
    procedure SetDbgColor(EquipNo: string);
    procedure Setup1DayChart(const ADate: TDateTime; const Fixed24: Boolean = True);

  end;

var
  TData2F: TTData2F;

implementation

{$R *.dfm}
uses
  DtMdl, YjMain;

{ Common Function/Procedure }

function IsValidFloat(Value: Double): Boolean;
begin
  Result := not (IsNan(Value) or IsInfinite(Value) or (Abs(Value) > 1E100));
end;


{ TTData2F }

constructor TTData2F.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  QryN := TUniQuery.Create(Self);  // 역시 Owner는 Self
  QryN.Connection := Dm.Conn1;

  QryA := TUniQuery.Create(Self);
  QryA.Connection := Dm.Conn1;

  QryC := TUniQuery.Create(Self);
  QryC.Connection := Dm.Conn1;
  DsC := TUniDataSource.Create(Self);
  DsC.DataSet := QryC;

  // 메모 테이블 + 그리드 바인딩
  MTblN := TMemTableEh.Create(Self);
  MDsN  := TUniDataSource.Create(Self);
  MDsN.DataSet := MTblN;
  Dbg1.DataSource := MDsN;
  DbN1.DataSource := MDsN;

  MTblC := TMemTableEh.Create(Self);
  MDsC  := TUniDataSource.Create(Self);
  MDsC.DataSet := MTblC;


  // 시리즈 컨테이너
  if Assigned(S22) then S22.Free;
  S22 := TDictionary<string, TLineSeries>.Create;

  // UI 초기 정렬 등 기존 코드
  ImgTemp1.Align := alClient;
  ImgEcPh.Align := alClient;

  PnCSV.Left:= 935;
  PnCSV.Top := 0;

end;

destructor TTData2F.Destroy;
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

  inherited Destroy;
end;


procedure TTData2F.FormCreate(Sender: TObject);
begin
  DBChart1.Title.Text.Clear;
  DBChart1.View3D := False;
  DBChart1.Legend.Visible := False;

  SetLabalBlank;

  DtpS.Date := Now - 7;
  DtpE.Date := Now;
  Cdar1.Date := Now;

  DBChart1.RemoveAllSeries;
  CreateS22_DB;        // 22개(DB 바인딩)
  CreateDay4_DB;       // 1일 4개
  FCurDay := 0;

  FUseCalendarMode := False;
  lastRec := 0;
  CurEquipNo := '02';


  InitialLoad_Normal;  // 최근 3개월 1일부터 ~ Now 까지
//  LoadCalendarDay(Cdar1.Date); // 하루 시리즈도 채워둠

//  StartTimerAtSecond(20, TimerDisp);
end;

procedure TTData2F.SetLabalBlank;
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

procedure TTData2F.CreateS22_DB;
  function AddOne(const TitleName: string): TLineSeries;
  var S: TLineSeries;
  begin
    S := TLineSeries.Create(DBChart1);
    S.ParentChart := DBChart1;
    S.Title := TitleName;
    S.DataSource := MTblN;        // ★ MTblN 바인딩
    S.XValues.ValueSource := 'rec';
    S.XValues.DateTime := True;
    S.YValues.ValueSource := TitleName;
    S.TreatNulls := tnSkip;
    S.Marks.Visible := False;
    S.Pen.Width := 2;
    DBChart1.AddSeries(S);
    Result := S;
  end;

  procedure AddAll(const Names: array of string);
  var i: Integer; S: TLineSeries;
  begin
    for i := Low(Names) to High(Names) do
    begin
      S := AddOne(Names[i]);
      S22.Add(Names[i], S);
    end;
  end;
begin
  S22.Clear;
  AddAll([
    'temp1','temp2','flow1','aflow1',
    'temp3','temp4','flow2','aflow2',
    'temp5','temp6','flow3','aflow3',
    'temp7','temp8','flow4','aflow4',
    'temp9','temp10','flow5','aflow5',
    'ec','ph'
  ]);
end;

procedure TTData2F.CreateDay4_DB;
  function NewDaySeries(const TitleName: string; AColor: TColor): TLineSeries;
  var S: TLineSeries;
  begin
    S := TLineSeries.Create(DBChart1);
    S.ParentChart := DBChart1;
    S.Title := TitleName + ' (Day)';
    S.DataSource := MTblC;            // 달력 모드 테이블 바인딩
    S.XValues.ValueSource := 'rec';
    S.XValues.DateTime := True;
    S.TreatNulls := tnSkip;
    S.Marks.Visible := False;
    S.Pen.Width := 2;

    // ★ 색 지정(라인/시리즈/포인터 모두 통일)
    S.SeriesColor := AColor;
    S.Pen.Color   := AColor;
    S.Pointer.Brush.Color := AColor;
    S.Pointer.Pen.Color   := AColor;

    DBChart1.AddSeries(S);
    Result := S;
  end;
begin
  Day1_T1  := NewDaySeries('T1',  clRed);
  Day1_T2  := NewDaySeries('T2',  clGreen);
  Day1_F1  := NewDaySeries('F1',  clBlue);
  Day1_AF1 := NewDaySeries('AF1', TColor(47575));
end;


{
procedure TTData2F.FillSeriesDay6ForDate(const ADate: TDateTime);
var
  recDT: TDateTime;
  function FOrNull(const N: string): Variant;
  var F: TField;
  begin
    F := MTblN.FindField(N);
    if (F = nil) or F.IsNull then Result := Null else Result := F.Value;
  end;
begin
  if MTblN.IsEmpty then Exit;

  ClearSeriesDay6;

  MTblN.DisableControls;
  try
    MTblN.First;
    while not MTblN.Eof do
    begin
      recDT := MTblN.FieldByName('Rec').AsDateTime;
      if DateOf(recDT) = DateOf(ADate) then
      begin
        // AddXY(시간, 값)
        if not VarIsNull(FOrNull('TEMP1'))  then Day1_T1.AddXY(recDT,  MTblN.FieldByName('TEMP1').AsFloat);
        if not VarIsNull(FOrNull('TEMP2'))  then Day1_T2.AddXY(recDT,  MTblN.FieldByName('TEMP2').AsFloat);
        if not VarIsNull(FOrNull('FLOW1'))  then Day1_F1.AddXY(recDT,  MTblN.FieldByName('FLOW1').AsFloat);
        if not VarIsNull(FOrNull('AFLOW1')) then Day1_AF1.AddXY(recDT, MTblN.FieldByName('AFLOW1').AsFloat);
        if not VarIsNull(FOrNull('EC'))     then Day1_EC.AddXY(recDT,  MTblN.FieldByName('EC').AsFloat);
        if not VarIsNull(FOrNull('PH'))     then Day1_PH.AddXY(recDT,  MTblN.FieldByName('PH').AsFloat);
      end;
      MTblN.Next;
    end;
  finally
    MTblN.EnableControls;
  end;

  // 축 자동범위 맞추기
  DBChart1.BottomAxis.Automatic := True;
  DBChart1.LeftAxis.Automatic := True;
end;
}
procedure TTData2F.BtnClsClick(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TTData2F.sBtn3Click(Sender: TObject);
begin
  BtnClsClick(sBtn3);
end;



procedure TTData2F.BtnCSVClick(Sender: TObject);
begin
  if PnCsvTop.Caption = '' then
    PnCsvTop.Caption := '  ' + MainF.SelMenu.MenuPn.LabelCaption + ' (Save to CSV)';

  if FUseCalendarMode = true then
  begin
    DtpS.Date := Cdar1.Date;
    DtpE.Date := Cdar1.Date;
    RbSel.Checked := True;

    RbAll.Enabled:= False;
    Rb3M.Enabled := False;
    Rb1W.Enabled := False;
    Rb6M.Enabled := False;
    Rb1M.Enabled := False;
    Rb1Y.Enabled := False;
    RbSel.Enabled:= False;

    DtpS.Enabled := False;
    DtpE.Enabled := False;
  end
  else
  begin
    RbAll.Enabled:= True;
    Rb3M.Enabled := True;
    Rb1W.Enabled := True;
    Rb6M.Enabled := True;
    Rb1M.Enabled := True;
    Rb1Y.Enabled := True;
    RbSel.Enabled:= True;

    DtpS.Enabled := True;
    DtpE.Enabled := True;
  end;

  PnCsv.Visible := True;
end;

procedure TTData2F.BtnOutputClick(Sender: TObject);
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
    Sql.Text := SQL_SELECT_22 +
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

procedure TTData2F.BuildMTblNSchemaFrom(Q: TDataSet);
var
  i: Integer;
begin
  MTblN.Close;
  MTblN.FieldDefs.Clear;
  for i := 0 to Q.FieldDefs.Count - 1 do
    MTblN.FieldDefs.Add(Q.FieldDefs[i].Name, Q.FieldDefs[i].DataType, Q.FieldDefs[i].Size);
  MTblN.CreateDataSet;
  MTblN.Open;
end;

procedure TTData2F.BuildMTblCSchemaFrom(Q: TDataSet);
var
  i: Integer;
begin
  if (not MTblC.Active) or (MTblC.FieldDefs.Count = 0) then
  begin
    MTblC.Close;
    MTblC.FieldDefs.Clear;
    for i := 0 to Q.FieldDefs.Count - 1 do
      MTblC.FieldDefs.Add(Q.FieldDefs[i].Name, Q.FieldDefs[i].DataType, Q.FieldDefs[i].Size);
    MTblC.CreateDataSet;
    MTblC.Open;
  end;
end;

procedure TTData2F.ImgArrLClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j > 0 then MainF.PanelClick(MainF.MenuCGrp[i][j - 1]);
end;

procedure TTData2F.ImgArrRClick(Sender: TObject);
var
  i , j : integer;
begin
  i := MainF.SelMenu.Par;
  j := MainF.SelMenu.Chd;

  if j < (MainF.MenuPArr[i].SubMenuCnt - 1) then MainF.PanelClick(MainF.MenuCGrp[i][j + 1]);
end;

procedure TTData2F.ImgCalClick(Sender: TObject);
begin
  ImgRet.Visible := True;
  ImgCal.Visible := False;

  CDar1.Top := 560;
  CDar1.Left:= PnLegend.Left;
  CDar1.Visible := True;
end;

procedure TTData2F.ImgP11Click(Sender: TObject);
begin
  ImgP12.BringToFront;
  ImgP21.BringToFront;

  TCardPn.ActiveCardIndex := 0;

  DbN1.Visible  := False;
  BtnCSV.Visible:= False;

  LbLastData.Visible := true;
  LbLastTime.Visible := true;
end;

procedure TTData2F.ImgP21Click(Sender: TObject);
begin
  ImgP11.BringToFront;
  ImgP22.BringToFront;

  TCardPn.ActiveCardIndex := 1;

  LbLastData.Visible := False;
  LbLastTime.Visible := False;

  DbN1.Visible  := True;
  BtnCSV.Visible:= True;

//  LoadData;

  SetDbgColor(MainF.SelMenu.MenuPn.EquipNo);
end;

procedure TTData2F.ImgRetClick(Sender: TObject);
begin
  ImgCal.Visible := True;
  CDar1.Visible := False;

  FUseCalendarMode := False;

  // 22개 본문 시리즈 복원
  SetS22Visible(True);

  // Day1_*는 꺼두기(원하시면 유지해도 무방)
  Day1_T1.Active := False;
  Day1_T2.Active := False;
  Day1_F1.Active := False;
  Day1_AF1.Active := False;

  Dbg1.DataSource := MDsN;
  DbN1.DataSource := MDsN;
  SetDbgColumn(MTblN);
  MTblN.First;

//  ExitCalendarMode;
//  SetupChart;


end;

procedure TTData2F.SetDbgColor(EquipNo: string);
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

procedure TTData2F.SetDbgColumn(DSet : TDataSet);
var
  i : integer;
begin
  i := 0;
  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg1.Columns[0].Alignment := taCenter;
  DSet.FieldByName('Rec').DisplayLabel := '측정시간';

  DSet.Fields[i + 1].DisplayLabel := Dm.FSensors[i + 3].TAG_NAME;
  DSet.Fields[i + 2].DisplayLabel := Dm.FSensors[i + 4].TAG_NAME;
  DSet.Fields[i + 3].DisplayLabel := Dm.FSensors[i + 5].TAG_NAME;
  DSet.Fields[i + 4].DisplayLabel := '누적유량1';

  DSet.Fields[i + 5].DisplayLabel := Dm.FSensors[i + 6].TAG_NAME;
  DSet.Fields[i + 6].DisplayLabel := Dm.FSensors[i + 7].TAG_NAME;
  DSet.Fields[i + 7].DisplayLabel := Dm.FSensors[i + 8].TAG_NAME;
  DSet.Fields[i + 8].DisplayLabel :=  '누적유량2';

  DSet.Fields[i + 9].DisplayLabel := Dm.FSensors[i + 9].TAG_NAME;
  DSet.Fields[i + 10].DisplayLabel:= Dm.FSensors[i + 10].TAG_NAME;
  DSet.Fields[i + 11].DisplayLabel:= Dm.FSensors[i + 11].TAG_NAME;
  DSet.Fields[i + 12].DisplayLabel:=  '누적유량3';

  DSet.Fields[i + 13].DisplayLabel:= Dm.FSensors[i + 12].TAG_NAME;
  DSet.Fields[i + 14].DisplayLabel:= Dm.FSensors[i + 13].TAG_NAME;
  DSet.Fields[i + 15].DisplayLabel:= Dm.FSensors[i + 14].TAG_NAME;
  DSet.Fields[i + 16].DisplayLabel:=  '누적유량4';

  DSet.Fields[i + 17].DisplayLabel:= Dm.FSensors[i + 15].TAG_NAME;
  DSet.Fields[i + 18].DisplayLabel:= Dm.FSensors[i + 16].TAG_NAME;
  DSet.Fields[i + 19].DisplayLabel:= Dm.FSensors[i + 17].TAG_NAME;
  DSet.Fields[i + 20].DisplayLabel:=  '누적유량5';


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

procedure TTData2F.InitialLoad_Normal;
var
  d0, d1: TDateTime;
  i: Integer; F: TField;
begin
  d1 := Now;
  d0 := StartOfTheMonth(IncMonth(d1, -3));   // 3개월 전의 1일 00:00:00

  QryN.Close;
  QryN.SQL.Text := SQL_SELECT_22 +
    ' WHERE a.rec BETWEEN :S AND :E ' +
    ' ORDER BY a.rec';  // ★ ASC 권장

  QryN.ParamByName('S').AsDateTime := d0;
  QryN.ParamByName('E').AsDateTime := d1;
  QryN.Open;

  MTblN.DisableControls;
  try
    BuildMTblNSchemaFrom(QryN);

    QryN.First;
    while not QryN.Eof do
    begin
      MTblN.Append;
      for i := 0 to QryN.Fields.Count - 1 do
      begin
        F := QryN.Fields[i];
        MTblN.FieldByName(F.FieldName).Assign(F);
      end;
      MTblN.Post;
      QryN.Next;
    end;

    if not MTblN.IsEmpty then
    begin
      MTblN.Last;
      lastRec := MTblN.FieldByName('rec').AsDateTime;
      LbLastTime.Caption := FormatDateTime('hh:nn:ss', lastRec);
//      LbLastData.Caption := 'Rows: ' + MTblN.RecordCount.ToString;
    end
    else
    begin
      lastRec := 0;
      LbLastTime.Caption := '';
//      LbLastData.Caption := 'Rows: 0';
    end;
  finally
    MTblN.EnableControls;
  end;

  MDsN.DataSet := MTblN;
  Dbg1.DataSource := MDsN;
  DbN1.DataSource := MDsN;

  SetDbgColumn(MTblN);
  MTblN.SortOrder := 'Rec DESC'; // ASC
  MTblN.First;

end;


procedure TTData2F.StartTimerAtSecond(TargetSecond: Integer; Timer: TTimer);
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

procedure TTData2F.Timer1Timer(Sender: TObject);
begin
  LbTimeT.Caption := FormatDateTime('hh:nn:ss', Now);
end;

procedure TTData2F.AppendNew_Normal;
var
  i, added: Integer;
  F: TField;
  curRec: TDateTime;
begin
  if lastRec = 0 then
  begin
    InitialLoad_Normal;
    Exit;
  end;

  QryN.Close;
  QryN.SQL.Text := SQL_SELECT_22 +
    ' WHERE a.rec > :LAST ' +
    ' ORDER BY a.rec'; // ASC

  QryN.ParamByName('LAST').AsDateTime := lastRec;
  QryN.Open;

  added := 0;
  MTblN.DisableControls;
  try
    while not QryN.Eof do
    begin
      MTblN.Append;
      for i := 0 to QryN.Fields.Count - 1 do
      begin
        F := QryN.Fields[i];
        MTblN.FieldByName(F.FieldName).Assign(F);
      end;
      MTblN.Post;

      curRec := QryN.FieldByName('rec').AsDateTime;
      if curRec > lastRec then lastRec := curRec; // 갱신
      Inc(added);
      QryN.Next;
    end;

    if added > 0 then
    begin
      LbLastTime.Caption := FormatDateTime('hh:nn:ss', lastRec);
//      LbLastData.Caption := 'Rows: ' + MTblN.RecordCount.ToString;

      // 달력 모드가 현재 선택 날짜가 오늘이면 Day6도 새 데이터 반영
      if FUseCalendarMode and (DateOf(Cdar1.Date) = DateOf(Now)) then
        LoadCalendarDay(Cdar1.Date);
    end;
  finally
    MTblN.EnableControls;
  end;

  MTblN.SortOrder := 'Rec DESC'; // ASC
  MTblN.First;

end;

procedure TTData2F.LoadCalendarDay(ADate: TDateTime);
var
  d0, d1: TDateTime;
begin
  d0 := StartOfTheDay(ADate);
  d1 := EndOfTheDay(ADate);

  QryC.Close;
  QryC.SQL.Text := SQL_SELECT_22 +
                   ' WHERE a.rec BETWEEN :D0 AND :D1 ' +
                   ' ORDER BY a.rec'; // ASC 권장
  QryC.ParamByName('D0').AsDateTime := d0;
  QryC.ParamByName('D1').AsDateTime := d1;
  QryC.Open;

  // 달력 테이블 준비 + 다른 날짜면 리셋
  BuildMTblCSchemaFrom(QryC);
  if (FCurDay = 0) or (DateOf(FCurDay) <> DateOf(ADate)) then
  begin
    MTblC.EmptyTable;     // 새 날짜 선택 시 기존 일자 데이터 제거
    FCurDay := DateOf(ADate);
  end;

  AppendQryToMTblC(QryC); // 중복 방지하며 append

  // 그리드/바인딩 전환
  MDsC.DataSet := MTblC;
  Dbg1.DataSource := MDsC;
  DbN1.DataSource := MDsC;
  SetDbgColumn(MTblC);

  // 시리즈 컬럼 매핑 (EquipNo 별)
  BindDay4ForEquip(CurEquipNo);

  // 축/범위 세팅
  Setup1DayChart(ADate, True); // 00~24 고정
end;

procedure TTData2F.Cdar1Click(Sender: TObject);
begin
  FUseCalendarMode := True;          // 달력 모드 on
  Dbg1.DataSource := MDsC;
  DbN1.DataSource := MDsC;

  LoadCalendarDay(Cdar1.Date);
  SetDbgColumn(MTblC);
  MTblC.First;

//  Setup1DayChart(CDar1.Date, True); // 00~24시 고정
end;

procedure TTData2F.Set_Equip(EquipNo: string);
begin
  if EquipNo = '' then Exit;

  CurEquipNo := EquipNo;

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

//    Set_EcPh(EquipNo);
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

//    Set_Temp(EquipNo);
  end;

  if TCardPn.ActiveCardIndex = 1 then
    SetDbgColor(EquipNo);

{  if RbT.Checked then
    SetRbT
  else if RbF.Checked then
    SetRbF
  else if RbA.Checked then
    SetRbA;

  Disp_TempData(EquipNo);}
end;


procedure TTData2F.SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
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


procedure TTData2F.Setup1DayChart(const ADate: TDateTime; const Fixed24: Boolean = True);
const
  X_PAD_RATIO = 0.15;
  Y_PAD_RATIO = 0.10;
var
  StartX, EndX: TDateTime;
  YMin, YMax, YRange: Double;
  AnyVisibleWithData: Boolean;

  procedure ApplyXRange(const X0, X1: TDateTime);
  var Extra: Double;
  begin
    Extra := (X1 - X0) * X_PAD_RATIO;
    DBChart1.Axes.Bottom.Automatic := False;
    DBChart1.Axes.Bottom.SetMinMax(X0, X1 + Extra);
    DBChart1.Axes.Bottom.DateTimeFormat := 'hh:nn';
    DBChart1.Axes.Bottom.Increment := 1/24;
    DBChart1.Axes.Bottom.ExactDateTime := True;
    DBChart1.AllowZoom := True;
    DBChart1.AllowPanning := pmHorizontal;
    DBChart1.Zoom.Allow := True;
    DBChart1.Zoom.MouseWheel := pmwNormal;
    FXMin := X0; FXMax := X1;
  end;

  procedure ScanXYRange(var X0, X1: TDateTime; var Y0, Y1: Double);
  var
    i: Integer; S: TChartSeries;
    xMin, xMax, yMinV, yMaxV: Double;
  begin
    X0 := EndOfTheDay(ADate); X1 := 0;
    Y0 := MaxDouble; Y1 := -MaxDouble;
    AnyVisibleWithData := False;

    for i := 0 to DBChart1.SeriesCount - 1 do
    begin
      S := DBChart1.Series[i];
      if (S = nil) or (not S.Active) or (not S.Visible) or (S.Count = 0) then Continue;
      if S.DataSource <> MTblC then Continue; // 1일용 4시리즈만 대상

      AnyVisibleWithData := True;

      xMin := S.XValues.MinValue;
      xMax := S.XValues.MaxValue;
      if xMin < X0 then X0 := xMin;
      if xMax > X1 then X1 := xMax;

      yMinV := S.YValues.MinValue;
      yMaxV := S.YValues.MaxValue;
      if yMinV < Y0 then Y0 := yMinV;
      if yMaxV > Y1 then Y1 := yMaxV;
    end;

    if not AnyVisibleWithData then
    begin
      X0 := StartOfTheDay(ADate);
      X1 := IncDay(X0, 1);
      Y0 := 0; Y1 := 1;
    end;
  end;

var
  dumpX0, dumpX1: TDateTime;
begin
  // ★ 라디오 필터 먼저 반영(가시성이 정해져야 축을 올바르게 계산)
  ApplyDayRadioFilter;

  if Fixed24 then
  begin
    StartX := StartOfTheDay(ADate);
    EndX   := IncDay(StartX, 1);
    // X는 고정, Y만 데이터 기반 계산
    ScanXYRange(dumpX0, dumpX1, YMin, YMax);
  end
  else
  begin
    // 데이터로 X/Y 모두 계산
    ScanXYRange(StartX, EndX, YMin, YMax);
  end;

  // X축 반영(오른쪽 패딩 포함)
  ApplyXRange(StartX, EndX);

  // Y축 반영
  DBChart1.Axes.Left.Automatic := False;
  if not AnyVisibleWithData then
  begin
    DBChart1.Axes.Left.SetMinMax(0, 1);
    FYMin := 0; FYMax := 1; FYRange := 1;
    Exit;
  end;

  YRange := YMax - YMin;
  if SameValue(YRange, 0.0) then
    DBChart1.Axes.Left.SetMinMax(YMin - 1, YMax + 1)
  else
    DBChart1.Axes.Left.SetMinMax(YMin - YRange * Y_PAD_RATIO,
                                 YMax + YRange * Y_PAD_RATIO);
  FYMin := YMin; FYMax := YMax; FYRange := YRange;
end;


procedure TTData2F.AppendQryToMTblC(Q: TDataSet);
var
  i: Integer; F: TField; R: TDateTime;
begin
  while not Q.Eof do
  begin
    R := Q.FieldByName('rec').AsDateTime;
    // 중복 방지: 이미 같은 Rec 이 있으면 Skip
    if not MTblC.Locate('rec', R, []) then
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


procedure TTData2F.BindDay4ForEquip(const EquipNo: string);
  procedure BindSeries(S: TLineSeries; const YField: string; const TitleText: string; AActive: Boolean = True);
  begin
    S.DataSource := MTblC;
    S.YValues.ValueSource := YField;  // ★ 핵심: 컬럼 매핑
    S.Title := TitleText + ' (Day)';
    S.Active := AActive;
    S.CheckDataSource;                // 즉시 반영
  end;

  function TempFieldN(N: Integer): string; begin Result := 'temp'  + N.ToString; end;
  function FlowFieldN(N: Integer): string; begin Result := 'flow'  + N.ToString; end;
  function AFlowFieldN(N: Integer): string; begin Result := 'aflow' + N.ToString; end;
var
  E, idxTemp1, idxTemp2, idxFlow: Integer;
begin
  // 02~06: (Temp1,2) (Temp3,4) ... (Temp9,10), Flow1..5
  if EquipNo <> '07' then
  begin
    E := StrToIntDef(EquipNo, 0);
    if (E >= 2) and (E <= 6) then
    begin
      idxTemp1 := (E - 2) * 2 + 1;   // 02→1, 03→3, … 06→9
      idxTemp2 := idxTemp1 + 1;      // 02→2, 03→4, … 06→10
      idxFlow  := (E - 2) + 1;       // 02→1, 03→2, … 06→5

      BindSeries(Day1_T1 , TempFieldN(idxTemp1),  'TEMP' + idxTemp1.ToString, True);
      BindSeries(Day1_T2 , TempFieldN(idxTemp2),  'TEMP' + idxTemp2.ToString, True);
      BindSeries(Day1_F1 , FlowFieldN(idxFlow),   'FLOW' + idxFlow.ToString,  True);
      BindSeries(Day1_AF1, AFlowFieldN(idxFlow),  'AFLOW' + idxFlow.ToString, True);
      Exit;
    end;
  end;

  // 07: EC/PH만 표시, 유량은 숨김
  if EquipNo = '07' then
  begin
    BindSeries(Day1_T1 , 'ec', 'EC', True);
    BindSeries(Day1_T2 , 'ph', 'PH', True);
    BindSeries(Day1_F1 , 'flow1', 'FLOW1', False);
    BindSeries(Day1_AF1, 'aflow1','AFLOW1', False);
  end;
end;


procedure TTData2F.SetS22Visible(AVisible: Boolean);
var
  kv: TPair<string, TLineSeries>;
begin
  for kv in S22 do
    kv.Value.Active := AVisible;
end;

procedure TTData2F.ApplyDayRadioFilter;
begin
  // 달력 모드에선 본문(3개월) 22개 시리즈는 숨김
  SetS22Visible(False);

  // 일단 전부 끄고
  Day1_T1.Active  := False;
  Day1_T2.Active  := False;
  Day1_F1.Active  := False;
  Day1_AF1.Active := False;

  // 라디오 버튼 상태 반영
  if RbT.Checked then
  begin
    Day1_T1.Active := True;
    Day1_T2.Active := True;
  end
  else if RbF.Checked then
  begin
    Day1_F1.Active := True;
  end
  else if RbA.Checked then
  begin
    Day1_AF1.Active := True;
  end
  else
  begin
    // 어떤 것도 선택 안 됐다면 기본: 4개 모두 표시 (원하시면 바꾸세요)
    Day1_T1.Active := True;
    Day1_T2.Active := True;
    Day1_F1.Active := True;
    Day1_AF1.Active := True;
  end;

  // 장비 07은 유량/누적유량 비표시(EC/PH만)
  if CurEquipNo = '07' then
  begin
    Day1_F1.Active  := False;
    Day1_AF1.Active := False;
  end;
end;

procedure TTData2F.RadioFilterChanged(Sender: TObject);
begin
  if FUseCalendarMode then
    Setup1DayChart(Cdar1.Date, True); // 패딩/축 재계산 포함
end;

procedure TTData2F.RbTClick(Sender: TObject);
begin
  RadioFilterChanged(RbT);
end;

end.

