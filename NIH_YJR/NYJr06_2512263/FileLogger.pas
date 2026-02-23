unit FileLogger;

interface

uses
  System.SysUtils, System.IOUtils, System.Classes, CommonTypes;

type
  TFileLogger = class
  private
    FLogDir: string;
  public
    constructor Create(const LogDir: string);
    procedure WriteLog(const LogEvent: TLogEvent);
    procedure WriteLog_Direct(EvtType: TLogEventType; const Source, Msg, Data: string);
  end;

// 공통 로그 파일명 생성 함수
function GenerateLogFileName(const LogDir: string): string;

// 비상용 로그 기록 함수 (FileLogger 없이도 작동)
procedure LogFileFallback(EvtType: TLogEventType; const Source, Msg, Data: string);

implementation

{ 전역 공통 로그 파일명 생성 }
function GenerateLogFileName(const LogDir: string): string;
var
  DateStr, Period: string;
  Hour: Integer;
begin
  if not TDirectory.Exists(LogDir) then
    TDirectory.CreateDirectory(LogDir);

  DateStr := FormatDateTime('yymmdd', Now);
  Hour := StrToInt(FormatDateTime('hh', Now));
  if Hour < 12 then Period := 'AM' else Period := 'PM';

  Result := TPath.Combine(LogDir, Format('%s_%s.txt', [DateStr, Period]));
end;

{ TFileLogger }

constructor TFileLogger.Create(const LogDir: string);
begin
  FLogDir := LogDir;
  if not TDirectory.Exists(FLogDir) then
    TDirectory.CreateDirectory(FLogDir);
end;

procedure TFileLogger.WriteLog(const LogEvent: TLogEvent);
var
  LogFile: string;
  Line: string;
  Writer: TStreamWriter;
begin
  LogFile := GenerateLogFileName(FLogDir);
  Line := FormatDateTime('yyyy-mm-dd hh:nn:ss', LogEvent.Timestamp) + ' ';

  case LogEvent.EventType of
    etInfo:    Line := Line + '[INFO] ';
    etWarning: Line := Line + '[WARNING] ';
    etError:   Line := Line + '[ERROR] ';
    etReport:  Line := Line + '[REPORT] ';
    etData:    Line := Line + '[DATA] ';
    etDebug:   Line := Line + '[DEBUG] ';
  end;

  Line := Line + Format('%s: %s', [LogEvent.Source, LogEvent.Message]);
  if LogEvent.Data <> '' then
    Line := Line + ' - ' + LogEvent.Data;

  try
    Writer := TStreamWriter.Create(LogFile, True, TEncoding.UTF8);
    try
      Writer.WriteLine(Line);
    finally
      Writer.Free;
    end;
  except
    // 무시
  end;
end;

procedure TFileLogger.WriteLog_Direct(EvtType: TLogEventType; const Source, Msg, Data: string);
var
  LogEvent: TLogEvent;
begin
  LogEvent.Timestamp := Now;
  LogEvent.EventType := EvtType;
  LogEvent.Source := Source;
  LogEvent.Message := Msg;
  LogEvent.Data := Data;

  WriteLog(LogEvent);
end;

{ Fallback 전역 함수 }

procedure LogFileFallback(EvtType: TLogEventType; const Source, Msg, Data: string);
var
  LogFile, Line, LogDir: string;
  Writer: TStreamWriter;
begin
  LogDir := ExtractFilePath(ParamStr(0)) + 'log';
  LogFile := GenerateLogFileName(LogDir);
  Line := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + ' ';

  case EvtType of
    etInfo:    Line := Line + '[INFO] ';
    etWarning: Line := Line + '[WARNING] ';
    etError:   Line := Line + '[ERROR] ';
    etReport:  Line := Line + '[REPORT] ';
    etData:    Line := Line + '[DATA] ';
    etDebug:   Line := Line + '[DEBUG] ';
  end;

  Line := Line + Format('%s: %s', [Source, Msg]);
  if Data <> '' then
    Line := Line + ' - ' + Data;

  try
    Writer := TStreamWriter.Create(LogFile, True, TEncoding.UTF8);
    try
      Writer.WriteLine(Line);
    finally
      Writer.Free;
    end;
  except
    // 최종 실패는 무시
  end;
end;

end.

