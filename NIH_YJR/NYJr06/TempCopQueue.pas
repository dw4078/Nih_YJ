unit TempCopQueue;

interface

uses
  CommonTypes,
  System.Classes, System.SyncObjs, System.Generics.Collections;

type
  TTempCOPQueue = class
  private
    FQueue: TQueue<TTempCOPData>;
    FLock: TCriticalSection;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Push(const Item: TTempCOPData);
    function Pop(out Item: TTempCOPData): Boolean;
    function Count: Integer;
    procedure Clear;
  end;

implementation

{ TTempCOPQueue }

constructor TTempCOPQueue.Create;
begin
  inherited Create;
  FQueue := TQueue<TTempCOPData>.Create;
  FLock := TCriticalSection.Create;
end;

destructor TTempCOPQueue.Destroy;
begin
  FLock.Free;
  FQueue.Free;
  inherited;
end;

procedure TTempCOPQueue.Push(const Item: TTempCOPData);
begin
  FLock.Acquire;
  try
    FQueue.Enqueue(Item);
  finally
    FLock.Release;
  end;
end;

function TTempCOPQueue.Pop(out Item: TTempCOPData): Boolean;
begin
  Result := False;
  FLock.Acquire;
  try
    if FQueue.Count > 0 then
    begin
      Item := FQueue.Dequeue;
      Result := True;
    end;
  finally
    FLock.Release;
  end;
end;

function TTempCOPQueue.Count: Integer;
begin
  FLock.Acquire;
  try
    Result := FQueue.Count;
  finally
    FLock.Release;
  end;
end;

procedure TTempCOPQueue.Clear;
begin
  FLock.Acquire;
  try
    FQueue.Clear;
  finally
    FLock.Release;
  end;
end;

end.
