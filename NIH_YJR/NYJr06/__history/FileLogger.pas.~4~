unit FileLogger;

interface

uses
  System.SysUtils, System.IOUtils, System.Classes, CommonTypes;

type
  TFileLogger = class
  private
    FLogDir: string;
    function GetLogFileName: string;
    procedure EnsureLogDirectory;
  public
    constructor Create(const LogDir: string);
    procedure WriteLog(const LogEvent: TLogEvent);
    procedure WriteLog_Direct(EvtType: TLogEventType; const Source, Msg, Data1: string);
  end;

implementation

constructor TFileLogger.Create(const LogDir: string);
begin
  FLogDir := LogDir;
  EnsureLogDirectory;
end;

procedure TFileLogger.EnsureLogDirectory;
begin
  if not TDirectory.Exists(FLogDir) then
    TDirectory.CreateDirectory(FLogDir);
end;

function TFileLogger.GetLogFileName: string;
var
  DateStr: string;
  Period: string;
  Hour: Integer;
begin
  DateStr := FormatDateTime('yymmdd', Now);
  Hour := StrToInt(FormatDateTime('hh', Now));
  if Hour < 12 then
    Period := 'AM'
  else
    Period := 'PM';
  Result := TPath.Combine(FLogDir, DateStr + '_' + Period + '.txt');
end;

procedure TFileLogger.WriteLog(const LogEvent: TLogEvent);
var
  LogFile: string;
  LogLine: string;
  FileStream: TStreamWriter;
begin
  LogFile := GetLogFileName;
  LogLine := FormatDateTime('yyyy-mm-dd hh:nn:ss', LogEvent.Timestamp) + ' ';
  case LogEvent.EventType of
    etInfo: LogLine := LogLine + '[INFO] ';
    etError: LogLine := LogLine + '[ERROR] ';
    etData: LogLine := LogLine + '[DATA] ';
    etReport: LogLine := LogLine + '[REPORT] ';
  end;
  LogLine := LogLine + LogEvent.Message;
  if LogEvent.Data <> '' then
    LogLine := LogLine + ' - ' + LogEvent.Data;

  try
    FileStream := TStreamWriter.Create(LogFile, True, TEncoding.UTF8);
    try
      FileStream.WriteLine(LogLine);
    finally
      FileStream.Free;
    end;
  except
    on E: Exception do
    begin
      // Silently handle file writing errors to avoid disrupting the application
    end;
  end;
end;

procedure TFileLogger.WriteLog_Direct(EvtType: TLogEventType; const Source, Msg, Data1: string);
var
  LogEvent: TLogEvent;
begin
  LogEvent.Timestamp := Now;
  LogEvent.EventType := EvtType;
  LogEvent.Source := Source;
  LogEvent.Message := Msg;
  LogEvent.Data := Data1;

  WriteLog(LogEvent);
end;
end.
