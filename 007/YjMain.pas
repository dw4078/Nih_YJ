unit YjMain;

interface

uses
  CommonTypes, DtMdl, MenuPanel_YJ, Th_WorkTemp, Th_WorkEcPh, Th_Manager,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.ComCtrls, SyncObjs, Vcl.Buttons, Vcl.WinXPanels, Vcl.Imaging.pngimage,
  Vcl.Menus, DateUtils, DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  IniFiles, Winapi.CommCtrl, Vcl.Clipbrd, Math, System.Generics.Collections;

const
  MaxLines = 12;
  MAX_LOG_LINES = 1000;

type
  TSelMenu = record
    MenuPn : TMenuPn;
    Par : integer;
    Chd : integer;
  end;

  TArrMenu = array of TMenuPn;

  TListViewHelper = class helper for TListView
    procedure ScrollToBottom;
  end;

  TMainF = class(TForm)
    BtnLogIn: TBitBtn;
    BtnStart: TButton;
    BtnStop: TButton;
    BtnClear: TButton;
    Card0: TCard;
    Card1: TCard;
    Card2: TCard;
    Card3: TCard;
    Card4: TCard;
    Card5: TCard;
    Cd5_Elec: TCard;
    Cd5_Temp: TCard;
    EdId: TEdit;
    EdPw: TEdit;
    ImgIntro: TImage;
    ImgLBack: TImage;
    ImgTop: TImage;
    PanelDataErr: TPanel;
    PanelNetErr: TPanel;
    PnIntro: TPanel;
    PnLeft: TPanel;
    PnRight: TCardPanel;
    PnTop: TPanel;
    ScrollBox: TScrollBox;
    Timer1: TTimer;
    Timer3M: TTimer;
    ListViewLog: TListView;
    BtnFst: TSpeedButton;
    BtnLst: TSpeedButton;
    TimerLog: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnStartClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnLogInClick(Sender: TObject);
    procedure BtnClearClick(Sender: TObject);
    procedure EdPwKeyPress(Sender: TObject; var Key: Char);
    procedure Timer3MTimer(Sender: TObject);
    procedure ListViewLogData(Sender: TObject; Item: TListItem);
    procedure ListViewLogCustomDrawItem(Sender: TCustomListView;
      Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure ListViewLogKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure UpdateListViewLog(toBot: Boolean = True);
    procedure UpdateListViewLogFromRefresh;     // Absent Call
    procedure BtnFstClick(Sender: TObject);
    procedure BtnLstClick(Sender: TObject);
    procedure TimerLogTimer(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);

  private
    FTh_Manager: TTh_Manager;

    MenuPn: TMenuPn;                  // 클래스 변수로 선언

    FFirstShow: Boolean;
    MessageLabels: array[0..MaxLines - 1] of TLabel;
    ESel, TSel : integer;             // Selected Submenu
//    FLogBuffer: TStringList;          // 로그를 저장하는 버퍼
    FLogBuffer: TList<TLogEvent>;

    FDbLogQueue: TThreadedQueue<TLogEvent>;
    FDbLogThread: TThread;

    procedure MkMenu;
    procedure MenuPArrowClick(Sender: TObject);
    procedure LogEvent(const LogEvent: TLogEvent);

    procedure AddMessage(const Msg: string);
    procedure AddResultMessage(const Msg: string);
    Function  IDPwCheck(var sCls: string; sId, sPw : string):Boolean;
    procedure StopThreadsAndWaitForQueues;
    procedure SaveLastLogin(const UserID: string);
    function  GetLastLoginID: string;
    function  GetNextCycleTime(IntervalMinutes: Integer): TDateTime;
    procedure WaitUntilNextCycle(IntervalMinutes: Integer);
    procedure MySilentException(Sender: TObject; E: Exception);
    procedure PreventIdleByMouseMovement;

    procedure InitDbLogThread;


  public
    FIsManuallyStopped: Boolean;  // BtnStop으로 강제 중지되었는지 추적
    SelMenu: TSelMenu;
    CUser: TUserInfo;

    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure DispMenu;
    procedure LogEvent_Direct(EvtType: TLogEventType; const Source, Msg, Data1: string);
    procedure PanelClick(Sender: TObject);
    procedure Event2Db(const LogEvent: TLogEvent);

    procedure PnNetErr(AVisible: Boolean);    // Absent Call
    procedure PnDataErr(AVisible: Boolean);   // Absent Call
  end;

var
  MainF: TMainF;
  MenuPArr: array of TMenuPn;
  MenuCGrp: array of TArrMenu;
  EdMenu: TMenuPn;
  CSLock: TCriticalSection;
  CalcCnt : integer;

implementation

{$R *.dfm}
uses
  System.TypInfo, Events, Settings, Reports, ElecData, TempData, FileLogger;

var
  CurrentMessageCount: Integer = 0;
  TryCnt : integer = 0;

// TListView에 ScrollToBottom 메서드 추가
procedure TListViewHelper.ScrollToBottom;
begin
  if Items.Count > 0 then
  begin
    // 마지막 항목 선택
//    Selected := Items[Items.Count - 1];
    // Win32 API를 사용해 마지막 항목이 보이도록 스크롤
    SendMessage(Handle, LVM_ENSUREVISIBLE, Items.Count - 1, LPARAM(False));
  end;
end;

function GetFileVersionString: string;
var
  VerSize, VerHandle: DWORD;
  VerBuffer: Pointer;
  VerValue: PVSFixedFileInfo;
  VerLen: UINT;
begin
  Result := '';
  VerSize := GetFileVersionInfoSize(PChar(ParamStr(0)), VerHandle);
  if VerSize = 0 then Exit;

  GetMem(VerBuffer, VerSize);
  try
    if GetFileVersionInfo(PChar(ParamStr(0)), VerHandle, VerSize, VerBuffer) then
    begin
      if VerQueryValue(VerBuffer, '\', Pointer(VerValue), VerLen) then
      begin
        Result := Format('%d.%d.%d.%d',
          [HiWord(VerValue.dwFileVersionMS), LoWord(VerValue.dwFileVersionMS),
           HiWord(VerValue.dwFileVersionLS), LoWord(VerValue.dwFileVersionLS)]);
      end;
    end;
  finally
    FreeMem(VerBuffer);
  end;
end;

procedure PreventIdleByMouseMovement;
var
  pt: TPoint;
begin
  GetCursorPos(pt);
  SetCursorPos(pt.X + 1, pt.Y);  // 오른쪽으로 1픽셀 이동
  Sleep(10);
  SetCursorPos(pt.X, pt.Y);      // 원래 위치로 복귀
end;

function IsValidEnvironment: Boolean;
var
  ScreenDC: HDC;
  DPI: Integer;
begin
  // 해상도 확인
  if (GetSystemMetrics(SM_CXSCREEN) <> 1920) or
     (GetSystemMetrics(SM_CYSCREEN) <> 1080) then
  begin
    Result := False;
    Exit;
  end;

  // DPI 확인
  ScreenDC := GetDC(0);
  try
    DPI := GetDeviceCaps(ScreenDC, LOGPIXELSX);
    // 100% 배율은 보통 96 DPI
    if DPI <> 96 then
    begin
      Result := False;
      Exit;
    end;
  finally
    ReleaseDC(0, ScreenDC);
  end;

  Result := True;
end;

function TLogEventTypeToString(EventType: TLogEventType): string;
begin
  case EventType of
    etInfo:    Result := '[INFO]';
    etWarning: Result := '[WARNING]';
    etError:   Result := '[ERROR]';
    etData:    Result := '[DATA]';
    etReport:  Result := '[REPORT]';
    etDebug:   Result := '[DEBUG]';
  else
    Result := '[UNKNOWN]';
  end;
end;

procedure TMainF.InitDbLogThread;
const
  MAX_EVREM_LEN = 500;
var
  LocalConn: TUniConnection;
  RemoteConn: TUniConnection;
  LocalQry: TUniQuery;
  RemoteQry: TUniQuery;
begin
  FDbLogQueue := TThreadedQueue<TLogEvent>.Create(1000, 100, 100);
  FDbLogThread := TThread.CreateAnonymousThread(
    procedure
    var
      LogItem: TLogEvent;
      eCls: string;
    begin
      // 스레드 내에서 독립적인 연결과 쿼리 생성
      LocalConn := TUniConnection.Create(nil);
      RemoteConn := TUniConnection.Create(nil);
      LocalQry := TUniQuery.Create(nil);
      RemoteQry := TUniQuery.Create(nil);
      try
        // 로컬 DB 연결 설정
        LocalConn.Assign(Dm.Conn1); // Dm.Conn1의 설정 복사
        LocalConn.Connected := True;

        // 원격 DB 연결 설정
        RemoteConn.Assign(Dm.Conn2); // Dm.Conn2의 설정 복사
        RemoteConn.Connected := True;

        LocalQry.Connection := LocalConn;
        RemoteQry.Connection := RemoteConn;

        while not TThread.CurrentThread.CheckTerminated do
        begin
          if FDbLogQueue.PopItem(LogItem) = wrSignaled then
          begin
            if LogItem.EventType = etExit then Break;

            if LogItem.EventType in [etData] then
              Continue;

            case LogItem.EventType of
              etError:   eCls := 'Error';
              etWarning: eCls := 'Warn';
              etInfo:    eCls := 'Info';
              etReport:  eCls := 'Report';
              etDebug:   eCls := 'Debug';
            else
              Continue;
            end;

            // 로컬 DB 삽입
            if LocalConn.Connected then
            begin
              try
                LocalQry.SQL.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
                                     'VALUES (:evtime, :evcls, :evsrc, :evrem)';
                LocalQry.ParamByName('evtime').AsDateTime := LogItem.Timestamp;
                LocalQry.ParamByName('evcls').AsString := eCls;
                LocalQry.ParamByName('evsrc').AsString := LogItem.Source;
                LocalQry.ParamByName('evrem').AsString := Copy(LogItem.Message, 1, MAX_EVREM_LEN);
                LocalQry.ExecSQL;
              except
                on E: Exception do
                  Dm.FileLogger.WriteLog_Direct(etError, 'DbLogThread', 'Local Db Error', E.Message);
              end;
            end;

            // 원격 DB 삽입
            if RemoteConn.Connected then
            begin
              try
                RemoteQry.SQL.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
                                      'VALUES (:evtime, :evcls, :evsrc, :evrem)';
                RemoteQry.ParamByName('evtime').AsDateTime := LogItem.Timestamp;
                RemoteQry.ParamByName('evcls').AsString := eCls;
                RemoteQry.ParamByName('evsrc').AsString := LogItem.Source;
                RemoteQry.ParamByName('evrem').AsString := Copy(LogItem.Message, 1, MAX_EVREM_LEN);
                RemoteQry.ExecSQL;
              except
                on E: Exception do
                  Dm.FileLogger.WriteLog_Direct(etError, 'DbLogThread', 'Remote Db Error', E.Message);
              end;
            end;
          end;
          Sleep(10); // CPU 사용량 감소
        end;
      finally
        LocalQry.Free;
        RemoteQry.Free;
        LocalConn.Free;
        RemoteConn.Free;
      end;
    end);
  FDbLogThread.FreeOnTerminate := False;
  FDbLogThread.Start;
end;

constructor TMainF.Create(AOwner: TComponent);
begin
  inherited;
  FLogBuffer := TList<TLogEvent>.Create;

end;

destructor TMainF.Destroy;
var
  LogItem : TLogEvent;
begin
  if Assigned(FDbLogThread) then
  begin
    FDbLogThread.Terminate;
//    FDbLogQueue.PushItem(TLogEvent.Create(etInfo, 'MainF', 'Shutting down', ''));
    FDbLogQueue.PushItem(TLogEvent.Create(etExit, '', '', ''));  // 종료 신호
    while FDbLogQueue.QueueSize > 0 do
      FDbLogQueue.PopItem(LogItem); // 큐 비우기
    FDbLogThread.WaitFor;
    FreeAndNil(FDbLogThread);    // 먼저 해제
    FreeAndNil(FDbLogQueue);
  end;

// 매니저 쓰레드 종료
  if Assigned(FTh_Manager) then
  begin
    FTh_Manager.Terminate;
    FTh_Manager := nil;
  end;

  FreeAndNil(FLogBuffer);
  FreeAndNil(CSLock);
  FreeAndNil(Dm);

  inherited;
end;

procedure TMainF.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if BtnStop.Enabled = False then
    BtnStopClick(BtnStop);
end;

procedure TMainF.FormCreate(Sender: TObject);
var
  I: Integer;
  DispMsg : string;
begin
  Self.Caption := '히트펌프 모니터링 시스템 Ver ' + GetFileVersionString;
  EdId.Text := GetLastLoginID;

  Application.OnException := MySilentException;        // 예외창 방지
  Application.ProcessMessages;

  if not IsValidEnvironment then
  begin
    DispMsg := '이 프로그램은 1920x1080 이상의 해상도, 100% 배율(96 DPI) 환경에서만 실행됩니다.';
    LogEvent_Direct(etError, 'MainF', '해상도, 화면비율 오류', '');
    MessageDlg(DispMsg, mtError, [mbOK], 0);

    Application.Terminate;
    Exit;
  end;

  if not ConnLOk then
  begin
    LogEvent_Direct(etError, 'MainF', ConnLMsg, '');
    MessageDlg(ConnLMsg, mtError, [mbOK], 0);
    Halt(1);
  end;

  if not ConnROk then
  begin
    LogEvent_Direct(etError, 'MainF', ConnRMsg, '');
    MessageDlg(ConnRMsg, mtError, [mbOK], 0);
  end;

  if ConnLOk and ConnROk then
    InitDbLogThread
  else
    Dm.FileLogger.WriteLog_Direct(etError, 'MainF', 'DB 연결 실패로 로그 스레드 시작 불가', '');


  PnTop.Visible  := False;
  PnLeft.Visible := False;
  PnRight.Visible:= False;
  Timer1.Enabled := False;

  ESel := 1;
  TSel := 1;

  PnIntro.Align  := alClient;
  ImgIntro.Align := alClient;

  for I := 0 to MaxLines - 1 do
  begin
    MessageLabels[I] := TLabel.Create(Self);
    with MessageLabels[I] do
    begin
      Parent := PnIntro;
      Left := 1500;
      Top := I * 20 + 160;
      Caption := '';
      Font.Color := clWhite;
      Font.Size := 9;
      Font.Name := '굴림';
    end;
  end;

// TListView 초기화
  ListViewLog.ViewStyle := vsReport;
  ListViewLog.OwnerData := True;          // 가상 데이터 모드 활성화
  ListViewLog.OnData := ListViewLogData;  // 데이터 제공 이벤트 연결
  ListViewLog.OnCustomDrawItem := ListViewLogCustomDrawItem;
  ListViewLog.MultiSelect := True;        // 다중 선택 활성화
  ListViewLog.RowSelect := True;          // 전체 행 선택 활성화
  ListViewLog.ClearSelection;             // 초기 선택 해제

  with ListViewLog.Columns.Add do
  begin
    Caption := 'Timestamp';
    Width := 170;
  end;
  with ListViewLog.Columns.Add do
  begin
    Caption := 'Type';
    Width := 100;
  end;
  with ListViewLog.Columns.Add do
  begin
    Caption := 'Source';
    Width := 120;
  end;
  with ListViewLog.Columns.Add do
  begin
    Caption := 'Message';
    Width := 700;
  end;
  with ListViewLog.Columns.Add do
  begin
    Caption := 'Data';
    Width := 300;
  end;

  ListViewLog.DoubleBuffered := True; // 깜빡임 방지

  Timer3M.Interval := 180000; // 1분 간격
  Timer3M.Enabled  := True;

  FFirstShow := True;
end;

procedure TMainF.FormActivate(Sender: TObject);
begin
  if not FFirstShow then exit;

//=====================================  Message Display
  PnRight.Align := alClient;
  CSLock := TCriticalSection.Create;

  AddMessage('Setup Looger... [' + ExtractFilePath(ParamStr(0)) + 'log]');
  Sleep(50);

  AddMessage('Loading IP Address Infomation... ');
  Application.ProcessMessages;
  Dm.LoadIPInfo;           // LoadIPInfo 호출
  Sleep(50);


  // LoadSensors 호출 및 에러 처리
  try
    // 센서 정보 로드
    AddMessage('Loading Sensors...');
    Dm.LoadSensors;        // LoadSensors 호출
    Dm.InitTempIpIndexMap;
    AddResultMessage('Success!!');
    Sleep(50);
  except
    on E: Exception do
    begin
      ShowMessage('센서 로드 중 오류 발생: ' + E.Message);
      LogEvent_Direct(etError, 'MainF', 'Sensor Load Error: ' + E.Message, '');
      Application.Terminate; // 프로그램 종료
      Exit;
    end;
  end;

  // Menu 구성
  try
    AddMessage('Build Menu... ');
    Dm.SetMenuInfo;
    MkMenu;
    AddResultMessage('Success!!');
    Sleep(50);
  except
    on E: Exception do
    begin
      ShowMessage('Menu 구성중오류 발생: ' + E.Message);
      LogEvent_Direct(etError, 'MainF', 'Menu Build Error: ' + E.Message, '');
      Application.Terminate; // 프로그램 종료
      Exit;
    end;
  end;

//  PanelClick(MenuPArr[201]);
//  PnRight.ActiveCardIndex := 1;

  FTh_Manager := nil;
  FIsManuallyStopped := True; // 초기 상태: 스레드 미시작

  BtnStart.Enabled := True;
  BtnStop.Enabled  := False;
  Application.ProcessMessages;

  AddMessage('Prepare Environment for Threads... ');
  Application.ProcessMessages;
  Sleep(50);
  AddResultMessage('OK!');

  Timer1.Enabled := False; // 최초 동작 시 타이머 비활성화

  PanelNetErr.Visible := False;
  PanelDataErr.Visible := False;
//=====================================  Message Display

//  LogEvent_Direct(etInfo, 'MainF', 'Start Data Gathering Process..', '');

  EdId.Visible := True;
  EdPw.Visible := True;
  EdId.Enabled := True;
  EdPw.Enabled := True;
  BtnLogin.Visible := True;
  BtnLogin.Enabled := True;

  EdPw.SetFocus;

  PanelClick(MenuCGrp[1][0]);

  FFirstShow := False;

end;

procedure TMainF.BtnLogInClick(Sender: TObject);
var
  uCls : string;
begin
//======================

{  PnIntro.Visible := False;

  PnLeft.Align := alLeft;
  PnTop.Visible  := True;
  PnLeft.Visible := True;
  PnRight.Visible:= True;

  Timer1.Enabled := False; }
//  Exit;

{  EdId.Text := 'soluwins';
  EdPw.Text := 'swins!@';
  CUser.UId  := '';
  CUser.UPw  := '';
  CUser.UCls := '';
}
//======================

  EdId.Text := 'soluwins';
  EdPw.Text := 'swins!@';

  if EdId.Text = '' then
  begin
    EdId.SetFocus;
    Exit;
  end;

  if EdPw.Text = '' then
  begin
    EdPw.SetFocus;
    Exit;
  end;

  if IdPwCheck(uCls, EdId.Text, EdPw.Text) then
  begin
    PnIntro.Visible := False;

    PnLeft.Align := alLeft;
    PnTop.Visible  := True;
    PnLeft.Visible := True;
    PnRight.Visible:= True;

    Timer1.Enabled := False;

    SaveLastLogin(EdId.Text);

    if uCls <> 'S' then
      Arr_MenuPI[7].Visible := False;

    if EDataF = nil then Application.CreateForm(TEDataF, EDataF);
    if TDataF = nil then Application.CreateForm(TTDataF, TDataF);

    DispMenu;
    Exit;
  end
  else
  begin
    ShowMessage('ID 또는 비번이 잘못 입력 되었습니다!!');
    inc(TryCnt);
  end;

  if TryCnt >= 3 then
  begin
    ShowMessage('ID 또는 비번 불일치가 3회 초과 되었습니다!!');
    Sleep(2000);

    BtnLogIn.Enabled := False;
    Application.Terminate;
    Exit;
  end;

end;

procedure TMainF.BtnFstClick(Sender: TObject);
begin
  CSLock.Acquire; // 스레드 동기화
  try
    ListViewLog.Items.BeginUpdate; // UI 갱신 중지
    try
      if ListViewLog.Items.Count > 0 then
      begin
        ListViewLog.Selected := ListViewLog.Items[0]; // 맨 처음 항목 선택
        ListViewLog.Selected.MakeVisible(False); // 선택 항목 보이게
      end;
    finally
      ListViewLog.Items.EndUpdate; // UI 갱신 재개
    end;
  finally
    CSLock.Release;
  end;
end;

procedure TMainF.BtnLstClick(Sender: TObject);
begin
  CSLock.Acquire;
  try
    ListViewLog.Items.BeginUpdate;
    try
      if ListViewLog.Items.Count > 0 then
      begin
        ListViewLog.ClearSelection; // 기존 선택 해제
        ListViewLog.Selected := ListViewLog.Items[ListViewLog.Items.Count - 1]; // 마지막 항목 선택
        ListViewLog.ScrollToBottom; // TListViewHelper의 Scro
      end;
    finally
      ListViewLog.Items.EndUpdate;
    end;
  finally
    CSLock.Release;
  end;
end;

procedure TMainF.SaveLastLogin(const UserID: string);
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(Dm.GetSettingsIniPath);
  try
    Ini.WriteString('LastLogin', 'UserID', UserID);
  finally
    Ini.Free;
  end;
end;

function TMainF.GetLastLoginID: string;
var
  Ini: TIniFile;
begin
  result := '';

  Ini := TIniFile.Create(Dm.GetSettingsIniPath);
  try
    Result := Ini.ReadString('LastLogin', 'UserID', '');
  finally
    Ini.Free;
  end;
end;

Function TMainF.IDPwCheck(var sCls: string; sId, sPw : string):Boolean;
begin
  result := false;

  with Dm.QryG do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM ausr ');
    Sql.Add('WHERE uid = :uid AND upw = :upw ');
    ParamByName('uid').AsString := sId;
    ParamByName('upw').AsString := sPw;
    Open;
  end;

  sCls := '';

  if Dm.QryG.RecordCount > 0 then
  begin
    sCls := Dm.QryG.FieldByName('ucls').AsString;
    result := true;
  end;

  CUser.UId  := Dm.QryG.FieldByName('uid').AsString;
  CUser.UPw  := Dm.QryG.FieldByName('upw').AsString;
  CUser.UCls := Dm.QryG.FieldByName('ucls').AsString;

end;


procedure TMainF.FormShow(Sender: TObject);
begin
  if not FFirstShow then exit;

end;


procedure TMainF.AddMessage(const Msg: string);
var
  I: Integer;
begin
  // 위로 한 줄씩 올리기
  for I := 0 to MaxLines - 2 do
    MessageLabels[I].Caption := MessageLabels[I + 1].Caption;

  // 마지막 줄에 새 메시지 표시
  MessageLabels[MaxLines - 1].Caption := Msg;
end;

procedure TMainF.AddResultMessage(const Msg: string);
var
  I: Integer;
begin
  // 마지막 줄에 새 메시지 추가
  MessageLabels[MaxLines - 1].Caption := MessageLabels[MaxLines - 1].Caption + ' ' + Msg;
end;



procedure TMainF.FormDestroy(Sender: TObject);
begin
{  if Assigned(FTh_Manager) then
  begin
    FTh_Manager.Terminate;
    FTh_Manager := nil;
  end;

//  FFileLogger.Free;
  CSLock.Free;
  Dm.Free; }
end;


procedure TMainF.MkMenu;
var
  i, j, k: integer;
  SubMenu: TArrMenu;
  LabelCaption, BldSeq, SensorCode, SensorSeq, EquipNo : string;
begin
  SetLength(MenuPArr, Length(Arr_MenuPI));
  SetLength(MenuCGrp, Length(Arr_MenuPI)); // 하위메뉴 크기 설정

  for i := Low(MenuPArr) to High(MenuPArr) do
  begin
    MenuPArr[i] := TMenuPn.Create(Self);
    MenuPArr[i].Parent := ScrollBox;
    MenuPArr[i].Tag := i + 1;

    MenuPArr[i].OnClick := PanelClick; // 사용자 정의 클릭 이벤트 연결
    MenuPArr[i].LabelCaption := Arr_MenuPI[i].Caption;

    MenuPArr[i].SetSubMenuCnt(Arr_MenuPI[i].SubCount);
    MenuPArr[i].Opened := False;
    MenuPArr[i].OnArrowClick := MenuPArrowClick; // 이벤트 핸들러 연결

    case i of
{      0:
        begin
          MenuPArr[i].SetOnImage('ENERGY32_PNG');
          MenuPArr[i].SetOffImage('ENERGY32_PNG');
        end; }
      1:
        begin
          MenuPArr[i].SetOnImage('ELECTRIC2_PNG');
          MenuPArr[i].SetOffImage('ELECTRIC2_PNG');
        end;
{      2:
        begin
          MenuPArr[i].SetOnImage('THERMOMETER_PNG');
          MenuPArr[i].SetOffImage('THERMOMETER_PNG');
        end;
      3:
        begin
          MenuPArr[i].SetOnImage('PIPE32_PNG');
          MenuPArr[i].SetOffImage('PIPE32_PNG');
        end;}
      4:
        begin
          MenuPArr[i].SetOnImage('MACHINE32_PNG');
          MenuPArr[i].SetOffImage('MACHINE32_PNG');
        end;
      5:
        begin
          MenuPArr[i].SetOnImage('EVENT32_PNG');
          MenuPArr[i].SetOffImage('EVENT32_PNG');
        end;
      6:
        begin
          MenuPArr[i].SetOnImage('SETTING32_PNG');
          MenuPArr[i].SetOffImage('SETTING32_PNG');
        end;
      7:
        begin
          MenuPArr[i].SetOnImage('ADMIN32_PNG');
          MenuPArr[i].SetOffImage('ADMIN32_PNG');
        end;
    end;

    SubMenu := MenuCGrp[i];
    SetLength(MenuCGrp[i], Arr_MenuPI[i].SubCount); // 하위메뉴 원소별 크기 설정

// 201~ : 전력센서, 501~ : 시설장치

    if Length(MenuCGrp[i]) > 0 then
    begin

      if (i = 1) then                               // 전력센서 하부메뉴 구성
      begin
        k := 1; // For SensorSeq
        MenuPArr[i].Opened := True;

        for j := Low(MenuCGrp[i]) to High(MenuCGrp[i]) do
        begin
          LabelCaption := GrpIMenuC[i].ArrIMenuC[j].Caption;
          BldSeq       := BUILD_SEQ; // MenuPArr[i].BldSeq;       // 건물 순서
          SensorCode   := '02';                     // 센서 종류
          SensorSeq    := Format('%3.3d', [k]);     // 센서 순서
          inc(k);

          MenuCGrp[i][j] := TMenuPn.Create(Self);
          MenuCGrp[i][j].Parent := ScrollBox;
          MenuCGrp[i][j].LabelCaption := LabelCaption;
          MenuCGrp[i][j].BldSeq       := BldSeq;
          MenuCGrp[i][j].SensorCode   := SensorCode;
          MenuCGrp[i][j].SensorSeq    := SensorSeq;
          MenuCGrp[i][j].Tag_Id := 't' + BldSeq + SensorCode + SensorSeq;

          MenuCGrp[i][j].Tag := 100 * (i + 1) + (j + 1);
          MenuCGrp[i][j].MenuLevel := 2;

          MenuCGrp[i][j].OnClick := PanelClick;     // 사용자 정의 클릭 이벤트 연결
        end;

      end
      else if (i = 4) then                          // 시설 장치 하부메뉴 구성
      begin
        MenuPArr[i].Opened := True;

        for j := Low(MenuCGrp[i]) to High(MenuCGrp[i]) do
        begin
          LabelCaption := GrpIMenuC[i].ArrIMenuC[j].Caption;
          if not Dm.EquipMap.TryGetValue(LabelCaption, EquipNo) then
          begin
          //  ShowMessage('히트펌프를 찾을 수 없습니다.');
             EquipNo := '';
          end;

          MenuCGrp[i][j] := TMenuPn.Create(Self);
          MenuCGrp[i][j].Parent := ScrollBox;
          MenuCGrp[i][j].LabelCaption := LabelCaption;
          MenuCGrp[i][j].EquipNo      := EquipNo;

          MenuCGrp[i][j].Tag := 100 * (i + 1) + (j + 1);
          MenuCGrp[i][j].MenuLevel := 2;

          MenuCGrp[i][j].OnClick   := PanelClick; // 사용자 정의 클릭 이벤트 연결
        end;

      end;

    end;

  end;

//  DispMenu;
end;

procedure TMainF.DispMenu;
var
  i, j: integer;
  sPos: integer;
  SubMenu: TArrMenu;
begin
  sPos := 3;

  for i := Low(MenuPArr) to High(MenuPArr) do
  begin
    if Arr_MenuPI[i].Visible = False then
       Continue;

    if i > 0 then
      sPos := sPos + 5;

    MenuPArr[i].Left := 5;
    MenuPArr[i].Top := sPos;
    sPos := sPos + (MenuPArr[i].Height);

    MenuPArr[i].BringToFront;

    SubMenu := MenuCGrp[i];
    if (Length(MenuCGrp[i]) > 0) then
    begin
      for j := Low(MenuCGrp[i]) to High(MenuCGrp[i]) do
      begin
        if MenuPArr[i].Opened then
        begin
          MenuCGrp[i][j].Visible := True;
          MenuCGrp[i][j].Left := 5;
          sPos := sPos + 3;
          MenuCGrp[i][j].Top := sPos;
          sPos := sPos + (MenuCGrp[i][j].Height);

          MenuCGrp[i][j].BringToFront;
        end
        else
          MenuCGrp[i][j].Visible := False;
      end;
    end;
  end;
end;

procedure TMainF.EdPwKeyPress(Sender: TObject; var Key: Char);
begin
  if (Key = #13) then begin
     if (EdId.Text = '') then  EdPw.SetFocus
     else if (EdId.Text <> '') and (EdPw.Text <> '') then BtnLoginClick(BtnLogin);
  end;
end;

procedure TMainF.MenuPArrowClick(Sender: TObject);
begin
  DispMenu;
end;

procedure TMainF.PanelClick(Sender: TObject);
var
  i, j, MenuNo, i1, j1, k: integer;
  iPar, iSub: integer;
  ColorValue: TColor;
begin
  // ShowMessage('Panel Clicked: ' + MenuPArr[0].Text);
  k := TMenuPn(Sender).Tag;
  if (k < 100) then
  begin
    i1 := k - 1;
    j1 := -1;
  end
  else
  begin
    i1 := (k div 100) - 1;
    j1 := (k mod 100) - 1;
  end;

  with SelMenu do
  begin
    MenuPn := TMenuPn(Sender);
    Par := i1;
    Chd := j1;
  end;

  for i := Low(MenuPArr) to High(MenuPArr) do
  begin
    MenuPArr[i].Color := clCream;

    for j := Low(MenuCGrp[i]) to High(MenuCGrp[i]) do
      MenuCGrp[i][j].Color := clCream;
  end;

  MenuNo := TMenuPn(Sender).Tag;

  if MenuNo  < 100 then
    TMenuPn(Sender).Color := $EABD86; //$BF941B;

  if MenuNo = 2 then MenuNo := MenuNo * 100 + TSel;
  if MenuNo = 5 then MenuNo := MenuNo * 100 + ESel;

  case MenuNo of
    1 : PnRight.ActiveCardIndex := 1;
    2 : PnRight.ActiveCardIndex := 2;
    3 : PnRight.ActiveCardIndex := 3;
    4 : PnRight.ActiveCardIndex := 4;
    5 : PnRight.ActiveCardIndex := 5;
    8 : PnRight.ActiveCardIndex := 0;
    //이벤트
    6:
      begin
        Application.CreateForm(TEventF, EventF);
        EventF.Left := 245;
        EventF.Top := 90;

        try
          EventF.ShowModal;
        finally
          EventF.Free;
        end;
      end;
    // 설정
    7:
      begin
        Application.CreateForm(TSetF, SetF);
        SetF.Left := 245;
        SetF.Top := 90;

        try
          SetF.ShowModal;
        finally
          SetF.Free;
        end;

      end;

    else begin
      i1 := MenuNo div 100 - 1;
      j1 := MenuNo mod 100 - 1;
      MenuPArr[i1].Color := $EABD86; //$BF941B;
      MenuCGrp[i1][j1].Color := $21E0EF;

      with SelMenu do
      begin
        MenuPn := MenuCGrp[i1][j1];
        Par := i1;
        Chd := j1;
      end;


      if (MenuNo div 100 = 2) then      // 전력센서 child
      begin
        PnRight.ActiveCardIndex := 6;
        TSel := MenuNo mod 100;

        if EDataF = nil then Application.CreateForm(TEDataF, EDataF);
        EDataF.CurTbl := SelMenu.MenuPn.Tag_Id;

        EDataF.Parent := Cd5_Elec;
        EDataF.Align  := alClient;
        EDataF.BorderStyle := bsNone;
        EDataF.Show;
        EDataF.Label1.Caption := 'CardName :' + TMenuPn(Sender).LabelCaption;
        EDataF.LblSensor.Caption := MenuCGrp[i1][j1].LabelCaption; // TMenuPn(Sender).LabelCaption;
        EDataF.LblBld.Caption := MenuPArr[SelMenu.Par].LabelCaption;

        EDataF.Label9.Caption := EDataF.CurTbl;

        EDataF.SelectData(strtoint(TMenuPn(Sender).SensorSeq), EDataF.CurTbl );
        EDataF.PnCsvTop.Caption := '  ' + SelMenu.MenuPn.LabelCaption + ' (Save to CSV)';

//        EDataF.TimerDispTimer(EdataF.TimerDisp);
        EDataF.SetupChart;
      end
      else if (MenuNo div 100 = 5) then      // 온도센서 child
      begin
        PnRight.ActiveCardIndex := 7;
        ESel := MenuNo mod 100;

        if TDataF = nil then Application.CreateForm(TTDataF, TDataF);

        TDataF.Parent := Cd5_Temp;
        TDataF.Align := alClient;
        TDataF.BorderStyle := bsNone;

        TDataF.LbEquip.Caption := MenuCGrp[i1][j1].LabelCaption;  //SelMenu.MenuPn.LabelCaption;
        TDataF.LblBld.Caption  := MenuPArr[SelMenu.Par].LabelCaption;
        TDataF.Show;

        TDataF.Set_Equip(SelMenu.MenuPn.EquipNo); //(TMenuPn(Sender).EquipNo);
        TDataF.PnCsvTop.Caption := '  ' + SelMenu.MenuPn.LabelCaption + ' (Save to CSV)';

        TDataF.SetupChart;

        if TDataF.TCardPn.ActiveCardIndex = 1 then
          TDataF.Set_DbgColor(TMenuPn(Sender).EquipNo);

      end
      else PnRight.ActiveCardIndex := 0;
    end;
  end;

end;

procedure TMainF.BtnStartClick(Sender: TObject);
begin
 //  WaitUntilNextCycle(Dm.CycleInterval div (60 * 1000));

  FIsManuallyStopped := False; // 스레드 시작: 자동 복구 가능 상태로 전환

  BtnStart.Enabled := False;
  BtnStop.Enabled  := True;

  EDataF.CleanMemTbl;
  TDataF.CleanMemTbl;

  if not Assigned(FTh_Manager) then
  begin
    FTh_Manager := TTh_Manager.Create(Self, LogEvent, 60000); // 1분 간격
    FTh_Manager.Start;
  end;

  LogEvent_Direct(etInfo, 'MainF', 'Thread Manager Start', '');
end;

procedure TMainF.WaitUntilNextCycle(IntervalMinutes: Integer);
var
  NextTime: TDateTime;
  WaitMs: Integer;
begin
  NextTime := GetNextCycleTime(IntervalMinutes);
  WaitMs := MillisecondsBetween(Now, NextTime);

  if WaitMs > 0 then
  begin
    LogEvent_Direct(etInfo, 'MainF', 'Wating(mSec) :', inttostr(WaitMs));
    Sleep(WaitMs);
  end;
end;

function TMainF.GetNextCycleTime(IntervalMinutes: Integer): TDateTime;
var
  NowTime: TDateTime;
  CurrentMinutes, Remainder, AddMinutes: Integer;
begin
  NowTime := Now;
  CurrentMinutes := MinuteOf(NowTime);
  Remainder := CurrentMinutes mod IntervalMinutes;

  AddMinutes := IntervalMinutes - Remainder;
  Result := IncMinute(Trunc(NowTime) + EncodeTime(HourOf(NowTime), CurrentMinutes, 0, 0), AddMinutes);
end;

procedure TMainF.BtnStopClick(Sender: TObject);
begin

  if Assigned(FTh_Manager) then
  begin
    FTh_Manager.Terminate;
    FTh_Manager := nil; // FreeOnTerminate가 True
    LogEvent_Direct(etData, 'MainF', '스레드 매니저 종료됨', '');
  end;

  FIsManuallyStopped := True;
  StopThreadsAndWaitForQueues;

  BtnStart.Enabled := True;
  BtnStop.Enabled := False;

  Timer1.Enabled := False;
end;

procedure TMainF.BtnClearClick(Sender: TObject);
begin

  CSLock.Acquire;                   // 스레드 동기화
  try
    ListViewLog.Items.BeginUpdate;  // UI 갱신 중지
    try
      FLogBuffer.Clear;             // 로그 버퍼 지우기
      ListViewLog.Items.Clear;      // TListView의 모든 아이템 제거
    finally
      ListViewLog.Items.EndUpdate;  // UI 갱신 재개
    end;
  finally
    CSLock.Release;
  end;

end;

procedure TMainF.PreventIdleByMouseMovement;
var
  pt: TPoint;
begin
  GetCursorPos(pt);
  SetCursorPos(pt.X + 1, pt.Y);  // 오른쪽으로 1픽셀 이동
  Sleep(10);
  SetCursorPos(pt.X, pt.Y);      // 원래 위치로 복귀
end;

procedure TMainF.Timer3MTimer(Sender: TObject);
begin
  PreventIdleByMouseMovement;         // 마우스 움직임
//  SimulateKeyPress;                   // 키 입력
//  PreventSleepAndScreenSaver;         // 화면 꺼짐/잠금 방지
end;

procedure TMainF.TimerLogTimer(Sender: TObject);
begin
//  Application.ProcessMessages;
  UpdateListViewLog(False);
end;

procedure TMainF.Timer1Timer(Sender: TObject);
begin
{  if Assigned(FTh_EcPhWorker) then
  begin
    FTh_EcPhWorker.TriggerCycle(Now);
    LogEvent_Direct(etReport, 'MainF', 'EcPhWorker periodic cycle triggered.', '');
  end;

  if Assigned(FTh_TempWorker) then
  begin
    FTh_TempWorker.TriggerCycle(Now);
    LogEvent_Direct(etReport, 'MainF', 'TempWorker periodic cycle triggered.', '');
  end;
}
{
  // 스레드가 강제 중지된 상태라면 자동 복구를 실행하지 않음
  if FIsManuallyStopped then
  begin
    Timer1.Enabled := False;
    Exit;
  end;

  if Dm.TcpErr_Cnt = 0 then
  begin
    Timer1.Enabled := False;
    BtnStartClick(nil);
  end;
}
end;

procedure TMainF.LogEvent_Direct(EvtType: TLogEventType; const Source, Msg, Data1: string);
var
  LogEvt: TLogEvent;
begin
  LogEvt := TLogEvent.Create(EvtType, Source, Msg, Data1);
  LogEvent(LogEvt);
  Event2Db(LogEvt);
end;

procedure TMainF.ListViewLogCustomDrawItem(Sender: TCustomListView;
  Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
begin
// Type 컬럼(Item.SubItems[0])에서 [ERROR] 확인
  if Pos('[ERROR]', Item.SubItems[0]) > 0 then
    Sender.Canvas.Font.Color := clRed // ERROR 행은 빨간색
  else
    Sender.Canvas.Font.Color := clBlack; // 다른 행은 검정색
  DefaultDraw := True; // 기본 렌더링 유지
end;

procedure TMainF.ListViewLogData(Sender: TObject; Item: TListItem);
begin
if Item.Index >= FLogBuffer.Count then Exit;
  CSLock.Acquire;
  try
    Item.Caption := FormatDateTime('yyyy-mm-dd hh:nn:ss', FLogBuffer[Item.Index].Timestamp);
//    Item.SubItems.Add(FLogBuffer[Item.Index].EventType.ToString);
    Item.SubItems.Add(TLogEventTypeToString(FLogBuffer[Item.Index].EventType));
    Item.SubItems.Add(FLogBuffer[Item.Index].Source);
    Item.SubItems.Add(FLogBuffer[Item.Index].Message);
    Item.SubItems.Add(FLogBuffer[Item.Index].Data);
  finally
    CSLock.Release;
  end;
end;


procedure TMainF.ListViewLogKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
const
  VK_C = Ord('C');
  VK_A = Ord('A');
var
  ClipboardText: string;
  I: Integer;
  LogEvent: TLogEvent;
  LogLine: string;
begin
  // Ctrl+C 처리
  if (Key = VK_C) and (ssCtrl in Shift) then
  begin
    ClipboardText := '';

    CSLock.Acquire;
    try
      if ListViewLog.SelCount > 0 then
      begin
        for I := 0 to ListViewLog.Items.Count - 1 do
        begin
          if ListViewLog.Items[I].Selected and (I < FLogBuffer.Count) then
          begin
            LogEvent := FLogBuffer[I];
            LogLine := FormatDateTime('yyyy-mm-dd hh:nn:ss', LogEvent.Timestamp) + ' ' +
                      TLogEventTypeToString(LogEvent.EventType) + ' ' +
                      Format('%s: %s', [LogEvent.Source, LogEvent.Message]);
            if LogEvent.Data <> '' then
              LogLine := LogLine + ' - ' + LogEvent.Data;
            ClipboardText := ClipboardText + LogLine + sLineBreak;
          end;
        end;
      end
      else
      begin
        for I := 0 to FLogBuffer.Count - 1 do
        begin
          LogEvent := FLogBuffer[I];
          LogLine := FormatDateTime('yyyy-mm-dd hh:nn:ss', LogEvent.Timestamp) + ' ' +
                    TLogEventTypeToString(LogEvent.EventType) + ' ' +
                    Format('%s: %s', [LogEvent.Source, LogEvent.Message]);
          if LogEvent.Data <> '' then
            LogLine := LogLine + ' - ' + LogEvent.Data;
          ClipboardText := ClipboardText + LogLine + sLineBreak;
        end;
      end;
    finally
      CSLock.Release;
    end;

    if ClipboardText <> '' then
    begin
      Clipboard.AsText := ClipboardText;
      LogEvent_Direct(etInfo, 'MainF', 'Log entries copied to clipboard', '');
    end;

    Key := 0;
  end
  // Ctrl+A 처리 (모든 항목 선택)
  else if (Key = VK_A) and (ssCtrl in Shift) then
  begin
    ListViewLog.SelectAll;
    Key := 0;
  end;
end;

procedure TMainF.UpdateListViewLog(toBot: Boolean = True);
var
  LastVisibleIndex: Integer;
begin
  ListViewLog.Items.BeginUpdate;
  try
    ListViewLog.Items.Count := FLogBuffer.Count;
    if toBot then
      ListViewLog.ScrollToBottom
    else
    begin
      // 마지막 항목이 보이는지 확인
      LastVisibleIndex := ListViewLog.TopItem.Index + ListViewLog.VisibleRowCount - 1;
      if (ListViewLog.Items.Count - LastVisibleIndex) <= 5 then
        ListViewLog.ScrollToBottom; // 마지막 근처일 때만 스크롤
    end;
  finally
    ListViewLog.Items.EndUpdate;
  end;
end;

procedure TMainF.LogEvent(const LogEvent: TLogEvent);
var
  LogLine: string;
begin
  // 로그 메시지 구성
  LogLine := FormatDateTime('yyyy-mm-dd hh:nn:ss', LogEvent.Timestamp) + ' ';
  case LogEvent.EventType of
    etInfo:    LogLine := LogLine + '[INFO] ';
    etWarning: LogLine := LogLine + '[WARNING] ';
    etError:   LogLine := LogLine + '[ERROR] ';
    etData:    LogLine := LogLine + '[DATA] ';
    etReport:  LogLine := LogLine + '[REPORT] ';
    etDebug:   LogLine := LogLine + '[DEBUG] ';
  end;

  LogLine := LogLine + Format('%s: %s', [LogEvent.Source, LogEvent.Message]);
  if LogEvent.Data <> '' then
    LogLine := LogLine + ' - ' + LogEvent.Data;

  Dm.FileLogger.WriteLog(LogEvent);

  if LogEvent.EventType = etReport then exit;
  // UI 필터
//  if not (LogEvent.EventType in GlobalLogFilter) then
//    Exit;

  if LogEvent.EventType in [etError, etWarning, etInfo, etDebug] then  //etData,
  begin
  // TLogEvent를 FLogBuffer에 추가
  CSLock.Acquire;
  try
    FLogBuffer.Add(LogEvent);
    while FLogBuffer.Count > MAX_LOG_LINES do
      FLogBuffer.Delete(0);
  finally
    CSLock.Release;
  end;
  end;

  if LogEvent.EventType in [etError, etWarning, etInfo] then  //etData, etDebug
    Event2Db(LogEvent);


  TThread.Queue(nil, procedure
  begin
    // UI 업데이트
    UpdateListViewLog(True);
  end);
end;

procedure TMainF.Event2Db(const LogEvent: TLogEvent);
var
  eCls : string;
begin
  if LogEvent.EventType in [etData] then Exit;

  case LogEvent.EventType of
    etError:   eCls := 'Error';
    etWarning: eCls := 'Warn';
    etInfo:    eCls := 'Info';
//    etData:    eCls := 'Data';
    etReport:  eCls := 'Report';
  end;

  if Dm.Conn1.Connected then
  begin
    try
      Dm.QryEvL.Connection := Dm.Conn1;

      with Dm.QryEvL do
      begin
        Close;
        SQL.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
                    ' VALUES (:evtime, :evcls, :evsrc, :evrem) ';
        ParamByName('evtime').AsDateTime := LogEvent.Timestamp;
        ParamByName('evcls').AsString := eCls;
        ParamByName('evsrc').AsString := LogEvent.Source;
        ParamByName('evrem').AsString := LogEvent.Message;
        ExecSQL;
      end;
    Except
      on E: Exception do
        Dm.FileLogger.WriteLog_Direct(etError, 'MainF', 'Local Db Event record error', E.Message);
    end;
  end
  else
    Dm.FileLogger.WriteLog_Direct(etError, 'MainF', 'Local Db Not Connected', '');

  if Dm.Conn2.Connected then
  begin
    try
      Dm.QryEvR.Connection := Dm.Conn2;

      with Dm.QryEvR do
      begin
        Close;
        SQL.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
                    ' VALUES (:evtime, :evcls, :evsrc, :evrem) ';
        ParamByName('evtime').AsDateTime := LogEvent.Timestamp;
        ParamByName('evcls').AsString := eCls;
        ParamByName('evsrc').AsString := LogEvent.Source;
        ParamByName('evrem').AsString := LogEvent.Message;
        ExecSQL;
      end;
    Except
      on E: Exception do
        Dm.FileLogger.WriteLog_Direct(etError, 'MainF', 'Remote Db Event record error', E.Message);
    end;
  end
  else
    Dm.FileLogger.WriteLog_Direct(etError, 'MainF', 'Remote Db Not Connected', '');

end;

procedure TmainF.StopThreadsAndWaitForQueues;
var
  I: Integer;
  AllQueuesEmpty: Boolean;
  StartTime: TDateTime;
begin
  // 1. 큐 대기
  LogEvent_Direct(etInfo, 'MainF', 'Wait For all DataQueues Being Empty...', '');

  StartTime := Now;

  repeat
    AllQueuesEmpty := True;

    for I := Low(Dm.LQueElec) to High(Dm.LQueElec) do
      if Dm.LQueElec[I].QueueSize > 0 then
        AllQueuesEmpty := False;

    for I := Low(Dm.LQueTemp) to High(Dm.LQueTemp) do
      if Dm.LQueTemp[I].QueueSize > 0 then
        AllQueuesEmpty := False;

    for I := Low(Dm.LQueFlow) to High(Dm.LQueFlow) do
      if Dm.LQueFlow[I].QueueSize > 0 then
        AllQueuesEmpty := False;

    for I := Low(Dm.RQueElec) to High(Dm.RQueElec) do
      if Dm.RQueElec[I].QueueSize > 0 then
        AllQueuesEmpty := False;

    for I := Low(Dm.RQueTemp) to High(Dm.RQueTemp) do
      if Dm.RQueTemp[I].QueueSize > 0 then
        AllQueuesEmpty := False;

    for I := Low(Dm.RQueFlow) to High(Dm.RQueFlow) do
      if Dm.RQueFlow[I].QueueSize > 0 then
        AllQueuesEmpty := False;

    Application.ProcessMessages; // UI 응답성
    Sleep(100); // CPU 사용량 감소

    if SecondsBetween(Now, StartTime) > 30 then
    begin
      LogEvent_Direct(etWarning, 'MainF', 'Timeout waiting for DataQueues to empty!', '');

      Break;
    end;
  until AllQueuesEmpty;

  LogEvent_Direct(etInfo, 'MainF', 'All DataQueues are empty!', '');

end;

procedure TmainF.MySilentException(Sender: TObject; E: Exception);
begin
  // 아무 메시지도 띄우지 않음
  // 필요시 로그만 기록
  LogEvent_Direct(etError, 'MainF', 'Application Exception: ', E.Message);

end;


// Call Absent Zone
procedure TMainF.UpdateListViewLogFromRefresh;
begin
  ListViewLog.Items.BeginUpdate;
  try
    ListViewLog.Items.Count := FLogBuffer.Count;
    ListViewLog.ScrollToBottom;
  finally
    ListViewLog.Items.EndUpdate;
  end;
end;

procedure TMainF.PnNetErr(AVisible: Boolean);
begin
  PanelNetErr.Visible := AVisible;
end;

procedure TMainF.PnDataErr(AVisible: Boolean);
begin
  PanelDataErr.Visible := AVisible;
end;

// Call Absent Zone


end.
