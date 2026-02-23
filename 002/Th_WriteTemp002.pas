unit Th_WriteTemp002;

interface

uses
  System.Classes, System.SysUtils, CommonTypes, DtMdl, Uni, SyncObjs;

type
  TTh_WriteEtc = class(TThread)
  private
    FStopEvent: TEvent;
    procedure WriteToDB(Data: TTPTemp);
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure TerminateThread;
  end;

implementation

{ TTh_WriteEtc }

constructor TTh_WriteEtc.Create;
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FStopEvent := TEvent.Create(nil, True, False, '');
end;

destructor TTh_WriteEtc.Destroy;
begin
  FStopEvent.Free;
  inherited;
end;

procedure TTh_WriteEtc.TerminateThread;
begin
  FStopEvent.SetEvent;
  Terminate;
end;

procedure TTh_WriteEtc.WriteToDB(Data: TTPTemp);
begin
  with Dm.QryG do
  begin
    Close;
    SQL.Clear;
    SQL.Add('INSERT INTO ' + Data.TblName + ' (Rec, TEMP1, TEMP2, TEMP3, TEMP4, ' +
            'TEMP5, TEMP6, TEMP7, TEMP8, TEMP9, TEMP10, EC, PH)');
    SQL.Add('VALUES (:Rec, :TEMP1, :TEMP2, :TEMP3, :TEMP4, ' +
            ':TEMP5, :TEMP6, :TEMP7, :TEMP8, :TEMP9, :TEMP10, :EC, :PH)');
    ParamByName('Rec').AsDateTime := Data.Rec;
    ParamByName('TEMP1').AsFloat := Data.TEMP1;
    ParamByName('TEMP2').AsFloat := Data.TEMP2;
    ParamByName('TEMP3').AsFloat := Data.TEMP3;
    ParamByName('TEMP4').AsFloat := Data.TEMP4;
    ParamByName('TEMP5').AsFloat := Data.TEMP5;
    ParamByName('TEMP6').AsFloat := Data.TEMP6;
    ParamByName('TEMP7').AsFloat := Data.TEMP7;
    ParamByName('TEMP8').AsFloat := Data.TEMP8;
    ParamByName('TEMP9').AsFloat := Data.TEMP7;
    ParamByName('TEMP10').AsFloat := Data.TEMP8;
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

procedure TTh_WriteEtc.Execute;
var
  Data: TTPTemp;
begin
  while not Terminated do
  begin
    if Assigned(Dm) and (Length(Dm.LocalQueTemp) > 0) then
    begin
      if Dm.LocalQueTemp[0].PopItem(Data) = wrSignaled then
        WriteToDB(Data);
    end;
    if FStopEvent.WaitFor(100) = wrSignaled then
      Break;
  end;
end;

end.
