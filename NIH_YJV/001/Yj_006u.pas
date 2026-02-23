unit Yj_006u;

interface

uses
  CommonTypes, DtMdl, MenuPanel_YJ, FileLogger, Th_WorkTemp, Th_WorkEcPh, Th_Manager,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.ComCtrls, SyncObjs, Vcl.Buttons, Vcl.WinXPanels, Vcl.Imaging.pngimage,
  Vcl.Menus, DateUtils, DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  IniFiles;

const
  MaxLines = 12;
  MAX_LOG_LINES = 5000;

type
  TSelMenu = record
    MenuPn : TMenuPn;
    Par : integer;
    Chd : integer;
  end;

  TArrMenu = array of TMenuPn;

  TMainF = class(TForm)
    BtnADel: TButton;
    BtnDelAR: TButton;
    BtnLogIn: TBitBtn;
    BtnStart: TButton;
    BtnStop: TButton;
    Button2: TButton;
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
    MemoLog: TMemo;
    PanelDataErr: TPanel;
    PanelNetErr: TPanel;
    PnIntro: TPanel;
    PnLeft: TPanel;
    PnRight: TCardPanel;
    PnTop: TPanel;
    ScrollBox: TScrollBox;
    Timer1: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnStartClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnLogInClick(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure EdPwKeyPress(Sender: TObject; var Key: Char);
    procedure BtnADelClick(Sender: TObject);
    procedure BtnDelARClick(Sender: TObject);
  private
    FTh_TempWorker: TTh_TempWorker;  // Single TempWorker thread
    FTh_EcPhWorker: TTh_EcPhWorker;  // Single EcPhWorker thread
    FTh_Manager: TTh_Manager;

    MenuPn: TMenuPn;              // 클래스 변수로 선언
    FFileLogger: TFileLogger;

    FFirstShow: Boolean;
    MessageLabels: array[0..MaxLines - 1] of TLabel;
    ESel, TSel : integer;         // Selected Submenu

    procedure MkMenu;
    procedure MenuPArrowClick(Sender: TObject);
    procedure LogEvent(const LogEvent: TLogEvent);

    procedure AddMessage(const Msg: string);
    procedure AddResultMessage(const Msg: string);
    Function  IDPwCheck(var sCls: string; sId, sPw : string):Boolean;
    procedure StopThreadsAndWaitForQueues;
    procedure SaveLastLogin(const UserID: string);
    function  GetLastLoginID: string;
    procedure Event2Db(const LogEvent: TLogEvent);
    function  GetNextCycleTime(IntervalMinutes: Integer): TDateTime;
    procedure WaitUntilNextCycle(IntervalMinutes: Integer);

  public
    FIsManuallyStopped: Boolean;  // BtnStop으로 강제 중지되었는지 추적
    SelMenu: TSelMenu;
    CUser: TUserInfo;

    { Public declarations }
    procedure DispMenu;
    procedure LogEvent_Direct(EvtType: TLogEventType; const Source, Msg, Data1: string);
    procedure PanelClick(Sender: TObject);

    procedure PnNetErr(AVisible: Boolean);
    procedure PnDataErr(AVisible: Boolean);
    procedure RefreshData;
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
  System.TypInfo, Events, Settings, Reports, ElectricData, TempData;

var
  CurrentMessageCount: Integer = 0;
  TryCnt : integer = 0;

procedure TMainF.FormCreate(Sender: TObject);
var
  I: Integer;
begin
  Self.Caption := '히트펌프 모니터링 시스템 V0.6 R25060 b32';
  EdId.Text := GetLastLoginID;

  Application.ProcessMessages;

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

  FFirstShow := True;
end;

procedure TMainF.FormActivate(Sender: TObject);
begin
  if not FFirstShow then exit;

//=====================================  Message Display
  PnRight.Align := alClient;
  CSLock := TCriticalSection.Create;

  FFileLogger := TFileLogger.Create(ExtractFilePath(ParamStr(0)) + 'log');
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

//  FTh_Manager := nil;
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

  MemoLog.Lines.Clear;
//  LogEvent_Direct(etInfo, 'MainF', 'Start Data Gathering Process..', '');

  EdId.Visible := True;
  EdPw.Visible := True;
  EdId.Enabled := True;
  EdPw.Enabled := True;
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
{
  PnIntro.Visible := False;

  PnLeft.Align := alLeft;
  PnTop.Visible  := True;
  PnLeft.Visible := True;
  PnRight.Visible:= True;

  Timer1.Enabled := False;
  Exit;
}
  EdId.Text := 'soluwins';
  EdPw.Text := 'swins!@';
  CUser.UId  := '';
  CUser.UPw  := '';
  CUser.UCls := '';
//======================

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
//  if Assigned(FTh_Manager) then
//  begin
//    FTh_Manager.Terminate;
//    FTh_Manager := nil;
//  end;

  FFileLogger.Free;
  CSLock.Free;
  Dm.Free;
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
          MenuPArr[i].SetOnImage('.\Image\energy32.png');
          MenuPArr[i].SetOffImage('.\Image\energy32.png');
        end; }
      1:
        begin
          MenuPArr[i].SetOnImage('.\Image\electric2.png');
          MenuPArr[i].SetOffImage('.\Image\electric2.png');
        end;
{      2:
        begin
          MenuPArr[i].SetOnImage('.\Image\thermometer.png');
          MenuPArr[i].SetOffImage('.\Image\thermometer.png');
        end;
      3:
        begin
          MenuPArr[i].SetOnImage('.\Image\pipe32.png');
          MenuPArr[i].SetOffImage('.\Image\pipe32.png');
        end;}
      4:
        begin
          MenuPArr[i].SetOnImage('.\Image\machine32.png');
          MenuPArr[i].SetOffImage('.\Image\machine32.png');
        end;
      5:
        begin
          MenuPArr[i].SetOnImage('.\Image\event32.png');
          MenuPArr[i].SetOffImage('.\Image\event32.png');
        end;
      6:
        begin
          MenuPArr[i].SetOnImage('.\Image\setting32.png');
          MenuPArr[i].SetOffImage('.\Image\setting32.png');
        end;
      7:
        begin
          MenuPArr[i].SetOnImage('.\Image\admin32.png');
          MenuPArr[i].SetOffImage('.\Image\admin32.png');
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
        EDataF.Align := alClient;
        EDataF.BorderStyle := bsNone;
        EDataF.Show;
        EDataF.Label1.Caption := 'CardName :' + TMenuPn(Sender).LabelCaption;
        EDataF.LblSensor.Caption := MenuCGrp[i1][j1].LabelCaption; // TMenuPn(Sender).LabelCaption;
        EDataF.LblBld.Caption := MenuPArr[SelMenu.Par].LabelCaption;

        EDataF.Label9.Caption := EDataF.CurTbl;
        EDataF.PnCsvTop.Caption := '  ' + SelMenu.MenuPn.LabelCaption + ' (Save to CSV)';

        EDataF.Timer1Timer(EdataF.Timer1);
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

        if TDataF.TCardPn.ActiveCardIndex = 1 then
          TDataF.Set_DbgColor(TMenuPn(Sender).EquipNo);

      end
      else PnRight.ActiveCardIndex := 0;
    end;
  end;

end;

procedure TMainF.BtnStartClick(Sender: TObject);
begin
  WaitUntilNextCycle(Dm.CycleInterval div (60 * 1000));

  FIsManuallyStopped := False; // 스레드 시작: 자동 복구 가능 상태로 전환

  BtnStart.Enabled := False;
  BtnStop.Enabled  := True;

  if not Assigned(FTh_Manager) then
  begin
    FTh_Manager := TTh_Manager.Create(Self, LogEvent, 60000); // 1분 간격
    FTh_Manager.Start;
    LogEvent_Direct(etInfo, 'MainF', '스레드 매니저 시작됨', '');
  end;
end;

procedure TMainF.WaitUntilNextCycle(IntervalMinutes: Integer);
var
  NextTime: TDateTime;
  WaitMs: Integer;
begin
  NextTime := GetNextCycleTime(IntervalMinutes);
  WaitMs := MillisecondsBetween(Now, NextTime);

  if WaitMs > 0 then
    Sleep(WaitMs);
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
    LogEvent_Direct(etInfo, 'MainF', '스레드 매니저 종료됨', '');
  end;

  FIsManuallyStopped := True;
  StopThreadsAndWaitForQueues;

  BtnStart.Enabled := True;
  BtnStop.Enabled := False;

  Timer1.Enabled := False;
end;

procedure TMainF.BtnADelClick(Sender: TObject);
begin
  try
    with Dm.QryG do
    begin
      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0102001');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0102002');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0102003');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0188001');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0188002');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM hevent');
      ExecSql;
    end;

    LogEvent(
      TLogEvent.Create(etReport, 'MainF', 'All Data Deleted!!', '')
    );
  except
    on E: Exception do
    begin
      LogEvent(
        TLogEvent.Create(etError, 'MainF', 'Localhost Db Connect Fault, (or) Local Data Delete Error!!', '')
      );
      Exit;
    end;

  end;
end;

procedure TMainF.BtnDelARClick(Sender: TObject);
var
  RConn: TUniConnection;
  RQry : TUniQuery;
begin
  try
    RConn := TUniConnection.Create(nil);
    RConn.ProviderName := 'MySQL';
    RConn.Server := '14.42.209.171';
    RConn.Database := 'yj2503';
    RConn.Username := 'yj2503';
    RConn.Password := '*yj2503';
    RConn.Port := 3306;
    RConn.LoginPrompt := False;
    RConn.Connect;

    RQry := TUniQuery.Create(nil);
    RQry.Connection := RConn;

    with RQry do
    begin
      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0102001');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0102002');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0102003');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0188001');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM t0188002');
      ExecSql;

      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM hevent');
      ExecSql;
    end;

    LogEvent(
      TLogEvent.Create(etReport, 'MainF', 'All Remote Data Deleted!!', '')
    );
  Except
    on E: Exception do
    begin
      LogEvent(
        TLogEvent.Create(etError, 'MainF', 'Remote Db Connect Fault, (or) Remote Data Delete Error!!', '')
      );
      Exit;
    end;

  end;

end;

procedure TMainF.Button2Click(Sender: TObject);
begin
  MemoLog.Clear;
end;

procedure TMainF.Timer1Timer(Sender: TObject);
begin
  if Assigned(FTh_EcPhWorker) then
  begin
    FTh_EcPhWorker.TriggerCycle(Now);
    LogEvent_Direct(etReport, 'MainF', 'EcPhWorker periodic cycle triggered.', '');
  end;

  exit;

  if Assigned(FTh_TempWorker) then
  begin
    FTh_TempWorker.TriggerCycle(Now);
    LogEvent_Direct(etReport, 'MainF', 'TempWorker periodic cycle triggered.', '');
  end;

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
  end;

  LogLine := LogLine + Format('%s: %s', [LogEvent.Source, LogEvent.Message]);
  if LogEvent.Data <> '' then
    LogLine := LogLine + ' - ' + LogEvent.Data;

  // 화면 로그는 필터에 포함될 때만 출력
  if LogEvent.EventType in GlobalLogFilter then
  begin
    while MemoLog.Lines.Count >= MAX_LOG_LINES do  // 라인 수 제한
      MemoLog.Lines.Delete(0);                     // 가장 오래된 로그 제거

    MemoLog.Lines.Add(LogLine);
  end;

  // 파일 로그는 항상 출력
  if Assigned(FFileLogger) then
    FFileLogger.WriteLog(LogEvent);

  // DB에 기록
  Event2Db(LogEvent);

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
        if Assigned(FFileLogger) then
          FFileLogger.WriteLog_Direct(etError, 'MainF', 'Local Db Event record error', '');
    end;
  end
  else
    if Assigned(FFileLogger) then
      FFileLogger.WriteLog_Direct(etError, 'MainF', 'Local Db Not Connected', '');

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
        if Assigned(FFileLogger) then
          FFileLogger.WriteLog_Direct(etError, 'MainF', 'Remote Db Event record error', '');
    end;
  end
  else
    if Assigned(FFileLogger) then
      FFileLogger.WriteLog_Direct(etError, 'MainF', 'Remote Db Not Connected', '');

end;

procedure TMainF.PnNetErr(AVisible: Boolean);
begin
  PanelNetErr.Visible := AVisible;
end;

procedure TMainF.PnDataErr(AVisible: Boolean);
begin
  PanelDataErr.Visible := AVisible;
end;

procedure TMainF.RefreshData;
var
  ElecData: TTPElec;
  TempData: TTPTemp;
  FlowData: TTPFlow;
  WaitResult: TWaitResult;
begin
  // 전력 데이터 표시
  while (Dm.LQueElec[0].QueueSize > 0) do
  begin
    WaitResult := Dm.LQueElec[0].PopItem(ElecData);
    if WaitResult = wrSignaled then
    begin
      MemoLog.Lines.Add(Format('Elec [%s] TotActEng: %.2f, TotRecEng: %.2f, TotAppEng: %.2f',
        [ElecData.TblName, ElecData.TotActEng, ElecData.TotRecEng, ElecData.TotAppEng]));
    end
    else
    begin
      MemoLog.Lines.Add('Elec Queue Pop Failed: ' + IntToStr(Ord(WaitResult)));
      Break;
    end;
  end;

  // 온도데이터 표시
  while (Dm.LQueTemp[0].QueueSize > 0) do
  begin
    WaitResult := Dm.LQueTemp[0].PopItem(TempData);
    if WaitResult = wrSignaled then
    begin
      MemoLog.Lines.Add(Format('Temp [%s] TEMP1: %.2f, TEMP2: %.2f',
        [TempData.TblName, TempData.TEMP1, TempData.TEMP2]));
    end
    else
    begin
      MemoLog.Lines.Add('Temp Queue Pop Failed: ' + IntToStr(Ord(WaitResult)));
      Break;
    end;
  end;


  // 유량/EC/PH 데이터 표시
  while (Dm.LQueFlow[0].QueueSize > 0) do
  begin
    WaitResult := Dm.LQueFlow[0].PopItem(FlowData);
    if WaitResult = wrSignaled then
    begin
      MemoLog.Lines.Add(Format('Flow [%s] FLOW1: %.2f, FLOW2: %.2f, EC: %.2f, PH: %.2f',
        [FlowData.TblName, FlowData.FLOW1, FlowData.FLOW2, FlowData.EC, FlowData.PH]));
    end
    else
    begin
      MemoLog.Lines.Add('Flow Queue Pop Failed: ' + IntToStr(Ord(WaitResult)));
      Break;
    end;
  end;

end;


procedure TmainF.StopThreadsAndWaitForQueues;
var
  I: Integer;
  AllQueuesEmpty: Boolean;
  StartTime: TDateTime;
begin
  // 1. 큐 대기
  MemoLog.Lines.Add('All DataQueues Checking...');
  MemoLog.Lines.Add('Wait For all DataQueues Being Empty!');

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
      MemoLog.Lines.Add('Timeout waiting for DataQueues to empty!');
      Break;
    end;
  until AllQueuesEmpty;

  MemoLog.Lines.Add('All DataQueues are empty.');

end;



end.
