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

  FQryR := TUniQuery.Create(nil);
  FQryR.Connection := FConnR;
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
      end;

      try
        with FQryL do
        begin
          Close;
          SQL.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
                      'VALUES (:evtime, :evcls, :evsrc, :evrem)';
          ParamByName('evtime').AsDateTime := Item.Timestamp;
          ParamByName('evcls').AsString := eCls;
          ParamByName('evsrc').AsString := Item.Source;
          ParamByName('evrem').AsString := Item.Message;
          ExecSQL;
        end;

        with FQryR do
        begin
          Close;
          SQL.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
                      'VALUES (:evtime, :evcls, :evsrc, :evrem)';
          ParamByName('evtime').AsDateTime := Item.Timestamp;
          ParamByName('evcls').AsString := eCls;
          ParamByName('evsrc').AsString := Item.Source;
          ParamByName('evrem').AsString := Item.Message;
          ExecSQL;
        end;

      except
        on E: Exception do
          ; // 에러 로깅은 FileLogger로 처리 가능
      end;
    end;
  end;
end;

end.