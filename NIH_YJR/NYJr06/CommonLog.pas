unit CommonLog;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, System.Threading, Uni;

procedure SendLog(EventProc: TLogProc; EventType: TLogEventType;
  const Source, Msg, Data: string); overload;

procedure SendLog(EventProc: TLogProc; const LogEvent: TLogEvent); overload;

procedure LogInfo(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogWarning(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogError(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogData(EventProc: TLogProc; const Source, Msg, Data: string);
procedure LogReport(EventProc: TLogProc; const Source, Msg, Data: string);

implementation

uses
  YjMain;

procedure SendLog(EventProc: TLogProc; EventType: TLogEventType;
  const Source, Msg, Data: string); overload;
var
  LogEvent: TLogEvent;
begin
  if not Assigned(EventProc) then Exit;

  LogEvent := TLogEvent.Create(EventType, Source, Msg, Data);

  // 1. 메인 스레드면 즉시 실행 → 진짜 실시간
  if TThread.CurrentThread.ThreadID = MainThreadID then
  begin
    EventProc(LogEvent);
    Exit;
  end;

  // 2. 워커 스레드면 안전하게 Queue
  TThread.Queue(nil,
    procedure
    begin
      EventProc(LogEvent);
      // record라서 여기서 자동 소멸
    end);
end;

procedure SendLog(EventProc: TLogProc; const LogEvent: TLogEvent); overload;
var
  TempLog: TLogEvent;
begin
  if not Assigned(EventProc) then Exit;

  TempLog := LogEvent;  // record 복사 (값 복사라 안전)

  // 여기서도 동일하게 메인 스레드 체크!
  if TThread.CurrentThread.ThreadID = MainThreadID then
  begin
    EventProc(TempLog);
    Exit;
  end;

  TThread.Queue(nil,
    procedure
    begin
      EventProc(TempLog);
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

