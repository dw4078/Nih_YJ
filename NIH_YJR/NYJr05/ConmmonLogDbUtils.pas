unit CommonLogDbUtils;

interface

uses
  CommonTypes, Uni, SysUtils;

procedure SendLogShared(EventProc: TLogProc;
  EventType: TLogEventType; const Source, Msg, Data: string);

procedure SendAndLogShared(EventProc: TLogProc;
  EventType: TLogEventType; const Source, Msg, Data: string;
  Qry: TUniQuery; ConnL, ConnR: TUniConnection);

implementation

procedure SendLogShared(EventProc: TLogProc;
  EventType: TLogEventType; const Source, Msg, Data: string);
begin
  if Assigned(EventProc) then
    EventProc(TLogEvent.Create(EventType, Source, Msg, Data));
end;

procedure SendAndLogShared(EventProc: TLogProc;
  EventType: TLogEventType; const Source, Msg, Data: string;
  Qry: TUniQuery; ConnL, ConnR: TUniConnection);
var
  E: TLogEvent;
  eCls: string;
begin
  E := TLogEvent.Create(EventType, Source, Msg, Data);
  SendLogShared(EventProc, EventType, Source, Msg, Data);  // UI/File

  if EventType = etData then Exit;

  case E.EventType of
    etError:   eCls := 'Error';
    etWarning: eCls := 'Warn';
    etInfo:    eCls := 'Info';
    etReport:  eCls := 'Report';
  else
    Exit;
  end;

  try
    Qry.Close;
    Qry.SQL.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
                    'VALUES (:evtime, :evcls, :evsrc, :evrem)';
    Qry.ParamByName('evtime').AsDateTime := E.Timestamp;
    Qry.ParamByName('evcls').AsString := eCls;
    Qry.ParamByName('evsrc').AsString := E.Source;
    Qry.ParamByName('evrem').AsString := E.Message;

    if Assigned(ConnL) and ConnL.Connected then
    begin
      Qry.Connection := ConnL;
      Qry.ExecSQL;
    end;
  except
    on Ex: Exception do
      SendLogShared(EventProc, etError, 'Event2Db', 'Local DB 저장 실패', Ex.Message);
  end;

  try
    if Assigned(ConnR) and ConnR.Connected then
    begin
      Qry.Connection := ConnR;
      Qry.ExecSQL;
    end;
  except
    on Ex: Exception do
      SendLogShared(EventProc, etError, 'Event2Db', 'Remote DB 저장 실패', Ex.Message);
  end;
end;

end.

