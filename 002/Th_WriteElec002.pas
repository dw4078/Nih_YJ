unit Th_WriteElec002;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, DtMdl, Uni, SyncObjs;

type
  TTh_WriteElec = class(TThread)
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

implementation

{ TTh_WriteElec }

constructor TTh_WriteElec.Create;
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FStopEvent := TEvent.Create(nil, True, False, '');
end;

destructor TTh_WriteElec.Destroy;
begin
  FStopEvent.Free;
  inherited;
end;

procedure TTh_WriteElec.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_WriteElec.WriteToDB(Data: TTPElec);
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

procedure TTh_WriteElec.Execute;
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

end.
