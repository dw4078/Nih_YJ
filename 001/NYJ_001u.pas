unit NYJ_001u;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, IdBaseComponent,
  IdComponent, IdTCPConnection, IdTCPClient, IdModBusClient, System.Diagnostics,
  UniProvider, MySQLUniProvider, Data.DB, MemDS, DBAccess, Uni, SyncObjs,
  DBGridEhGrouping, ToolCtrlsEh, DBGridEhToolCtrls, DynVarsEh, EhLibVCL,
  GridsEh, DBAxisGridsEh, DBGridEh, Vcl.ExtCtrls, Vcl.DBCtrls, ComObj,
  scExcelExport, Vcl.Buttons, IOUtils, DateUtils, IdGlobal, Th_read001;

const
  Ver1 = '1.01.25032.51';

type
  TTagRec = record
    TID  : string;
    TNAME: string;
    TTYPE: smallint;
    TSEQ : smallint;
    DLEN : integer;
    TUSE : boolean;
    UID  : integer;
    ERRCNT : smallint;
  end;

  TForm1 = class(TForm)
    mctPLC: TIdModBusClient;
    BtnExl: TButton;
    BtnInitDb: TButton;
    BtnRd: TButton;
    BtnStop: TButton;
    Button1: TButton;
    CBoxTable: TComboBox;
    ChkSaveToDB: TCheckBox;
    ChView: TCheckBox;
    Conn: TUniConnection;
    Dbg1: TDBGridEh;
    DBNavigator1: TDBNavigator;
    DS1: TUniDataSource;
    EdPort: TEdit;
    edtIPAddress: TEdit;
    ExlExp: TscExcelExport;
    GroupBox1: TGroupBox;
    Label1: TLabel;
    Label4: TLabel;
    LblExl: TLabel;
    Memo1: TMemo;
    Prov1: TMySQLUniProvider;
    QryG: TUniQuery;
    QryH: TUniQuery;
    QryI: TUniQuery;
    BtnExit: TButton;
    LblTag: TLabel;
    Label3: TLabel;
    Label5: TLabel;
    LblKwh: TLabel;
    LblCo2: TLabel;
    Label9: TLabel;
    Label7: TLabel;
    LblToe: TLabel;
    Label6: TLabel;
    QryE: TUniQuery;
    Label8: TLabel;
    Rb20: TRadioButton;
    Rb30: TRadioButton;
    Rb60: TRadioButton;
    Label2: TLabel;
    GroupBox2: TGroupBox;
    BtnKwhSet: TButton;
    Ed1s: TEdit;
    Ed1f: TEdit;
    Ed3s: TEdit;
    Ed3f: TEdit;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    PnNet: TPanel;
    PnData: TPanel;
    BtnSetup: TButton;
    PnTag: TPanel;
    DBGridEh1: TDBGridEh;
    DsT: TUniDataSource;
    TblT: TUniTable;
    TblTTAG_ID: TStringField;
    TblTTAG_TYPE: TSmallintField;
    TblTTAG_SEQ: TSmallintField;
    TblTRCV_LENGTH: TIntegerField;
    TblTTAG_USE: TBooleanField;
    TblTUNIT_ID: TIntegerField;
    BtnCc: TBitBtn;
    Panel1: TPanel;
    sBtn1: TSpeedButton;
    Label16: TLabel;
    RbYes: TRadioButton;
    RbNO: TRadioButton;
    BtnCh1: TBitBtn;
    Timer1: TTimer;
    Timer2: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure BtnRdClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure BtnInitDbClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ChViewClick(Sender: TObject);
    procedure CBoxTableClick(Sender: TObject);
    procedure QryIAfterOpen(DataSet: TDataSet);
    procedure BtnExlClick(Sender: TObject);
    procedure BtnExitClick(Sender: TObject);
    procedure BtnEvtClick(Sender: TObject);
    procedure QryEAfterOpen(DataSet: TDataSet);
    procedure Rb20Click(Sender: TObject);
    procedure BtnKwhSetClick(Sender: TObject);
    procedure BtnSetupClick(Sender: TObject);
    procedure TblTTAG_TYPEGetText(Sender: TField; var Text: string;
      DisplayText: Boolean);
    procedure BtnCcClick(Sender: TObject);
    procedure sBtn1Click(Sender: TObject);
    procedure TblTAfterPost(DataSet: TDataSet);
    procedure TblTAfterScroll(DataSet: TDataSet);
    procedure Panel1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure BtnCh1Click(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
  private
    FReadThread: TReadThread;     // 스레드 참조 변수
    LastLogTime: TDateTime;       // 마지막으로 파일을 열었던 시간
    FIsLogFileOpen: Boolean;      // 파일 열림 상태를 추적하는 변수
    procedure ReadThreadTerminate(Sender: TObject);
    procedure StartReadThread;
    procedure StopReadThread;
    procedure GetKwh;
    function  IsExcelInstalled: Boolean;
    procedure GetTagData;
    function  IsDeviceRunning(const IpAddress: string; const Port: Integer): Boolean;
    procedure AppendDbLog(TagId: string; const Msg: string);
  public
    { Public declarations }
    procedure RefreshData;
    procedure ShowMemo(S:string);
    procedure PnNetErr(Err: boolean);
    procedure PnDataErr(Err: boolean);
    procedure SetTagData(TId:string; TUSE: Boolean);
    procedure OpenLogFile;
    procedure CloseLogFile;
    function  FileIsOpen: Boolean;          // 파일 Open 여부 확인 함수
    procedure UpdateLog(const Msg: string); // 로그 파일에 기록할 메서드
    procedure AddMemo(const Msg: string);
    procedure RestartThread;
end;

var
  Form1: TForm1;
  Min1Pow, Max1Pow, Min3Pow, Max3Pow : integer;
  TcpErr, DataErr: Boolean;
  FetchInterval, TcpErr_Hold, TcpErr_Cnt : integer;
  TagR: array of TTagRec;
implementation

{$R *.dfm}
var
  Dsp_Tag_Type : smallint;
  ExcelInst, DataModified: Boolean;
  LogFile1: TextFile;
  LogFileName1: string;
  DevChk_Cnt : integer;

{ TForm1 }
// Log file 작성
// 매일 오전 오후 작성
procedure TForm1.UpdateLog(const Msg: string);
var
  CurrentTime: TDateTime;
begin
  CurrentTime := Now;

  AddMemo(Msg);

  if (HourOf(CurrentTime) = 0) or (HourOf(CurrentTime) = 12) then begin
    if (CurrentTime - LastLogTime) > 1/24 then begin
      CloseLogFile;

      OpenLogFile;
    end;
  end;

  if FileIsOpen then begin
    Writeln(LogFile1, Msg);
    Flush(LogFile1);
  end;

end;

// 화면상의 메모구역에 메시지 작성
procedure TForm1.AddMemo(const Msg: string);
var
  ExcessLines, i, OldPos: Integer;
begin
  Memo1.Lines.Add(Msg);
  OldPos := Memo1.SelStart;             // 현재 커서 위치 저장

  if Memo1.Lines.Count > 2048 then begin
    ExcessLines := Memo1.Lines.Count - 2048;
    if ExcessLines > 0 then begin
      for i := 1 to ExcessLines do
        Memo1.Lines.Delete(0);
    end;
  end;

  Memo1.SelStart := OldPos;             // 커서 위치 복원
  Memo1.Perform(EM_SCROLLCARET, 0, 0);  // 화면 갱신 방지

end;

// 신규 로그파일 생성
procedure TForm1.OpenLogFile;
var
  DateStr, PeriodStr, LogDir: string;
begin
  DateStr := FormatDateTime('yymmdd', Now);

  if HourOf(Now) < 12 then PeriodStr := '_AM'
  else PeriodStr := '_PM';

  LogDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'Log';
  if not DirectoryExists(LogDir) then TDirectory.CreateDirectory(LogDir);

  LogFileName1 := Format('%s%s%s%s.txt', [LogDir, PathDelim, DateStr, PeriodStr]);

  AssignFile(LogFile1, LogFileName1);
  if FileExists(LogFileName1) then Append(LogFile1)
  else Rewrite(LogFile1);

  memo1.Lines.Add('LogFile Open: ' + LogFileName1);

  FIsLogFileOpen := True;  // 파일이 열렸으므로 상태를 True로 설정
  LastLogTime := Now;
end;

// 로그파일 닫기
procedure TForm1.CloseLogFile;
begin
  if FIsLogFileOpen then begin
    CloseFile(LogFile1);
    FIsLogFileOpen := False;  // 파일을 닫았으므로 상태를 False로 설정
  end;
end;

// 파일 Open 여부 확인
function TForm1.FileIsOpen: Boolean;
begin
  Result := FIsLogFileOpen;
end;

// Working 스레드 시작 프로시져
procedure TForm1.StartReadThread;
begin
  if Assigned(FReadThread) then Exit; // 이미 스레드가 실행 중인 경우

  try
    FReadThread := TReadThread.Create(edtIPAddress.Text,
                             StrToIntDef(EdPort.Text, 502), chkSaveToDB.Checked);
    FReadThread.OnTerminate := ReadThreadTerminate;
  except
    on E: Exception do
    begin
      ShowMemo('Thread 시작실패: ' + E.Message);
    end;
  end;
end;

// Working 스레드 종료 프로시져
procedure TForm1.StopReadThread;
begin
  try
    if Assigned(FReadThread) then begin
      FReadThread.TerminateThread;  // 중지 요청
      FReadThread.WaitFor;          // 스레드 종료 대기
      FreeAndNil(FReadThread);      // 스레드 메모리 해제
    end;
  except
    on E: Exception do
    begin
      ShowMemo('Thread 종료실패: ' + E.Message);
//      DbLog('', 'ModBus 연결 실패: ' + E.Message);
    end;
  end;
end;

// TblT 동작 관련함수
procedure TForm1.TblTAfterPost(DataSet: TDataSet);
begin
  DataModified := true;
end;

procedure TForm1.TblTAfterScroll(DataSet: TDataSet);
begin
  if TblT.FieldByName('TAG_USE').AsBoolean then RbYes.Checked := true
  else RbNo.Checked := true;
end;

procedure TForm1.TblTTAG_TYPEGetText(Sender: TField; var Text: string;
  DisplayText: Boolean);
Var
  iTemp : integer;
begin
  if DisplayText then begin
     iTemp := Sender.AsInteger;
     if iTemp = 1 then Text := '단상'
     else if iTemp = 2 then Text := '3상3선'
     else if iTemp = 3 then Text := '3상4선';
  end;
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
  Timer1.Enabled := false;
  RestartThread;
end;

// Network 오류시 Retry 를 위한 timer
procedure TForm1.Timer2Timer(Sender: TObject);
var
  Msg1 : string;
begin
  Timer2.Enabled := False; // 타이머 일시 중지

  if IsDeviceRunning(edtIPAddress.Text, StrToIntDef(EdPort.Text, 8000)) then
  begin
    Msg1 := 'Device Alive! (' + IntToStr(DevChk_Cnt) + '): ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
    UpdateLog(Msg1);
    AppendDbLog('',Msg1);
    DevChk_Cnt := 0;
    BtnRdClick(BtnRd); // 스레드 재시작
  end
  else
  begin
    Msg1 := 'Device Fault! (' + IntToStr(DevChk_Cnt) + '): ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
    UpdateLog(Msg1);
    AppendDbLog('',Msg1);
    Inc(DevChk_Cnt); // 반복 횟수 증가

    // 대기 시간 조정
    if DevChk_Cnt < 3 then Timer2.Interval := 10000
    else if (DevChk_Cnt >=  3) and (DevChk_Cnt <  6) then Timer2.Interval := 20000
    else if (DevChk_Cnt >=  6) and (DevChk_Cnt <  9) then Timer2.Interval := 60000
    else if (DevChk_Cnt >=  9) and (DevChk_Cnt < 12) then Timer2.Interval := 60000 * 5
    else if (DevChk_Cnt >= 12) and (DevChk_Cnt < 15) then Timer2.Interval := 60000 * 10
    else Timer2.Interval := 60000 * 30;

    Timer2.Interval := Timer2.Interval - 1000;
    Timer2.Enabled := True; // 다음 체크를 위해 타이머 재개
  end;
end;

// Working 스레드 재시작 프로시져
procedure TForm1.RestartThread;
begin
  StopReadThread;
  DevChk_Cnt := 0; // 변수 초기화

  Timer2.Interval := 100; // 타이머 초기 간격 설정
  Timer2.Enabled := True; // 타이머 시작
end;

// Dbgrid의 데이터 Refresh 프로시져 (event/data 를 구분해서 처리함)
procedure TForm1.RefreshData;
begin
  if CboxTable.ItemIndex = 0 then begin
    if ChView.Checked and QryE.Active  then begin
      QryE.Refresh;
      QryE.First;
    end;
  end
  else if CboxTable.ItemIndex >= 1 then begin
    if QryI.Active then begin
      QryI.Refresh;
      QryI.First;
      GetKwh;
    end;
  end;
end;

// 센서 규격 설정 Panel 닫기
procedure TForm1.sBtn1Click(Sender: TObject);
begin
  BtnCcClick(sBtn1);
end;

procedure TForm1.BtnRdClick(Sender: TObject);
begin
  BtnRd.Enabled := False;       // BtnRd 비활성화
  BtnStop.Enabled := True;      // BtnStop 활성화
  BtnInitDb.Enabled := False;

  StartReadThread;              // 스레드 시작
end;

// 센서 규격 설정
procedure TForm1.BtnSetupClick(Sender: TObject);
begin
  if TblT.Active then TblT.Refresh
  else TblT.Open;

  TblT.First;

  PnTag.Visible := true;
  DataModified := false;
end;

procedure TForm1.BtnStopClick(Sender: TObject);
begin
  BtnStop.Enabled := False; // BtnStop 비활성화
  BtnRd.Enabled := True; // BtnRd 활성화
  BtnInitDb.Enabled := True;

  StopReadThread; // 스레드 중지
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  Memo1.Clear;
end;


procedure TForm1.CBoxTableClick(Sender: TObject);
var
  i : integer;
begin
  i := CboxTable.ItemIndex;
  if i = 0 then begin
    LblTag.Caption := '';
    LblKwh.Caption := '';
    LblToe.Caption := '';
    LblCo2.Caption := '';
    Label6.Caption := '';
    Label7.Caption := '';
    Label8.Caption := '';
    BtnExl.Enabled := false;

    Ds1.DataSet := QryE;
    with QryE do begin
      Close;
      Sql.Clear;
      SQl.Add('SELECT * FROM hevent ');
      SQl.Add('ORDER BY Rec DESC ');
      Open;
    end;

  end
  else begin
    BtnExl.Enabled := true;

    LblTag.Caption := CboxTable.Text;
    Label6.Caption := 'kWh';
    Label7.Caption := 'toe';
    Label8.Caption := 'tCO2';

    Dsp_Tag_Type := TagR[i - 1].TTYPE;

    Ds1.DataSet := QryI;
    with QryI do begin
      Close;
      Sql.Clear;
      SQl.Add('SELECT * FROM ' + CboxTable.Text);
      SQl.Add(' ORDER BY Rec DESC ');
      Open;
    end;

    GetKwh;
  end;
end;

procedure TForm1.GetKwh;
begin
  if Dsp_Tag_Type = 1 then begin
     LblKwh.Caption := CurrtoStrF(QryI.FieldByName('Whl1').AsFloat, ffnumber, 0);
     LblToe.Caption := FloatToStrF(QryI.FieldByName('Whl1').AsFloat /1000 * 0.229, ffnumber, 18, 5);
     LblCo2.Caption := FloatToStrF(QryI.FieldByName('Whl1').AsFloat /1000 * 0.4747, ffnumber, 18, 5);
  end
  else begin
     LblKwh.Caption := CurrtoStrF(QryI.FieldByName('Whl1').AsFloat +
                                  QryI.FieldByName('Whl2').AsFloat +
                                  QryI.FieldByName('Whl3').AsFloat, ffnumber, 0);
     LblToe.Caption := FloatToStrF((QryI.FieldByName('Whl1').AsFloat +
                                  QryI.FieldByName('Whl2').AsFloat +
                                  QryI.FieldByName('Whl3').AsFloat) /1000 * 0.229, ffnumber, 18, 5);
     LblCo2.Caption := FloatToStrF((QryI.FieldByName('Whl1').AsFloat +
                                  QryI.FieldByName('Whl2').AsFloat +
                                  QryI.FieldByName('Whl3').AsFloat) /1000 * 0.4747, ffnumber, 18, 5);
  end;
end;


procedure TForm1.ChViewClick(Sender: TObject);
begin
  if ChView.Checked then begin
    CboxTable.Enabled := true;
    CBoxTableClick(CBoxTable);
  end
  else begin
    CboxTable.Enabled := False;
    QryI.Close;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  FilePath: string;
begin
  Self.Caption := '동진볼트 TAG 데이터 수집 시스템 ' + 'Ver. ' + Ver1;
//  Form1.ClientWidth := 1920;
//  Form1.ClientHeight := 1017;

  Memo1.Clear;
  LblExl.Caption := '';
  LblTag.Caption := '';
  ExcelInst := False;
  TcpErr := false;
  Timer1.Enabled := false;
  Timer2.Enabled := false;

  Min1Pow := 0;
  Max1Pow := 100000;
  Min3Pow := 0;
  Max3Pow := 100000;

  FetchInterval:= 60000;
  TcpErr_Hold  := 30000;
  TcpErr_Cnt   := 0;

  mctPLC.Port := strtoint(EdPort.Text);

  Conn.ProviderName := 'MySQL';
  Conn.Server := 'localhost';
  Conn.Port   := 3306;
  Conn.Database := 'swins_dj';
  Conn.Username := 'swins';
  Conn.Password := '*swins';
  Conn.LoginPrompt := False;

  Conn.Connect;

  QryH.Connection := Conn;
  QryI.Connection := Conn;

  GetTagData;
  OpenLogFile;
end;

procedure TForm1.GetTagData;
var
  i : integer;
begin
  SetLength(TagR, 0);

  TblT.Close;
  TblT.Open;

  SetLength(TagR, TblT.RecordCount);
  i := 0;
  CBoxTable.Items.Clear;
  CBoxTable.Items.Add('Event');
  TblT.First;

  while not TblT.Eof do begin
    TagR[i].TID := TblT.FieldByName('TAG_ID').AsString;
    TagR[i].TTYPE:= TblT.FieldByName('TAG_TYPE').AsInteger;
    TagR[i].TSEQ := TblT.FieldByName('TAG_SEQ').AsInteger;

    TagR[i].DLEN := TblT.FieldByName('RCV_LENGTH').AsInteger;
    TagR[i].TUSE := TblT.FieldByName('TAG_USE').AsBoolean;
    TagR[i].UID  := TblT.FieldByName('UNIT_ID').AsInteger;
    TagR[i].ERRCNT := 0;

    CBoxTable.Items.Add(TagR[i].TID);

    inc(i);
    TblT.Next;
  end;
  CBoxTable.ItemIndex := 1;
end;

procedure TForm1.SetTagData(TId:string; TUSE: Boolean);
begin
  with QryG do begin
    Close;
    Sql.Clear;
    Sql.Add('UPDATE atag SET TAG_USE = :tuse ');
    Sql.Add('WHERE TAG_ID = :tid ');
    ParamByName('tuse').AsBoolean := TUSE;
    ParamByName('tid').AsString := TID;
    ExecSql;
  end;
end;


procedure TForm1.FormDestroy(Sender: TObject);
begin
  CloseLogFile;
  StopReadThread; // 폼 종료 시 스레드 중지
end;

procedure TForm1.QryEAfterOpen(DataSet: TDataSet);
begin
  Dbg1.Columns[1].DisplayFormat := 'yy-mm-dd HH:mm:ss';
  Dbg1.Columns[1].Alignment := taCenter;
  Dbg1.Columns[2].Width := 100;
  Dbg1.Columns[2].Alignment := taCenter;
  Dbg1.Columns[3].Width := 600;
  Dbg1.Columns[4].Width := 100;
end;

procedure TForm1.QryIAfterOpen(DataSet: TDataSet);
var
  i : integer;
begin
  for i := 0 to Dbg1.Columns.Count - 1 do begin
     if i = 0  then Dbg1.Columns[i].Width := 150
     else Dbg1.Columns[i].Width := 85;
  end;
  Dbg1.Columns[0].DisplayFormat := 'yy-mm-dd HH:mm:ss';
  Dbg1.Columns[0].Alignment := taCenter;

  if Dsp_Tag_Type = 1 then begin
    Dbg1.Columns[1].DisplayFormat := '0.0';
    Dbg1.Columns[2].DisplayFormat := '0.00';
    Dbg1.Columns[3].DisplayFormat := '0.000';
    Dbg1.Columns[4].DisplayFormat := '0,';

    Dbg1.Columns[3].Title.caption := 'kWL1';
    Dbg1.Columns[4].Title.caption := 'kWhL1';
  end

  else if Dsp_Tag_Type = 2 then begin
    Dbg1.Columns[1].DisplayFormat := '0.0';
    Dbg1.Columns[2].DisplayFormat := '0.0';
    Dbg1.Columns[3].DisplayFormat := '0.0';
    Dbg1.Columns[4].DisplayFormat := '0.00';
    Dbg1.Columns[5].DisplayFormat := '0.00';
    Dbg1.Columns[6].DisplayFormat := '0.00';
    Dbg1.Columns[7].DisplayFormat := '0.000';
    Dbg1.Columns[8].DisplayFormat := '0.000';
    Dbg1.Columns[9].DisplayFormat := '0.000';
    Dbg1.Columns[10].DisplayFormat := '0,';
    Dbg1.Columns[11].DisplayFormat := '0,';
    Dbg1.Columns[12].DisplayFormat := '0,';

    Dbg1.Columns[7].Title.caption := 'kWL1';
    Dbg1.Columns[8].Title.caption := 'kWL2';
    Dbg1.Columns[9].Title.caption := 'kWL3';
    Dbg1.Columns[10].Title.caption := 'kWhL1';
    Dbg1.Columns[11].Title.caption := 'kWhL2';
    Dbg1.Columns[12].Title.caption := 'kWhL3';
  end

  else if Dsp_Tag_Type = 3 then begin
    Dbg1.Columns[1].DisplayFormat := '0.0';
    Dbg1.Columns[2].DisplayFormat := '0.0';
    Dbg1.Columns[3].DisplayFormat := '0.0';
    Dbg1.Columns[4].DisplayFormat := '0.00';
    Dbg1.Columns[5].DisplayFormat := '0.00';
    Dbg1.Columns[6].DisplayFormat := '0.00';
    Dbg1.Columns[7].DisplayFormat := '0.00';
    Dbg1.Columns[8].DisplayFormat := '0.000';
    Dbg1.Columns[9].DisplayFormat := '0.000';
    Dbg1.Columns[10].DisplayFormat := '0.000';
    Dbg1.Columns[11].DisplayFormat := '0,';
    Dbg1.Columns[12].DisplayFormat := '0,';
    Dbg1.Columns[13].DisplayFormat := '0,';

    Dbg1.Columns[8].Title.caption := 'kWL1';
    Dbg1.Columns[9].Title.caption := 'kWL2';
    Dbg1.Columns[10].Title.caption := 'kWL3';
    Dbg1.Columns[11].Title.caption := 'kWhL1';
    Dbg1.Columns[12].Title.caption := 'kWhL2';
    Dbg1.Columns[13].Title.caption := 'kWhL3';
  end;

end;

procedure TForm1.Rb20Click(Sender: TObject);
begin
  if Rb20.Checked then FetchInterval := 20000
  else if Rb30.Checked then FetchInterval := 30000
  else if Rb60.Checked then FetchInterval := 60000;

  if Assigned(FReadThread) then
    FReadThread.INTERVAL_MS := FetchInterval;
end;

procedure TForm1.ReadThreadTerminate(Sender: TObject);
begin
  FReadThread := nil;
end;

function TForm1.IsExcelInstalled: Boolean;
begin
  Screen.Cursor := crHourGlass;

  Result := True;
  if ExcelInst then Exit;

  ExcelInst := true;

  try
    LblExl.Caption := '엑셀 설치여부를 확인하고 있습니다';
    CreateOleObject('Excel.Application');
  except
    on E: EOleSysError do begin
      ExcelInst := false;
      Result := False;
    end;
  end;
  Screen.Cursor := crDefault;
end;


procedure TForm1.BtnCh1Click(Sender: TObject);
begin
  TblT.Edit;
  if RbYes.Checked then TblT.FieldByName('TAG_USE').AsBoolean := true
  else TblT.FieldByName('TAG_USE').AsBoolean := false;
  TblT.Post;

  DataModified := true;
end;

procedure TForm1.BtnCcClick(Sender: TObject);
begin
  if DataModified then GetTagData;
  PnTag.Visible := false;
end;

procedure TForm1.BtnEvtClick(Sender: TObject);
begin
//
end;

procedure TForm1.BtnExitClick(Sender: TObject);
begin
  Close;
end;

procedure TForm1.BtnExlClick(Sender: TObject);
const
  // SheetType
  xlChart = -4109;
  xlWorksheet = -4167;

  // WBATemplate
  xlWBATWorksheet = -4167;
  xlWBATChart = -4109;

  // Page Setup
  xlPortrait = 1;
  xlLandscape = 2;
  xlPaperA4 = 9;

  // Format Cells
  xlBottom = -4107;
  xlLeft = -4131;
  xlRight = -4152;
  xlTop = -4160;

  // Borders 상수값
  xlDiagonalDown = 5;
  xlDiagonalUp = 6;
  xlEdgeBottom = 9;
  xlEdgeLeft = 7;
  xlEdgeRight = 10;
  xlEdgeTop = 8;
  xlInsideHorizontal = 12;
  xlInsideVertical = 11;

  // Text Alignment
  xlHAlignCenter = -4108;
  xlHAlignLeft = -4131;  //Left.
  xlHAlignRight	= -4152; //Right

  xlVAlignCenter = -4108;

  // Cell Borders
//  xlThick = 4;
//  xlThin = 2;

  //Line
  xlContinuous = 1;
  xlDash = -4115;
  xlDashDot = 4;
  xlDashDotDot = 5;
  xlDot = -4118;
  xlDouble = -4119;
  xlLineStyleNone = -4142;
  xlSlantDshDot = 13;

  //Line weight
  xlHairline = 1;
  xlThin = -4183;
  xlMedium = 4;
  xlThick = 2;

var
  i, Rcnt, sRow, lRow, FldCnt : integer;
//  SOrdcd, sCols, lCols, sRows, lRows, Jn, Kn : string;
  sCols, lCols, sRows, lRows: string;
begin
  if not IsExcelInstalled then begin
    ShowMessage('엑셀이 설치되어 있지 않습니다.');
    exit;
  end;

  LblExl.Caption := '엑셀 데이터 변환 중입니다!!';

  RCnt := QryI.RecordCount;
  FldCnt := QryI.FieldCount;
  lCols := char(ord('A') + (FldCnt - 1));

  if RCnt = 0 then begin
     showmessage('데이터가 없습니다!!');
     exit;
  end;

  sRow := 5;
  lRow := sRow + Rcnt;    // 타이틀 포함

  sRows := inttostr(sRow);
  lRows := inttostr(lRow);

  ExlExp.LoadDefaultProperties;
  ExlExp.ExcelVisible:=true;

  ExlExp.BeginRowTitles := sRow;
  ExlExp.BeginRowData   := sRow + 1;
//  Dm.ExlExp.SummarySelection  := ssValues;
//  Dm.ExlExp.SummaryCalculation:= scSUM;
//  Dm.ExlExp.StyleColumnWidth  := cwAutoFit;
  ExlExp.WorksheetName     := CBoxTable.Text;

  ExlExp.BorderTitles.BackColor := clYellow;
  ExlExp.Dataset:= QryI;

  ExlExp.ExportDataset;
  ExlExp.ExcelWorkSheet.Range['A1','A1'].Value2 := 'Tag 이름:';
  ExlExp.ExcelWorkSheet.Range['C1','D1'].Merge(False);
  ExlExp.ExcelWorkSheet.Range['C1','C1'].Value2 := CBoxTable.Text;
  ExlExp.ExcelWorkSheet.Range['C1','D1'].HorizontalAlignment := xlHAlignLeft;

  i := CBoxTable.ItemIndex;
  case TagR[i - 1].TTYPE of
    1 : ExlExp.ExcelWorkSheet.Range['E1','E1'].Value2 := '단상';
    2 : ExlExp.ExcelWorkSheet.Range['E1','E1'].Value2 := '3p3w';
    3 : ExlExp.ExcelWorkSheet.Range['E1','E1'].Value2 := '3p4w';
  end;

  ExlExp.ExcelWorkSheet.Range['A2','A2'].Value2 := '변환일시:';
  ExlExp.ExcelWorkSheet.Range['C2','D2'].Merge(False);
  ExlExp.ExcelWorkSheet.Range['C2','C2'].Value2 := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now);
  ExlExp.ExcelWorkSheet.Range['C2','D2'].HorizontalAlignment := xlHAlignLeft;

  ExlExp.ExcelWorkSheet.Range['A1','A1'].Font.Size := 12;
  ExlExp.ExcelWorkSheet.Range['A1','A1'].Font.Bold := true;

  for i := 1 to QryI.FieldCount do begin
    sCols := char(ord('A') + (i-1)) + '5';
    ExlExp.ExcelWorkSheet.Range[sCols,sCols].Value2 := QryI.Fields[i-1].DisplayLabel;
  end;
  ExlExp.ExcelWorkSheet.Range['A5', lCols + '5'].Font.Bold := true;
  ExlExp.ExcelWorkSheet.Range['A5', lCols + '5'].HorizontalAlignment := xlHAlignCenter;

  ExlExp.ExcelWorkSheet.Range['A6','A' + LRows].NumberFormat := 'yyyy-mm-dd HH:mm';

  ExlExp.ExcelWorkSheet.Range['A6','A' + LRows].HorizontalAlignment := xlHAlignCenter;

  ExlExp.ExcelWorkSheet.Range['A5',lCols + LRows].Borders.Weight := xlHairline;
  ExlExp.ExcelWorkSheet.Range['A5',lCols + LRows].Borders.Item[xlEdgeBottom].Weight:= xlThick;
  ExlExp.ExcelWorkSheet.Range['A5',lCols + LRows].Borders.Item[xlEdgeLeft].Weight  := xlThick;
  ExlExp.ExcelWorkSheet.Range['A5',lCols + LRows].Borders.Item[xlEdgeRight].Weight := xlThick;
  ExlExp.ExcelWorkSheet.Range['A5',lCols + LRows].Borders.Item[xlEdgeTop].Weight   := xlThick;

  ExlExp.ExcelWorkSheet.Range['A5',lCols + '3'].Borders.Item[xlEdgeBottom].LineStyle := xlDouble;

  ExlExp.Disconnect;

  LblExl.Caption := '(' +  CBoxTable.Text + ') 엑셀 데이터 변환을 마쳤습니다!!';

end;


procedure TForm1.BtnInitDbClick(Sender: TObject);
var
  TblName: string;
begin
  with QryH do
  begin
    Close;
    Sql.Clear;
    Sql.Add('DELETE FROM ')
  end;

  with QryG do
  begin
    Close;
    Sql.Clear;
    Sql.Add('SELECT * FROM atag ');
    Sql.Add('ORDER BY TAG_TYPE, TAG_SEQ ');
    Open;
  end;

  CBoxTable.Items.Clear;
  CBoxTable.Items.Add('Event');
  while not QryG.Eof do
  begin
    TblName := QryG.FieldByName('TAG_ID').AsString;
    CBoxTable.Items.Add(TblName);
    try
      QryH.Close;
      QryH.Sql[0] := 'DELETE FROM ' + TblName;
      QryH.ExecSql;
      ShowMemo(TblName + ' Data Clear Success!!');
    except
      ShowMemo(TblName + ' Data Cleared Failed!!');
    end;

    QryG.Next;
  end;

end;

procedure TForm1.BtnKwhSetClick(Sender: TObject);
begin
  Min1Pow := strtointDef(Ed1s.Text, 0);
  Max1Pow := strtointDef(Ed1f.Text, 1000000);

  Min3Pow := strtointDef(Ed3s.Text, 0);
  Max3Pow := strtointDef(Ed3f.Text, 1000000);

  Ed1s.Text := inttostr(Min1Pow);
  Ed1f.Text := inttostr(Max1Pow);
  Ed3s.Text := inttostr(Min3Pow);
  Ed3f.Text := inttostr(Max3Pow);
end;

procedure TForm1.PnNetErr(Err: boolean);
begin
  if Err then begin
    PnNet.Caption := 'Network Error!!';
    PnNet.Color := clRed;
    PnNet.Font.Color := clWhite;
  end
  else begin
    PnNet.Caption := 'Network OK!!';
    PnNet.Color := clMoneyGreen;
    PnNet.Font.Color := clBlack;
  end;
end;

procedure TForm1.Panel1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  ReleaseCapture;
  SendMessage(PnTag.Handle, WM_SYSCOMMAND, $F012, 0 );
end;

procedure TForm1.PnDataErr(Err: boolean);
begin
  if Err then begin
    PnData.Caption := 'Data Error!!';
    PnData.Color := clRed;
    PnData.Font.Color := clWhite;
  end
  else begin
    PnData.Caption := 'Data OK!!';
    PnData.Color := clMoneyGreen;
    PnData.Font.Color := clBlack;
  end;
end;

procedure TForm1.ShowMemo(S:string);
var
  ExcessLines, i: Integer;
begin
  Memo1.Lines.Add(S);

  if Memo1.Lines.Count > 2048 then
  begin
    ExcessLines := Memo1.Lines.Count - 2048;

    if ExcessLines > 0 then
      for i := 1 to ExcessLines do Memo1.Lines.Delete(0);
  end;
end;

function TForm1.IsDeviceRunning(const IpAddress: string; const Port: Integer): Boolean;
var
  TcpClient: TIdTCPClient;
begin
  Result := False;
  TcpClient := TIdTCPClient.Create(nil);

  try
    TcpClient.Host := IpAddress;
    TcpClient.Port := Port;
    TcpClient.ConnectTimeout := 1000;
    TcpClient.ReadTimeout := 1000;

    try
      TcpClient.Connect;
      Result := TcpClient.Connected;
    except
      on E: Exception do
        Result := False;
    end;

  finally
    TcpClient.Disconnect;
    TcpClient.Free;
  end;
end;


procedure TForm1.AppendDbLog(TagId: string; const Msg: string);
begin
  with QryG do
  begin
    Close;
    Sql.Clear;
    Sql.Add('INSERT INTO hevent (tagid, evrem, evlevel)  ');
    Sql.Add('VALUES (:tagid, :evrem, 1)                  ');
    ParamByName('tagid').AsString := TagId;
    ParamByName('evrem').AsString := Msg;
    ExecSql;
  end;
end;


end.
