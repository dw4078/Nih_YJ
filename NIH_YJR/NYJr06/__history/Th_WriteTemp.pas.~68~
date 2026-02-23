unit Th_WriteTemp;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  CommonLog, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl, Math, DateUtils;

type
  TTh_WriteTemp = class(TThread)
  private
    WConnL, WConnR: TUniConnection;
    FEventQry: TUniQuery;
    WQry: TUniQuery;  // [개선] Execute에서 매번 생성하던 것을 고정 멤버로 변경
    CQry, RQry: TUniQuery;  // Heat, Cop 계산용

    FLogProc: TLogProc;
    FStopEvent: TEvent;  // [개선] 종료 동기화를 위한 TEvent 도입
    FPreparedTable: string;

    procedure WriteToDatabase(const Data: TTPTemp);
    procedure PrepareQueryIfNeeded(const TblName: string);  // [개선] 테이블 변경 시 SQL 갱신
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
  FPreparedTable := ''; // [개선] PrepareQueryIfNeeded 비교용 초기화

  WConnL := TUniConnection.Create(nil);
  with WConnL do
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
  WQry.Connection := WConnL;

  CQry := TUniQuery.Create(nil);      // [개선] 스레드당 1회 생성
  CQry.Connection := WConnL;

  WConnR := TUniConnection.Create(nil);
  with WConnR do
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

  RQry := TUniQuery.Create(nil);      // [개선] 스레드당 1회 생성
  RQry.Connection := WConnR;

  FEventQry := TUniQuery.Create(nil);
end;

destructor TTh_WriteTemp.Destroy;
begin
  FStopEvent.SetEvent;  // [개선] 종료 명령 알림

  FreeAndNil(RQry);     // [개선] 안전한 순서로 해제
  FreeAndNil(CQry);     // [개선] 안전한 순서로 해제
  FreeAndNil(WQry);     // [개선] 안전한 순서로 해제
  FreeAndNil(FEventQry);
  FreeAndNil(WConnL);
  FreeAndNil(WConnR);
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
  if not Assigned(WConnL) or not Assigned(WQry) then
  begin
    SendLog(FLogProc, etError, 'WriteTemp', 'WriteToDatabase 실패', 'WConnL 또는 WQry is nil');
    Exit;
  end;

  if not WConnL.Connected then
  begin
    try
      WConnL.Connect;
    except
      on E: Exception do
      begin
        SendLog(FLogProc, etError, 'WriteTemp', 'WConnL 재연결 실패', E.Message);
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
      Close;
      SQL.Text := Format(
        'INSERT INTO %s (Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5, TEMP6, TEMP7, TEMP8, TEMP9, TEMP10) ' +
        'VALUES (:Rec, :TEMP1, :TEMP2, :TEMP3, :TEMP4, :TEMP5, :TEMP6, :TEMP7, :TEMP8, :TEMP9, :TEMP10)',
        [Data.TblName]);
      ParamByName('Rec').AsDateTime := Data.Rec;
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
      ExecSql;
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

  try
    with WQry do
    begin
      Close;
      Sql.Clear;
      Sql.Add('CALL Calc_Heat_COP_ByRec(:rec1)');
      ParamByName('rec1').AsDateTime := Data.Rec;
      ExecSQL;
    end;
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'WriteTemp', 'Local COP Data Save Error : ', E.Message);
  end;

end;

procedure TTh_WriteTemp.PrepareQueryIfNeeded(const TblName: string);
var
  SQL: string;
begin
  if FPreparedTable = TblName then Exit; // [개선] 동일 테이블이면 건너뜀

  SQL := Format(
    'INSERT INTO %s (Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5, TEMP6, TEMP7, TEMP8, TEMP9, TEMP10) ' +
    'VALUES (:Rec, :TEMP1, :TEMP2, :TEMP3, :TEMP4, :TEMP5, :TEMP6, :TEMP7, :TEMP8, :TEMP9, :TEMP10)',
    [TblName]);

  WQry.Close;
  WQry.SQL.Text := SQL;
  WQry.Prepare;  // [개선] SQL 변경 시 Prepare

  FPreparedTable := TblName;
end;

end.

