unit Th_RWriteTemp;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  CommonLog, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl, Math, DateUtils;

type
  TTh_RWriteTemp = class(TThread)
  private
    WConnL: TUniConnection;
    WConnR: TUniConnection;
    FEventQry: TUniQuery;
    WQry : TUniQuery; // [고정 생성으로 변경됨]

//    FQueue: TThreadedQueue<TTPTemp>;
    FLogProc: TLogProc;
    FStopEvent: TEvent;
    FPreparedTable: string;

    procedure WriteToDatabase(const Data: TTPTemp);
    procedure PrepareQueryIfNeeded(const TblName: string);
  protected
    procedure Execute; override;
  public
    constructor Create(ALogProc: TLogProc);
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TTh_WriteTemp }

constructor TTh_RWriteTemp.Create(ALogProc: TLogProc);
begin
  inherited Create(False);
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FPreparedTable := '';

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
        SendLog(FLogProc, etError, 'RWriteTemp', 'InitConn: 로컬 DB 연결 실패', E.Message);
    end;
  end;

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

  WQry := TUniQuery.Create(nil);     // [추가됨: 고정 생성]
  WQry.Connection := WConnR;

  FEventQry := TUniQuery.Create(nil);
end;

destructor TTh_RWriteTemp.Destroy;
begin
  FStopEvent.SetEvent;

  // [안전한 해제 순서]
  FreeAndNil(WQry);
  FreeAndNil(FEventQry);
  FreeAndNil(WConnR);
  FreeAndNil(WConnL);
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
  if not Assigned(WConnR) or not Assigned(WQry) then
  begin
    SendLog(FLogProc, etError, 'RWriteTemp', 'WriteToDatabase 실패', 'WConnR 또는 WQry is nil');
    Exit;
  end;

  if not WConnR.Connected then
  begin
    try
      WConnR.Connect;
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
    if MilliSecondsBetween(ETime, STime) > 3000 then  // [추가됨: 저장 지연 경고]
      SendLog(FLogProc, etWarning, 'RWriteTemp', 'DB 저장 지연',
        FormatFloat('0.0', MilliSecondsBetween(ETime, STime) / 1000) + '초');
  except
    on E: Exception do
      SendLog(FLogProc, etError, 'RWriteTemp', 'Remote Temp Data Save Error : ' + Data.TblName, E.Message);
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
      SendLog(FLogProc, etError, 'WriteTemp', 'Remotr COP Data Save Error : ', E.Message);
  end;


end;

procedure TTh_RWriteTemp.PrepareQueryIfNeeded(const TblName: string);
var
  SQL: string;
begin
  if FPreparedTable = TblName then Exit;

  SQL := Format(
    'INSERT INTO %s (Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5, TEMP6, TEMP7, TEMP8, TEMP9, TEMP10) ' +
    'VALUES (:Rec, :TEMP1, :TEMP2, :TEMP3, :TEMP4, :TEMP5, :TEMP6, :TEMP7, :TEMP8, :TEMP9, :TEMP10)',
    [TblName]);

  WQry.Close;
  WQry.SQL.Text := SQL;
  WQry.Prepare;

  FPreparedTable := TblName;
end;

end.

