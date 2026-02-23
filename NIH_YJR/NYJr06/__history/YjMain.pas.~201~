unit YjMain;

interface

uses
  CommonTypes, DtMdl, MenuPanel_YJ, Th_WorkTemp, Th_WorkEcPh, Th_Manager, Th_WriteEvent,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.ComCtrls, SyncObjs, Vcl.Buttons, Vcl.WinXPanels, Vcl.Imaging.pngimage,
  Vcl.Menus, DateUtils, DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  IniFiles, Winapi.CommCtrl, Vcl.Clipbrd, Math, System.Generics.Collections,
  MemTableDataEh, MemTableEh, DBGridEhGrouping, ToolCtrlsEh, DBGridEhToolCtrls,
  DynVarsEh, EhLibVCL, GridsEh, DBAxisGridsEh, DBGridEh, Vcl.DBCtrls;

const
  MaxLines = 12;
//  MAX_LOG_LINES = 1000;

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
    ImgTop: TImage;
    PanelDataErr: TPanel;
    PanelNetErr: TPanel;
    PnIntro: TPanel;
    PnRight: TCardPanel;
    PnTop: TPanel;
    Timer3M: TTimer;
    TimerLog: TTimer;
    DsEv: TUniDataSource;
    Dbg1: TDBGridEh;
    DbNav1: TDBNavigator;
    BtnSet: TBitBtn;
    Panel1: TPanel;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    LbGStart: TLabel;
    LbGEnd: TLabel;
    LbGDur: TLabel;
    LbGNext: TLabel;
    LbGSta: TLabel;
    Timer1: TTimer;
    BtnCls: TBitBtn;
    LbTime: TLabel;
    Label5: TLabel;
    MemTbl: TMemTableEh;
    procedure FormCreate(Sender: TObject);
    procedure BtnStartClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnLogInClick(Sender: TObject);
    procedure EdPwKeyPress(Sender: TObject; var Key: Char);
    procedure Timer3MTimer(Sender: TObject);
    procedure TimerLogTimer(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Dbg1GetCellParams(Sender: TObject; Column: TColumnEh;
      AFont: TFont; var Background: TColor; State: TGridDrawState);
    procedure Timer1Timer(Sender: TObject);
    procedure BtnSetClick(Sender: TObject);
    procedure BtnClsClick(Sender: TObject);
    procedure MemTblAfterScroll(DataSet: TDataSet);
    procedure Dbg1Exit(Sender: TObject);
    procedure FormDestroy(Sender: TObject);

  private
    FTh_Manager: TTh_Manager;
    FDbLogThread: TTh_WriteEvent;

    MenuPn: TMenuPn;                  // 클래스 변수로 선언

    FFirstShow: Boolean;
    MessageLabels: array[0..MaxLines - 1] of TLabel;
    ESel, TSel : integer;             // Selected Submenu

    FQueueWaitRunning: Boolean;

    FLastMaxLogID  : Int64;
    FLastCleanup   : TDateTime;
    FUserActivelyScrolling: Boolean; // 사용자 조작 상태 플래그
    FSkippingScrollEvent: Boolean;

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

    procedure LoadInitialData;
    procedure LoadNewRecords;
    procedure CleanupOldRecords;


  public
    FIsManuallyStopped: Boolean;  // BtnStop으로 강제 중지되었는지 추적
    SelMenu: TSelMenu;
    CUser: TUserInfo;
    FDbLogQueue: TLogEventQueue;
    FLoadNewCount: Integer;

    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LogEvent_Direct(EvtType: TLogEventType; const Source, Msg, Data1: string);

    procedure PnNetErr(AVisible: Boolean);    // Absent Call
    procedure PnDataErr(AVisible: Boolean);   // Absent Call

    procedure UpdateCycleSummary(const GStart , GEnd, GDur, GNext: Double; GSta : string);

  end;

var
  MainF: TMainF;
  CSLock: TCriticalSection;
  CalcCnt : integer;

implementation

{$R *.dfm}
uses
  System.TypInfo, Events, Settings, Reports, FileLogger;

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

constructor TMainF.Create(AOwner: TComponent);
begin
  inherited;

end;

procedure TMainF.Dbg1GetCellParams(Sender: TObject; Column: TColumnEh;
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

destructor TMainF.Destroy;
begin
// 매니저 쓰레드 종료
  if Assigned(FTh_Manager) then
  begin
    FTh_Manager.Terminate;
    FTh_Manager := nil;
  end;

  if Assigned(FDbLogThread) then
  begin
    FDbLogQueue.PushItem(TLogEvent.Create(etExit, '', '', ''));  // 종료 신호
    FDbLogThread.WaitFor; // 더 이상 큐에 데이터 없음
    FreeAndNil(FDbLogThread);
    FreeAndNil(FDbLogQueue);
  end;

//  FreeAndNil(FLogBuffer);
  FreeAndNil(CSLock);
  FreeAndNil(Dm);

  inherited;
end;

procedure TMainF.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if BtnStop.Enabled = False then
    BtnStopClick(BtnStop);
end;

procedure TMainF.FormDestroy(Sender: TObject);
begin
  FinalizeGlobalSync;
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
  begin
    FDbLogQueue := TLogEventQueue.Create;
    FDbLogThread := TTh_WriteEvent.Create(FDbLogQueue);
    FDbLogThread.Start;
  end
  else
    Dm.FileLogger.WriteLog_Direct(etError, 'MainF', 'DB 연결 실패로 로그 스레드 시작 불가', '');

  LbTime.Caption := '';  LbGStart.Caption:= '';  LbGEnd.Caption := '';
  LbGDur.Caption := '';  LbGNext.Caption := '';  LbGSta.Caption := '';

  PnTop.Visible  := False;
  PnRight.Visible:= False;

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

  Timer3M.Interval := 180000; // 1분 간격
  Timer3M.Enabled  := True;

  TimerLog.Interval := 3000;
  FUserActivelyScrolling := False;
  FLoadNewCount := 0;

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

  AddMessage('Get event records... ');
  Application.ProcessMessages;

  LoadInitialData;

  AddResultMessage('OK!');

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

  FFirstShow := False;
end;

procedure TMainF.BtnClsClick(Sender: TObject);
begin
  Close;
end;

procedure TMainF.BtnLogInClick(Sender: TObject);
var
  uCls : string;
begin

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

    PnTop.Visible  := True;
    PnRight.Visible:= True;

    SaveLastLogin(EdId.Text);

    if uCls <> 'S' then
      Arr_MenuPI[7].Visible := False;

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
  for I := 0 to MaxLines - 2 do
    MessageLabels[I].Caption := MessageLabels[I + 1].Caption;

  MessageLabels[MaxLines - 1].Caption := Msg;
end;

procedure TMainF.AddResultMessage(const Msg: string);
begin
  // 마지막 줄에 새 메시지 추가
  MessageLabels[MaxLines - 1].Caption := MessageLabels[MaxLines - 1].Caption + ' ' + Msg;
end;

procedure TMainF.EdPwKeyPress(Sender: TObject; var Key: Char);
begin
  if (Key = #13) then begin
     if (EdId.Text = '') then  EdPw.SetFocus
     else if (EdId.Text <> '') and (EdPw.Text <> '') then BtnLoginClick(BtnLogin);
  end;
end;

procedure TMainF.BtnSetClick(Sender: TObject);
begin
  Application.CreateForm(TSetF, SetF);
  SetF.Left := 260;
  SetF.Top := 90;

  try
    SetF.ShowModal;
  finally
    SetF.Free;
  end;
end;

Procedure TMainF.BtnStartClick(Sender: TObject);
begin
  FIsManuallyStopped := False; // 스레드 시작: 자동 복구 가능 상태로 전환

  BtnStart.Enabled := False;
  BtnStop.Enabled  := True;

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
//  LogEvent_Direct(etInfo, 'MainF', 'BtnStopClick 호출됨', '');  // 로그로 감시
  BtnStop.Enabled := False;  // 중복 방지

  if Assigned(FTh_Manager) then
  begin
    FTh_Manager.Terminate;
    FTh_Manager := nil; // FreeOnTerminate가 True
    LogEvent_Direct(etData, 'MainF', '스레드 매니저 종료됨', '');
  end;

  FIsManuallyStopped := True;
  StopThreadsAndWaitForQueues;

  BtnStart.Enabled := True;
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

procedure TMainF.Timer1Timer(Sender: TObject);
begin
  LbTime.Caption := FormatDateTime('hh:nn:ss', Now);
end;

procedure TMainF.Timer3MTimer(Sender: TObject);
begin
  PreventIdleByMouseMovement;         // 마우스 움직임
end;

procedure TMainF.TimerLogTimer(Sender: TObject);
begin
//  Dm.QryEV.First;
  LoadNewRecords;
  CleanupOldRecords;

  // ★ LoadNewRecords가 3회 발생하면 최신 로그로 이동
  if FLoadNewCount >= 3 then
  begin
    if not MemTbl.IsEmpty then
      MemTbl.First;

    FLoadNewCount := 0;  // 카운터 초기화
  end;
end;

procedure TMainF.LogEvent_Direct(EvtType: TLogEventType; const Source, Msg, Data1: string);
var
  LogEvt: TLogEvent;
begin
  LogEvt := TLogEvent.Create(EvtType, Source, Msg, Data1);
  LogEvent(LogEvt);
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

  if LogEvent.EventType in [etError, etWarning, etInfo, etData] then  //, etDebug
    FDbLogQueue.PushItem(LogEvent);

end;

procedure TMainF.UpdateCycleSummary(const GStart, GEnd, GDur, GNext: Double; GSta : string);
begin
  if GStart <> 0.0 then
    LbGStart.Caption := FormatDateTime('hh:nn:ss', GStart);

  if GEnd = 0.0 then
    LbGEnd.Caption := ''
  else
    LbGEnd.Caption := FormatDateTime('hh:nn:ss', GEnd);

  if GDur = 0.0 then
    LbGDur.Caption := ''
  else
    LbGDur.Caption := Format('%.1f', [GDur]);

  if GNext = 0.0 then
    LbGNext.Caption := ''
  else
    LbGNext.Caption := FormatDateTime('hh:nn:ss', GNext);

  LbGSta.Caption := '( ' + GSta + ' )';

// ★ Refresh를 비동기 큐로 분리 → 메인 스레드 블로킹 방지
//  TThread.Queue(nil,
//    procedure
//    begin
//      if Dm.QryEV.Active then
//        Dm.QryEV.Refresh;
//    end);

end;

procedure TmainF.StopThreadsAndWaitForQueues;
var
  I: Integer;
  AllQueuesEmpty: Boolean;
  StartTime: TDateTime;
  Dummy: TLogEvent;
begin
  if FQueueWaitRunning then Exit;

  FQueueWaitRunning := True;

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

    // 로그 큐도 확인
    if Assigned(FDbLogQueue) and (FDbLogQueue.QueueSize > 0) then
      AllQueuesEmpty := False;

    Application.ProcessMessages; // UI 응답성
    Sleep(100); // CPU 사용량 감소

    if SecondsBetween(Now, StartTime) > 30 then
    begin
      LogEvent_Direct(etWarning, 'MainF', 'Timeout waiting for DataQueues to empty!', '');

      Break;
    end;
  until AllQueuesEmpty;

  if Assigned(FDbLogQueue) then
  begin
    while FDbLogQueue.QueueSize > 0 do
      FDbLogQueue.PopItem(Dummy);
  end;

  LogEvent_Direct(etInfo, 'MainF', 'All DataQueues are empty!', '');

end;

procedure TmainF.MySilentException(Sender: TObject; E: Exception);
begin
  // 아무 메시지도 띄우지 않음
  // 필요시 로그만 기록
  LogEvent_Direct(etError, 'MainF', 'Application Exception: ', E.Message);

end;


// Call Absent Zonet
procedure TMainF.PnNetErr(AVisible: Boolean);
begin
  PanelNetErr.Visible := AVisible;
end;

procedure TMainF.PnDataErr(AVisible: Boolean);
begin
  PanelDataErr.Visible := AVisible;
end;
// Call Absent Zone

// MemTable 관련

procedure TMainF.MemTblAfterScroll(DataSet: TDataSet);
begin
  if FSkippingScrollEvent then
    Exit;

  FUserActivelyScrolling := True;
end;

procedure TMainF.Dbg1Exit(Sender: TObject);
begin
  FUserActivelyScrolling := False;
end;

procedure TMainF.LoadInitialData;
var
  LogIDField: TField;
begin
  Dm.QryEV.Close;
  Dm.QryEV.SQL.Text :=
    'SELECT * FROM hevent ' +
    'WHERE evtime >= DATE_SUB(NOW(), INTERVAL 48 HOUR) ' +
    'ORDER BY logid DESC ';
  Dm.QryEV.Open;

  MemTbl.Close;
  MemTbl.LoadFromDataSet(Dm.QryEV, -1, lmCopy, False);
  // 또는 EHLib 전용 메서드: MemTableEh1.LoadFromUniQuery(UniQuery1);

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

procedure TMainF.LoadNewRecords;
var
  NewMaxID: Int64;
  Bmk: TBookmark;
begin
  if FLastMaxLogID = 0 then Exit;

  // 1. 새 레코드 조회
  Dm.QryEV.Close;
  Dm.QryEV.SQL.Text :=
    'SELECT * FROM hevent WHERE logid > :LastID ORDER BY logid ASC';
  Dm.QryEV.ParamByName('LastID').AsLargeInt := FLastMaxLogID;
  Dm.QryEV.Open;

  if Dm.QryEV.IsEmpty then Exit;

  MemTbl.DisableControls;

  // 정렬/추가 전에 현재 위치 북마크 저장
  if not MemTbl.IsEmpty then
    Bmk := MemTbl.GetBookmark
  else
    Bmk := nil;

  try
    // 새 레코드 append
    MemTbl.LoadFromDataSet(Dm.QryEV, Dm.QryEV.RecordCount, lmAppend, False);

    // 최대 logid 갱신
    if not Dm.QryEV.IsEmpty then
    begin
      Dm.QryEV.Last;
      NewMaxID := Dm.QryEV.FieldByName('logid').AsLargeInt;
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

    Dm.QryEV.Close;
    MemTbl.EnableControls;
  end;

  Inc(FLoadNewCount);
end;

procedure TMainF.CleanupOldRecords;
var
  CutoffTime: TDateTime;
  Bmk: TBookmark;
begin
  // 1분에 한 번만 실행
  if (Now - FLastCleanup) * 24*60 < 1 then Exit;
  FLastCleanup := Now;

  if MemTbl.IsEmpty then Exit;

  CutoffTime := Now - 2;  // 48시간 이전 로그 삭제 (2일치만 유지)

  MemTbl.DisableControls;
  Bmk := MemTbl.GetBookmark;

  try
    MemTbl.First;
    while not MemTbl.Eof do
    begin
      if MemTbl.FieldByName('evtime').AsDateTime < CutoffTime then
        MemTbl.Delete
      else
        MemTbl.Next;  // 삭제 안 된 레코드만 다음으로
    end;

    // 정렬 유지
    MemTbl.SortOrder := 'logid DESC';

    // 기존 위치 복원 시도 (사용자가 스크롤 중이었을 수 있음)
    if Assigned(Bmk) and MemTbl.BookmarkValid(Bmk) then
      try
        MemTbl.GotoBookmark(Bmk);
      except
        // 북마크 무효화되면 최신 로그로 이동
        if not MemTbl.IsEmpty then MemTbl.First;
      end;

  finally
    if Assigned(Bmk) then
      MemTbl.FreeBookmark(Bmk);
    MemTbl.EnableControls;
  end;
end;

end.
