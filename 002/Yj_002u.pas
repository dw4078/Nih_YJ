unit Yj_002u;

interface

uses
  CommonTypes, DtMdl, Th_ReadElec002, Th_ReadTemp002, Th_WriteElec002, Th_WriteTemp002,
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  SyncObjs;

type
  TMainF = class(TForm)
    BtnStart: TButton;
    BtnPause: TButton;
    BtnResume: TButton;
    BtnStop: TButton;
    MemoLog: TMemo;
    Timer1: TTimer;
    PanelNetErr: TPanel;
    PanelDataErr: TPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnStartClick(Sender: TObject);
    procedure BtnPauseClick(Sender: TObject);
    procedure BtnResumeClick(Sender: TObject);
    procedure BtnStopClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  private
    FThreadElec: TThReadElec;
    FThReadTemp: TThReadTemp;
    FThWriteElec: TTh_WriteElec;
    FThWriteEtc: TTh_WriteEtc;
    FIsManuallyStopped: Boolean; // BtnStop으로 강제 중지되었는지 추적
    procedure LogEvent(const LogEvent: TLogEvent);
  public
    procedure PnNetErr(AVisible: Boolean);
    procedure PnDataErr(AVisible: Boolean);
    procedure RefreshData;
  end;

var
  MainF: TMainF;

implementation

{$R *.dfm}

procedure TMainF.FormCreate(Sender: TObject);
begin
  Dm := TDm.Create(Self);
  Dm.SetMenuInfo;

  FThreadElec := nil;
  FThReadTemp := nil;
  FThWriteElec := nil;
  FThWriteEtc := nil;
  FIsManuallyStopped := True; // 초기 상태: 스레드 미시작

  BtnStart.Enabled := True;
  BtnPause.Enabled := False;
  BtnResume.Enabled := False;
  BtnStop.Enabled := False;

  Timer1.Enabled := False; // 최초 동작 시 타이머 비활성화

  PanelNetErr.Visible := False;
  PanelDataErr.Visible := False;

  MemoLog.Lines.Clear;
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
  Dm.Free;
end;

procedure TMainF.BtnStartClick(Sender: TObject);
begin
  // 읽기 스레드 생성 및 시작
  FThreadElec := TThReadElec.Create(LogEvent);
  FThreadElec.Start;
  FThReadTemp := TThReadTemp.Create(LogEvent);
  FThReadTemp.Start;

  // 쓰기 스레드 생성 및 시작
  FThWriteElec := TTh_WriteElec.Create;
  FThWriteElec.Start;
  FThWriteEtc := TTh_WriteEtc.Create;
  FThWriteEtc.Start;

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
    FThreadElec.TerminateThread;
    FThreadElec.Free;
    FThreadElec := nil;
  end;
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

  // 온도/유량/EC/PH 데이터 표시
  while (Dm.LocalQueTemp[0].QueueSize > 0) do
  begin
    WaitResult := Dm.LocalQueTemp[0].PopItem(TempData);
    if WaitResult = wrSignaled then
    begin
      MemoLog.Lines.Add(Format('Temp [%s] TEMP1: %.2f, TEMP2: %.2f, EC: %.2f, PH: %.2f',
        [TempData.TblName, TempData.TEMP1, TempData.TEMP2, TempData.EC, TempData.PH]));
    end
    else
    begin
      MemoLog.Lines.Add('Temp Queue Pop Failed: ' + IntToStr(Ord(WaitResult)));
      Break;
    end;
  end;
end;

end.
