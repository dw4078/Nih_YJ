unit ModbusUtils;

interface

uses
  System.SysUtils, IdGlobal;

const
  MAX_TOTAL_RETRIES = 2;
  DELAY_MS = 300;
  READ_HOLDING = $03;
  READ_INPUT   = $04;

function WordsToFloat(HighWord, LowWord: Word): Single;
function WordToFloat(Value: Word): Single;
function GetMinuteTimestamp: TDateTime;
function ModbusCRC16(const Data: TIdBytes): Word;
function BuildModbusRequest(FuncCode: Byte; SlaveID: Byte; StartAddr, Quantity: Word): TIdBytes;

implementation

function WordsToFloat(HighWord, LowWord: Word): Single;
var
  Combined: Cardinal;
  ResultFloat: Single absolute Combined;
begin
  Combined := (HighWord shl 16) or LowWord;
  Result := ResultFloat;
end;

function WordToFloat(Value: Word): Single;
begin
  Result := Value;
end;

function GetMinuteTimestamp: TDateTime;
begin
  Result := StrToDateTime(FormatDateTime('yyyy-mm-dd hh:nn', Now));
end;

function ModbusCRC16(const Data: TIdBytes): Word;
var
  CRC: Word;
  i, j: Integer;
begin
  CRC := $FFFF;
  for i := 0 to Length(Data) - 1 do
  begin
    CRC := CRC xor Data[i];
    for j := 0 to 7 do
    begin
      if (CRC and 1) <> 0 then
        CRC := (CRC shr 1) xor $A001
      else
        CRC := CRC shr 1;
    end;
  end;
  Result := CRC;
end;

function BuildModbusRequest(FuncCode: Byte; SlaveID: Byte; StartAddr, Quantity: Word): TIdBytes;
var
  Payload: TIdBytes;
  CRC: Word;
begin
  SetLength(Payload, 6);
  Payload[0] := SlaveID;
  Payload[1] := FuncCode;
  Payload[2] := Hi(StartAddr);
  Payload[3] := Lo(StartAddr);
  Payload[4] := Hi(Quantity);
  Payload[5] := Lo(Quantity);

  CRC := ModbusCRC16(Payload);

  SetLength(Result, 8);
  Move(Payload[0], Result[0], 6);
  Result[6] := CRC and $FF;
  Result[7] := (CRC shr 8) and $FF;
end;

end.

