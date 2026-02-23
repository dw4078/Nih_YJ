unit Th_Write002;
unit Th_Write001;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, DtMdl, Uni;

type
  TDataWriteThreadElec = class(TThread)
  private
    FStopEvent: TEvent;
    procedure WriteToDB(Data: TTPElec);
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure TerminateThread;
  end;

  TDataWriteThreadEtc = class(TThread)
  private
    FStopEvent: TEvent;
    procedure WriteToDB(Data: TTPEtc);
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TDataWriteThreadElec }

constructor TDataWriteThreadElec.Create;
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FStopEvent := TEvent.Create(nil, True, False, '');
  Start;
end;

destructor TDataWriteThreadElec.Destroy;
begin
  FStopEvent.Free;
  inherited;
end;

procedure TDataWriteThreadElec.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TDataWriteThreadElec.WriteToDB(Data: TTPElec);
begin
  with Dm.QryG do
  begin
    Close;
    SQL.Clear;
    SQL.Add('INSERT INTO ' + Data.TblName + ' (Rec, V1n, V2n, V3n, I1, I2, I3, Act1, Act2, Act3, ' +
            'TotActEng, TotRecEng, TotAppEng, ThdV1, ThdV2, ThdV3, ThdI1, ThdI2, ThdI3)');
    SQL.Add('VALUES (:Rec, :V1n, :V2n, :V3n, :I1, :I2, :I3, :Act1, :Act2, :Act3, ' +
            ':TotActEng, :TotRecEng, :TotAppEng, :ThdV1, :ThdV2, :ThdV3, :ThdI1, :ThdI2, :ThdI3)');
    ParamByName('Rec').AsDateTime := Data.Rec;
    ParamByName('V1n').AsFloat := Data.V1n;
    ParamByName('V2n').AsFloat := Data.V2n;
    ParamByName('V3n').AsFloat := Data.V3n;
    ParamByName('I1').AsFloat := Data.I1;
    ParamByName('I2').AsFloat := Data.I2;
    ParamByName('I3').AsFloat := Data.I3;
    ParamByName('Act1').AsFloat := Data.Act1;
    ParamByName('Act2').AsFloat := Data.Act2;
    ParamByName('Act3').AsFloat := Data.Act3;
    ParamByName('TotActEng').AsFloat := Data.TotActEng;
    ParamByName('TotRecEng').AsFloat := Data.TotRecEng;
    ParamByName('TotAppEng').AsFloat := Data.TotAppEng;
    ParamByName('ThdV1').AsFloat := Data.ThdV1;
    ParamByName('ThdV2').AsFloat := Data.ThdV2;
    ParamByName('ThdV3').AsFloat := Data.ThdV3;
    ParamByName('ThdI1').AsFloat := Data.ThdI1;
    ParamByName('ThdI2').AsFloat := Data.ThdI2;
    ParamByName('ThdI3').AsFloat := Data.ThdI3;
    try
      ExecSQL;
    except
      on E: Exception do
        ; // 에러 로그 추가 가능
    end;
  end;
end;

procedure TDataWriteThreadElec.Execute;
var
  Data: TTPElec;
begin
  while not Terminated do
  begin
    if Assigned(Dm) and (Length(Dm.LocalQueElec) > 0) then
    begin
      if Dm.LocalQueElec[0].PopItem(Data) = wrSignaled then
        WriteToDB(Data);
    end;
    if FStopEvent.WaitFor(100) = wrSignaled then
      Break;
  end;
end;

{ TDataWriteThreadEtc }

constructor TDataWriteThreadEtc.Create;
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FStopEvent := TEvent.Create(nil, True, False, '');
  Start;
end;

destructor TDataWriteThreadEtc.Destroy;
begin
  FStopEvent.Free;
  inherited;
end;

procedure TDataWriteThreadEtc.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TDataWriteThreadEtc.WriteToDB(Data: TTPEtc);
begin
  with Dm.QryG do
  begin
    Close;
    SQL.Clear;
    SQL.Add('INSERT INTO ' + Data.TblName + ' (Rec, TEMP1, TEMP2, FLOW1, TEMP3, TEMP4, FLOW2, ' +
            'TEMP5, TEMP6, FLOW3, TEMP7, TEMP8, FLOW4, EC, PH)');
    SQL.Add('VALUES (:Rec, :TEMP1, :TEMP2, :FLOW1, :TEMP3, :TEMP4, :FLOW2, ' +
            ':TEMP5, :TEMP6, :FLOW3, :TEMP7, :TEMP8, :FLOW4, :EC, :PH)');
    ParamByName('Rec').AsDateTime := Data.Rec;
    ParamByName('TEMP1').AsFloat := Data.TEMP1;
    ParamByName('TEMP2').AsFloat := Data.TEMP2;
    ParamByName('FLOW1').AsFloat := Data.FLOW1;
    ParamByName('TEMP3').AsFloat := Data.TEMP3;
    ParamByName('TEMP4').AsFloat := Data.TEMP4;
    ParamByName('FLOW2').AsFloat := Data.FLOW2;
    ParamByName('TEMP5').AsFloat := Data.TEMP5;
    ParamByName('TEMP6').AsFloat := Data.TEMP6;
    ParamByName('FLOW3').AsFloat := Data.FLOW3;
    ParamByName('TEMP7').AsFloat := Data.TEMP7;
    ParamByName('TEMP8').AsFloat := Data.TEMP8;
    ParamByName('FLOW4').AsFloat := Data.FLOW4;
    ParamByName('EC').AsFloat := Data.EC;
    ParamByName('PH').AsFloat := Data.PH;
    try
      ExecSQL;
    except
      on E: Exception do
        ; // 에러 로그 추가 가능
    end;
  end;
end;

procedure TDataWriteThreadEtc.Execute;
var
  Data: TTPEtc;
begin
  while not Terminated do
  begin
    if Assigned(Dm) and (Length(Dm.LocalQueEtc) > 0) then
    begin
      if Dm.LocalQueEtc[0].PopItem(Data) = wrSignaled then
        WriteToDB(Data);
    end;
    if FStopEvent.WaitFor(100) = wrSignaled then
      Break;
  end;
end;

end.
