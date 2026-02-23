unit Th_ReadFlow0041;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  IdBaseComponent, IdComponent, IdTCPConnection, IdTCPClient, IdGlobal,
  System.Diagnostics, System.Generics.Collections, SyncObjs, CommonTypes;

type
  TThReadFlow = class(TThread)
  private
    FStopEvent: TEvent;
    FPauseEvent: TEvent;
    FPaused: Boolean;
    FLogProc: TLogProc;
    FLastNetworkCheck: TDateTime;

    procedure SendLogEvent(EventType: TLogEventType; const Msg, Data: string);
    procedure PnNetErr;
    procedure PnDataErr;
    procedure PushToQueue(Data: TTPFlow);
    function WordsToFloat(HighWord, LowWord: Word): Single;
    function WordToFloat(Value: Word): Single;
    function GetMinuteTimestamp: TDateTime;
    function ModbusCRC16(const Data: TIdBytes): Word;
    function BuildModbusRequest(SlaveID: Byte; StartAddr, Quantity: Word): TIdBytes;
    function ReadRegistersWithRetry(Client: TIdTCPClient; SlaveID: Byte; StartReg, Count: Integer; var Data: array of Word; const WkTtl: string): Boolean;
    function MapSensorData(const Data: array of Word; const TblName: string; const RecTime: TDateTime; GroupIdx, Uid: Integer): TTPFlow;
    function ProcessSensor(Sensor: TSensorInfo; CycleTimestamp: TDateTime): Boolean;
    function CheckNetworkRecovery(Sensor: TSensorInfo): Boolean;
  protected
    procedure Execute; override;
  public
    INTERVAL_MS: Integer;
    constructor Create(LogProc: TLogProc); reintroduce;
    destructor Destroy; override;
    procedure TerminateThread;
    procedure Pause;
    procedure Resume;
    property Paused: Boolean read FPaused;
  end;


implementation

end.
