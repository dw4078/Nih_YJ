unit CommonLog;

interface

uses
  System.Classes, System.SysUtils, CommonTypes;

procedure SendLog(EventProc: TLogProc; EventType: TLogEventType;
  const Source, Msg, Data: string);

procedure LogInfo(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogWarning(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogError(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogData(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogReport(EventProc: TLogProc; const Source, Msg, Data: string);

implementation

procedure SendLog(EventProc: TLogProc; EventType: TLogEventType;
  const Source, Msg, Data: string);
begin
  if Assigned(EventProc) then
    TThread.Queue(nil, procedure
    begin
      EventProc(TLogEvent.Create(EventType, Source, Msg, Data));
    end);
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

