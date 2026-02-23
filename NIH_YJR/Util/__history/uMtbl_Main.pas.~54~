unit uMtbl_Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Controls, Vcl.Forms, Vcl.DBGrids, Vcl.ExtCtrls,
  Data.DB, DBAccess, Uni, UniProvider,
  MemTableDataEh, MemTableEh, DBGridEhGrouping, DBGridEh, ToolCtrlsEh,
  DBGridEhToolCtrls, DynVarsEh, EhLibVCL, GridsEh, DBAxisGridsEh,
  MySQLUniProvider, Vcl.StdCtrls, Vcl.DBCtrls;

type
  TForm1 = class(TForm)
    Dbg1: TDBGridEh;
    MySQLUniProvider1: TMySQLUniProvider;
    LbTime: TLabel;
    TimerWatch: TTimer;
    Navi1: TDBNavigator;
    LblUscroll: TLabel;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    LblUscroll1: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure TimerWatchTimer(Sender: TObject);
    procedure Navi1Click(Sender: TObject; Button: TNavigateBtn);

  private
    { Private declarations }
    Conn   : TUniConnection;
    Qry1   : TUniQuery;
    MemTbl : TMemTableEh;
    DsMem  : TDataSource;
    Timer1 : TTimer;

    FLastMaxLogID  : Int64;
    FLastCleanup   : TDateTime;
    FUserActivelyScrolling: Boolean; // 사용자 조작 상태 플래그
    FSkippingScrollEvent: Boolean;

    procedure Timer1Timer(Sender: TObject);
    procedure LoadInitialData;
    procedure LoadNewRecords;
    procedure CleanupOldRecords;

    procedure MemTblAfterScroll(DataSet: TDataSet);
    procedure Dbg1Exit(Sender: TObject); // 그리드 포커스 벗어남 감지

    procedure SetDbgCol;
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
begin
  // 1. UniConnection 동적 생성
  Conn := TUniConnection.Create(Self);
  Conn.ProviderName := 'MySQL';
  Conn.Port := 3306;
  Conn.Server := '14.42.209.171';
  Conn.Username := 'yj2503';
  Conn.Password := '*yj2503';
  Conn.Database := 'yj2503';
  Conn.LoginPrompt := False;
  Conn.Connect;

  // 2. UniQuery 동적 생성
  Qry1 := TUniQuery.Create(Self);
  Qry1.Connection := Conn;

  // 3. MemTableEh 동적 생성
  MemTbl := TMemTableEh.Create(Self);
  MemTbl.CachedUpdates := False;   // 필요 없어도 되지만 명시

  // 4. DataSource
  DsMem := TDataSource.Create(Self);
  DsMem.DataSet := MemTbl;

  // 5. Timer 동적 생성
  Timer1 := TTimer.Create(Self);
  Timer1.Interval := 3000;
  Timer1.OnTimer := Timer1Timer;

  // 6. DBGridEh Set
  Dbg1.Align := alBottom;
  Dbg1.DataSource := DsMem;
  Dbg1.TitleParams.MultiTitle := True;
  Dbg1.Options := Dbg1.Options + [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgConfirmDelete, dgCancelOnExit];

  // Dbg1에 이벤트 핸들러 연결
  MemTbl.AfterScroll := MemTblAfterScroll;
  Dbg1.OnExit := Dbg1Exit;
  FUserActivelyScrolling := False;

  Navi1.DataSource := DsMem;

  // 초기 데이터 로드
  LoadInitialData;

  Timer1.Enabled := True;
  TimerWatch.Enabled := True;

  LblUscroll.Caption := '';
  LblUscroll1.Caption := '';
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  Timer1.Enabled := False;
  MemTbl.Close;
  Qry1.Close;
  Conn.Disconnect;
  // Owner가 Self이므로 Free는 자동
end;

procedure TForm1.SetDbgCol;
begin
  Dbg1.FindFieldColumn('logid').Width := 90;
  Dbg1.FindFieldColumn('evtime').Width:= 120;
  Dbg1.FindFieldColumn('evcls').Width := 80;
  Dbg1.FindFieldColumn('evsrc').Width := 90;
  Dbg1.FindFieldColumn('evrem').Width := 700;

  Dbg1.FindFieldColumn('logid').Alignment := taCenter;
  Dbg1.FindFieldColumn('evtime').Alignment := taCenter;
  Dbg1.FindFieldColumn('evcls').Alignment := taCenter;

  Dbg1.FindFieldColumn('evtime').DisplayFormat := 'yy-mm-dd HH:nn:ss';
end;

procedure TForm1.LoadInitialData;
var
  LogIDField: TField;
begin
  Qry1.Close;
  Qry1.SQL.Text :=
    'SELECT * FROM hevent ' +
    'WHERE evtime >= DATE_SUB(NOW(), INTERVAL 72 HOUR) ' +
    'ORDER BY logid DESC ';
  Qry1.Open;

  MemTbl.Close;
  MemTbl.LoadFromDataSet(Qry1, -1, lmCopy, False);
  // 또는 EHLib 전용 메서드: MemTableEh1.LoadFromUniQuery(UniQuery1);

  SetDbgCol;

  // logid 필드 Auto Inc  기능 중지
  LogIDField := MemTbl.FieldByName('logid');
  if LogIDField <> nil then
  begin
    LogIDField.ProviderFlags := [];
    LogIDField.AutoGenerateValue := arNone;
  end;

  if not MemTbl.IsEmpty then
    FLastMaxLogID := MemTbl.FieldByName('logid').AsLargeInt
  else
    FLastMaxLogID := 0;

  FLastCleanup := Now;
  MemTbl.SortOrder := 'logid DESC';

  // 최신 로그가 위로 오게
  if not MemTbl.IsEmpty then MemTbl.First;
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
  FUserActivelyScrolling := False;

  LoadNewRecords;
  CleanupOldRecords;
end;

procedure TForm1.TimerWatchTimer(Sender: TObject);
begin
  LbTime.Caption := FormatDateTime('hh:nn:ss', Now);
end;

procedure TForm1.LoadNewRecords;
var
  NewMaxID: Int64;
  Bmk: TBookmark;
begin
  if FLastMaxLogID = 0 then Exit;

  // 1. 새 레코드 조회
  Qry1.Close;
  Qry1.SQL.Text :=
    'SELECT * FROM hevent WHERE logid > :LastID ORDER BY logid ASC';
  Qry1.ParamByName('LastID').AsLargeInt := FLastMaxLogID;
  Qry1.Open;

  if Qry1.IsEmpty then Exit;

  MemTbl.DisableControls;

  // 정렬/추가 전에 현재 위치 북마크 저장
  if not MemTbl.IsEmpty then
    Bmk := MemTbl.GetBookmark
  else
    Bmk := nil;

  try
    // 새 레코드 append
    MemTbl.LoadFromDataSet(Qry1, Qry1.RecordCount, lmAppend, False);

    // 최대 logid 갱신
    if not Qry1.IsEmpty then
    begin
      Qry1.Last;
      NewMaxID := Qry1.FieldByName('logid').AsLargeInt;
      if NewMaxID > FLastMaxLogID then
        FLastMaxLogID := NewMaxID;
    end;

    // 정렬 + 위치 복원 (AfterScroll은 무시)
    FSkippingScrollEvent := True;
    try
      MemTbl.SortOrder := 'logid DESC';

      // 사용자가 스크롤 중이면 기존 위치 유지
      if FUserActivelyScrolling then
      begin
        if (Bmk <> nil) and MemTbl.BookmarkValid(Bmk) then
          MemTbl.GotoBookmark(Bmk);
      end
      else
      begin
        // 사용자가 스크롤 안 하면 최신 로그로 이동
        if not MemTbl.IsEmpty then
          MemTbl.First;
      end;
    finally
      FSkippingScrollEvent := False;
    end;

  finally
    if Bmk <> nil then
      MemTbl.FreeBookmark(Bmk);

    Qry1.Close;
    MemTbl.EnableControls;
  end;
end;


procedure TForm1.Navi1Click(Sender: TObject; Button: TNavigateBtn);
begin
  if Button = nbRefresh then
  begin
    Timer1.Enabled := False;

    Screen.Cursor := crHourGlass;
    try
      LoadInitialData;
    finally
      Screen.Cursor := crDefault;
      Timer1.Enabled := True;
    end;
  end
  // 다른 버튼(nbFirst, nbNext 등)은 기본 동작을 따릅니다.
  else
    inherited;
end;

procedure TForm1.CleanupOldRecords;
var
  Bmk: TBookmark;
begin
  // 1분에 한 번 실행 (성능)
  if (Now - FLastCleanup) * 24*60 < 1 then Exit;
  FLastCleanup := Now;

  if MemTbl.IsEmpty then Exit;

  MemTbl.DisableControls;
  Bmk := MemTbl.GetBookmark;

  try
    MemTbl.First;

    while not MemTbl.Eof do
    begin
      if MemTbl.FieldByName('evtime').AsDateTime < Now - 3 then
        MemTbl.Delete
      else
        MemTbl.Next;
    end;
  finally
    if MemTbl.BookmarkValid(Bmk) then
      MemTbl.GotoBookmark(Bmk);
    MemTbl.FreeBookmark(Bmk);
    MemTbl.EnableControls;
  end;
end;


procedure TForm1.MemTblAfterScroll(DataSet: TDataSet);
begin
  if FSkippingScrollEvent then
    Exit;

  FUserActivelyScrolling := True;
end;

procedure TForm1.Dbg1Exit(Sender: TObject);
begin
  FUserActivelyScrolling := False;
end;


end.
