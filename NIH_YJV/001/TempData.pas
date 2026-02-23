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
  System.DateUtils, System.IOUtils, Math;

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
    BtnData1: TBitBtn;
    BtnData2: TBitBtn;
    DbN1: TDBNavigator;
    BtnCSV: TBitBtn;
    Timer1: TTimer;
    LbTemp1: TLabel;
    LbEc: TLabel;
    Image12: TImage;
    ImgArrR: TImage;
    LbEquip: TLabel;
    ImgArrL: TImage;
    Lblbld: TLabel;
    Series2: TLineSeries;
    Series3: TLineSeries;
    RbT: TRadioButton;
    RbF: TRadioButton;
    PnDisp: TPanel;
    LbDt: TLabel;
    LbS1: TLabel;
    LbS2: TLabel;
    LbS3: TLabel;
    LbS1T: TLabel;
    LbS2T: TLabel;
    LbS3T: TLabel;
    procedure BtnData1Click(Sender: TObject);
    procedure BtnData2Click(Sender: TObject);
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
    procedure Timer1Timer(Sender: TObject);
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
  private
    { Private declarations }
    Qry1: TUniQuery;
    QryC: TUniQuery;
    DsT : TUniDataSource;

    procedure Set_Temp(EquipNo: string);
    procedure Set_EcPh(EquipNo: string);
    procedure SetLabalBlank;
    procedure SaveQueryToCSV(Query: TUniQuery; const FileNameOnly: string);
    procedure QryTAfterOpen(DataSet: TDataSet);
    procedure SetupChart;
    function  FindIndexByX(Series: TChartSeries; XVal: Double; Tolerance: Double = 0.0001): Integer;

  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Set_Equip(EquipNo: string);
    procedure Set_DbgColor(EquipNo: string);
    procedure Disp_TempData(EquipNo: string);
  end;

var
  TDataF: TTDataF;

implementation

{$R *.dfm}
uses
  DtMdl, Yj_006u;

constructor TTDataF.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Qry1 := TUniQuery.Create(Self);  // 역시 Owner는 Self
  Qry1.Connection := Dm.Conn1;

  QryC := TUniQuery.Create(Self);  // 역시 Owner는 Self
  QryC.Connection := Dm.Conn1;
  QryC.AfterOpen := QryTAfterOpen;

  DsT := TUniDataSource.Create(Self);
  DsT.DataSet := QryC;

  ImgTemp.Align := alClient;
  ImgEcPh.Align := alClient;
  ImgEcPh.Visible := false;

  Dbg1.DataSource := DsT;
  DbN1.DataSource := DsT;

  PnCSV.Left:= 935;
  PnCSV.Top := 0;
end;


destructor TTDataF.Destroy;
begin
  // 굳이 Free할 필요는 없지만 명시적 해제를 원한다면 다음처럼:
  Qry1.Free;
  QryC.Free;
  DsT.Free;

  inherited Destroy;
end;

procedure TTDataF.FormCreate(Sender: TObject);
begin
  DBChart1.Title.Text.Clear;
  LbDt.Caption := '';  LbS1.Caption := '';  LbS2.Caption := '';  LbS3.Caption := '';
  LbS1t.Caption:= '';  LbS2t.Caption:= '';  LbS3t.Caption:= '';

  Series1.DataSource := QryC;
  Series2.DataSource := QryC;
  Series3.DataSource := QryC;

  Timer1Timer(Timer1);     // 미리 실행하고
  Timer1.Interval := Dm.CycleInterval;
  Timer1.Enabled := true;

  TCardPn.ActiveCardIndex := 0;
  SetLabalBlank;
end;

procedure TTDataF.SetLabalBlank;
begin
  LbFlow1.Caption  := '';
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
begin
  // 모든 시리즈의 X, Y 최소/최대 값 계산
  YMin := MaxDouble;
  YMax := -MaxDouble;
  XMin := MaxDouble;
  XMax := -MaxDouble;

//  if not QryC.Active then
//    QryC.Open;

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

  SetupChart;
end;

procedure TTDataF.RbTClick(Sender: TObject);
begin
  Series1.Visible := True;
  Series2.Visible := True;
  Series3.Visible := False;

  SetupChart;
end;

procedure TTDataF.BtnData1Click(Sender: TObject);
begin
  TCardPn.ActiveCardIndex := 0;
  BtnData1.Font.Name := '나눔스퀘어라운드 ExtraBold';
  BtnData1.Font.Style := [fsBold];
  BtnData2.Font.Name := '나눔스퀘어라운드 Regular';
  BtnData2.Font.Style := [];

  DbN1.Visible  := False;
  BtnCSV.Visible:= False;
end;

procedure TTDataF.BtnData2Click(Sender: TObject);
var
  i, j, k : integer;
begin
  TCardPn.ActiveCardIndex := 1;
  BtnData1.Font.Name := '나눔스퀘어라운드 Regular';
  BtnData1.Font.Style := [];
  BtnData2.Font.Name := '나눔스퀘어라운드 ExtraBold';
  BtnData2.Font.Style := [fsBold];

  DbN1.Visible  := True;
  BtnCSV.Visible:= True;

  Timer1Timer(Timer1);

  j := 1;
  for i := 0 to Length(Dm.FSensors) - 1 do
  begin
    if Dm.FSensors[i].TAG_TYPE in [7,4] then
    begin
      QryC.Fields[j].DisplayLabel := Dm.FSensors[i].TAG_NAME;
      inc(j);
    end;
  end;

  QryC.Fields[j].DisplayLabel := 'EC';
  QryC.Fields[j + 1].DisplayLabel := 'PH';

  Set_DbgColor(MainF.SelMenu.MenuPn.EquipNo);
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
    SQl.Text := 'SELECT a.rec,                        ' +
                '       a.temp1, a.temp2, b.flow1,    ' +
                '       a.temp3, a.temp4, b.flow2,    ' +
                '       a.temp5, a.temp6, b.flow3,    ' +
                '       a.temp7, a.temp8, b.flow4,    ' +
                '       a.temp9, a.temp10, b.flow5,   ' +
                '       b.ec, b.ph                    ' +
                'FROM t0188001 a LEFT JOIN t0188002 b ' +
                'ON a.rec = b.rec       '               +
                'WHERE a.rec >= :RecS and a.rec <= :RecE  ' +
                'ORDER BY a.rec ';
    ParamByName('RecS').AsDateTime := RecStart;
    ParamByName('RecE').AsDateTime := RecEnd;
    Open;
  end;

  FileName := MainF.SelMenu.MenuPn.LabelCaption + FormatDateTime('yymmddHHnnss', now)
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

  MainF.LogEvent_Direct(etInfo, 'ElectricData', 'CSV 저장 완료: ', FullPath);
  EdCsv.Text := 'CSV 저장 완료: ' + FullPath;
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
    Dbg1.Columns[(i-2) * 3 + 1].Color := $80B3BA;
    Dbg1.Columns[(i-2) * 3 + 2].Color := $80B3BA;
  end
  else
  begin
    Dbg1.Columns[(i-2) * 3 + 1].Color := $EAE6C7;
    Dbg1.Columns[(i-2) * 3 + 2].Color := $EAE6C7;
    Dbg1.Columns[(i-2) * 3 + 3].Color := $C7F7FA;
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
//    LbTemp1.Left := 165;
    LbTemp1.Visible := False;
    LbEc.Visible := true;

    Set_EcPh(EquipNo);
  end
  else
  begin
    ImgTemp.Visible := True;
    ImgEcph.Visible := False;
    LbFlow1Ss.Visible := True;
    LbFlow1.Visible := True;
//    LbTemp1.Left := 215;
    LbTemp1.Visible := True;
    LbEc.Visible := False;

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
  end;

  if RbF.Checked then
  begin
    Series1.Visible := False;
    Series2.Visible := False;
    Series3.Visible := True;
  end;

  SetupChart;
end;

procedure TTDataF.SpeedButton3Click(Sender: TObject);
begin
  PnDate.Enabled := False;
  PnCsv.Visible := False;
end;

procedure TTDataF.Timer1Timer(Sender: TObject);
begin
  with QryC do
  begin
    Close;
    Sql.Text := 'SELECT a.rec,                        ' +
                '       a.temp1, a.temp2, b.flow1,    ' +
                '       a.temp3, a.temp4, b.flow2,    ' +
                '       a.temp5, a.temp6, b.flow3,    ' +
                '       a.temp7, a.temp8, b.flow4,    ' +
                '       a.temp9, a.temp10, b.flow5,   ' +
                '       b.ec, b.ph                    ' +
                'FROM t0188001 a LEFT JOIN t0188002 b ON a.rec = b.rec ' +
                'WHERE a.rec >= DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL 3 MONTH),''%Y-%m-01'') ' +
                'ORDER BY a.rec DESC ';
    Open;
  end;

  QryC.Fields[0].DisplayLabel := '축정시간';

  if MainF.SelMenu.MenuPn.EquipNo <> '01' then
    Disp_TempData(MainF.SelMenu.MenuPn.EquipNo);
end;

procedure TTDataF.Disp_TempData(EquipNo: string);
begin

  if EquipNo = '02' then
  begin
    LbTemp1.Caption := Format('%.1f',[QryC.FieldByName('Temp1').AsFloat]); // Format('%.1f', [Qry2.FieldByName('Temp1').AsFloat]);
    LbTemp2.Caption := Format('%.1f', [QryC.FieldByName('Temp2').AsFloat]);
    LbfLOW1.Caption := Format('%.1f', [QryC.FieldByName('Flow1').AsFloat]);
  end
  else if EquipNo = '03' then
  begin
    LbTemp1.Caption := Format('%.1f', [QryC.FieldByName('Temp3').AsFloat]);
    LbTemp2.Caption := Format('%.1f', [QryC.FieldByName('Temp4').AsFloat]);
    LbFlow1.Caption := Format('%.1f', [QryC.FieldByName('Flow2').AsFloat]);
  end
  else if EquipNo = '04' then
  begin
    LbTemp1.Caption := Format('%.1f', [QryC.FieldByName('Temp5').AsFloat]);
    LbTemp2.Caption := Format('%.1f', [QryC.FieldByName('Temp6').AsFloat]);
    LbFlow1.Caption := Format('%.1f', [QryC.FieldByName('Flow3').AsFloat]);
  end
  else if EquipNo = '05' then
  begin
    LbTemp1.Caption := Format('%.1f', [QryC.FieldByName('Temp7').AsFloat]);
    LbTemp2.Caption := Format('%.1f', [QryC.FieldByName('Temp8').AsFloat]);
    LbFlow1.Caption := Format('%.1f', [QryC.FieldByName('Flow4').AsFloat]);
  end
  else if EquipNo = '06' then
  begin
    LbTemp1.Caption := Format('%.1f', [QryC.FieldByName('Temp9').AsFloat]);
    LbTemp2.Caption := Format('%.1f', [QryC.FieldByName('Temp10').AsFloat]);
    LbFlow1.Caption := Format('%.1f', [QryC.FieldByName('Flow5').AsFloat]);
  end
  else if EquipNo = '07' then
  begin
    LbEc.Caption := Format('%.0f', [QryC.FieldByName('Ec').AsFloat]);
    LbTemp2.Caption := Format('%.1f', [QryC.FieldByName('Ph').AsFloat]);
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
    Series3.Visible := false;
  end;

  RbT.Visible := False;
  RbF.Visible := False;

  Series1.CheckDataSource;
  Series2.CheckDataSource;
  Series3.CheckDataSource;

  SetupChart;
end;

procedure TTDataF.QryTAfterOpen(DataSet: TDataSet);
begin
  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:nn:ss';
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

procedure TTDataF.DBChart1ClickSeries(Sender: TCustomChart;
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

    if not DBChart1.Series[i].Visible then Continue;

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

procedure TTDataF.DBChart1MouseMove(Sender: TObject; Shift: TShiftState; X,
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
