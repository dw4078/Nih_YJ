unit Th_RWriteTemp;

interface

uses
  CommonTypes, CommonLog, DtMdl,
  System.Classes, System.SysUtils, SyncObjs, Math, DateUtils,
  DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider;

type
  TTh_RWriteTemp = class(TThread)
  private
    WConn: TUniConnection;
    WQry : TUniQuery; // [고정 생성으로 변경됨]

    FLogProc: TLogProc;
    FStopEvent: TEvent;

    procedure WriteToDatabase(const Data: TTPTemp);
  protected
    procedure Execute; override;
  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TTh_RWriteTemp }

constructor TTh_RWriteTemp.Create(ALogProc: TLogProc);
begin
  inherited Create(False);
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');

  WConn := TUniConnection.Create(nil);
  with WConn do
  begin
    ProviderName := 'MySQL';
    Server := RDb_IP;
    Database := 'yj2503';
    Username := 'yj2503';
    Password := '*yj2503';
    Port := MySQL_PORT;
    LoginPrompt := False;
    try
      Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'RWriteTemp', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  WQry := TUniQuery.Create(nil);     // [추가됨: 고정 생성]
  WQry.Connection := WConn;

  WQry.SQL.Text :=
    'CALL SaveTempAndCalcCOP(' +
    ':TblName,:Rec,:TEMP1,:TEMP2,:TEMP3,:TEMP4,:TEMP5,:TEMP6,:TEMP7,:TEMP8,:TEMP9,:TEMP10)';
  WQry.Prepare;

  // 파라미터 타입 1회 지정 (NULL 전송 시 타입 보장)
  WQry.ParamByName('TblName').DataType := ftString;
  WQry.ParamByName('Rec').DataType     := ftDateTime;
  WQry.ParamByName('TEMP1').DataType   := ftFloat;
  WQry.ParamByName('TEMP2').DataType   := ftFloat;
  WQry.ParamByName('TEMP3').DataType   := ftFloat;
  WQry.ParamByName('TEMP4').DataType   := ftFloat;
  WQry.ParamByName('TEMP5').DataType   := ftFloat;
  WQry.ParamByName('TEMP6').DataType   := ftFloat;
  WQry.ParamByName('TEMP7').DataType   := ftFloat;
  WQry.ParamByName('TEMP8').DataType   := ftFloat;
  WQry.ParamByName('TEMP9').DataType   := ftFloat;
  WQry.ParamByName('TEMP10').DataType  := ftFloat;
end;

destructor TTh_RWriteTemp.Destroy;
begin
  FStopEvent.SetEvent;

  // [안전한 해제 순서]
  FreeAndNil(WQry);
  FreeAndNil(WConn);
  inherited;
end;

procedure TTh_RWriteTemp.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_RWriteTemp.Execute;
var
  Data: TTPTemp;
begin
  Dm.RDbErr := False;

  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.RQueTemp[0].QueueSize > 0) then
    begin
      if Dm.RQueTemp[0].QueueSize > 1000 then  // [추가됨: 큐 적재 경고]
        SendLog(FLogProc, etWarning, 'RWriteTemp', '큐 적재량 과다', IntToStr(Dm.RQueTemp[0].QueueSize));

      if Dm.RQueTemp[0].PopItem(Data) = wrSignaled then
        try
          WriteToDatabase(Data);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'RWriteTemp', 'Remote DB 저장 오류', E.Message);
        end;
    end
    else
      Sleep(10);

    if FStopEvent.WaitFor(100) = wrSignaled then
      Break;
  end;
end;

procedure TTh_RWriteTemp.WriteToDatabase(const Data: TTPTemp);
var
  STime, ETime: TDateTime;
begin
  if not Assigned(WConn) or not Assigned(WQry) then
  begin
    SendLog(FLogProc, etError, 'RWriteTemp', 'WriteToDatabase 실패', 'WConnR 또는 WQry is nil');
    Exit;
  end;

  if not WConn.Connected then
  begin
    try
      WConn.Connect;
    except
      on E: Exception do
      begin
        SendLog(FLogProc, etError, 'RWriteTemp', 'WConnR 재연결 실패', E.Message);
        Exit;
      end;
    end;
  end;

  if Trim(Data.TblName) = '' then
  begin
    SendLog(FLogProc, etError, 'RWriteTemp', '잘못된 테이블명', 'TblName is empty');
    Exit;
  end;

  STime := Now; // [추가됨: 성능 측정용 시작 시간]

  try
    with WQry do
    begin
      // Close;  // 준비된 호출은 Close 불필요(원하면 습관적으로 넣어도 무방)
      ParamByName('TblName').AsString   := Data.TblName;
      ParamByName('Rec').AsDateTime     := Data.Rec;

      if not IsNan(Data.TEMP1) then ParamByName('TEMP1').AsFloat := Data.TEMP1 else ParamByName('TEMP1').Clear;
      if not IsNan(Data.TEMP2) then ParamByName('TEMP2').AsFloat := Data.TEMP2 else ParamByName('TEMP2').Clear;
      if not IsNan(Data.TEMP3) then ParamByName('TEMP3').AsFloat := Data.TEMP3 else ParamByName('TEMP3').Clear;
      if not IsNan(Data.TEMP4) then ParamByName('TEMP4').AsFloat := Data.TEMP4 else ParamByName('TEMP4').Clear;
      if not IsNan(Data.TEMP5) then ParamByName('TEMP5').AsFloat := Data.TEMP5 else ParamByName('TEMP5').Clear;
      if not IsNan(Data.TEMP6) then ParamByName('TEMP6').AsFloat := Data.TEMP6 else ParamByName('TEMP6').Clear;
      if not IsNan(Data.TEMP7) then ParamByName('TEMP7').AsFloat := Data.TEMP7 else ParamByName('TEMP7').Clear;
      if not IsNan(Data.TEMP8) then ParamByName('TEMP8').AsFloat := Data.TEMP8 else ParamByName('TEMP8').Clear;
      if not IsNan(Data.TEMP9) then ParamByName('TEMP9').AsFloat := Data.TEMP9 else ParamByName('TEMP9').Clear;
      if not IsNan(Data.TEMP10) then ParamByName('TEMP10').AsFloat := Data.TEMP10 else ParamByName('TEMP10').Clear;

      ExecSQL;
    end;

    ETime := Now;
    if MilliSecondsBetween(ETime, STime) > 3000 then  // [추가됨: 저장 지연 경고]
      SendLog(FLogProc, etWarning, 'RWriteTemp', 'DB 저장 지연',
        FormatFloat('0.0', MilliSecondsBetween(ETime, STime) / 1000) + '초');
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'RWriteTemp', 'Remote Temp Data Save Error : ' + Data.TblName, E.Message);
  end;

end;


end.

