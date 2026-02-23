unit socket_u2;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, IdBaseComponent,
  IdComponent, IdTCPConnection, IdTCPClient, IdGlobal;

type
  TForm1 = class(TForm)
    EdS: TEdit;
    Memo1: TMemo;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    IdTCPClient1: TIdTCPClient;
    procedure Button3Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private
    { Private declarations }
    procedure DispData(sData : TIdBytes; ByteCnt: Integer; sID: Byte);
    function  BuildModbusRequest1(SlaveID: Byte; FunctionCode: Byte;
      StartAddress: Word; Quantity: Word): TIdBytes;
    procedure SendAndReadModbus(SlaveID, FuncCode: Byte; StartAddr, RegCount: Word);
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

function BuildModbusRequest: TIdBytes;
var
  Payload: TIdBytes;
  CRC: Word;
  CRCBytes: TBytes;
begin
  // 요청 데이터 구성: [01 04 00 00 00 02]
  SetLength(Payload, 6);
  Payload[0] := $01; // Slave ID
  Payload[1] := $03; // Function code
  Payload[2] := $00; // Address high
  Payload[3] := $01; // Address low
  Payload[4] := $00; // Quantity high
  Payload[5] := $03; // Quantity low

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
    Memo1.Lines.Add('Connected to server');
  except
    Memo1.Lines.Add('Connection Failed');
  end;

end;

procedure TForm1.Button2Click(Sender: TObject);
begin
  try
    IdTCPClient1.Connect;
    Memo1.Lines.Add('Connected to server: ' + IdTCPClient1.Host);

    SendAndReadModbus($01, $03, $01, $03); // ID=1
    sleep(10);
    SendAndReadModbus($02, $03, $01, $03); // ID=2
    sleep(10);
    SendAndReadModbus($0B, $03, $22, $02); // ID=11

  finally
    IdTCPClient1.Disconnect;
  end;
end;

procedure TForm1.SendAndReadModbus(SlaveID, FuncCode: Byte; StartAddr, RegCount: Word);
var
  ModbusFrame: TIdBytes;
  Response: TIdBytes;
  ByteCount: Integer;
  CRCReceived, CRCCalculated: Word;
begin
  try
    // 1. 요청 프레임 생성 및 송신
    IdTCPClient1.IOHandler.InputBuffer.Clear;
    ModbusFrame := BuildModbusRequest1(SlaveID, FuncCode, StartAddr, RegCount);
    IdTCPClient1.IOHandler.Write(ModbusFrame);

    Memo1.Lines.Add('');
    Memo1.Lines.Add(Format('[ID=%d] %s', [SlaveID, BytesToHexString(ModbusFrame)]));
    Memo1.Lines.Add('Modbus 요청 프레임 전송 완료');

    // 2. 응답 수신
    SetLength(Response, 0);
    IdTCPClient1.IOHandler.ReadBytes(Response, 3, False);
    ByteCount := Response[2];
    IdTCPClient1.IOHandler.ReadBytes(Response, ByteCount + 2, True);

    // 3. CRC 확인
    CRCCalculated := ModbusCRC16(Copy(Response, 0, Length(Response) - 2));
    CRCReceived := Response[Length(Response) - 2] + (Response[Length(Response) - 1] shl 8);

    if CRCCalculated <> CRCReceived then
    begin
      Memo1.Lines.Add('[ID=' + IntToStr(SlaveID) + '] CRC 불일치 - 응답 무시');
      Exit;
    end;

    // 4. 결과 출력
    Memo1.Lines.Add('응답 수신 성공:');
    Memo1.Lines.Add('Slave ID: ' + IntToHex(Response[0], 2));
    Memo1.Lines.Add('Function: ' + IntToHex(Response[1], 2));
    Memo1.Lines.Add('Data Bytes: ' + IntToStr(ByteCount));

    DispData(Response, ByteCount, SlaveID);
  except
    on E: Exception do
      Memo1.Lines.Add('[ID=' + IntToStr(SlaveID) + '] 예외 발생: ' + E.Message);
  end;
end;

procedure TForm1.Button3Click(Sender: TObject);
begin
  Close;
end;

procedure TForm1.DispData(sData : TIdBytes; ByteCnt: Integer; sID: Byte);
var
  Byte1, Byte2, Byte3, Byte4: Byte;
  i, cv : integer;
  FloatBytes: TBytes;
  FloatValue: Single;
  WordValue: Word;
  DecimalValue: Double;
begin
    if IdTCPClient1.Host = '192.168.0.157' then
    begin
      for i := 0 to (ByteCnt div 4) - 1 do
      begin
        Byte1 := sData[3 + i * 4]; // MSB
        Byte2 := sData[4 + i * 4];
        Byte3 := sData[5 + i * 4];
        Byte4 := sData[6 + i * 4]; // LSB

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
      if (sID = 1) or (sID =2) then
      begin
        for i := 0 to (ByteCnt div 2) - 1 do
        begin
          Byte1 := sData[3 + i * 2];     // MSB (High Byte)
          Byte2 := sData[4 + i * 2];     // LSB (Low Byte)

          // 정상적인 Big Endian → Word 변환
          WordValue := (Byte1 shl 8) or Byte2;

          DecimalValue := WordValue / 10.0;  // or /100.0 depending on scale

          Memo1.Lines.Add(
            Format('Reg[%d] = %.2X %.2X → Word = %d → Decimal = %.1f',
              [i, Byte1, Byte2, WordValue, DecimalValue])
          );
        end;
      end;

      if (sID = 11) then
      begin

        for i := 0 to (ByteCnt div 4) - 1 do
        begin
          Byte1 := sData[3 + i * 4]; // MSB
          Byte2 := sData[4 + i * 4];
          Byte3 := sData[5 + i * 4];
          Byte4 := sData[6 + i * 4]; // LSB

          // 4바이트 → 32비트 정수 (Big Endian)
          CV := (Cardinal(Byte1) shl 24) or
                (Cardinal(Byte2) shl 16) or
                (Cardinal(Byte3) shl 8) or
                Cardinal(Byte4);

          Memo1.Lines.Add(
            Format('RegPair[%d] = %.2X %.2X %.2X %.2X → CV = 0x%.8X → %d [리터]',
              [i, Byte1, Byte2, Byte3, Byte4, CV, CV])
          );
        end;

      end;


    end;
end;


procedure TForm1.FormCreate(Sender: TObject);
begin
  IdTCPClient1.Host := '192.168.0.152';
  IdTCPClient1.Port := 8899;
  IdTCPClient1.ConnectTimeout := 2000;
end;

end.
