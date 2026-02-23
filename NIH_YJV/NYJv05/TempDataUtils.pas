unit TempDataUtils;

interface

uses
  DtMdl,
  CommonTypes, System.Generics.Collections, System.Generics.Defaults, Vcl.StdCtrls;

function GetSortedSensors(const EquipNo: string; TagType: Integer): TList<TSensorInfo>;
procedure SetSensorLabels(Label1, Label2: TLabel; SensorList: TList<TSensorInfo>);
procedure SetSingleSensorLabel(Label1: TLabel; SensorList: TList<TSensorInfo>);

implementation

function GetSortedSensors(const EquipNo: string; TagType: Integer): TList<TSensorInfo>;
var
  Sensor: TSensorInfo;
  ResultList: TList<TSensorInfo>;
begin
  ResultList := TList<TSensorInfo>.Create;

  for Sensor in Dm.FSensors do
  begin
    if (Length(Sensor.EQCD) >= 4) and
       (Copy(Sensor.EQCD, 3, 2) = EquipNo) and
       (Sensor.TAG_TYPE = TagType) then
      ResultList.Add(Sensor);
  end;

  ResultList.Sort(TComparer<TSensorInfo>.Construct(
    function(const L, R: TSensorInfo): Integer
    begin
      Result := L.TAG_SEQ - R.TAG_SEQ;
    end));

  Result := ResultList;
end;

procedure SetSensorLabels(Label1, Label2: TLabel; SensorList: TList<TSensorInfo>);
begin
  if  SensorList[0].TAG_NAME = 'EC/PH센서' then
  begin
    Label1.Caption := 'EC센서';
    Label2.Caption := 'PH센서';
  end
  else
  begin
    if SensorList.Count > 0 then
      Label1.Caption := SensorList[0].TAG_NAME
    else
      Label1.Caption := '';

    if SensorList.Count > 1 then
      Label2.Caption := SensorList[1].TAG_NAME
    else
      Label2.Caption := '';
  end;
end;

procedure SetSingleSensorLabel(Label1: TLabel; SensorList: TList<TSensorInfo>);
begin
  if SensorList.Count > 0 then
    Label1.Caption := SensorList[0].TAG_NAME
  else
    Label1.Caption := '';
end;

end.
