unit Th_Read001;

interface
uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, IdBaseComponent,
  IdComponent, IdTCPConnection, IdTCPClient, IdModBusClient, System.Diagnostics,
  UniProvider, MySQLUniProvider, Data.DB, MemDS, DBAccess, Uni, SyncObjs,
  DBGridEhGrouping, ToolCtrlsEh, DBGridEhToolCtrls, DynVarsEh, EhLibVCL,
  GridsEh, DBAxisGridsEh, DBGridEh, Vcl.ExtCtrls, Vcl.DBCtrls, ComObj,
  scExcelExport, Vcl.Buttons, IOUtils, DateUtils, IdGlobal;

type
// 스레드 클래스 정의
  TReadThread = class(TThread)
  private
    FIPAddress: string;
    FPort: Integer;
    FReadReg: Integer;
    FReadAmount: Integer;
    FUnitID: Byte;
    FSaveToDB: Boolean;   // DB 저장 여부
    FStopEvent: TEvent;

    FConn: TUniConnection;
    FQry1: TUniQuery;     // 단상   4 Ea
    FQry2: TUniQuery;     // 3상3선14 Ea
    FQry3: TUniQuery;     // 3상4선 1 Ea
    FQryEv: TUniQuery;
    FQryTag: TUniQuery;
    mctPLCThread: TIdModBusClient; // ModBus 클라이언트 멤버 변수 추가
//    AWhL: array of array of Integer;
    FMsg: string;

    procedure DbLog(TagId: string; const Msg: string);
    procedure SetupQry;
    procedure SetupModBusClient;
    Function Save_1pData(Data1: array of word; Tablename: string; seq: integer): boolean;
    Function Save_3p3wData(Data1: array of word; Tablename: string; seq: integer): boolean;
    Function Save_3p4wData(Data1: array of word; Tablename: string; seq: integer): boolean;
    procedure AddLogMessage(const Msg: string);
    procedure LogToMainThread;
    procedure PnNetErr;
    procedure PnDataErr;
  protected
    procedure Execute; override;
  public
    INTERVAL_MS : integer;
    constructor Create(const AIPAddress: string; APort: Integer;
      ASaveToDB: Boolean);
    destructor Destroy; override;
    procedure TerminateThread;
  end;


implementation
uses NYJ_001u;

{ TReadThread }

// 메인 스레드에서 로그를 기록함
procedure TReadThread.AddLogMessage(const Msg: string);
begin
  FMsg := Msg;
  Synchronize(LogToMainThread);
end;

// 메인 스레드의 로그 기록 메서드 호출
procedure TReadThread.LogToMainThread;
begin
  Form1.UpdateLog(FMsg);
end;

// TReadThread 생성자
constructor TReadThread.Create(const AIPAddress: string; APort: Integer;
  ASaveToDB: Boolean);
begin
  inherited Create(False);  // Create and start immediately
  FreeOnTerminate := False; // 자동으로 스레드 종료 시 메모리 해제

  FIPAddress := AIPAddress;
  FPort := APort;
  FSaveToDB := ASaveToDB;
  FStopEvent := TEvent.Create(nil, True, False, '');

  SetupQry;
  SetupModBusClient;        // ModBus 클라이언트 설정
end;

// TReadThread 파괴자
destructor TReadThread.Destroy;
begin
//  CloseLogFile; // 로그 파일 닫기

  // ModBus 클라이언트 해제
  if Assigned(mctPLCThread) then
  begin
    if mctPLCThread.Connected then mctPLCThread.Disconnect;
    mctPLCThread.Free;
  end;

  // Database 관련 변수 해제
  if FConn.Connected then FConn.Disconnect;
  FConn.Free;
  FQry1.Free;
  FQry2.Free;
  FQry3.Free;
  FQryTag.Free;
  FQryEv.Free;
  FStopEvent.Free;

  inherited Destroy;
end;

procedure TReadThread.TerminateThread;
begin
  FStopEvent.SetEvent;  // 중지 신호 전송
  Terminate;            // 스레드 종료 요청
end;

// Database 에 로그를 기록함
procedure TReadThread.DbLog(TagId: string; const Msg: string);
begin
  try
    with FQryEv do begin
      Close;
//      Sql.Clear;
//      Sql.Add('INSERT INTO hevent (tagid, evrem, evlevel)  ');
//      Sql.Add('VALUES (:tagid, :evrem, 1)                  ');
      ParamByName('tagid').AsString := TagId;
      ParamByName('evrem').AsString := Msg;
      ExecSql;
    end;
  except

  end;
end;

// ModBus 클라이언트 초기화
procedure TReadThread.SetupModBusClient;
begin
  mctPLCThread := TIdModBusClient.Create(nil);
  mctPLCThread.Host := FIPAddress;
  mctPLCThread.Port := FPort;
  mctPLCThread.UnitID := $A0; // 초기 UnitID 설정, 필요 시 수정
end;

// Working 스레드용 DB 관련 컴포넌트 초기화
procedure TReadThread.SetupQry;
var
 i, j : integer;
begin
  FConn := TUniConnection.Create(nil);
  FQry1 := TUniQuery.Create(nil);
  FQry2 := TUniQuery.Create(nil);
  FQry3 := TUniQuery.Create(nil);
  FQryTag := TUniQuery.Create(nil);
  FQryEv:= TUniQuery.Create(nil);

  try
    // UniDAC 연결 설정 (폼의 UniConnection1과 동일하게 설정)
    FConn.ProviderName := Form1.Conn.ProviderName;
    FConn.Server := Form1.Conn.Server;
    FConn.Database := Form1.Conn.Database;
    FConn.Username := Form1.Conn.Username;
    FConn.Password := Form1.Conn.Password;
    FConn.LoginPrompt := False;
    FConn.Pooling := False;

    FConn.Connect;

    FQry1.Connection := FConn;
    FQry2.Connection := FConn;
    FQry3.Connection := FConn;
    FQryTag.Connection := FConn;
    FQryEv.Connection:= FConn;

    with FQry1 do
    begin
      Close;
      Sql.Clear;
      Sql.Add('INSERT INTO tblname                    ');
      Sql.Add('(Rec, VL1, AL1, WL1, WhL1)             ');
      Sql.Add('VALUES (:Rec, :VL1, :AL1, :WL1, :WhL1) ');
    end;

    with FQry2 do
    begin
      Close;
      Sql.Clear;
      Sql.Add('INSERT INTO tblname                               ');
      Sql.Add('  (Rec, VL1, VL2, VL3, AL1, AL2, AL3,             ');
      Sql.Add('   WL1, WL2, WL3, WhL1, WhL2, WhL3)               ');
      Sql.Add('VALUES (:Rec, :VL1, :VL2, :VL3, :AL1, :AL2, :AL3, ');
      Sql.Add('        :WL1, :WL2, :WL3, :WhL1, :WhL2, :WhL3)    ');
    end;

    with FQry3 do
    begin
      Close;
      Sql.Clear;
      Sql.Add('INSERT INTO tblname                               ');
      Sql.Add('  (Rec, VL1, VL2, VL3, AL1, AL2, AL3,             ');
      Sql.Add('   AN, WL1, WL2, WL3, WhL1, WhL2, WhL3)           ');
      Sql.Add('VALUES (:Rec, :VL1, :VL2, :VL3, :AL1, :AL2, :AL3, ');
      Sql.Add('      :AN, :WL1, :WL2, :WL3, :WhL1, :WhL2, :WhL3) ');
    end;

    with FQryTag do
    begin
      Close;
      Sql.Clear;
      Sql.Add('SELECT * FROM atag          ');
      Sql.Add('ORDER BY TAG_TYPE, TAG_SEQ  ');
      Open;
    end;

//    SetLength(AWhL, FQryTag.RecordCount, 3);
//    for i := 0 to Length(AWhL) - 1 do
//      for j := 0 to Length(AWhL[i]) - 1 do
//         AWhL[i, j] := 0;

    with FQryEv do
    begin
      Close;
      Sql.Clear;
      Sql.Add('INSERT INTO hevent (tagid, evrem, evlevel)  ');
      Sql.Add('VALUES (:tagid, :evrem, 1)                  ');
    end;

  except
    on E: Exception do
    begin
      Synchronize(
        procedure
        begin
          AddLogMessage('Db SetUp Failed : ' + E.Message);
          DbLog('', 'Db SetUp Failed : ' + E.Message);
        end);
    end;
  end;
end;

// NetWork Error Panel 설정
procedure TReadThread.PnNetErr;
begin
  if TcpErr then Form1.PnNetErr(true)
  else Form1.PnNetErr(false);
end;

// Data Error Panel 설정
procedure TReadThread.PnDataErr;
begin
  if DataErr then Form1.PnDataErr(true)
  else Form1.PnDataErr(false);
end;

// Working 스레드 Main
procedure TReadThread.Execute;
const
  MAX_RETRIES = 3;
  DELAY_MS    = 30;
  RECOVER_MS  = 100;
var
  Data5: array[0..4] of Word;
  Data15: array[0..14] of Word;
  Data16: array[0..15] of Word;
  DataPtr: PWordArray;        // Pointer를 사용해 동적으로 선택된 배열에 접근

  WkTtl, ErrMsg : string;
  i, RetryCount, Uid, SleepDuration : integer;
  SaveData : boolean;              //Success,
  StartTime, EndTime, NextRunTime: TDateTime;
  Stopwatch: TStopwatch;
begin
  INTERVAL_MS := FetchInterval;
  NextRunTime := Now;
  AddLogMessage('Thread Start : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now));

  while not Terminated do
  begin

    try
      // ModBus 연결 상태 확인 및 재연결 시도
      if not mctPLCThread.Connected then begin
        try
          mctPLCThread.Connect;
          AddLogMessage('ModBus Connect Ok!');

          TcpErr := false;
          Synchronize(PnNetErr);

          TcpErr_Cnt  := 0;

        except
          on E: Exception do begin
            AddLogMessage('ModBus Connect Failed: ' + E.Message);
            DbLog('', 'ModBus connect Failed: ' + E.Message);

            TcpErr := true;
            Synchronize(PnNetErr);

            inc(TcpErr_Cnt);
            AddLogMessage('Network Error #1');

            break;
          end;
        end;
      end;

      StartTime := Now;
      NextRunTime := Now + (INTERVAL_MS / MSecsPerDay);

      Stopwatch := TStopwatch.StartNew;
      AddLogMessage('>');
      AddLogMessage('Data Read Start: ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', StartTime));

      FQryTag.First;

      for i := 0 to Length(TagR) - 1 do
      begin
        if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then Exit;

        if not TagR[i].TUSE then continue;

        WkTtl:= TagR[i].TID;
        Uid  := TagR[i].UID;

        mctPLCThread.UnitID := Uid;

//        Success := False;

        FReadReg := 1;
        FReadAmount := TagR[i].DLEN div 2;

        case FReadAmount of
          5: begin
              FillChar(Data5, SizeOf(Data5), 0);
              DataPtr := @Data5;
            end;
         15: begin
              FillChar(Data15, SizeOf(Data15), 0);
              DataPtr := @Data15;
            end;
         16: begin
              FillChar(Data16, SizeOf(Data16), 0);
              DataPtr := @Data16;
            end;
        else
          raise Exception.Create('Invalid Data Size(FReadAmount)');
        end;

        if Terminated or (FStopEvent.WaitFor(0) = wrSignaled) then Exit;

        if mctPLCThread.ReadHoldingRegisters(FReadReg, FReadAmount, DataPtr^) then begin

          TcpErr_Cnt  := 0;

          TagR[i].ERRCNT := 0;
          AddLogMessage(WkTtl + ' : Read Success');

          DataErr := false;
          Synchronize(PnDataErr);

          if FSaveToDB then begin
            if (Uid = $80) then SaveData := Save_3p4wData(Data16, WkTtl, i)
            else if (Uid >= $90) and (Uid <= $9D) then SaveData := Save_3p3wData(Data15, WkTtl, i)
            else if (Uid = $A0) or (Uid = $A1)then SaveData := Save_1pData(Data5, WkTtl, i);

            if SaveData = false then begin
              raise Exception.Create('Data Over/Underflow 예외 발생');
            end;
          end;

        end
        else begin

          DataErr := true;
          Synchronize(PnDataErr);

          ErrMsg := mctPLCThread.GetLastErrorMessage;

          AddLogMessage(WkTtl + ' : Read Failed!! - ' + ErrMsg );
          DbLog(WkTtl, 'Read Failed!! - ' + ErrMsg);
          TagR[i].ERRCNT := TagR[i].ERRCNT + 1;

          if TagR[i].ERRCNT >= 3 then begin
            TagR[i].ERRCNT := 0;
            raise Exception.Create(WkTtl + '예외 발생, Thread Restart!!');
          end;

        end;

        Sleep(DELAY_MS); // 각 요청 후 추가 지연 시간
      end;

      Form1.RefreshData;

      Stopwatch.Stop;
      EndTime := Now;

      AddLogMessage('Finish Time : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', EndTime) + #13 + ' / ' +
                    'Tag Read Duration : ' + FormatFloat('0.00', Stopwatch.Elapsed.TotalSeconds) + ' Sec');
      AddLogMessage('<');

    except
      on E: Exception do begin
        mctPLCThread.Disconnect;

        AddLogMessage('데이터 수집 중 오류 발생: ' + E.Message);
        DbLog('', '데이터 수집 중 오류 발생: ' + E.Message);

        TcpErr := true;
        Synchronize(PnNetErr);

        inc(TcpErr_Cnt);
        AddLogMessage('Network Error #2');

        Break;
      end;
    end;

    if TcpErr_Cnt = 0 then SleepDuration := Round((NextRunTime - Now) * MSecsPerDay)
    else SleepDuration := TcpErr_Hold;

    FStopEvent.ResetEvent;
    if SleepDuration > 0 then begin
      if FStopEvent.WaitFor(SleepDuration) = wrSignaled then Break;
    end
    else Continue;

  end;

  // Cleanup
  if mctPLCThread.Connected then mctPLCThread.Disconnect;

  AddLogMessage('Thread Stop : ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now));

  TThread.Queue(nil,
    procedure
    begin
      if Assigned(Form1) then Form1.BtnRd.Enabled := True;
      if TcpErr_Cnt > 0 then Form1.Timer1.Enabled := True;
    end);
end;

// 단상 센서 데이터 DB 저장
Function TReadThread.Save_1pData(Data1: array of word; Tablename: string; seq: integer): boolean;
var
  DValue: array [0 .. 3] of double;
  RecTime: TDateTime;
begin
  Result := true;

  DValue[0] := Data1[0] / 10;
  DValue[1] := Data1[1] / 100;
  DValue[2] := Data1[2] / 1000;
  DValue[3] := Data1[3] * 65536 + Data1[4];

  if (DValue[3] < Min1Pow) or (DValue[3] > Max1Pow)  then begin
     AddLogMessage('데이터 오류(' + Tablename + '): WhL1 ' + CurrtoStrF(DValue[3], ffnumber, 0));
     DbLog(Tablename, '데이터 오류 : WhL1 ' + CurrtoStrF(DValue[3], ffnumber, 0));
     Result := false;
     exit;
  end;

{  if AWhL[seq][0] > DValue[3] then begin
     AddLogMessage('데이터 오류('+Tablename +'): 전력량의 값이 직전의 값보다 작습니다');
     DbLog(Tablename, '데이터 오류('+Tablename +'): 전력량의 값이 직전의 값보다 작습니다');
//     exit;
  end;

  AWhL[seq][0] := trunc(DValue[3]);
}

  RecTime := Now();

  try
    with FQry1 do
    begin
      Close;
      Sql[0] := 'INSERT INTO ' + Tablename;
      ParamByName('Rec').AsDateTime := RecTime;
      ParamByName('VL1').AsFloat := DValue[0];
      ParamByName('AL1').AsFloat := DValue[1];
      ParamByName('WL1').AsFloat := DValue[2];
      ParamByName('WhL1').AsFloat := DValue[3];
      ExecSql;
    end;

  except
    on E: Exception do
    begin
      Synchronize(
        procedure
        begin
          AddLogMessage('DB 삽입 실패(' + Tablename + '):' + E.Message);
          DbLog(Tablename, 'DB 삽입 실패:' + E.Message);
        end);
      Result := false;
    end;
  end;

end;

// 3상3선 센서 데이터 DB 저장
Function TReadThread.Save_3p3wData(Data1: array of word; Tablename: string; seq: integer): boolean;
var
  DValue: array [0 .. 11] of double;
  RecTime: TDateTime;
begin
  Result := true;

  DValue[0] := Data1[0] / 10;
  DValue[1] := Data1[1] / 10;
  DValue[2] := Data1[2] / 10;
  DValue[3] := Data1[3] / 100;
  DValue[4] := Data1[4] / 100;
  DValue[5] := Data1[5] / 100;
  DValue[6] := Data1[6] / 1000;
  DValue[7] := Data1[7] / 1000;
  DValue[8] := Data1[8] / 1000;
  DValue[9] := Data1[9] * 65536 + Data1[10];
  DValue[10] := Data1[11] * 65536 + Data1[12];
  DValue[11] := Data1[13] * 65536 + Data1[14];

  if (DValue[9] < Min3Pow) or (DValue[9] > Max3Pow) or
     (DValue[10] < Min3Pow) or (DValue[10] > Max3Pow) or
     (DValue[11] < Min3Pow) or (DValue[11] > Max3Pow) then begin
     AddLogMessage('데이터 오류(' + Tablename + '):' +
                   ' WhL1 ' + CurrtoStrF(DValue[9],  ffnumber, 0) +
                   '/WhL2 ' + CurrtoStrF(DValue[10], ffnumber, 0) +
                   '/WhL3 ' + CurrtoStrF(DValue[11], ffnumber, 0));
     DbLog(Tablename, '데이터 오류 :' +
                      ' WhL1 ' + CurrtoStrF(DValue[9],  ffnumber, 0)+
                      '/WhL2 ' + CurrtoStrF(DValue[10], ffnumber, 0) +
                      '/WhL3 ' + CurrtoStrF(DValue[11], ffnumber, 0));
     Result := false;
     exit;
  end;

{  if (AWhL[seq][0] > DValue[9]) or
     (AWhL[seq][1] > DValue[10]) or
     (AWhL[seq][2] > DValue[11]) then begin
     AddLogMessage('데이터 오류('+Tablename +'): 전력량의 값이 직전의 값보다 작습니다');
     DbLog(Tablename, '데이터 오류('+Tablename +'): 전력량의 값이 직전의 값보다 작습니다');
//     exit;
  end;

  AWhL[seq][0] := trunc(DValue[9]);
  AWhL[seq][1] := trunc(DValue[10]);
  AWhL[seq][2] := trunc(DValue[11]);
}

  RecTime := Now();

  try
    with FQry2 do
    begin
      Close;
      Sql[0] := 'INSERT INTO ' + Tablename;
      ParamByName('Rec').AsDateTime := RecTime;
      ParamByName('VL1').AsFloat := DValue[0];
      ParamByName('VL2').AsFloat := DValue[1];
      ParamByName('VL3').AsFloat := DValue[2];
      ParamByName('AL1').AsFloat := DValue[3];
      ParamByName('AL2').AsFloat := DValue[4];
      ParamByName('AL3').AsFloat := DValue[5];
      ParamByName('WL1').AsFloat := DValue[6];
      ParamByName('WL2').AsFloat := DValue[7];
      ParamByName('WL3').AsFloat := DValue[8];
      ParamByName('WhL1').AsFloat := DValue[9];
      ParamByName('WhL2').AsFloat := DValue[10];
      ParamByName('WhL3').AsFloat := DValue[11];
      ExecSql;
    end;

  except
    on E: Exception do
    begin
      Synchronize(
        procedure
        begin
          AddLogMessage('DB 삽입 실패(' + Tablename + '):' + E.Message);
          DbLog(Tablename, 'DB 삽입 실패:' + E.Message);
        end);
      Result := false;
    end;
  end;

//  Result := true;
end;

// 3상4선 센서 데이터 DB 저장
Function TReadThread.Save_3p4wData(Data1: array of word; Tablename: string; seq: integer): boolean;
var
  DValue: array [0 .. 12] of double;
  RecTime: TDateTime;
begin
  Result := true;

  DValue[0] := Data1[0] / 10;
  DValue[1] := Data1[1] / 10;
  DValue[2] := Data1[2] / 10;
  DValue[3] := Data1[3] / 100;
  DValue[4] := Data1[4] / 100;
  DValue[5] := Data1[5] / 100;
  DValue[6] := Data1[6] / 100;
  DValue[7] := Data1[7] / 1000;
  DValue[8] := Data1[8] / 1000;
  DValue[9] := Data1[9] / 1000;
  DValue[10] := Data1[10] * 65536 + Data1[11];
  DValue[11] := Data1[12] * 65536 + Data1[13];
  DValue[12] := Data1[14] * 65536 + Data1[15];

  if (DValue[10] < Min3Pow) or (DValue[10] > Max3Pow) or
     (DValue[11] < Min3Pow) or (DValue[11] > Max3Pow) or
     (DValue[12] < Min3Pow) or (DValue[12] > Max3Pow) then begin
     AddLogMessage('데이터 오류(' + Tablename + '):' +
                   ' WhL1 ' + CurrtoStrF(DValue[10], ffnumber, 0) +
                   '/WhL2 ' + CurrtoStrF(DValue[11], ffnumber, 0) +
                   '/WhL3 ' + CurrtoStrF(DValue[12], ffnumber, 0));
     DbLog(Tablename, '데이터 오류 :' +
                      ' WhL1 ' + CurrtoStrF(DValue[10], ffnumber, 0)+
                      '/WhL2 ' + CurrtoStrF(DValue[11], ffnumber, 0) +
                      '/WhL3 ' + CurrtoStrF(DValue[12], ffnumber, 0));
     Result := false;
     exit;
  end;


{  if (AWhL[seq][0] > DValue[10]) or
     (AWhL[seq][1] > DValue[11]) or
     (AWhL[seq][2] > DValue[12]) then begin
     AddLogMessage('데이터 오류('+Tablename +'): 전력량의 값이 직전의 값보다 작습니다');
     DbLog(Tablename, '데이터 오류('+Tablename +'): 전력량의 값이 직전의 값보다 작습니다');
//     exit;
  end;

  AWhL[seq][0] := trunc(DValue[10]);
  AWhL[seq][1] := trunc(DValue[11]);
  AWhL[seq][2] := trunc(DValue[12]);
}
  RecTime := Now();

  try
    with FQry3 do
    begin
      Close;
      Sql[0] := 'INSERT INTO ' + Tablename;
      ParamByName('Rec').AsDateTime := RecTime;
      ParamByName('VL1').AsFloat := DValue[0];
      ParamByName('VL2').AsFloat := DValue[1];
      ParamByName('VL3').AsFloat := DValue[2];
      ParamByName('AL1').AsFloat := DValue[3];
      ParamByName('AL2').AsFloat := DValue[4];
      ParamByName('AL3').AsFloat := DValue[5];
      ParamByName('AN').AsFloat  := DValue[6];
      ParamByName('WL1').AsFloat := DValue[7];
      ParamByName('WL2').AsFloat := DValue[8];
      ParamByName('WL3').AsFloat := DValue[9];
      ParamByName('WhL1').AsFloat := DValue[10];
      ParamByName('WhL2').AsFloat := DValue[11];
      ParamByName('WhL3').AsFloat := DValue[12];
      ExecSql;
    end;
    // AddLogMessage('데이터 추가: (' + Tablename + '):' + timetostr(RecTime));

  except
    on E: Exception do
    begin
      Synchronize(
        procedure
        begin
          AddLogMessage('DB 삽입 실패(' + Tablename + '):' + E.Message);
          DbLog(Tablename, 'DB 삽입 실패:' + E.Message);
        end);
      Result := false;
    end;
  end;

//  Result := true;
end;



end.
