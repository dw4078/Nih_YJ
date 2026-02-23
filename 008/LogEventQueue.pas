unit LogEventQueue;

interface

uses
  System.SysUtils, System.Classes, System.SyncObjs, Generics.Collections;

type
  TLogEventType = (etError, etWarning, etInfo, etReport, etData);

  TLogEvent = record
    EventType: TLogEventType;
    Timestamp: TDateTime;
    Source: string;
    Message: string;
  end;

  TLogEventQueue = class
  private
    FQueue: TQueue<TLogEvent>;
    FLock: TCriticalSection;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Enqueue(const Event: TLogEvent);
    function Dequeue(var Event: TLogEvent): Boolean;
    function Count: Integer;
  end;

implementation

{ TLogEventQueue }

constructor TLogEventQueue.Create;
begin
  inherited Create;
  FQueue := TQueue<TLogEvent>.Create;
  FLock := TCriticalSection.Create;
end;

destructor TLogEventQueue.Destroy;
begin
  FLock.Free;
  FQueue.Free;
  inherited;
end;

procedure TLogEventQueue.Enqueue(const Event: TLogEvent);
begin
  FLock.Enter;
  try
    FQueue.Enqueue(Event);
  finally
    FLock.Leave;
  end;
end;

function TLogEventQueue.Dequeue(var Event: TLogEvent): Boolean;
begin
  Result := False;
  FLock.Enter;
  try
    if FQueue.Count > 0 then
    begin
      Event := FQueue.Dequeue;
      Result := True;
    end;
  finally
    FLock.Leave;
  end;
end;

function TLogEventQueue.Count: Integer;
begin
  FLock.Enter;
  try
    Result := FQueue.Count;
  finally
    FLock.Leave;
  end;
end;

end.

