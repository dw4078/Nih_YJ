 unit Yj_001u;

interface

uses
  MenuPanel, CommonTypes,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.Imaging.pngimage, Vcl.ExtCtrls,Vcl.Menus, System.ImageList,
  Vcl.ImgList, Vcl.StdCtrls, Vcl.WinXPanels, Vcl.Buttons, DateUtils,
  System.SyncObjs;

type
  TSelMenu = record
    MenuPn : TMenuPn;
    Par : integer;
    Chd : integer;
  end;

  TArrMenu = array of TMenuPn;

  TMainF = class(TForm)
    PnTop: TPanel;
    PnLeft: TPanel;
    ImgTop: TImage;
    ImgLBack: TImage;
    ScrollBox: TScrollBox;
    CardPn: TCardPanel;
    Card0: TCard;
    Pm1: TPopupMenu;
    N1: TMenuItem;
    PnMenuItem: TPanel;
    Label7: TLabel;
    EdRen: TEdit;
    BtnRen: TBitBtn;
    PnRenTop: TPanel;
    sBtn1: TSpeedButton;
    Memo1: TMemo;
    Button1: TButton;
    Label1: TLabel;
    Label2: TLabel;
    Panel1: TPanel;
    Button2: TButton;
    Button3: TButton;
    Card1: TCard;
    Card2: TCard;
    Card3: TCard;
    LbNotiL: TLabel;
    LbNotiR: TLabel; // TTPFull 사용

    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure N1Click(Sender: TObject);
    procedure BtnRenClick(Sender: TObject);
    procedure sBtn1Click(Sender: TObject);
    procedure PnRenTopMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Pm1Popup(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);

    procedure TableUpdated(const UpdateEvent: TTableUpdateEvent);

  private
//    FThRead: TDataReadThread;
//    FWriteThs: TArray<TDataWriteThread>;   // 쓰기 스레드 배열
//    FWriteRThs: TArray<TDataWriteRThread>; // Remote Db 쓰기 스레드 배열
    MenuPn: TMenuPn; // 클래스 변수로 선언
    { Private declarations }
    procedure MkMenu;
    procedure DispMenu;
    procedure MenuPArrowClick(Sender: TObject);
    procedure LogEvent(const LogEvent: TLogEvent);

    procedure ArrangeDate;
    procedure ArrTblDate(TableName : string);
    procedure StopThreadsAndWaitForQueues;
    procedure CalcSensorData(TableName : string);

  public
    SelMenu : TSelMenu;
    { Public declarations }
    procedure PanelClick(Sender: TObject);
  end;

var
  MainF: TMainF;
  MenuPArr: array of TMenuPn;
  MenuCGrp: array of TArrMenu;
  EdMenu: TMenuPn;
  CSLock: TCriticalSection;
  CalcCnt : integer;

//  CardP, CardC : array of TCard;

  // cLCream -> FFFBF0
implementation

{$R *.dfm}

uses
  System.TypInfo, DtMdl;

procedure TMainF.FormCreate(Sender: TObject);
var
  i : integer;
begin
//  FThread := nil;

  CardPn.Align := alClient;
  PnMenuItem.Left := 270;
  PnMenuItem.Top  := 75;
  Label1.Caption  := '';
  Label2.Caption  := '';
  LbNotiL.Caption := '';
  LbNotiR.Caption := '';
  CSLock := TCriticalSection.Create;

  Dm.SetMenuInfo;

  MkMenu;
  CardPN.ActiveCardIndex := 0;
end;

procedure TMainF.FormDestroy(Sender: TObject);
begin
{
  if Assigned(FThread) then
  begin
    FThread.Terminate;
    FThread.WaitFor;
    FThread := nil;

    CSLock.Free;
  end;
}
end;


procedure TMainF.TableUpdated(const UpdateEvent : TTableUpdateEvent);
begin

  if Assigned(SelMenu.MenuPn) and (UpdateEvent.SourceType = ustLocal) and
    (UpdateEvent.TableName = SelMenu.MenuPn.Tag_Id) then
  begin
    CalcSensorData(UpdateEvent.TableName);
    LbNotiL.Caption := 'Noti(Local): Table ' + UpdateEvent.TableName + ', Data Time = ' +
                       FormatDateTime('yyyy-mm-dd hh:nn:ss', UpdateEvent.Timestamp);
  end;

  if Assigned(SelMenu.MenuPn) and (UpdateEvent.SourceType = ustRemote) then
  begin
    LbNotiR.Caption := 'Noti(Remote): Table ' + UpdateEvent.TableName + ', Data Time = ' +
                       FormatDateTime('yyyy-mm-dd hh:nn:ss', UpdateEvent.Timestamp);
  end;

end;

procedure TmainF.StopThreadsAndWaitForQueues;
begin
end;


procedure TMainF.MkMenu;
var
  i, j, k: integer;
  SubMenu: TArrMenu;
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
          MenuPArr[i].PopupMenu := Pm1;

          MenuPArr[i].SetOnImage('.\Image\electric2.png');
          MenuPArr[i].SetOffImage('.\Image\electric2.png');
        end;
      2:
        begin
          MenuPArr[i].PopupMenu := Pm1;

          MenuPArr[i].SetOnImage('.\Image\thermometer.png');
          MenuPArr[i].SetOffImage('.\Image\thermometer.png');
        end;
      3:
        begin
          MenuPArr[i].PopupMenu := Pm1;

          MenuPArr[i].SetOnImage('.\Image\flow32.png');
          MenuPArr[i].SetOffImage('.\Image\flow32.png');
        end;
      4:
        begin
          MenuPArr[i].SetOnImage('.\Image\event32.png');
          MenuPArr[i].SetOffImage('.\Image\event32.png');
        end;
      5:
        begin
          MenuPArr[i].SetOnImage('.\Image\setting32.png');
          MenuPArr[i].SetOffImage('.\Image\setting32.png');
        end;
//      6:
//        begin
//          MenuPArr[i].SetOnImage('.\Image\report32.png');
//          MenuPArr[i].SetOffImage('.\Image\report32.png');
//        end;
    end;

    SubMenu := MenuCGrp[i];
    SetLength(MenuCGrp[i], Arr_MenuPI[i].SubCount); // 하위메뉴 원소별 크기 설정

    if Length(MenuCGrp[i]) > 0 then
    begin

      k := 1; // For SensorSeq
      MenuPArr[i].Opened := True;

      for j := Low(MenuCGrp[i]) to High(MenuCGrp[i]) do
      begin
        MenuCGrp[i][j] := TMenuPn.Create(Self);
        MenuCGrp[i][j].Parent := ScrollBox;
        MenuCGrp[i][j].BldSeq := MenuPArr[i].BldSeq; // BldSeq
        MenuCGrp[i][j].SensorCode := '02'; // SensorCode
        MenuCGrp[i][j].SensorSeq := Format('%3.3d', [k]); // SensorSeq
        inc(k);
        MenuCGrp[i][j].Tag_Id := 't' + MenuPArr[i].BldSeq // Tag_Id
                               + MenuCGrp[i][j].SensorCode + MenuCGrp[i][j].SensorSeq;

        MenuCGrp[i][j].Tag := 100 * (i + 1) + (j + 1);
        MenuCGrp[i][j].MenuLevel := 2;
        MenuCGrp[i][j].LabelCaption := GrpIMenuC[i].ArrIMenuC[j].Caption;

        MenuCGrp[i][j].OnClick := PanelClick; // 사용자 정의 클릭 이벤트 연결
        MenuCGrp[i][j].PopupMenu := Pm1;
      end;
    end;

  end;

  DispMenu;
end;

procedure TMainF.N1Click(Sender: TObject);
var
  TargetComponent: TComponent;
begin
  // Sender는 TMenuItem이고, 부모 PopupMenu의 PopupComponent를 이용
  EdMenu := nil;

  if (Sender is TMenuItem) and (TMenuItem(Sender).GetParentMenu is TPopupMenu)
  then
  begin
    TargetComponent := TPopupMenu(TMenuItem(Sender).GetParentMenu)
      .PopupComponent;

    if TargetComponent is TMenuPn then
    begin
      // 해당 TEdit의 텍스트 변경
      PnMenuItem.Visible := True;
      EdMenu := TMenuPn(TargetComponent);

      EdRen.Text := EdMenu.LabelCaption;
    end;
  end;

end;

procedure TMainF.BtnRenClick(Sender: TObject);
var
  i1, j1, k: integer;
begin
  if EdMenu = nil then
    Exit;

  k := EdMenu.Tag;
  if (k < 100) then i1 := k - 1
  else
  begin
    i1 := (k div 100) - 1;
    j1 := (k mod 100) - 1;
  end;

  if (EdMenu.MenuLevel = 1) then
  begin
    MenuPArr[i1].LabelCaption := Trim(EdRen.Text);

    with Dm.QryG do
    begin
      Close;
      Sql.Clear;
      Sql.Add('UPDATE cds SET cdnm = :cdnm ');
      Sql.Add('WHERE cdno = :cdno          ');
      ParamByName('cdnm').asString := EdRen.Text;
      ParamByName('cdno').asString := 'B1' + EdMenu.BldSeq;
      ExecSql;
    end;

  end
  else if (EdMenu.MenuLevel = 2) then
  begin
    MenuCGrp[i1][j1].LabelCaption := Trim(EdRen.Text);

    with Dm.QryG do
    begin
      Close;
      Sql.Clear;
      Sql.Add('UPDATE atag SET tag_name = :tag_name ');
      Sql.Add('WHERE tag_id = :tag_id               ');
      ParamByName('tag_name').asString := EdRen.Text;
      ParamByName('tag_id').asString   := EdMenu.Tag_Id;
      ExecSql;
    end;
  end;

//  Dm.SetMenuInfo;
end;


procedure TMainF.Button2Click(Sender: TObject);
var
  TblName : string;
begin
  Dm.TblTag.First;

  while not Dm.TblTag.Eof do
  begin

    TblName := Dm.TblTag.FieldByName('TAG_ID').AsString;

    with Dm.QryG do
    begin
      Close;
      Sql.Clear;
      Sql.Add('DELETE FROM ' + TblName);

      try
        ExecSQL;
        Memo1.Lines.Add('Deleted data from ' + TblName);
      except
        on E: Exception do
          Memo1.Lines.Add('Error deleting from ' + TblName);
      end;

    end;

    Dm.TblTag.Next;
  end;
end;

procedure TMainF.Button3Click(Sender: TObject);
begin
  ArrangeDate;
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

  case MenuNo of
    1    : CardPn.ActiveCardIndex := 1;
    2..5 : CardPn.ActiveCardIndex := 2;
  end;


end;

procedure TMainF.Pm1Popup(Sender: TObject);
var
  SelMenu : tMenuPn;
begin
  SelMenu := tMenuPn(Pm1.PopupComponent);

  if SelMenu.MenuLevel = 1 then
  begin
    N1.Caption := '건물이름 변경';
    PnRenTop.Caption := '  건물이름 변경';
  end
  else if SelMenu.MenuLevel = 2 then
  begin
    N1.Caption := '센서이름 변경';
    PnRenTop.Caption := '  센서이름 변경';
  end;

end;

procedure TMainF.PnRenTopMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ReleaseCapture;
  SendMessage(PnMenuItem.Handle, WM_SYSCOMMAND, $F012, 0 );
end;

procedure TMainF.sBtn1Click(Sender: TObject);
begin
  PnMenuItem.Visible := False;
end;

procedure TMainF.MenuPArrowClick(Sender: TObject);
begin
  DispMenu;
end;


procedure TMainF.LogEvent(const LogEvent: TLogEvent);
var
  LogLine: string;
begin
  if Pos('Record retrieved', LogEvent.Message) > 0 then
    Memo1.Lines.Add('');

  if Pos('Calculated Data', LogEvent.Message) > 0 then
    LogLine := StringOfChar(' ', 28) // 타임스탬프 길이만큼 공백
  else
    LogLine := FormatDateTime('yy-mm-dd hh:nn:ss', LogEvent.Timestamp);

  LogLine := LogLine + ' -[' + GetEnumName(TypeInfo(TLogEventType), Ord(LogEvent.EventType)) + '] ' +
             LogEvent.Message;
  if LogEvent.Data <> '' then
    LogLine := LogLine +' | ' + #9 + LogEvent.Data;
  Memo1.Lines.Add(LogLine);
end;


procedure TMainF.ArrangeDate;
var
  TblNm, TmpTblNm : string;
begin
{
-- 세션 변수 초기화
SET @rn := 0;

-- 정렬된 데이터를 임시 테이블로 만들고 행 번호 부여
CREATE TEMPORARY TABLE tmp_t0102001 AS
SELECT
    Rec,
    (@rn := @rn + 1) AS rn
FROM t0102001
ORDER BY Rec;

-- 업데이트
UPDATE t0102001 t
JOIN tmp_t0102001 tmp ON t.Rec = tmp.Rec
SET t.Rec = TIMESTAMPADD(MINUTE, (tmp.rn - 1) * 15, '2025-01-01 00:00:00');
}
  Dm.TblTag.First;

  while not Dm.TblTag.Eof do
  begin
    TblNm := Dm.TblTag.FieldByName('TAG_ID').AsString;
    TmpTblNm := 'tmp_' + TblNm;

    Memo1.Lines.Add(TblNm + ', ' + TmpTblNm + ' Processing!!');

    with Dm.QryG do
    begin
      // 1단계: 변수 초기화
      Close;
      SQL.Text := 'SET @rn := 0';
      ExecSQL;

      // 2단계: 임시 테이블 생성
      Close;
      SQL.Text :=
        'CREATE TEMPORARY TABLE ' + TmpTblNM + ' AS ' +
        'SELECT Rec, (@rn := @rn + 1) AS rn ' +
        'FROM ' + TblNM + ' ' +
        'ORDER BY Rec';
      ExecSQL;

      // 3단계: UPDATE 수행
      Close;
      SQL.Text :=
        'UPDATE ' + TblNm + ' t ' +
        'JOIN ' + TmpTblNm + ' tmp ON t.Rec = tmp.Rec ' +
        'SET t.Rec = TIMESTAMPADD(MINUTE, (tmp.rn - 1) * 15, ''2025-01-01 00:00:00'')';
      ExecSQL;
    end;

    Dm.TblTag.Next;
  end;

end;

procedure TMainF.ArrTblDate(TableName : string);
var
  uTime : tDatetime;
  i : integer;
begin
  with Dm.QryG do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM ' + TableName + ' ORDER BY rec ');
    Open;
  end;

  memo1.Lines.Add('');
  memo1.Lines.Add(FormatDateTime('yy-mm-dd hh:nn:ss ', now) + TableName + ' Date Rearrange Start!!');

  i := 1;
  Memo1.Lines.Add(inttostr(i) + '/' + inttostr(Dm.QryG.RecordCount));

  uTime := EncodeDateTime(2020, 1, 1, 0, 0, 0, 0);


  while not Dm.QryG.Eof do
  begin

    Dm.QryH.SQL.Text := 'UPDATE ' + TableName + ' SET rec = :nrec ' +
                        'WHERE rec = :orec ';
    Dm.QryH.ParamByName('nrec').AsDateTime := uTime;
    Dm.QryH.ParamByName('orec').AsDateTime := Dm.QryG.FieldByName('rec').AsDateTime;
    Dm.QryH.ExecSQL;

    Memo1.Lines[Memo1.Lines.Count - 1] := inttostr(i) + '/' + inttostr(Dm.QryG.RecordCount);

    uTime := IncMinute(uTime, 15);
    inc(i);
    Dm.QryG.Next;
  end;
  Application.ProcessMessages;


  i := 1;
  Dm.QryG.Close;
  Dm.QryG.Open;
  uTime := EncodeDateTime(2025, 1, 1, 0, 0, 0, 0);

  while not Dm.QryG.Eof do
  begin
    Memo1.Lines[Memo1.Lines.Count - 1] := inttostr(i) + '/' + inttostr(Dm.QryG.RecordCount);

    Dm.QryH.SQL.Text := 'UPDATE ' + TableName + ' SET rec = :nrec ' +
                        'WHERE rec = :orec ';
    Dm.QryH.ParamByName('nrec').AsDateTime := uTime;
    Dm.QryH.ParamByName('orec').AsDateTime := Dm.QryG.FieldByName('rec').AsDateTime;
    Dm.QryH.ExecSQL;

    uTime := IncMinute(uTime, 15);
    inc(i);
    Dm.QryG.Next;
  end;

  memo1.Lines.Add(FormatDateTime('yy-mm-dd hh:nn:ss ', now) + TableName + ' Date Rearrange Finish!!');
  memo1.Lines.Add('');
  Application.ProcessMessages;

end;


procedure TMainF.CalcSensorData(TableName : string);
begin
end;

end.
