unit socket_All;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, IdBaseComponent,
  IdComponent, IdTCPConnection, IdTCPClient, IdGlobal;

const
  READ_HOLDING  = $03;
  READ_INPUT    = $04;

type
  TForm1 = class(TForm)
    EdS: TEdit;
    Memo1: TMemo;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    IdTCPClient1: TIdTCPClient;
    E1: TRadioButton;
    E2: TRadioButton;
    E3: TRadioButton;
    T3: TRadioButton;
    T4: TRadioButton;
    F2: TRadioButton;
    T5: TRadioButton;
    T6: TRadioButton;
    F3: TRadioButton;
    EC: TRadioButton;
    PH: TRadioButton;
    procedure Button3Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure E1Click(Sender: TObject);
  private
    { Private declarations }
    function BuildModbusRequest: TIdBytes;
    function BuildModbusRequest1(SlaveID: Byte; FunctionCode: Byte;
      StartAddress: Word; Quantity: Word): TIdBytes;
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

function BytesToHexString(const Bytes: TIdBytes): string;
var
  I: Integer;
begin
  Result := '';
  for I := Low(Bytes) to High(Bytes) do
  begin
    Result := Result + IntToHex(Bytes[I], 2) + ' ';
  end;
  Result := TrimRight(Result); // 마지막 공백 제거
end;


function HexStringToBytes(const HexStr: string): TBytes;
var
  StrippedStr, ByteStr: string;
  i, Len: Integer;
begin
  // 공백 제거
  StrippedStr := StringReplace(HexStr, ' ', '', [rfReplaceAll]);
  Len := Length(StrippedStr) div 2;
  SetLength(Result, Len);

  for i := 0 to Len - 1 do
  begin
    ByteStr := Copy(StrippedStr, i * 2 + 1, 2);
    Result[i] := StrToInt('$' + ByteStr);
  end;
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
      if (CRC and $0001) <> 0 then
        CRC := (CRC shr 1) xor $A001
      else
        CRC := CRC shr 1;
    end;
  end;
  Result := CRC;
end;

function TForm1.BuildModbusRequest: TIdBytes;
var
  Payload: TIdBytes;
  CRC: Word;
  CRCBytes: TBytes;
begin
  // 요청 데이터 구성: [01 04 00 00 00 02]
  SetLength(Payload, 6);

  Payload[0] := $0B; // Slave ID
  Payload[1] := $03; // Function code
  Payload[2] := $00; // Address high
  Payload[3] := $22; // Address low
  Payload[4] := $00; // Quantity high
  Payload[5] := $02; // Quantity low

  // CRC 계산 및 추가
  CRC := ModbusCRC16(Payload);
  SetLength(Result, 8);
  Move(Payload[0], Result[0], 6);
  Result[6] := CRC and $FF;       // CRC Low byte
  Result[7] := (CRC shr 8) and $FF; // CRC High byte
end;

function TForm1.BuildModbusRequest1(SlaveID: Byte; FunctionCode: Byte;
  StartAddress: Word; Quantity: Word): TIdBytes;
var
  Payload: TIdBytes;
  CRC: Word;
begin
  // 요청 데이터: [SlaveID FunctionCode AddrHi AddrLo QtyHi QtyLo CRC_L CRC_H]
  SetLength(Payload, 6);
  Payload[0] := SlaveID;
  Payload[1] := FunctionCode;
  Payload[2] := Hi(StartAddress);
  Payload[3] := Lo(StartAddress);
  Payload[4] := Hi(Quantity);
  Payload[5] := Lo(Quantity);

  CRC := ModbusCRC16(Payload);

  SetLength(Result, 8);
  Move(Payload[0], Result[0], 6);
  Result[6] := CRC and $FF;         // CRC Low byte
  Result[7] := (CRC shr 8) and $FF; // CRC High byte
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  try
    IdTCPClient1.Connect;
    Memo1.Lines.Add('Connected to server:' + IdTCPClient1.Host);
  except
    Memo1.Lines.Add('Connection Failed :' + IdTCPClient1.Host);
  end;

end;

procedure TForm1.Button2Click(Sender: TObject);
var
  ModbusFrame: TIdBytes;
//  Response : string;
  Response: TIdBytes;
  ByteCount: Integer;
  CRCReceived, CRCCalculated: Word;
  i: Integer;

  Byte1, Byte2, Byte3, Byte4: Byte;
  FloatBytes: TBytes;
  FloatValue: Single;

  WordValue: Word;
  DecimalValue: Double;

  Header: TIdBytes;
  Data: TIdBytes;
  TotalResponse: TIdBytes;
begin
  try
    ModbusFrame := BuildModbusRequest;
//    ModbusFrame := BuildModbusRequest1($1F, $04, $00, $46);

    // Write(TIdBytes, ALength: Integer = -1; AOffset: Integer = 0)
    IdTCPClient1.IOHandler.Write(ModbusFrame);
    Memo1.Lines.Add(BytesToHexString(ModbusFrame));
    Memo1.Lines.Add('Modbus 요청 프레임 전송 완료');

    // 3바이트 먼저 읽기 (SlaveID + FuncCode + ByteCount)
    IdTCPClient1.IOHandler.ReadBytes(Response, 3, False);

    ByteCount := Response[2];

    // 이어서 나머지 데이터와 CRC를 읽기
    IdTCPClient1.IOHandler.ReadBytes(Response, ByteCount + 2, True); // True = append

    // 전체 응답 CRC 검사
    CRCCalculated := ModbusCRC16(Copy(Response, 0, Length(Response) - 2));
    CRCReceived := Response[Length(Response) - 2] + (Response[Length(Response) - 1] shl 8);

    if CRCCalculated <> CRCReceived then
    begin
      Memo1.Lines.Add('CRC 불일치 - 응답 무시');
      Exit;
    end;

    Memo1.Lines.Add('응답 수신 성공:');
    Memo1.Lines.Add('Slave ID: ' + IntToHex(Response[0], 2));
    Memo1.Lines.Add('Function: ' + IntToHex(Response[1], 2));
    Memo1.Lines.Add('Data Bytes: ' + IntToStr(ByteCount));

    if IdTCPClient1.Host = '192.168.0.157' then
    begin
      for i := 0 to (ByteCount div 4) - 1 do
      begin
        Byte1 := Response[3 + i * 4]; // MSB
        Byte2 := Response[4 + i * 4];
        Byte3 := Response[5 + i * 4];
        Byte4 := Response[6 + i * 4]; // LSB

        // Big Endian → Little Endian 배열로 재정렬
        SetLength(FloatBytes, 4);
        FloatBytes[0] := Byte4;
        FloatBytes[1] := Byte3;
        FloatBytes[2] := Byte2;
        FloatBytes[3] := Byte1;

        // 바이트 → float
        Move(FloatBytes[0], FloatValue, 4);

        Memo1.Lines.Add(
          Format('RegPair[%d] = %.2X %.2X %.2X %.2X → Float = %.6f',
            [i, Byte1, Byte2, Byte3, Byte4, FloatValue])
        );
      end;
    end
    else
    begin
      for i := 0 to (ByteCount div 2) - 1 do
      begin
        Byte1 := Response[3 + i * 2];     // MSB (High Byte)
        Byte2 := Response[4 + i * 2];     // LSB (Low Byte)

        // 정상적인 Big Endian → Word 변환
        WordValue := (Byte1 shl 8) or Byte2;

        DecimalValue := WordValue / 10.0;  // or /100.0 depending on scale

        Memo1.Lines.Add(
          Format('Reg[%d] = %.2X %.2X → Word = %d → Decimal = %.1f',
            [i, Byte1, Byte2, WordValue, DecimalValue])
        );
      end;
    end;

  finally
    IdTCPClient1.Disconnect;
  end;
end;


procedure TForm1.Button3Click(Sender: TObject);
begin
  Close;
end;

procedure TForm1.E1Click(Sender: TObject);
var
  i : integer;
begin
  i := TRadioButton(Sender).Tag;

  case i of
    1..3 : IdTCPClient1.Host := '192.168.0.157';
    4..6 : IdTCPClient1.Host := '192.168.0.152';
    7..9 : IdTCPClient1.Host := '192.168.0.153';
   10,11 : IdTCPClient1.Host := '192.168.0.156';
  end;

  IdTCPClient1.Port := 8899;
  IdTCPClient1.ConnectTimeout := 2000;

end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  IdTCPClient1.Host := '192.168.0.157';
  IdTCPClient1.Port := 8899;
  IdTCPClient1.ConnectTimeout := 2000;
end;

end.
