unit CommonLog;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, System.Threading, Uni;

procedure SendLog(EventProc: TLogProc; EventType: TLogEventType;
  const Source, Msg, Data: string); overload;

procedure SendLog(EventProc: TLogProc; const LogEvent: TLogEvent); overload;

procedure SendAndLog(EventProc: TLogProc; EventType: TLogEventType;
  const Source, Msg, Data: string;
  Qry: TUniQuery; ConnL, ConnR: TUniConnection);

procedure LogInfo(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogWarning(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogError(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogData(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogReport(EventProc: TLogProc; const Source, Msg, Data: string);

implementation

procedure SendLog(EventProc: TLogProc; EventType: TLogEventType;
  const Source, Msg, Data: string);  overload;
begin
  if Assigned(EventProc) then
    TThread.Queue(nil, procedure
    begin
      EventProc(TLogEvent.Create(EventType, Source, Msg, Data));
    end);
end;

procedure SendLog(EventProc: TLogProc; const LogEvent: TLogEvent); overload;
var
  TempLog: TLogEvent;
begin
  if Assigned(EventProc) then
  begin
    TempLog := LogEvent;  // 캡처에 사용할 복사본
    TThread.Queue(nil, procedure
    begin
      EventProc(TempLog);
    end);
  end;
end;

procedure SendAndLog(EventProc: TLogProc; EventType: TLogEventType;
  const Source, Msg, Data: string;
  Qry: TUniQuery; ConnL, ConnR: TUniConnection);
const
  MAX_EVREM_LEN = 500;

var
  E: TLogEvent;
  eCls: string;
begin
  E := TLogEvent.Create(EventType, Source, Msg, Data);
  SendLog(EventProc, EventType, Source, Msg, Data);

  if E.EventType = etData then Exit;

  case E.EventType of
    etError:   eCls := 'Error';
    etWarning: eCls := 'Warn';
    etInfo:    eCls := 'Info';
    etReport:  eCls := 'Report';
  else
    Exit;
  end;

  Qry.Close;
  Qry.SQL.Text := 'INSERT INTO hevent (evtime, evcls, evsrc, evrem) ' +
                  'VALUES (:evtime, :evcls, :evsrc, :evrem)';
  Qry.ParamByName('evtime').AsDateTime := E.Timestamp;
  Qry.ParamByName('evcls').AsString := eCls;
  Qry.ParamByName('evsrc').AsString := E.Source;
  Qry.ParamByName('evrem').AsString := Copy(E.Message, 1, MAX_EVREM_LEN); //E.Message;

  // Local DB
  if Assigned(ConnL) and ConnL.Connected then
  begin
    try
      Qry.Connection := ConnL;
      Qry.ExecSQL;
    except
      on Ex: Exception do
        SendLog(EventProc, etError, 'CommonLog', 'SendAndLog: Local DB 저장 실패', Ex.Message);
    end;
  end;

  // Remote DB
  if Assigned(ConnR) and ConnR.Connected then
  begin
    try
      Qry.Connection := ConnR;
      Qry.ExecSQL;
    except
      on Ex: Exception do
        SendLog(EventProc, etError, 'CommonLog', 'SendAndLog: Remote DB 저장 실패', Ex.Message);
    end;
  end;
end;

// 편의 함수들
procedure LogInfo(EventProc: TLogProc; const Source, Msg, Data: string);
begin
  SendLog(EventProc, etInfo, Source, Msg, Data);
end;

procedure LogWarning(EventProc: TLogProc; const Source, Msg, Data: string);
begin
  SendLog(EventProc, etWarning, Source, Msg, Data);
end;

procedure LogError(EventProc: TLogProc; const Source, Msg, Data: string);
begin
  SendLog(EventProc, etError, Source, Msg, Data);
end;

procedure LogData(EventProc: TLogProc; const Source, Msg, Data: string);
begin
  SendLog(EventProc, etData, Source, Msg, Data);
end;

procedure LogReport(EventProc: TLogProc; const Source, Msg, Data: string);
begin
  SendLog(EventProc, etReport, Source, Msg, Data);
end;

end.

