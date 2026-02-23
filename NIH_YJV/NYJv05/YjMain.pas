unit YjMain;

interface

uses
  CommonTypes, DtMdl, MenuPanel_YJ,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.ComCtrls, SyncObjs, Vcl.Buttons, Vcl.WinXPanels,
  Vcl.Imaging.pngimage, Vcl.Menus, DateUtils, DBAccess, Uni, Data.DB, MemDS,
  UniProvider, MySQLUniProvider, IniFiles, Winapi.CommCtrl, Vcl.Clipbrd, Math,
  System.Generics.Collections, MemTableDataEh, MemTableEh, DBGridEhGrouping,
  ToolCtrlsEh, DBGridEhToolCtrls, DynVarsEh, EhLibVCL, GridsEh, DBAxisGridsEh,
  DBGridEh, Vcl.DBCtrls, System.Threading;

const
  MaxLines = 12;
  MAX_LOG_LINES = 1000;

type
  TSelMenu = record
    MenuPn: TMenuPn;
    Par: integer;
    Chd: integer;
  end;

  TArrMenu = array of TMenuPn;

  TListViewHelper = class helper for TListView
    procedure ScrollToBottom;
  end;

  TMainF = class(TForm)
    BtnLogIn: TBitBtn;
    Card0: TCard;
    Card1: TCard;
    Card2: TCard;
    Card3: TCard;
    Card4: TCard;
    Cd4_COP: TCard;
    Cd5_Elec: TCard;
    Cd5_Temp: TCard;
    EdId: TEdit;
    EdPw: TEdit;
    ImgIntro: TImage;
    ImgLBack: TImage;
    ImgTop: TImage;
    PnIntro: TPanel;
    PnLeft: TPanel;
    PnRight: TCardPanel;
    PnTop: TPanel;
    ScrollBox: TScrollBox;
    TimerLog: TTimer;
    LbTime: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnLogInClick(Sender: TObject);
    procedure EdPwKeyPress(Sender: TObject; var Key: Char);
    procedure Dbg1GetCellParams(Sender: TObject; Column: TColumnEh;
      AFont: TFont; var Background: TColor; State: TGridDrawState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);

  private
//    MenuPn: TMenuPn; // 클래스 변수로 선언

    FFirstShow: Boolean;
    MessageLabels: array [0 .. MaxLines - 1] of TLabel;
    ESel, TSel: integer; // Selected Submenu

    procedure MkMenu;
    procedure MenuPArrowClick(Sender: TObject);
    procedure LogEvent(const LogEvent: TLogEvent);

    procedure AddMessage(const Msg: string);
    procedure AddResultMessage(const Msg: string);
    Function IDPwCheck(var sCls: string; sId, sPw: string): Boolean;
    procedure SaveLastLogin(const UserID: string);
    function GetLastLoginID: string;
    function GetNextCycleTime(IntervalMinutes: integer): TDateTime;
    procedure WaitUntilNextCycle(IntervalMinutes: integer);
    procedure MySilentException(Sender: TObject; E: Exception);

  public
    FIsManuallyStopped: Boolean; // BtnStop으로 강제 중지되었는지 추적
    SelMenu: TSelMenu;
    CUser: TUserInfo;

    MenuPArr: array of TMenuPn;
    MenuCGrp: array of TArrMenu;
    CSLock: TCriticalSection;

    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure DispMenu;
    procedure LogEvent_Direct(EvtType: TLogEventType;
      const Source, Msg, Data1: string);
    procedure PanelClick(Sender: TObject);
    procedure Event2Db(const LogEvent: TLogEvent);

  end;

var
  MainF: TMainF;

implementation

{$R *.dfm}

uses
  System.TypInfo, Events, Settings, Reports, ElecData, TempData, FileLogger, CopData;

var
  CurrentMessageCount: integer = 0;
  TryCnt: integer = 0;

  // TListView에 ScrollToBottom 메서드 추가
procedure TListViewHelper.ScrollToBottom;
begin
  if Items.Count > 0 then
  begin
    // 마지막 항목 선택
    // Selected := Items[Items.Count - 1];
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
  if VerSize = 0 then
    Exit;

  GetMem(VerBuffer, VerSize);
  try
    if GetFileVersionInfo(PChar(ParamStr(0)), VerHandle, VerSize, VerBuffer)
    then
    begin
      if VerQueryValue(VerBuffer, '\', Pointer(VerValue), VerLen) then
      begin
        Result := Format('%d.%d.%d.%d', [HiWord(VerValue.dwFileVersionMS),
          LoWord(VerValue.dwFileVersionMS), HiWord(VerValue.dwFileVersionLS),
          LoWord(VerValue.dwFileVersionLS)]);
      end;
    end;
  finally
    FreeMem(VerBuffer);
  end;
end;

function IsValidEnvironment: Boolean;
var
  ScreenDC: HDC;
  DPI: integer;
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

constructor TMainF.Create(AOwner: TComponent);
begin
  inherited;
  // FLogBuffer := TList<TLogEvent>.Create;

end;

procedure TMainF.Dbg1GetCellParams(Sender: TObject; Column: TColumnEh;
  AFont: TFont; var Background: TColor; State: TGridDrawState);
var
  EvClsValue: string;
  DS: TDataSet;
begin
  DS := Column.Field.DataSet;
  if not Assigned(DS) or not DS.Active then
    Exit;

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
  inherited;
end;

procedure TMainF.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  TimerLog.Enabled := False;

  // 크리티컬 섹션 해제
  FreeAndNil(CSLock);

  if Assigned(EDataF) then
    FreeAndNil(EDataF);

  if Assigned(TDataF) then
    FreeAndNil(TDataF);

  if Assigned(CopF) then
    FreeAndNil(CopF);

  FreeAndNil(Dm);
  Action := caFree;
end;

procedure TMainF.FormCreate(Sender: TObject);
var
  I: integer;
  DispMsg: string;
begin
  Self.Caption := '히트펌프 모니터링 시스템 Ver ' + GetFileVersionString;
  EdId.Text := GetLastLoginID;

  Application.OnException := MySilentException; // 예외창 방지
  Application.ProcessMessages;

  if not IsValidEnvironment then
  begin
    DispMsg := '이 프로그램은 1920x1080 이상의 해상도, 100% 배율(96 DPI) 환경에서만 실행됩니다.';
    LogEvent_Direct(etError, 'MainF', '해상도, 화면비율 오류', '');
    MessageDlg(DispMsg, mtError, [mbOK], 0);

    Application.Terminate;
    Exit;
  end;

  if not Dm.ConnLOk then
  begin
    LogEvent_Direct(etError, 'MainF', Dm.ConnLMsg, '');
    MessageDlg(Dm.ConnLMsg, mtError, [mbOK], 0);
    Halt(1);
  end;

  LbTime.Caption   := '';

  PnTop.Visible  := False;
  PnLeft.Visible := False;
  PnRight.Visible:= False;

  ESel := 1;
  TSel := 1;

  PnIntro.Align := alClient;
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

  FFirstShow := True;
end;

procedure TMainF.FormActivate(Sender: TObject);
var
  LogFile, RelativePath: string;
begin
  if not FFirstShow then
    Exit;

  // =====================================  Message Display
  PnRight.Align := alClient;
  CSLock := TCriticalSection.Create;

  LogFile := GenerateLogFileName(ExtractFilePath(ParamStr(0)) + 'log');
  RelativePath := ExtractRelativePath(ExtractFilePath(ParamStr(0)), LogFile);
  AddMessage('Logger initialized: [' + RelativePath + ']');
  Sleep(50);

  AddMessage('Loading IP Address Infomation... ');
  Application.ProcessMessages;
  Dm.LoadIPInfo; // LoadIPInfo 호출
  Sleep(50);

  // LoadSensors 호출 및 에러 처리
  try
    // 센서 정보 로드
    AddMessage('Loading Sensors...');

    Dm.LoadSensors; // LoadSensors 호출
    Dm.InitTempIpIndexMap;
    AddResultMessage('Success!!');
    Application.ProcessMessages;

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
  AddResultMessage('OK!');
  Application.ProcessMessages;

  // Menu 구성
  try
    AddMessage('Build Menu... ');
    Dm.SetMenuInfo;
    MkMenu;
    AddResultMessage('Success!!');
    Application.ProcessMessages;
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
  AddResultMessage('OK!');
  Application.ProcessMessages;

  try
    Screen.Cursor := crHourGlass;
    AddMessage('Loading Electric Data Monitoring System... ');
    Application.ProcessMessages;

    PanelClick(MenuCGrp[1][0]);
  except
    on E: Exception do
    begin
      Screen.Cursor := crDefault;
      ShowMessage('전력데이터 모니터링 시스템 로드 중 오류 발생: ' + E.Message);
      LogEvent_Direct(etError, 'MainF', 'EData Create Load Error: ' + E.Message, '');
      Application.Terminate; // 프로그램 종료
      Exit;
    end;
  end;
  Screen.Cursor := crDefault;
  AddResultMessage('OK!');
  Application.ProcessMessages;


  try
    Screen.Cursor := crHourGlass;
    AddMessage('Loading Temperature Data Monitoring System... ');
    Application.ProcessMessages;

    if not Assigned(TDataF) then
      TDataF := TTDataF.Create(Self);
  except
    on E: Exception do
    begin
      Screen.Cursor := crDefault;
      ShowMessage('온도데이터 모니터링 시스템 로드 중 오류 발생: ' + E.Message);
      LogEvent_Direct(etError, 'MainF', 'TDataF Create Error: ' + E.Message, '');
      Application.Terminate; // 프로그램 종료
      Exit;
    end;
  end;
  Screen.Cursor := crDefault;
  AddResultMessage('OK!');
  Application.ProcessMessages;

  try
    Screen.Cursor := crHourGlass;
    AddMessage('Loading COP Monitoring System... ');
    Application.ProcessMessages;

    if not Assigned(CopF) then
      CopF := TCopF.Create(Self);
  except
    on E: Exception do
    begin
      Screen.Cursor := crDefault;
      ShowMessage('COP 모니터링 시스템 로드 중 오류 발생: ' + E.Message);
      LogEvent_Direct(etError, 'MainF', 'TCopF Create Error: ' + E.Message, '');
      Application.Terminate; // 프로그램 종료
      Exit;
    end;
  end;
  Screen.Cursor := crDefault;
  AddResultMessage('OK!');
  Application.ProcessMessages;



  FIsManuallyStopped := True; // 초기 상태: 스레드 미시작


  // =====================================  Message Display

  EdId.Visible := True;
  EdPw.Visible := True;
  EdId.Enabled := True;
  EdPw.Enabled := True;
  BtnLogIn.Visible := True;
  BtnLogIn.Enabled := True;

  EdPw.SetFocus;

  FFirstShow := False;

end;


procedure TMainF.BtnLogInClick(Sender: TObject);
var
  uCls: string;
begin
  // ======================

  { PnIntro.Visible := False;

    PnLeft.Align := alLeft;
    PnTop.Visible  := True;
    PnLeft.Visible := True;
    PnRight.Visible:= True;

    Timer1.Enabled := False; }
  // Exit;

  { EdId.Text := 'soluwins';
    EdPw.Text := 'swins!@';
    CUser.UId  := '';
    CUser.UPw  := '';
    CUser.UCls := '';
  }
  // ======================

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

  if IDPwCheck(uCls, EdId.Text, EdPw.Text) then
  begin
    PnIntro.Visible:= False;
    PnLeft.Align   := alLeft;
    PnTop.Visible  := True;
    PnLeft.Visible := True;
    PnRight.Visible:= True;

    SaveLastLogin(EdId.Text);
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
  end
  else begin
    if uCls <> 'S' then
      Arr_MenuPI[7].Visible := False;

    if not Assigned(EDataF) then
      EDataF := TEDataF.Create(Self);

{    TTask.Run(procedure
    begin
      Sleep(100); // 약간의 대기 (선택사항)

      TThread.Queue(nil, procedure
      begin
        if not Assigned(TDataF) then
          TDataF := TTDataF.Create(Self); // 반드시 UI 스레드에서 생성
      end);
    end);
}
    DispMenu;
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
  Result := '';

  Ini := TIniFile.Create(Dm.GetSettingsIniPath);
  try
    Result := Ini.ReadString('LastLogin', 'UserID', '');
  finally
    Ini.Free;
  end;
end;

Function TMainF.IDPwCheck(var sCls: string; sId, sPw: string): Boolean;
begin
  Result := False;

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
    Result := True;
  end;

  CUser.UId := Dm.QryG.FieldByName('uid').AsString;
  CUser.UPw := Dm.QryG.FieldByName('upw').AsString;
  CUser.uCls := Dm.QryG.FieldByName('ucls').AsString;

end;

procedure TMainF.FormShow(Sender: TObject);
begin
  if not FFirstShow then
    Exit;

end;

procedure TMainF.AddMessage(const Msg: string);
var
  I: integer;
begin
  // 위로 한 줄씩 올리기
  for I := 0 to MaxLines - 2 do
    MessageLabels[I].Caption := MessageLabels[I + 1].Caption;

  // 마지막 줄에 새 메시지 표시
  MessageLabels[MaxLines - 1].Caption := Msg;
end;

procedure TMainF.AddResultMessage(const Msg: string);
begin
  // 마지막 줄에 새 메시지 추가
  MessageLabels[MaxLines - 1].Caption := MessageLabels[MaxLines - 1].Caption +
    ' ' + Msg;
end;

procedure TMainF.FormDestroy(Sender: TObject);
begin
  { if Assigned(FTh_Manager) then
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
  I, j, k: integer;
  SubMenu: TArrMenu;
  LabelCaption, BldSeq, SensorCode, SensorSeq, EquipNo: string;
begin
  SetLength(MenuPArr, Length(Arr_MenuPI));
  SetLength(MenuCGrp, Length(Arr_MenuPI)); // 하위메뉴 크기 설정

  for I := Low(MenuPArr) to High(MenuPArr) do
  begin
    MenuPArr[I] := TMenuPn.Create(Self);
    MenuPArr[I].Parent := ScrollBox;
    MenuPArr[I].Tag := I + 1;

    MenuPArr[I].OnClick := PanelClick; // 사용자 정의 클릭 이벤트 연결
    MenuPArr[I].LabelCaption := Arr_MenuPI[I].Caption;

    MenuPArr[I].SetSubMenuCnt(Arr_MenuPI[I].SubCount);
    MenuPArr[I].Opened := False;
    MenuPArr[I].OnArrowClick := MenuPArrowClick; // 이벤트 핸들러 연결

    case I of
      { 0:
        begin
        MenuPArr[i].SetOnImage('ENERGY32_PNG');
        MenuPArr[i].SetOffImage('ENERGY32_PNG');
        end; }
      1:
        begin
          MenuPArr[I].SetOnImage('ELECTRIC2_PNG');
          MenuPArr[I].SetOffImage('ELECTRIC2_PNG');
        end;
      { 2:
        begin
        MenuPArr[i].SetOnImage('THERMOMETER_PNG');
        MenuPArr[i].SetOffImage('THERMOMETER_PNG');
        end; }
      3:
        begin
        MenuPArr[i].SetOnImage('PIPE32_PNG');
        MenuPArr[i].SetOffImage('PIPE32_PNG');
        end;
      4:
        begin
          MenuPArr[I].SetOnImage('MACHINE32_PNG');
          MenuPArr[I].SetOffImage('MACHINE32_PNG');
        end;
      5:
        begin
          MenuPArr[I].SetOnImage('EVENT32_PNG');
          MenuPArr[I].SetOffImage('EVENT32_PNG');
        end;
      6:
        begin
          MenuPArr[I].SetOnImage('SETTING32_PNG');
          MenuPArr[I].SetOffImage('SETTING32_PNG');
        end;
     { 7:
        begin
          MenuPArr[I].SetOnImage('ADMIN32_PNG');
          MenuPArr[I].SetOffImage('ADMIN32_PNG');
        end;  }
    end;

    SubMenu := MenuCGrp[I];
    SetLength(MenuCGrp[I], Arr_MenuPI[I].SubCount); // 하위메뉴 원소별 크기 설정

    // 201~ : 전력센서, 501~ : 시설장치

    if Length(MenuCGrp[I]) > 0 then
    begin

      if (I = 1) then // 전력센서 하부메뉴 구성
      begin
        k := 1; // For SensorSeq
        MenuPArr[I].Opened := True;

        for j := Low(MenuCGrp[I]) to High(MenuCGrp[I]) do
        begin
          LabelCaption := GrpIMenuC[I].ArrIMenuC[j].Caption;
          BldSeq := BUILD_SEQ; // MenuPArr[i].BldSeq;       // 건물 순서
          SensorCode := '02'; // 센서 종류
          SensorSeq := Format('%3.3d', [k]); // 센서 순서
          inc(k);

          MenuCGrp[I][j] := TMenuPn.Create(Self);
          MenuCGrp[I][j].Parent := ScrollBox;
          MenuCGrp[I][j].LabelCaption := LabelCaption;
          MenuCGrp[I][j].BldSeq := BldSeq;
          MenuCGrp[I][j].SensorCode := SensorCode;
          MenuCGrp[I][j].SensorSeq := SensorSeq;
          MenuCGrp[I][j].Tag_Id := 't' + BldSeq + SensorCode + SensorSeq;

          MenuCGrp[I][j].Tag := 100 * (I + 1) + (j + 1);
          MenuCGrp[I][j].MenuLevel := 2;

          MenuCGrp[I][j].OnClick := PanelClick; // 사용자 정의 클릭 이벤트 연결
        end;

      end
      else if (I = 4) then // 시설 장치 하부메뉴 구성
      begin
        MenuPArr[I].Opened := True;

        for j := Low(MenuCGrp[I]) to High(MenuCGrp[I]) do
        begin
          LabelCaption := GrpIMenuC[I].ArrIMenuC[j].Caption;
          if not Dm.EquipMap.TryGetValue(LabelCaption, EquipNo) then
          begin
            // ShowMessage('히트펌프를 찾을 수 없습니다.');
            EquipNo := '';
          end;

          MenuCGrp[I][j] := TMenuPn.Create(Self);
          MenuCGrp[I][j].Parent := ScrollBox;
          MenuCGrp[I][j].LabelCaption := LabelCaption;
          MenuCGrp[I][j].EquipNo := EquipNo;

          MenuCGrp[I][j].Tag := 100 * (I + 1) + (j + 1);
          MenuCGrp[I][j].MenuLevel := 2;

          MenuCGrp[I][j].OnClick := PanelClick; // 사용자 정의 클릭 이벤트 연결
        end;

      end;

    end;

  end;

end;

procedure TMainF.DispMenu;
var
  I, j: integer;
  sPos: integer;
  SubMenu: TArrMenu;
begin
  sPos := 3;

  for I := Low(MenuPArr) to High(MenuPArr) do
  begin
    if Arr_MenuPI[I].Visible = False then
      Continue;

    if I > 0 then
      sPos := sPos + 5;

    MenuPArr[I].Left := 5;
    MenuPArr[I].Top := sPos;
    sPos := sPos + (MenuPArr[I].Height);

    MenuPArr[I].BringToFront;

    SubMenu := MenuCGrp[I];
    if (Length(MenuCGrp[I]) > 0) then
    begin
      for j := Low(MenuCGrp[I]) to High(MenuCGrp[I]) do
      begin
        if MenuPArr[I].Opened then
        begin
          MenuCGrp[I][j].Visible := True;
          MenuCGrp[I][j].Left := 5;
          sPos := sPos + 3;
          MenuCGrp[I][j].Top := sPos;
          sPos := sPos + (MenuCGrp[I][j].Height);

          MenuCGrp[I][j].BringToFront;
        end
        else
          MenuCGrp[I][j].Visible := False;
      end;
    end;
  end;
end;

procedure TMainF.EdPwKeyPress(Sender: TObject; var Key: Char);
begin
  if (Key = #13) then
  begin
    if (EdId.Text = '') then
      EdPw.SetFocus
    else if (EdId.Text <> '') and (EdPw.Text <> '') then
      BtnLogInClick(BtnLogIn);
  end;
end;

procedure TMainF.MenuPArrowClick(Sender: TObject);
begin
  DispMenu;
end;

procedure TMainF.PanelClick(Sender: TObject);
var
  I, j, MenuNo, i1, j1, k: integer;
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

  for I := Low(MenuPArr) to High(MenuPArr) do
  begin
    MenuPArr[I].Color := clCream;

     for j := Low(MenuCGrp[I]) to High(MenuCGrp[I]) do
      MenuCGrp[I][j].Color := clCream;
  end;

  MenuNo := TMenuPn(Sender).Tag;

  if MenuNo < 100 then
    TMenuPn(Sender).Color := $EABD86; // $BF941B;

  if MenuNo = 2 then
    MenuNo := MenuNo * 100 + TSel;
  if MenuNo = 5 then
    MenuNo := MenuNo * 100 + ESel;

  case MenuNo of
    1: PnRight.ActiveCardIndex := 1;
    2: PnRight.ActiveCardIndex := 2;
    3: PnRight.ActiveCardIndex := 3;
    4: begin
        PnRight.ActiveCardIndex := 4;

        if not Assigned(CopF) then
          CopF := TCopF.Create(Self);

        CopF.Parent := Cd4_COP;
        CopF.Align := alClient;
        CopF.BorderStyle := bsNone;
        CopF.Show;
//        CopF.Label1.Caption := 'CardName :' + TMenuPn(Sender).LabelCaption;

      end;
    5:
      PnRight.ActiveCardIndex := 5;
    8:
      PnRight.ActiveCardIndex := 0;
    // 이벤트
    6: begin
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
    7: begin
        Application.CreateForm(TSetF, SetF);
        SetF.Left := 245;
        SetF.Top := 90;

        try
          SetF.ShowModal;
        finally
          SetF.Free;
        end;

      end;

  else
    begin
      i1 := MenuNo div 100 - 1;
      j1 := MenuNo mod 100 - 1;
      MenuPArr[i1].Color := $EABD86; // $BF941B;
      MenuCGrp[i1][j1].Color := $21E0EF;

      with SelMenu do
      begin
        MenuPn := MenuCGrp[i1][j1];
        Par := i1;
        Chd := j1;
      end;

      if (MenuNo div 100 = 2) then // 전력센서 child
      begin
        PnRight.ActiveCardIndex := 6;
        TSel := MenuNo mod 100;

        if not Assigned(EDataF) then
          EDataF := TEDataF.Create(Self);

        EDataF.CurTbl := SelMenu.MenuPn.Tag_Id;

        EDataF.Parent := Cd5_Elec;
        EDataF.Align := alClient;
        EDataF.BorderStyle := bsNone;
        EDataF.Show;
        EDataF.Label1.Caption := 'CardName :' + TMenuPn(Sender).LabelCaption;
        EDataF.LblSensor.Caption := MenuCGrp[i1][j1].LabelCaption;
        EDataF.LblBld.Caption := MenuPArr[SelMenu.Par].LabelCaption;

        EDataF.Label9.Caption := EDataF.CurTbl;

        EDataF.SelectData(strtoint(TMenuPn(Sender).SensorSeq), EDataF.CurTbl);
        EDataF.PnCsvTop.Caption := '  ' + SelMenu.MenuPn.LabelCaption + ' (Save to CSV)';

//        EDataF.SetupChart;
      end
      else if (MenuNo div 100 = 5) then // 온도센서 child
      begin
        PnRight.ActiveCardIndex := 7;
        ESel := MenuNo mod 100;

        if not Assigned(TDataF) then
          TDataF := TTDataF.Create(Self);

        TDataF.Parent := Cd5_Temp;
        TDataF.Align := alClient;
        TDataF.BorderStyle := bsNone;

        TDataF.LbEquip.Caption := MenuCGrp[i1][j1].LabelCaption;
        // SelMenu.MenuPn.LabelCaption;
        TDataF.LblBld.Caption := MenuPArr[SelMenu.Par].LabelCaption;
        TDataF.Show;

        TDataF.Set_Equip(SelMenu.MenuPn.EquipNo); // (TMenuPn(Sender).EquipNo);
        TDataF.PnCsvTop.Caption := '  ' + SelMenu.MenuPn.LabelCaption + ' (Save to CSV)';

//        TDataF.SetupChart;
       // if TDataF.TCardPn.ActiveCardIndex = 1 then
       //   TDataF.Set_DbgColor(TMenuPn(Sender).EquipNo);

      end
      else
        PnRight.ActiveCardIndex := 0;
    end;
  end;

end;

procedure TMainF.WaitUntilNextCycle(IntervalMinutes: integer);
var
  NextTime: TDateTime;
  WaitMs: integer;
begin
  NextTime := GetNextCycleTime(IntervalMinutes);
  WaitMs := MillisecondsBetween(Now, NextTime);

  if WaitMs > 0 then
  begin
    LogEvent_Direct(etInfo, 'MainF', 'Wating(mSec) :', inttostr(WaitMs));
    Sleep(WaitMs);
  end;
end;

function TMainF.GetNextCycleTime(IntervalMinutes: integer): TDateTime;
var
  NowTime: TDateTime;
  CurrentMinutes, Remainder, AddMinutes: integer;
begin
  NowTime := Now;
  CurrentMinutes := MinuteOf(NowTime);
  Remainder := CurrentMinutes mod IntervalMinutes;

  AddMinutes := IntervalMinutes - Remainder;
  Result := IncMinute(Trunc(NowTime) + EncodeTime(HourOf(NowTime),
    CurrentMinutes, 0, 0), AddMinutes);
end;

procedure TMainF.LogEvent_Direct(EvtType: TLogEventType;
  const Source, Msg, Data1: string);
var
  LogEvt: TLogEvent;
begin
  LogEvt := TLogEvent.Create(EvtType, Source, Msg, Data1);
  LogEvent(LogEvt);
end;

procedure TMainF.LogEvent(const LogEvent: TLogEvent);
begin
end;

procedure TMainF.Event2Db(const LogEvent: TLogEvent);
var
  eCls: string;
begin
  if LogEvent.EventType in [etData] then
    Exit;

  case LogEvent.EventType of
    etError:
      eCls := 'Error';
    etWarning:
      eCls := 'Warn';
    etInfo:
      eCls := 'Info';
    // etData:    eCls := 'Data';
    etReport:
      eCls := 'Report';
  end;

  if Dm.Conn1.Connected then
  begin
    try
      Dm.QryEvL.Connection := Dm.Conn1;

      with Dm.QryEvL do
      begin
        Close;
        Sql.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
          ' VALUES (:evtime, :evcls, :evsrc, :evrem) ';
        ParamByName('evtime').AsDateTime := LogEvent.Timestamp;
        ParamByName('evcls').AsString := eCls;
        ParamByName('evsrc').AsString := LogEvent.Source;
        ParamByName('evrem').AsString := LogEvent.Message;
        ExecSQL;
      end;
    Except
      on E: Exception do
        Dm.FileLogger.WriteLog_Direct(etError, 'MainF',
          'Local Db Event record error', E.Message);
    end;
  end
  else
    Dm.FileLogger.WriteLog_Direct(etError, 'MainF',
      'DataBase Not Connected', '');

end;


procedure TMainF.MySilentException(Sender: TObject; E: Exception);
begin
  // 아무 메시지도 띄우지 않음
  // 필요시 로그만 기록
  LogEvent_Direct(etError, 'MainF', 'Application Exception: ', E.Message);

end;


end.
