unit Th_WriteTemp;

interface

uses
  CommonTypes, CommonLog, DtMdl,
  System.Classes, System.SysUtils, SyncObjs, Math, DateUtils,
  DBAccess, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider;

type
  TTh_WriteTemp = class(TThread)
  private
    WConn: TUniConnection;
    WQry: TUniQuery;  // [개선] Execute에서 매번 생성하던 것을 고정 멤버로 변경

    FLogProc: TLogProc;
    FStopEvent: TEvent;  // [개선] 종료 동기화를 위한 TEvent 도입

    procedure WriteToDatabase(const Data: TTPTemp);
  protected
    procedure Execute; override;
  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TTh_WriteTemp }

constructor TTh_WriteTemp.Create(ALogProc: TLogProc);
begin
  inherited Create(False);
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, ''); // [개선] 명시적 종료 동기화용

  WConn := TUniConnection.Create(nil);
  with WConn do
  begin
    ProviderName := 'MySQL';
    Server := 'localhost';
    Database := 'yj2503';
    Username := 'yj2503';
    Password := '*yj2503';
    Port := MySQL_PORT;
    LoginPrompt := False;
    try
      Connect;
    except
      on E: Exception do
        SendLog(FLogProc, etError, 'WriteTemp', 'InitConn: 로컬 DB 연결 실패', E.Message);
    end;
  end;

  WQry := TUniQuery.Create(nil);      // [개선] 스레드당 1회 생성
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

destructor TTh_WriteTemp.Destroy;
begin
  FStopEvent.SetEvent;  // [개선] 종료 명령 알림

  FreeAndNil(WQry);     // [개선] 안전한 순서로 해제
  FreeAndNil(WConn);
  inherited;
end;

procedure TTh_WriteTemp.TerminateThread;
begin
  FStopEvent.SetEvent;  // [개선] 명시적 종료 처리
  Terminate;
end;

procedure TTh_WriteTemp.Execute;
var
  Data: TTPTemp;
begin
  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.LQueTemp[0].QueueSize > 0) then
    begin
      // [개선] 큐 적재량 과다 감시
      if Dm.LQueTemp[0].QueueSize > 1000 then
        SendLog(FLogProc, etWarning, 'WriteTemp', '큐 적재량 과다', IntToStr(Dm.LQueTemp[0].QueueSize));

      if Dm.LQueTemp[0].PopItem(Data) = wrSignaled then
        try
          WriteToDatabase(Data);
        except
          on E: Exception do
            SendLog(FLogProc, etError, 'WriteTemp', '로컬 DB 저장 오류', E.Message);
        end;
    end
    else
      Sleep(10); // 큐가 비어있으면 짧게 대기

    if FStopEvent.WaitFor(100) = wrSignaled then  // [개선] 안전한 종료 대기
      Break;
  end;
end;

function TTPTempToString(const AData: TTPTemp): string;
begin
  Result := Format(
    'TblName=%s, Rec=%s, TEMP1=%.2f, TEMP2=%.2f, TEMP3=%.2f, TEMP4=%.2f, TEMP5=%.2f, ' +
    'TEMP6=%.2f, TEMP7=%.2f, TEMP8=%.2f, TEMP9=%.2f, TEMP10=%.2f',
    [AData.TblName,
     FormatDateTime('yyyy-mm-dd hh:nn:ss', AData.Rec),
     AData.TEMP1, AData.TEMP2, AData.TEMP3, AData.TEMP4, AData.TEMP5,
     AData.TEMP6, AData.TEMP7, AData.TEMP8, AData.TEMP9, AData.TEMP10]);
end;

procedure TTh_WriteTemp.WriteToDatabase(const Data: TTPTemp);
var
  STime, ETime: TDateTime;
  S1 : String;
begin
  if not Assigned(WConn) or not Assigned(WQry) then
  begin
    SendLog(FLogProc, etError, 'WriteTemp', 'WriteToDatabase 실패', 'WConn 또는 WQry is nil');
    Exit;
  end;

  if not WConn.Connected then
  begin
    try
      WConn.Connect;
    except
      on E: Exception do
      begin
        SendLog(FLogProc, etError, 'WriteTemp', 'WConn 재연결 실패', E.Message);
        Exit;
      end;
    end;
  end;

  if Trim(Data.TblName) = '' then
  begin
    SendLog(FLogProc, etError, 'WriteTemp', '잘못된 테이블명', 'TblName is empty');
    Exit;
  end;

  S1 := TTPTempToString(Data);
  SendLog(FLogProc, etReport, 'WriteTemp', 'TPTemp :' + S1, '');

  STime := Now;  // [개선] DB 저장 시간 측정 시작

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
    if MilliSecondsBetween(ETime, STime) > 3000 then
      // [개선] DB 저장 지연 경고 로그
      SendLog(FLogProc, etWarning, 'WriteTemp', 'DB 저장 지연',
        FormatFloat('0.0', MilliSecondsBetween(ETime, STime) / 1000) + '초');
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'WriteTemp', 'Local Temp Data Save Error : ' + Data.TblName, E.Message);
  end;

end;


end.

