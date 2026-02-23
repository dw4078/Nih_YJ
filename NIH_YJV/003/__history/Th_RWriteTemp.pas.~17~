unit Th_RWriteTemp;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  CommonLog, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl, Math;

type
  TTh_RWriteTemp = class(TThread)
  private
    WConnL: TUniConnection;
    WConnR: TUniConnection;
    FEventQry: TUniQuery;
    WQry : TUniQuery;

    FQueue: TThreadedQueue<TTPTemp>;
    FLogProc: TLogProc;
    FStopEvent: TEvent;
    FPreparedTable: string;

    procedure WriteToDatabase(const Data: TTPTemp);
//    procedure SendLog(EventType: TLogEventType; const Msg, Data: string);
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
  inherited Create(False); // 바로 실행
  FreeOnTerminate := False;
  FLogProc := ALogProc;

  FStopEvent := TEvent.Create(nil, True, False, '');
  FPreparedTable := ''; // 반드시 초기화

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
    Server := RDb_IP; // ← 외부에서 주입하거나 상수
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

  FEventQry := TUniQuery.Create(nil);

end;

destructor TTh_RWriteTemp.Destroy;
begin
  WQry.Free;
  WConnL.Free;
  WConnR.Free;

  FEventQry.Free;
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

  try
    WQry := TUniQuery.Create(nil);
    WQry.Connection := WConnR;
  Except
    on E: Exception do
    begin
      SendLog(FLogProc, etError, 'RWriteTemp', 'Remote DB 연결 오류', E.Message);
      Dm.RDbErr := true;
      Exit;
    end;

  end;

  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.RQueTemp[0].QueueSize > 0) then
    begin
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
  SQL: string;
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
    SendAndLog(FLogProc, etError, 'RWriteTemp', '잘못된 테이블명', 'TblName is empty', FEventQry, WConnL, WConnR);
    Exit;
  end;


  try
    WQry.Connection := WConnR;
    PrepareQueryIfNeeded(Data.TblName);

//    WQry.Connection := WConnR;

//    SQL := Format(
//      'INSERT INTO %s (Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5, TEMP6, TEMP7, TEMP8, TEMP9, TEMP10) ' +
//      'VALUES (:Rec, :TEMP1, :TEMP2, :TEMP3, :TEMP4, :TEMP5, :TEMP6, :TEMP7, :TEMP8, :TEMP9, :TEMP10)',
//      [Data.TblName]);

//    WQry.SQL.Text := SQL;
    //WQry.Prepared := True;
{
    WQry.ParamByName('Rec').AsDateTime := Data.Rec;

    WQry.ParamByName('TEMP1').AsFloat := Data.TEMP1;
    WQry.ParamByName('TEMP2').AsFloat := Data.TEMP2;
    WQry.ParamByName('TEMP3').AsFloat := Data.TEMP3;
    WQry.ParamByName('TEMP4').AsFloat := Data.TEMP4;
    WQry.ParamByName('TEMP5').AsFloat := Data.TEMP5;
    WQry.ParamByName('TEMP6').AsFloat := Data.TEMP6;
    WQry.ParamByName('TEMP7').AsFloat := Data.TEMP7;
    WQry.ParamByName('TEMP8').AsFloat := Data.TEMP8;
    WQry.ParamByName('TEMP9').AsFloat := Data.TEMP9;
    WQry.ParamByName('TEMP10').AsFloat:= Data.TEMP10;
}
    with WQry do
    begin
      ParamByName('Rec').AsDateTime := Data.Rec;

      if not IsNan(Data.TEMP1) then ParamByName('TEMP1').AsFloat := Data.TEMP1
      else ParamByName('TEMP1').Clear;

      if not IsNan(Data.TEMP2) then ParamByName('TEMP2').AsFloat := Data.TEMP2
      else ParamByName('TEMP2').Clear;

      if not IsNan(Data.TEMP3) then ParamByName('TEMP3').AsFloat := Data.TEMP3
      else ParamByName('TEMP3').Clear;

      if not IsNan(Data.TEMP4) then ParamByName('TEMP4').AsFloat := Data.TEMP4
      else ParamByName('TEMP4').Clear;

      if not IsNan(Data.TEMP5) then ParamByName('TEMP5').AsFloat := Data.TEMP5
      else ParamByName('TEMP5').Clear;

      if not IsNan(Data.TEMP6) then ParamByName('TEMP6').AsFloat:= Data.TEMP6
      else ParamByName('TEMP6').Clear;

      if not IsNan(Data.TEMP7) then ParamByName('TEMP7').AsFloat:= Data.TEMP7
      else ParamByName('TEMP7').Clear;

      if not IsNan(Data.TEMP8) then ParamByName('TEMP8').AsFloat:= Data.TEMP8
      else ParamByName('TEMP8').Clear;

      if not IsNan(Data.TEMP9) then ParamByName('TEMP9').AsFloat:= Data.TEMP9
      else ParamByName('TEMP9').Clear;

      if not IsNan(Data.TEMP10) then ParamByName('TEMP10').AsFloat:= Data.TEMP10
      else ParamByName('TEMP10').Clear;

    end;

    WQry.Execute;
  except
    on E: Exception do
      SendAndLog(FLogProc, etError, 'RWriteTemp', 'Remote Temp Data Save Error : ' + Data.TblName, E.Message, FEventQry, WConnL, WConnR);

  end;

  SendAndLog(FLogProc, etInfo, 'RWriteTemp', 'R-DB 저장 성공', Data.TblName, FEventQry, WConnL, WConnR);
  SendAndLog(FLogProc, etInfo, 'RWriteTemp', Format('LQueTemp size %d',[Dm.LQueTemp[0].QueueSize]), '', FEventQry, WConnL, WConnR);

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

{
procedure TTh_RWriteTemp.SendLog(EventType: TLogEventType; const Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, 'WriteTemp', Msg, Data));
end;
}
end.


