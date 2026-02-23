unit uEnergyBars;

interface

uses
  System.SysUtils, System.DateUtils, System.StrUtils,
  Vcl.Graphics,
  VCLTee.TeEngine, VCLTee.TeeProcs, VCLTee.Chart, VCLTee.Series, VCLTee.TeeTools,
  DBAccess, Uni, Winapi.Windows, Data.DB, Vcl.Dialogs ;

type
  TEnergyBars = class
  public
    // AnchorDate=0이면 오늘(CURRENT_DATE) 기준
    class procedure FillBars_Daily  (Conn: TUniConnection; Chart: TChart;
      const DayTable: string = 't0102003_day'; AnchorDate: TDate = 0);

    class procedure FillBars_Weekly (Conn: TUniConnection; Chart: TChart;
      const DayTable: string = 't0102003_day'; AnchorDate: TDate = 0);

    class procedure FillBars_Monthly(Conn: TUniConnection; Chart: TChart;
      const DayTable: string = 't0102003_day'; AnchorDate: TDate = 0);

    // (선택) 차트 초기화가 필요할 때 호출
    class procedure ClearChart(Chart: TChart);
  end;

implementation

{ =============== 내부 유틸 =============== }

function MondayOf(const D: TDate): TDate;
var
  w: Integer;
begin
  // 지역설정 무관하게 월요일을 주 시작으로 고정
  w := DayOfTheWeek(D);   // 1=Mon .. 7=Sun
  Result := IncDay(D, -(w-1));
end;

procedure ApplyCommonChartStyle(Chart: TChart);
var
  tip: TMarksTipTool;
  i: Integer;
begin
  Chart.View3D := False;
  Chart.Color := clWhite;
  Chart.BackWall.Brush.Style := bsClear;

  // 범례
  Chart.Legend.Visible := True;
  Chart.Legend.Alignment := laBottom;
  Chart.Legend.Font.Size := 9;

  // 좌측축/하단축
  Chart.LeftAxis.Title.Caption := 'kWh / kW';
  Chart.LeftAxis.AxisValuesFormat := '#,##0.##';
  Chart.LeftAxis.Grid.Visible := True;
  Chart.LeftAxis.Grid.Style := psDot;
  Chart.LeftAxis.MinorTicks.Visible := False;

  Chart.BottomAxis.Title.Caption := '';
  Chart.BottomAxis.LabelStyle := talText;  // 텍스트 라벨
  Chart.BottomAxis.Grid.Visible := False;
  Chart.BottomAxis.MinorTicks.Visible := False;

  // MarksTipTool(툴팁) 보장
  tip := nil;
  for i := 0 to Chart.Tools.Count - 1 do
    if Chart.Tools[i] is TMarksTipTool then
    begin
      tip := TMarksTipTool(Chart.Tools[i]);
      Break;
    end;

  if tip = nil then
  begin
    tip := TMarksTipTool.Create(Chart);
    tip.ParentChart := Chart;
//    tip.DoubleBuffer := True;
    tip.HideDelay := 25;
  end;
  tip.Series := nil; // 모든 시리즈 대상으로
end;

function EnsureBarSeries(Chart: TChart; const ATitle: string): TBarSeries;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to Chart.SeriesCount - 1 do
    if (Chart.Series[i] is TBarSeries)
       and SameText(TBarSeries(Chart.Series[i]).Title, ATitle) then
      Exit(TBarSeries(Chart.Series[i]));

  Result := TBarSeries.Create(Chart);
  Result.Title := ATitle;
  Result.MultiBar := mbSide;                // 나란히 배치
  Result.BarWidthPercent := 60;
  Result.Marks.Visible := True;
  Result.Marks.Transparent := True;
  Result.Marks.Font.Size := 9;
  Result.ValueFormat := '#,##0.##';   // 기본 포맷 (단위는 아래서 붙임)
  Result.XValues.Order := loNone;           // 텍스트 라벨 순서대로
  Chart.AddSeries(Result);
end;

procedure ApplyPaletteByTitle(S: TBarSeries);
begin
  // 시각 구분을 돕기 위해 제목에 따라 고정 팔레트 적용 (원하시면 임의 변경)
  // Daily: 따뜻한 계열 / Weekly: 파랑 계열 / Monthly: 보라 계열
  if ContainsText(S.Title, 'Daily') then
  begin
    if ContainsText(S.Title, 'Energy') then
      S.SeriesColor := RGB(230,159,0)     // 오렌지
    else
      S.SeriesColor := RGB(240,228,66);   // 골드
  end
  else if ContainsText(S.Title, 'Weekly') then
  begin
    if ContainsText(S.Title, 'Energy') then
      S.SeriesColor := RGB(86,180,233)    // 파랑
    else
      S.SeriesColor := RGB(0,114,178);    // 진파랑
  end
  else if ContainsText(S.Title, 'Monthly') then
  begin
    if ContainsText(S.Title, 'Energy') then
      S.SeriesColor := RGB(204,121,167)   // 라일락
    else
      S.SeriesColor := RGB(148,0,211);    // 보라
  end;
end;

procedure SetUnitsForMarks(EnergyS, PowerS: TBarSeries);
begin
  if Assigned(EnergyS) then
    EnergyS.ValueFormat := '#,##0.##" kWh"';
  if Assigned(PowerS) then
    PowerS.ValueFormat := '#,##0.##" kW"';
end;

{ =============== 공개 유틸(선택) =============== }

class procedure TEnergyBars.ClearChart(Chart: TChart);
begin
  Chart.FreeAllSeries;
  ApplyCommonChartStyle(Chart); // 초기 스타일은 유지
end;

{ =============== Daily =============== }

class procedure TEnergyBars.FillBars_Daily(Conn: TUniConnection; Chart: TChart;
  const DayTable: string; AnchorDate: TDate);
//const
//  SQL_DAY =
//    'SELECT lbl, e_kwh, p_avg_kw_obs FROM (' + sLineBreak +
//    '  SELECT ''D:금일'' AS lbl, e_kwh, p_avg_kw_obs FROM %s WHERE day = :D0 ' + sLineBreak +
//    '  UNION ALL ' + sLineBreak +
//    '  SELECT ''D:전주'', e_kwh, p_avg_kw_obs FROM %s WHERE day = :D7 ' + sLineBreak +
//    '  UNION ALL ' + sLineBreak +
//    '  SELECT ''D:전월'', e_kwh, p_avg_kw_obs FROM %s WHERE day = :DM1 ' + sLineBreak +
//    '  UNION ALL ' + sLineBreak +
//    '  SELECT ''D:전년'', e_kwh, p_avg_kw_obs FROM %s WHERE day = :DY1 ' + sLineBreak +
//    ') x;';
var
  Q: TUniQuery;
  S_E, S_P: TBarSeries;
  today: TDate;
  Dt1, Dt2, Dt3, Dt4: string;
begin
  if AnchorDate = 0 then today := Date else today := AnchorDate;

  ApplyCommonChartStyle(Chart);

  // 같은 차트에 누적되도록 "제목"으로 시리즈 보장
  S_E := EnsureBarSeries(Chart, 'Energy (kWh) - Daily');
  S_P := EnsureBarSeries(Chart, 'Avg Power (kW) - Daily');
  ApplyPaletteByTitle(S_E);
  ApplyPaletteByTitle(S_P);
  SetUnitsForMarks(S_E, S_P);

  Dt1 := datetostr(today);
  Dt2 := datetostr(IncDay(today, -7));
  Dt3 := datetostr(IncMonth(today, -1));
  Dt4 := datetostr(IncYear(today, -1));


  Q := TUniQuery.Create(nil);
  try
    Q.Connection := Conn;
//    Q.SQL.Text := Format(SQL_DAY, [DayTable, DayTable, DayTable, DayTable]);
    Q.SQL.Clear;
//    Q.ParamCheck := True;           // (보통 기본 True)

    Q.SQL.Text :=
     'SELECT lbl, COALESCE(e_kwh,0) AS e_kwh, COALESCE(p_avg_kw_obs,0) AS p_avg_kw_obs ' +
     'FROM ('  +
     ' SELECT ''D:금일'' AS lbl, e_kwh, p_avg_kw_obs FROM t0102003_day WHERE `day` = ''' + Dt1 + '''' +
     ' UNION ALL ' +
     ' SELECT ''D:전주'', e_kwh, p_avg_kw_obs FROM t0102003_day WHERE `day` = ''' + Dt2 + '''' +
     ' UNION ALL ' +
     ' SELECT ''D:전월'', e_kwh, p_avg_kw_obs FROM t0102003_day WHERE `day` = ''' + Dt3 + '''' +
     ' UNION ALL ' +
     ' SELECT ''D:전년'', e_kwh, p_avg_kw_obs FROM t0102003_day WHERE `day` = ''' + Dt4 + '''' +
     ' ) x';

    try
      Q.Open;
//      ShowMessage('Query executed, records: ' + IntToStr(Q.RecordCount));
    except
      on E: Exception do
        ShowMessage('Daily SQL 오류: ' + E.Message);
    end;

    while not Q.Eof do
    begin
      S_E.AddY(Q.FieldByName('e_kwh').AsFloat,        Q.FieldByName('lbl').AsString);
      S_P.AddY(Q.FieldByName('p_avg_kw_obs').AsFloat, Q.FieldByName('lbl').AsString);
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  Chart.Invalidate;
end;

{ =============== Weekly =============== }

class procedure TEnergyBars.FillBars_Weekly(Conn: TUniConnection; Chart: TChart;
  const DayTable: string; AnchorDate: TDate);
const
  SQL_WEEK =
    'SELECT lbl, COALESCE(e_kwh,0) AS e_kwh, ' + sLineBreak +
    '       CASE WHEN COALESCE(valid_sec,0)>0 THEN e_kwh/(valid_sec/3600.0) ELSE 0 END AS p_avg_kw_obs ' + sLineBreak +
    'FROM (' + sLineBreak +
    '  SELECT ''W:금주'' AS lbl,' + sLineBreak +
    '         (SELECT COALESCE(SUM(e_kwh),0) FROM %s WHERE day >= :W0  AND day < :W0e) AS e_kwh,' + sLineBreak +
    '         (SELECT COALESCE(SUM(valid_span_s),0) FROM %s WHERE day >= :W0  AND day < :W0e) AS valid_sec ' + sLineBreak +
    '  UNION ALL ' + sLineBreak +
    '  SELECT ''W:전주'',' + sLineBreak +
    '         (SELECT COALESCE(SUM(e_kwh),0) FROM %s WHERE day >= :W1  AND day < :W1e),' + sLineBreak +
    '         (SELECT COALESCE(SUM(valid_span_s),0) FROM %s WHERE day >= :W1 AND day < :W1e) ' + sLineBreak +
    '  UNION ALL ' + sLineBreak +
    '  SELECT ''W:전월'',' + sLineBreak +
    '         (SELECT COALESCE(SUM(e_kwh),0) FROM %s WHERE day >= :WM AND day < :WMe),' + sLineBreak +
    '         (SELECT COALESCE(SUM(valid_span_s),0) FROM %s WHERE day >= :WM AND day < :WMe) ' + sLineBreak +
    '  UNION ALL ' + sLineBreak +
    '  SELECT ''W:전년'',' + sLineBreak +
    '         (SELECT COALESCE(SUM(e_kwh),0) FROM %s WHERE day >= :WY AND day < :WYe),' + sLineBreak +
    '         (SELECT COALESCE(SUM(valid_span_s),0) FROM %s WHERE day >= :WY AND day < :WYe) ' + sLineBreak +
    ') w;';
var
  Q: TUniQuery;
  S_E, S_P: TBarSeries;
  today, wk0, wk0e, wk1, wk1e, wkm, wkme, wky, wkye, m1Anchor, y1Anchor: TDate;
begin
  if AnchorDate = 0 then today := Date else today := AnchorDate;

  // 주 경계: 월요일 시작
  wk0  := MondayOf(today);
  wk0e := IncDay(wk0, 7);

  // 전주
  wk1  := IncDay(wk0, -7);
  wk1e := IncDay(wk1, 7);

  // 전월 앵커일의 주
  m1Anchor := IncMonth(today, -1);
  wkm  := MondayOf(m1Anchor);
  wkme := IncDay(wkm, 7);

  // 전년 앵커일의 주
  y1Anchor := IncYear(today, -1);
  wky  := MondayOf(y1Anchor);
  wkye := IncDay(wky, 7);

  ApplyCommonChartStyle(Chart);

  S_E := EnsureBarSeries(Chart, 'Energy (kWh) - Weekly');
  S_P := EnsureBarSeries(Chart, 'Avg Power (kW) - Weekly');
  ApplyPaletteByTitle(S_E);
  ApplyPaletteByTitle(S_P);
  SetUnitsForMarks(S_E, S_P);

  Q := TUniQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := Format(SQL_WEEK, [DayTable, DayTable, DayTable, DayTable,
                                    DayTable, DayTable, DayTable, DayTable]);

    Q.ParamByName('W0').AsDate  := wk0;   Q.ParamByName('W0e').AsDate := wk0e;
    Q.ParamByName('W1').AsDate  := wk1;   Q.ParamByName('W1e').AsDate := wk1e;
    Q.ParamByName('WM').AsDate  := wkm;   Q.ParamByName('WMe').AsDate := wkme;
    Q.ParamByName('WY').AsDate  := wky;   Q.ParamByName('WYe').AsDate := wkye;

    Q.Open;
    while not Q.Eof do
    begin
      S_E.AddY(Q.FieldByName('e_kwh').AsFloat,        Q.FieldByName('lbl').AsString);
      S_P.AddY(Q.FieldByName('p_avg_kw_obs').AsFloat, Q.FieldByName('lbl').AsString);
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  Chart.Invalidate;
end;

{ =============== Monthly =============== }

class procedure TEnergyBars.FillBars_Monthly(Conn: TUniConnection; Chart: TChart;
  const DayTable: string; AnchorDate: TDate);
const
  SQL_MONTH =
    'SELECT lbl, COALESCE(e_kwh,0) AS e_kwh, ' + sLineBreak +
    '       CASE WHEN COALESCE(valid_sec,0)>0 THEN e_kwh/(valid_sec/3600.0) ELSE 0 END AS p_avg_kw_obs ' + sLineBreak +
    'FROM (' + sLineBreak +
    '  SELECT ''M:금월'' AS lbl,' + sLineBreak +
    '         (SELECT COALESCE(SUM(e_kwh),0) FROM %s WHERE day >= :M0  AND day < :M0e) AS e_kwh,' + sLineBreak +
    '         (SELECT COALESCE(SUM(valid_span_s),0) FROM %s WHERE day >= :M0  AND day < :M0e) AS valid_sec ' + sLineBreak +
    '  UNION ALL ' + sLineBreak +
    '  SELECT ''M:전월'',' + sLineBreak +
    '         (SELECT COALESCE(SUM(e_kwh),0) FROM %s WHERE day >= :M1  AND day < :M0),' + sLineBreak +
    '         (SELECT COALESCE(SUM(valid_span_s),0) FROM %s WHERE day >= :M1  AND day < :M0) ' + sLineBreak +
    '  UNION ALL ' + sLineBreak +
    '  SELECT ''M:전년'',' + sLineBreak +
    '         (SELECT COALESCE(SUM(e_kwh),0) FROM %s WHERE day >= :Y1  AND day < :Y1e),' + sLineBreak +
    '         (SELECT COALESCE(SUM(valid_span_s),0) FROM %s WHERE day >= :Y1  AND day < :Y1e) ' + sLineBreak +
    ') m;';
var
  Q: TUniQuery;
  S_E, S_P: TBarSeries;
  today, m0, m1, m0e, y1, y1e: TDate;
begin
  if AnchorDate = 0 then today := Date else today := AnchorDate;

  // 월 경계
  m0  := EncodeDate(YearOf(today), MonthOf(today), 1);
  m1  := IncMonth(m0, -1);
  m0e := IncMonth(m0,  1);
  y1  := IncYear(m0,  -1);
  y1e := IncMonth(y1,  1);

  ApplyCommonChartStyle(Chart);

  S_E := EnsureBarSeries(Chart, 'Energy (kWh) - Monthly');
  S_P := EnsureBarSeries(Chart, 'Avg Power (kW) - Monthly');
  ApplyPaletteByTitle(S_E);
  ApplyPaletteByTitle(S_P);
  SetUnitsForMarks(S_E, S_P);

  Q := TUniQuery.Create(nil);
  try
    Q.Connection := Conn;
    Q.SQL.Text := Format(SQL_MONTH, [DayTable, DayTable, DayTable, DayTable, DayTable, DayTable]);

    Q.ParamByName('M0').AsDate  := m0;   Q.ParamByName('M0e').AsDate := m0e;
    Q.ParamByName('M1').AsDate  := m1;
    Q.ParamByName('Y1').AsDate  := y1;   Q.ParamByName('Y1e').AsDate := y1e;

    Q.Open;
    while not Q.Eof do
    begin
      S_E.AddY(Q.FieldByName('e_kwh').AsFloat,        Q.FieldByName('lbl').AsString);
      S_P.AddY(Q.FieldByName('p_avg_kw_obs').AsFloat, Q.FieldByName('lbl').AsString);
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  Chart.Invalidate;
end;

end.

