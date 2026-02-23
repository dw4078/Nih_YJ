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
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}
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
//    IdTCPClient1.Connect;
//    Eds.Text := '1F 04 00 00 00 02 E1 B0';
    ModbusFrame := BuildModbusRequest;

    // Write(TIdBytes, ALength: Integer = -1; AOffset: Integer = 0)
    IdTCPClient1.IOHandler.Write(ModbusFrame);
//    IdTCPClient1.IOHandler.WriteLn('1F0400000002E1B0');
    Memo1.Lines.Add('Modbus 요청 프레임 전송 완료');

{
    // --- 1. 응답 헤더 3바이트 읽기 ---
    SetLength(Header, 3);
    IdTCPClient1.IOHandler.ReadBytes(Header, 3, False);

    // --- 2. ByteCount 추출 ---
    ByteCount := Header[2]; // 데이터 바이트 수

    Memo1.Lines.Add(Format('헤더 수신: %s %s %s',
      [IntToHex(Header[0], 2), IntToHex(Header[1], 2), IntToHex(Header[2], 2)]));

    // --- 3. 실제 데이터 + CRC 2바이트 더 읽기 ---
    SetLength(Data, ByteCount + 2);
    IdTCPClient1.IOHandler.ReadBytes(Data, ByteCount + 2, False);

    // --- 4. 전체 응답 통합 (헤더 + 데이터) ---
    SetLength(TotalResponse, Length(Header) + Length(Data));
    Move(Header[0], TotalResponse[0], Length(Header));
    Move(Data[0], TotalResponse[3], Length(Data));
}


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

procedure TForm1.FormCreate(Sender: TObject);
begin
  IdTCPClient1.Host := '192.168.0.152';
  IdTCPClient1.Port := 8899;
  IdTCPClient1.ConnectTimeout := 2000;
end;

end.
