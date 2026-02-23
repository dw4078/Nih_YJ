unit Events;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, DBGridEhGrouping, ToolCtrlsEh,
  DBGridEhToolCtrls, DynVarsEh, Vcl.StdCtrls, Vcl.Buttons, Vcl.ExtCtrls,
  Vcl.DBCtrls, EhLibVCL, GridsEh, DBAxisGridsEh, DBGridEh,
  Uni, MySQLUniProvider, MemDS, DBAccess, Data.DB;

type
  TEventF = class(TForm)
    Dbg1: TDBGridEh;
    DbN1: TDBNavigator;
    BtnCls: TBitBtn;
    ChkError: TCheckBox;
    ChkWarn: TCheckBox;
    ChkInfo: TCheckBox;
    ChkData: TCheckBox;
    ChkReport: TCheckBox;
    EdSrc: TEdit;
    SpeedButton1: TSpeedButton;
    Label1: TLabel;
    Label2: TLabel;
    Timer1: TTimer;
    procedure BtnClsClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure ChkErrorClick(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure Dbg1GetCellParams(Sender: TObject; Column: TColumnEh;
      AFont: TFont; var Background: TColor; State: TGridDrawState);
    procedure Timer1Timer(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
    Qry1: TUniQuery;
    Ds1 : TUniDataSource;
    procedure EnsureAtLeastOneChecked(Sender: TObject);
    function  GetCheckedSQL: string;
    procedure GetEvData;
    procedure SetDbg1Column(DataSet: TDataSet);
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  EventF: TEventF;

implementation

{$R *.dfm}
uses DtMdl;

var
  InChange: Boolean = False;

procedure TEventF.ChkErrorClick(Sender: TObject);
begin
  EnsureAtLeastOneChecked(Sender);
end;

constructor TEventF.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Qry1 := TUniQuery.Create(Self);       // Owner는 Self
  Qry1.Connection := Dm.Conn1;
  Qry1.AfterOpen := SetDbg1Column;

  Ds1 := TUniDatasource.Create(Self);
  Ds1.DataSet := Qry1;

  DbN1.DataSource := Ds1;
end;

procedure TEventF.Dbg1GetCellParams(Sender: TObject; Column: TColumnEh;
  AFont: TFont; var Background: TColor; State: TGridDrawState);
var
  EvClsValue: string;
  DS: TDataSet;
begin
  DS := Column.Field.DataSet;
  if not Assigned(DS) or not DS.Active then Exit;

  try
    EvClsValue := UpperCase(DS.FieldByName('evcls').AsString);

    // 조건은 모든 컬럼에 동일하게 적용되므로, Column.FieldName 비교 불필요
    if EvClsValue = 'ERROR' then
      AFont.Color := clRed
    else if EvClsValue = 'WARN' then
      AFont.Color := clBlue;
  except
    // evcls가 없거나 오류 시 무시
  end;
end;

destructor TEventF.Destroy;
begin

  Qry1.Free;
  Ds1.Free;

  inherited Destroy;
end;


procedure TEventF.FormActivate(Sender: TObject);
begin
   Qry1.Refresh;
   Timer1.Enabled := true;
end;

procedure TEventF.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Timer1.Enabled := False;
end;

procedure TEventF.FormCreate(Sender: TObject);
begin
  Dbg1.Datasource := Ds1;
  GetEvData;
  Timer1.Enabled := True;
end;

procedure TEventF.BtnClsClick(Sender: TObject);
begin
  Close;
end;

procedure TEventF.EnsureAtLeastOneChecked(Sender: TObject);
var
  CountChecked: Integer;
  ChkStr : string;
begin
  if InChange then Exit;

  InChange := True;
  try
    CountChecked := 0;
    if ChkError.Checked  then Inc(CountChecked);
    if ChkWarn.Checked   then Inc(CountChecked);
    if ChkInfo.Checked   then Inc(CountChecked);
    if ChkData.Checked   then Inc(CountChecked);
    if ChkReport.Checked then Inc(CountChecked);

    // 현재 클릭한 체크박스가 마지막 체크된 항목일 경우 다시 체크 상태로 되돌림
    if (CountChecked = 0) and (Sender is TCheckBox) then
      TCheckBox(Sender).Checked := True;
  finally
    InChange := False;
  end;

  GetEvData;
end;

procedure TEventF.GetEvData;
begin
  try
    Qry1.Close;
    Qry1.SQL.Text := GetCheckedSQL;
    Qry1.Open;
  except
    on E: Exception do
      ShowMessage('쿼리 실행 중 오류: ' + E.Message);
  end;
end;


function TEventF.GetCheckedSQL: string;
var
  Conditions: TStringList;
begin
  Conditions := TStringList.Create;
  try
    if ChkError.Checked  then Conditions.Add(QuotedStr('Error'));
    if ChkWarn.Checked   then Conditions.Add(QuotedStr('Warn'));
    if ChkInfo.Checked   then Conditions.Add(QuotedStr('Info'));
    if ChkData.Checked   then Conditions.Add(QuotedStr('Data'));
    if ChkReport.Checked then Conditions.Add(QuotedStr('Report'));

    if Conditions.Count = 0 then
      raise Exception.Create('적어도 하나의 필터를 선택해야 합니다.');

    Result := 'SELECT * FROM hevent WHERE evcls IN (' + Conditions.CommaText + ') ';

    if EdSrc.Text <> '' then
      Result := Result + 'AND evrem LIKE ''%' + EdSrc.Text + '%'' ' ;

     Result := Result + 'ORDER BY evtime DESC';
  finally
    Conditions.Free;
  end;
end;

procedure TEventF.SetDbg1Column(DataSet: TDataSet);
begin
  Dbg1.AutoFitColWidths := False;
  Dbg1.Columns[0].Alignment := taCenter;

  Dbg1.Columns[1].Width := 135;
//  Dbg1.Columns[1].DisplayFormat := 'yy-mm-dd HH:nn:ss';
  Dbg1.Columns[1].Title.Caption := '시각';
  Dbg1.Columns[1].Alignment := taCenter;

  Dbg1.Columns[2].Width := 80;
  Dbg1.Columns[2].Title.Caption := '구분';

  Dbg1.Columns[3].Width := 110;
  Dbg1.Columns[3].Title.Caption := 'Source';
//  Dbg1.Columns[3].Visible := False;


  Dbg1.Columns[4].Width := 500;
  Dbg1.Columns[4].Title.Caption := 'Event 내용';

  Dbg1.AutoFitColWidths := true;
end;


procedure TEventF.SpeedButton1Click(Sender: TObject);
begin
  GetEvData;
  SetDbg1Column(Qry1);
end;

procedure TEventF.Timer1Timer(Sender: TObject);
begin
  Qry1.Refresh;
end;

end.


