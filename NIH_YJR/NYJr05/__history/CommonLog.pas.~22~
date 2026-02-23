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

uses
  YjMain;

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
var
  E: TLogEvent;
begin
//  E := TLogEvent.Create(EventType, Source, Msg, Data);
//  SendLog(EventProc, E); // UI 로그
//  if not (E.EventType in [etData]) then
//    MainF.Event2Db(E); // 비동기 DB 로그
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

