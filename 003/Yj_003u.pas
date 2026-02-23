unit Yj_003u;

interface

uses
  CommonTypes, DtMdl, MenuPanel_YJ, Th_ReadElec003, Th_ReadTemp003, Th_WriteElec003,
  Th_WriteTemp003, FileLogger,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  SyncObjs, Vcl.Buttons, Vcl.WinXPanels, Vcl.Imaging.pngimage, Vcl.Menus;

const
  MaxLines = 12;

type
  TSelMenu = record
    MenuPn : TMenuPn;
    Par : integer;
    Chd : integer;
  end;

  TArrMenu = array of TMenuPn;

  TMainF = class(TForm)
    Timer1: TTimer;
    PnTop: TPanel;
    ImgTop: TImage;
    PnLeft: TPanel;
    ImgLBack: TImage;
    ScrollBox: TScrollBox;
    PnRight: TCardPanel;
    Card0: TCard;
    Button2: TButton;
    Button3: TButton;
    Card1: TCard;
    Card2: TCard;
    Card3: TCard;
    MemoLog: TMemo;
    BtnStart: TButton;
    BtnPause: TButton;
    BtnResume: TButton;
    BtnStop: TButton;
    PanelNetErr: TPanel;
    PanelDataErr: TPanel;
    Panel1: TPanel;
    Label2: TLabel;
    Label1: TLabel;
    LbNotiL: TLabel;
    LbNotiR: TLabel;
    PnMenuItem: TPanel;
    Label7: TLabel;
    EdRen: TEdit;
    BtnRen: TBitBtn;
    PnRenTop: TPanel;
    sBtn1: TSpeedButton;
    Pm1: TPopupMenu;
    N1: TMenuItem;
    Card4: TCard;
    Cd5_Elec: TCard;
    LblTblNm: TLabel;
    LblEquip: TLabel;
    LblMenuCap: TLabel;
    Cd5_Temp: TCard;
    Card5: TCard;
    PnIntro: TPanel;
    ImgIntro: TImage;
    BtnLogIn: TBitBtn;
    EdId: TEdit;
    EdPw: TEdit;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnStartClick(Sender: TObject);
    procedure BtnPauseClick(Sender: TObject);
    procedure BtnResumeClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure PnRenTopMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BtnLogInClick(Sender: TObject);
  private
    FThreadElec: TThReadElec;
    FThReadTemp: TThReadTemp;
    FThWriteElec: TTh_WriteElec;
    FThWriteEtc: TTh_WriteEtc;
    FIsManuallyStopped: Boolean;  // BtnStop으로 강제 중지되었는지 추적

    MenuPn: TMenuPn;              // 클래스 변수로 선언
    FFileLogger: TFileLogger;

    FFirstShow: Boolean;
    MessageLabels: array[0..MaxLines - 1] of TLabel;

    procedure MkMenu;
    procedure DispMenu;
    procedure MenuPArrowClick(Sender: TObject);
    procedure LogEvent(const LogEvent: TLogEvent);
    procedure LogEvent_Direct(EvtType: TLogEventType; Msg,Data1: string);

    procedure AddMessage(const Msg: string);
    procedure AddResultMessage(const Msg: string);
    Function  IDPwCheck(sId, sPw : string):Boolean;
  public
    SelMenu : TSelMenu;
    { Public declarations }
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
  Self.Caption := '온실에너지 모니터링 시스템 V1.00 R25050 b91';
  PnTop.Visible  := False;
  PnLeft.Visible := False;
  PnRight.Visible:= False;
  Timer1.Enabled := False;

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

procedure TMainF.BtnLogInClick(Sender: TObject);
begin
//======================
    PnIntro.Visible := False;

    PnLeft.Align := alLeft;
    PnTop.Visible  := True;
    PnLeft.Visible := True;
    PnRight.Visible:= True;

    Timer1.Enabled := False;
    Exit;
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

  if IdPwCheck(EdId.Text, EdPw.Text) then
  begin
    PnIntro.Visible := False;

    PnLeft.Align := alLeft;
    PnTop.Visible  := True;
    PnLeft.Visible := True;
    PnRight.Visible:= True;

    Timer1.Enabled := False;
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

    TryCnt := 0;
  end;

end;

Function TMainF.IDPwCheck(sId, sPw : string):Boolean;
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

  if Dm.QryG.RecordCount > 0 then
    result := true;
end;


procedure TMainF.FormActivate(Sender: TObject);
begin
  if not FFirstShow then exit;

//=====================================  Message Display
  PnRight.Align := alClient;
  PnMenuItem.Left := 270;
  PnMenuItem.Top  := 75;
  Label1.Caption  := '';
  Label2.Caption  := '';
  LbNotiL.Caption := '';
  LbNotiR.Caption := '';
  LblTblnm.Caption:= '';
  LblEquip.Caption:= '';
  LblMenuCap.Caption := '';
  CSLock := TCriticalSection.Create;

  FFileLogger := TFileLogger.Create(ExtractFilePath(ParamStr(0)) + 'log');
  AddMessage('Setup Looger... [' + ExtractFilePath(ParamStr(0)) + 'log]');
  Sleep(50);

  Dm.SetMenuInfo;
  MkMenu;
  AddMessage('Build Menu... ');
  Sleep(50);

  PanelClick(MenuPArr[0]);
//  PnRight.ActiveCardIndex := 1;

  FThreadElec := nil;
  FThReadTemp := nil;
  FThWriteElec := nil;
  FThWriteEtc := nil;
  FIsManuallyStopped := True; // 초기 상태: 스레드 미시작

  BtnStart.Enabled := True;
  BtnPause.Enabled := False;
  BtnResume.Enabled:= False;
  BtnStop.Enabled  := False;
  Application.ProcessMessages;

  AddMessage('Prepare Environment for Threads... ');
  Application.ProcessMessages;
  Sleep(50);

  AddMessage('Display System Message #4 ');
  Application.ProcessMessages;
  Sleep(50);

  AddMessage('Display System Message #5 ');
  Application.ProcessMessages;
  Sleep(50);

  AddMessage('Display System Message #6 ');
  Application.ProcessMessages;
  Sleep(50);

  AddMessage('Display System Message #7 ');
  Application.ProcessMessages;
  Sleep(50);

  AddMessage('Sensor Check... #8 ');
  Application.ProcessMessages;
  Sleep(50);

  AddMessage('Sensor Data Read Thread Start!! #9 ');
  Application.ProcessMessages;
  Sleep(50);
  AddResultMessage('OK!');

  AddMessage('Sensor Data Write Thread Start!! #10 ');
  Application.ProcessMessages;
  Sleep(50);
  AddResultMessage('OK!');

{  AddMessage('Display System Message #11 ');
  Application.ProcessMessages;
  Sleep(500);

  AddMessage('Display System Message #12 ');
  Application.ProcessMessages;
  Sleep(500);
}
  Timer1.Enabled := False; // 최초 동작 시 타이머 비활성화

  PanelNetErr.Visible := False;
  PanelDataErr.Visible := False;
//=====================================  Message Display

  MemoLog.Lines.Clear;
  LogEvent_Direct(etInfo, 'Start Data Gathering Process..', '');

  EdId.Visible := True;
  EdPw.Visible := True;
  EdId.Enabled := True;
  EdPw.Enabled := True;
  BtnLogin.Enabled := True;

  EdPw.SetFocus;

  FFirstShow := False;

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
  if Assigned(FThreadElec) then
  begin
    FThreadElec.TerminateThread;
    FThreadElec.Free;
  end;
  if Assigned(FThReadTemp) then
  begin
    FThReadTemp.TerminateThread;
    FThReadTemp.Free;
  end;
  if Assigned(FThWriteElec) then
  begin
    FThWriteElec.TerminateThread;
    FThWriteElec.Free;
  end;
  if Assigned(FThWriteEtc) then
  begin
    FThWriteEtc.TerminateThread;
    FThWriteEtc.Free;
  end;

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
      0:
        begin
          MenuPArr[i].SetOnImage('.\Image\energy32.png');
          MenuPArr[i].SetOffImage('.\Image\energy32.png');
        end;
      1:
        begin
//          MenuPArr[i].PopupMenu := Pm1;

          MenuPArr[i].SetOnImage('.\Image\electric2.png');
          MenuPArr[i].SetOffImage('.\Image\electric2.png');
        end;
      2:
        begin
//          MenuPArr[i].PopupMenu := Pm1;

          MenuPArr[i].SetOnImage('.\Image\thermometer.png');
          MenuPArr[i].SetOffImage('.\Image\thermometer.png');
        end;
      3:
        begin
//          MenuPArr[i].PopupMenu := Pm1;

          MenuPArr[i].SetOnImage('.\Image\pipe32.png');
          MenuPArr[i].SetOffImage('.\Image\pipe32.png');
        end;
      4:
        begin
//          MenuPArr[i].PopupMenu := Pm1;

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

      if (i = 1) then                            // 전력센서 하부메뉴 구성
      begin
        k := 1; // For SensorSeq
        MenuPArr[i].Opened := True;

        for j := Low(MenuCGrp[i]) to High(MenuCGrp[i]) do
        begin
          LabelCaption := GrpIMenuC[i].ArrIMenuC[j].Caption;
          BldSeq       := MenuPArr[i].BldSeq;   // 건물 순서
          SensorCode   := '02';                 // 센서 종류
          SensorSeq    := Format('%3.3d', [k]); // 센서 순서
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

          MenuCGrp[i][j].OnClick := PanelClick; // 사용자 정의 클릭 이벤트 연결
          MenuCGrp[i][j].PopupMenu := Pm1;
        end;

      end
      else if (i = 4) then                            // 시설 장치 하부메뉴 구성
      begin
        MenuPArr[i].Opened := True;

        for j := Low(MenuCGrp[i]) to High(MenuCGrp[i]) do
        begin
          LabelCaption := GrpIMenuC[i].ArrIMenuC[j].Caption;
          if not EquipMap.TryGetValue(LabelCaption, EquipNo) then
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
          MenuCGrp[i][j].PopupMenu := Pm1;
        end;

      end;


    end;

  end;

  DispMenu;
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

procedure TMainF.MenuPArrowClick(Sender: TObject);
begin
  DispMenu;
end;

procedure TMainF.PanelClick(Sender: TObject);
var
  i, j, MenuNo, i1, j1, k: integer;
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

  with SelMenu  do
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

  // 클릭 시 색상 변경 (예제 기능)
  ColorValue := Random($FFFFFF); // 랜덤 색상 설정
  TMenuPn(Sender).Color := ColorValue;

  Label2.Caption := Format('color : #%.6X', [ColorToRGB(ColorValue)]);

  MenuNo := TMenuPn(Sender).Tag;
  // showmessage(inttostr(MenuNo));
  Label1.Caption := 'Menu.Tag =' + IntToStr(MenuNo);
  LblTblnm.Caption := TMenuPn(Sender).Tag_Id;
  LblEquip.Caption := TMenuPn(Sender).EquipNo;
  LblMenuCap.Caption := SelMenu.MenuPn.LabelCaption;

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
      if (MenuNo div 100 = 2) then      // 전력센서 child
      begin
        PnRight.ActiveCardIndex := 6;

        if EDataF = nil then Application.CreateForm(TEDataF, EDataF);
        EDataF.Parent := Cd5_Elec;
        EDataF.Align := alClient;
        EDataF.BorderStyle := bsNone;
        EDataF.Show;
        EDataF.Label1.Caption := 'CardName :' + TMenuPn(Sender).LabelCaption;
        EDataF.LblSensor.Caption := TMenuPn(Sender).LabelCaption;
        EDataF.LblBld.Caption := MenuPArr[SelMenu.Par].LabelCaption;
      end
      else if (MenuNo div 100 = 5) then      // 전력센서 child
      begin
        PnRight.ActiveCardIndex := 7;

        if TDataF = nil then Application.CreateForm(TTDataF, TDataF);

        TDataF.Parent := Cd5_Temp;
        TDataF.Align := alClient;
        TDataF.BorderStyle := bsNone;

        TDataF.LbEquip.Caption := SelMenu.MenuPn.LabelCaption;
        TDataF.Show;

        TDataF.Set_Equip(TMenuPn(Sender).EquipNo);

        if TDataF.TCardPn.ActiveCardIndex = 1 then
          TDataF.Set_DbgColor(TMenuPn(Sender).EquipNo);

      end
      else PnRight.ActiveCardIndex := 0;



    end;

  end;


end;

procedure TMainF.BtnStartClick(Sender: TObject);
begin
  // 읽기 스레드 생성 및 시작
  FThreadElec := TThReadElec.Create(LogEvent);
  FThreadElec.Start;
//  FThReadTemp := TThReadTemp.Create(LogEvent);
//  FThReadTemp.Start;

  // 쓰기 스레드 생성 및 시작
//  FThWriteElec := TTh_WriteElec.Create;
//  FThWriteElec.Start;
//  FThWriteEtc := TTh_WriteEtc.Create;
//  FThWriteEtc.Start;

  FIsManuallyStopped := False; // 스레드 시작: 자동 복구 가능 상태로 전환

  BtnStart.Enabled := False;
  BtnPause.Enabled := True;
  BtnResume.Enabled := False;
  BtnStop.Enabled := True;
end;

procedure TMainF.BtnPauseClick(Sender: TObject);
begin
  if Assigned(FThreadElec) then
    FThreadElec.Pause;
  if Assigned(FThReadTemp) then
    FThReadTemp.Pause;

  BtnPause.Enabled := False;
  BtnResume.Enabled := True;
end;

procedure TMainF.BtnResumeClick(Sender: TObject);
begin
  if Assigned(FThreadElec) then
    FThreadElec.Resume;
  if Assigned(FThReadTemp) then
    FThReadTemp.Resume;

  BtnPause.Enabled := True;
  BtnResume.Enabled := False;
end;

procedure TMainF.BtnStopClick(Sender: TObject);
begin
  if Assigned(FThreadElec) then
  begin
    // 일시 중지 상태라면 해제
    if FThreadElec.Paused then
      FThreadElec.Resume;

    // 스레드 종료 요청
    FThreadElec.TerminateThread;

    // 스레드 종료 대기 (5초 타임아웃)
    if WaitForSingleObject(FThreadElec.Handle, 5000) = WAIT_TIMEOUT then
    begin
      MemoLog.Lines.Add('FThread Stop Timeout!!');
      // 타임아웃 시 추가 처리 (필요 시)
      // 주의: TerminateThread API는 최후의 수단으로만 사용
      // TerminateThread(FThreadElec.Handle, 0);
    end
    else
    begin
      MemoLog.Lines.Add('FThread Stopped Successfully');
    end;

    // 스레드 객체 정리
    FreeAndNil(FThreadElec);
    Application.ProcessMessages;
  end;

{
  if Assigned(FThReadTemp) then
  begin
    FThReadTemp.TerminateThread;
    FThReadTemp.Free;
    FThReadTemp := nil;
  end;
  if Assigned(FThWriteElec) then
  begin
    FThWriteElec.TerminateThread;
    FThWriteElec.Free;
    FThWriteElec := nil;
  end;
  if Assigned(FThWriteEtc) then
  begin
    FThWriteEtc.TerminateThread;
    FThWriteEtc.Free;
    FThWriteEtc := nil;
  end;
}
  FIsManuallyStopped := True; // 강제 중지: 자동 복구 비활성화

  BtnStart.Enabled := True;
  BtnPause.Enabled := False;
  BtnResume.Enabled := False;
  BtnStop.Enabled := False;

  Timer1.Enabled := False; // 타이머 비활성화
end;

procedure TMainF.Timer1Timer(Sender: TObject);
begin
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
end;

procedure TMainF.LogEvent_Direct(EvtType: TLogEventType; Msg,Data1: string);
var
  LogEvt : TLogEvent;
begin
  LogEvt.Timestamp := Now;
  LogEvt.EventType := EvtType;
  LogEvt.Message := Msg;
  LogEvt.Data := Data1;

  LogEvent(LogEvt);
end;

procedure TMainF.LogEvent(const LogEvent: TLogEvent);
var
  LogLine: string;
begin
  LogLine := FormatDateTime('yyyy-mm-dd hh:nn:ss', LogEvent.Timestamp) + ' ';
  case LogEvent.EventType of
    etInfo: LogLine := LogLine + '[INFO] ';
    etError: LogLine := LogLine + '[ERROR] ';
    etData: LogLine := LogLine + '[DATA] ';
  end;
  LogLine := LogLine + LogEvent.Message;
  if LogEvent.Data <> '' then
    LogLine := LogLine + ' - ' + LogEvent.Data;

  MemoLog.Lines.Add(LogLine);
  if Assigned(FFileLogger) then
    FFileLogger.WriteLog(LogEvent);
end;

procedure TMainF.PnNetErr(AVisible: Boolean);
begin
  PanelNetErr.Visible := AVisible;
end;

procedure TMainF.PnRenTopMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ReleaseCapture;
  SendMessage(PnMenuItem.Handle, WM_SYSCOMMAND, $F012, 0 );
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
  while (Dm.LocalQueElec[0].QueueSize > 0) do
  begin
    WaitResult := Dm.LocalQueElec[0].PopItem(ElecData);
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
  while (Dm.LocalQueTemp[0].QueueSize > 0) do
  begin
    WaitResult := Dm.LocalQueTemp[0].PopItem(TempData);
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
  while (Dm.LocalQueFlow[0].QueueSize > 0) do
  begin
    WaitResult := Dm.LocalQueFlow[0].PopItem(FlowData);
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

end.
