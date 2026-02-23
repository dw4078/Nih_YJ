unit Th_WriteEvent;

interface

uses
  DtMdl,
  CommonTypes, System.SysUtils, System.Classes,
  Uni, Data.DB, MemDS, UniProvider, MySQLUniProvider;

type
  TTh_WriteEvent = class(TThread)
  private
    FQueue: TLogEventQueue;
    FConnL, FConnR: TUniConnection;
    FQryL, FQryR: TUniQuery;
  protected
    procedure Execute; override;
  public
    constructor Create(AQueue: TLogEventQueue);
    destructor Destroy; override;
  end;

implementation

{ TTh_WriteEvent }

constructor TTh_WriteEvent.Create(AQueue: TLogEventQueue);
begin
  inherited Create(True);
  FreeOnTerminate := False; //True; MainF에서 Waitfor 처리시 False
  FQueue := AQueue;

  // 스레드 전용 DB 연결 구성
  FConnL := TUniConnection.Create(nil);
  FConnL.Assign(Dm.Conn1);        // 공통 설정 복사
  FConnL.Connected := True;

  FConnR := TUniConnection.Create(nil);
  FConnR.Assign(Dm.Conn2);
  FConnR.Connected := True;

  FQryL := TUniQuery.Create(nil);
  FQryL.Connection := FConnL;

  FQryL.SQL.Text :=
    'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
    'VALUES (:evtime, :evcls, :evsrc, :evrem)';
  FQryL.Prepare;
  // 파라미터 타입 고정(Null 전송 시 안전)
  FQryL.ParamByName('evtime').DataType := ftDateTime;
  FQryL.ParamByName('evcls').DataType  := ftString;
  FQryL.ParamByName('evsrc').DataType  := ftString;
  FQryL.ParamByName('evrem').DataType  := ftString;

  FQryR := TUniQuery.Create(nil);
  FQryR.Connection := FConnR;

  FQryR.SQL.Text :=
    'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
    'VALUES (:evtime, :evcls, :evsrc, :evrem)';
  FQryR.Prepare;
  FQryR.ParamByName('evtime').DataType := ftDateTime;
  FQryR.ParamByName('evcls').DataType  := ftString;
  FQryR.ParamByName('evsrc').DataType  := ftString;
  FQryR.ParamByName('evrem').DataType  := ftString;

end;

destructor TTh_WriteEvent.Destroy;
begin
  FQryL.Free;
  FQryR.Free;

  FConnL.Free;
  FConnR.Free;
  inherited;
end;

procedure TTh_WriteEvent.Execute;
var
  Item: TLogEvent;
  eCls: string;
begin
  while not Terminated do
  begin
    if not FQueue.PopItem(Item) then
    begin
      Sleep(50);
      Continue;
    end;

    if Item.EventType = etExit then
      Break;

    if Item.EventType in [etError, etWarning, etInfo] then
    begin
      case Item.EventType of
        etError:   eCls := 'Error';
        etWarning: eCls := 'Warn';
        etInfo:    eCls := 'Info';
        etReport:  eCls := 'Report';
      else
        eCls := 'Etc';
      end;

      // 로컬: 준비된 쿼리에 파라미터만 바인딩
      try
        FQryL.ParamByName('evtime').AsDateTime := Item.Timestamp;
        FQryL.ParamByName('evcls').AsString    := eCls;
        if Item.Source <> '' then
          FQryL.ParamByName('evsrc').AsString := Item.Source
        else
          FQryL.ParamByName('evsrc').Clear;
        if Item.Message <> '' then
          FQryL.ParamByName('evrem').AsString := Item.Message
        else
          FQryL.ParamByName('evrem').Clear;

        FQryL.ExecSQL;
      except
        on E: Exception do
          ; // 필요시 FileLogger로만 기록
      end;

      // 원격: 동일
      try
        FQryR.ParamByName('evtime').AsDateTime := Item.Timestamp;
        FQryR.ParamByName('evcls').AsString    := eCls;
        if Item.Source <> '' then
          FQryR.ParamByName('evsrc').AsString := Item.Source
        else
          FQryR.ParamByName('evsrc').Clear;
        if Item.Message <> '' then
          FQryR.ParamByName('evrem').AsString := Item.Message
        else
          FQryR.ParamByName('evrem').Clear;

        FQryR.ExecSQL;
      except
        on E: Exception do
          ; // 필요시 FileLogger로만 기록
      end;
    end;
  end;
end;

end.
