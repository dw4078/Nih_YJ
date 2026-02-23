unit Th_WriteTemp;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, SyncObjs, DBAccess,
  CommonLog, Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider,
  Generics.Collections, DtMdl, Math, TempData;

type
  TTh_WriteTemp = class(TThread)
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

constructor TTh_WriteTemp.Create(ALogProc: TLogProc);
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
        SendLog(FLogProc, etError, 'WriteTemp', 'InitConn: 로컬 DB 연결 실패', E.Message);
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
        SendLog(FLogProc, etError, 'WriteTemp', 'InitConn: 백업 DB 연결 실패', E.Message);
    end;
  end;

  FEventQry := TUniQuery.Create(nil);

end;

destructor TTh_WriteTemp.Destroy;
begin
  WQry.Free;
  WConnL.Free;
  WConnR.Free;

  FEventQry.Free;
  inherited;
end;

procedure TTh_WriteTemp.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_WriteTemp.Execute;
var
  Data: TTPTemp;
begin
  try
    WQry := TUniQuery.Create(nil);
    WQry.Connection := WConnL;
  Except
    on E: Exception do
    begin
      SendLog(FLogProc, etError, 'WriteTemp', 'DB 연결 오류', E.Message);
      Exit;
    end;

  end;

  while not Terminated do
  begin
    if Assigned(Dm) and (Dm.LQueTemp[0].QueueSize > 0) then
    begin
      if Dm.LQueTemp[0].PopItem(Data) = wrSignaled then
        try
          WriteToDatabase(Data);
        except
          on E: Exception do
            SendAndLog(FLogProc, etError, 'WriteTemp', 'Local DB 저장 오류', E.Message, FEventQry, WConnL, WConnR);
        end;
    end
    else
      Sleep(10);

    if FStopEvent.WaitFor(100) = wrSignaled then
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
  SQL: string;
  S1 : string;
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
    SendAndLog(FLogProc, etError, 'WriteTemp', '잘못된 테이블명', 'TblName is empty', FEventQry, WConnL, WConnR);
    Exit;
  end;


  try
    WQry.Connection := WConnL;
    PrepareQueryIfNeeded(Data.TblName);

//    WQry.Connection := WConnL;

//    SQL := Format(
//      'INSERT INTO %s (Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5, TEMP6, TEMP7, TEMP8, TEMP9, TEMP10) ' +
//      'VALUES (:Rec, :TEMP1, :TEMP2, :TEMP3, :TEMP4, :TEMP5, :TEMP6, :TEMP7, :TEMP8, :TEMP9, :TEMP10)',
//      [Data.TblName]);

//    WQry.SQL.Text := SQL;
    //WQry.Prepared := True;

{    WQry.ParamByName('Rec').AsDateTime := Data.Rec;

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

    s1 := TTPTempToString(Data);
    SendAndLog(FLogProc, etInfo, 'WriteTemp', 'TPTemp :' + S1, '', FEventQry, WConnL, WConnR);

    with WQry do
    begin
      ParamByName('Rec').AsDateTime := Data.Rec;

      if not IsNan(Data.TEMP1) then ParamByName('TEMP1').AsFloat := Data.TEMP1
      else
        ParamByName('TEMP1').Clear;

      if not IsNan(Data.TEMP2) then ParamByName('TEMP2').AsFloat := Data.TEMP2
      else
        ParamByName('TEMP2').Clear;

      if not IsNan(Data.TEMP3) then ParamByName('TEMP3').AsFloat := Data.TEMP3
      else
        ParamByName('TEMP3').Clear;

      if not IsNan(Data.TEMP4) then ParamByName('TEMP4').AsFloat := Data.TEMP4
      else
        ParamByName('TEMP4').Clear;

      if not IsNan(Data.TEMP5) then ParamByName('TEMP5').AsFloat := Data.TEMP5
      else
        ParamByName('TEMP5').Clear;

      if not IsNan(Data.TEMP6) then ParamByName('TEMP6').AsFloat:= Data.TEMP6
      else
        ParamByName('TEMP6').Clear;

      if not IsNan(Data.TEMP7) then ParamByName('TEMP7').AsFloat:= Data.TEMP7
      else
        ParamByName('TEMP7').Clear;

      if not IsNan(Data.TEMP8) then ParamByName('TEMP8').AsFloat:= Data.TEMP8
      else
        ParamByName('TEMP8').Clear;

      if not IsNan(Data.TEMP9) then ParamByName('TEMP9').AsFloat:= Data.TEMP9
      else
        ParamByName('TEMP9').Clear;

      if not IsNan(Data.TEMP10) then ParamByName('TEMP10').AsFloat:= Data.TEMP10
      else
        ParamByName('TEMP10').Clear;

    end;

    WQry.Execute;
  except
    on E: Exception do
      SendAndLog(FLogProc, etError, 'WriteTemp', 'Local Temp Data Save Error : ' + Data.TblName, E.Message, FEventQry, WConnL, WConnR);

  end;

  SendAndLog(FLogProc, etInfo, 'WriteTemp', 'DB 저장 성공', Data.TblName, FEventQry, WConnL, WConnR);
  SendAndLog(FLogProc, etInfo, 'WriteTemp', Format('LQueTemp size %d',[Dm.LQueTemp[0].QueueSize]), '', FEventQry, WConnL, WConnR);

//  if Assigned(TDataF) then
//    TdataF.RefreshData;

end;

procedure TTh_WriteTemp.PrepareQueryIfNeeded(const TblName: string);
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
procedure TTh_WriteTemp.SendLog(EventType: TLogEventType; const Msg, Data: string);
begin
  if Assigned(FLogProc) then
    FLogProc(TLogEvent.Create(EventType, 'WriteTemp', Msg, Data));
end;
}
end.


