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

    class procedure FillBars_Weekly  (Conn: TUniConnection; Chart: TChart;
      const DayTable: string = 't0102003_day'; AnchorDate: TDate = 0);

    class procedure FillBars_Monthly  (Conn: TUniConnection; Chart: TChart;
      const DayTable: string = 't0102003_day'; AnchorDate: TDate = 0);

    // (선택) 차트 초기화가 필요할 때 호출
    class procedure ClearChart(Chart: TChart);
     // 클릭된 포인트의 X/Y/라벨 추출 헬퍼
    class function TryGetPoint(const ASeries: TChartSeries; AIndex: Integer;
      out AX, AY: Double; out ALabel: string): Boolean;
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
  Chart.Legend.Alignment := laRight;
  Chart.Legend.Font.Size := 9;

  // 좌측축/하단축
  Chart.LeftAxis.Title.Caption := 'kWh / kW';
  Chart.LeftAxis.AxisValuesFormat := '#,##0.##';
  Chart.LeftAxis.Grid.Visible := True;
  Chart.LeftAxis.Grid.Style := psDot;
  Chart.LeftAxis.MinorTicks.Visible := False;

  Chart.BottomAxis.Title.Caption := '평균 전력';
  Chart.BottomAxis.LabelStyle := talText;  // 텍스트 라벨
  Chart.BottomAxis.LabelsMultiLine := False;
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
  Result.BarWidthPercent := 25;              // 막대 폭을 넓힘
  Result.OffsetPercent := 5;                 // 시리즈 간 간격 추가
  Result.Marks.Visible := True;
  Result.Marks.Transparent := True;
  Result.Marks.Font.Size := 9;
  Result.Marks.ArrowLength := 10;            // 라벨과 막대 간 거리 조정
  Result.ValueFormat := '#,##0.##';         // 기본 포맷 (단위는 아래서 붙임)
  Result.XValues.Order := loNone;           // 텍스트 라벨 순서대로
  Chart.AddSeries(Result);
end;

procedure ApplyPaletteByTitle(S: TBarSeries);
begin
  // 시각 구분을 돕기 위해 제목에 따라 고정 팔레트 적용
  if ContainsText(S.Title, '평균전력 - 금일') then
    S.SeriesColor := RGB(240,228,66)   // 골드
  else if ContainsText(S.Title, '평균전력 - 전일') then
    S.SeriesColor := RGB(255,200,0)    // 밝은 오렌지
  else if ContainsText(S.Title, '평균전력 - 전주') then
    S.SeriesColor := RGB(255,165,0)    // 오렌지
  else if ContainsText(S.Title, '평균전력 - 전월') then
    S.SeriesColor := RGB(255,140,0)    // 진한 오렌지
  else if ContainsText(S.Title, '평균전력 - 전년') then
    S.SeriesColor := RGB(255,99,71)    // 토마토 레드
  else if ContainsText(S.Title, '에너지 - 금일') then
    S.SeriesColor := RGB(86,180,233)   // 파랑
  else if ContainsText(S.Title, '에너지 - 전일') then
    S.SeriesColor := RGB(135,206,250)  // 밝은 파랑
  else if ContainsText(S.Title, '에너지 - 전주') then
    S.SeriesColor := RGB(0,114,178)    // 진파랑
  else if ContainsText(S.Title, '에너지 - 전월') then
    S.SeriesColor := RGB(0,80,150)     // 더 진한 파랑
  else if ContainsText(S.Title, '에너지 - 전년') then
    S.SeriesColor := RGB(0,50,120);    // 가장 진한 파랑
end;

procedure SetUnitsForMarks(Series: TBarSeries);
begin
  if ContainsText(Series.Title, '에너지') then
    Series.ValueFormat := '#,##0.##" kWh"'
  else if ContainsText(Series.Title, '평균전력') then
    Series.ValueFormat := '#,##0.##" kW"';
end;

{ =============== 공개 유틸(선택) =============== }

class procedure TEnergyBars.ClearChart(Chart: TChart);
begin
  Chart.FreeAllSeries;
  ApplyCommonChartStyle(Chart); // 초기 스타일은 유지
end;

class function TEnergyBars.TryGetPoint(const ASeries: TChartSeries; AIndex: Integer;
  out AX, AY: Double; out ALabel: string): Boolean;
begin
  Result := False;
  AX := 0; AY := 0; ALabel := '';
  if (ASeries <> nil) and (AIndex >= 0) and (AIndex < ASeries.Count) then
  begin
    // TeeChart 표준 접근: X/YValues 리스트에서 직접 꺼내기
    AX := ASeries.XValues.Value[AIndex];
    AY := ASeries.YValues.Value[AIndex];
    ALabel := ASeries.XLabel[AIndex]; // AddXY 때 넣어줬던 텍스트 라벨
    Result := True;
  end;
end;

{ =============== Daily =============== }

class procedure TEnergyBars.FillBars_Daily(Conn: TUniConnection; Chart: TChart;
  const DayTable: string; AnchorDate: TDate);
const
  BAR_WIDTH_PCT = 18;   // 막대 폭 (작을수록 얇음; 16~22 권장)
  BAR_STEP      = 0.35; // 0.80; // 같은 묶음 내 막대 간 X 간격(작을수록 촘촘)
  GROUP_GAP     = 1.00; // 1.60; // 두 묶음 간 간격(클수록 더 벌어짐)
var
  Q: TUniQuery;
  S_P, S_E: TBarSeries;
  today, d1, d7, dm1, dy1: TDate;
  lbls: array[0..4] of string;
  valsP, valsE: array[0..4] of Double;
  i: Integer;
  Dt1, Dt2, Dt3, Dt4, Dt5: string;
  leftStart, rightStart, xMin, xMax: Double;

  procedure Read_Power;
  begin
    Q := TUniQuery.Create(nil);
    try
      Q.Connection := Conn;
      // SQL 형태 유지 (UNION ALL + 라벨 컬럼)
      Q.SQL.Text :=
        'SELECT lbl, COALESCE(p_avg_kw_obs,0) AS p_avg_kw_obs ' +
        'FROM (' +
        ' SELECT ''금일'' AS lbl, p_avg_kw_obs FROM ' + DayTable + ' WHERE `day` = ''' + Dt1 + '''' +
        ' UNION ALL ' +
        ' SELECT ''전일'', p_avg_kw_obs FROM ' + DayTable + ' WHERE `day` = ''' + Dt2 + '''' +
        ' UNION ALL ' +
        ' SELECT ''전주'', p_avg_kw_obs FROM ' + DayTable + ' WHERE `day` = ''' + Dt3 + '''' +
        ' UNION ALL ' +
        ' SELECT ''전월'', p_avg_kw_obs FROM ' + DayTable + ' WHERE `day` = ''' + Dt4 + '''' +
        ' UNION ALL ' +
        ' SELECT ''전년'', p_avg_kw_obs FROM ' + DayTable + ' WHERE `day` = ''' + Dt5 + '''' +
        ' ) x';
      Q.Open;
      i := 0;
      while not Q.Eof and (i < 5) do
      begin
        valsP[i] := Q.FieldByName('p_avg_kw_obs').AsFloat;
        Inc(i); Q.Next;
      end;
      while i < 5 do begin valsP[i] := 0; Inc(i); end;
    finally
      Q.Free;
    end;
  end;

  procedure Read_Energy;
  begin
    Q := TUniQuery.Create(nil);
    try
      Q.Connection := Conn;
      Q.SQL.Text :=
        'SELECT lbl, COALESCE(e_kwh,0) AS e_kwh ' +
        'FROM (' +
        ' SELECT ''금일'' AS lbl, e_kwh FROM ' + DayTable + ' WHERE `day` = ''' + Dt1 + '''' +
        ' UNION ALL ' +
        ' SELECT ''전일'', e_kwh FROM ' + DayTable + ' WHERE `day` = ''' + Dt2 + '''' +
        ' UNION ALL ' +
        ' SELECT ''전주'', e_kwh FROM ' + DayTable + ' WHERE `day` = ''' + Dt3 + '''' +
        ' UNION ALL ' +
        ' SELECT ''전월'', e_kwh FROM ' + DayTable + ' WHERE `day` = ''' + Dt4 + '''' +
        ' UNION ALL ' +
        ' SELECT ''전년'', e_kwh FROM ' + DayTable + ' WHERE `day` = ''' + Dt5 + '''' +
        ' ) x';
      Q.Open;
      i := 0;
      while not Q.Eof and (i < 5) do
      begin
        valsE[i] := Q.FieldByName('e_kwh').AsFloat;
        Inc(i); Q.Next;
      end;
      while i < 5 do begin valsE[i] := 0; Inc(i); end;
    finally
      Q.Free;
    end;
  end;

begin
  if AnchorDate = 0 then today := Date else today := AnchorDate;

  // 비교 기준일 계산
  d1  := IncDay(today, -1);    // 전일
  d7  := IncDay(today, -7);    // 전주
  dm1 := IncMonth(today, -1);  // 전월
  dy1 := IncYear(today, -1);   // 전년

  // 라벨
  lbls[0] := '금일';
  lbls[1] := '전일';
  lbls[2] := '전주';
  lbls[3] := '전월';
  lbls[4] := '전년';

  // 날짜 문자열(요청하신 방식 유지)
  Dt1 := DateToStr(today);
  Dt2 := DateToStr(d1);
  Dt3 := DateToStr(d7);
  Dt4 := DateToStr(dm1);
  Dt5 := DateToStr(dy1);

  // 공통 스타일
  ApplyCommonChartStyle(Chart);
  Chart.BottomAxis.Labels := True;               // X축 라벨 보이기
  Chart.BottomAxis.LabelsMultiLine := False;     // 한 줄 라벨
  Chart.BottomAxis.Title.Caption := '';          // X축 타이틀 제거

  Chart.LeftAxis.Automatic := True;
  Chart.LeftAxis.MaximumOffset := 50;

  // 평균전력 시리즈
  S_P := EnsureBarSeries(Chart, '평균전력');
  S_P.Clear;
  S_P.MultiBar := mbNone;
  S_P.BarWidthPercent := BAR_WIDTH_PCT;
  S_P.Marks.Visible := True;            // ★ 막대 위 값 표시
  S_P.Marks.Style := smsValue;
  S_P.Marks.ArrowLength := 10;
  S_P.Marks.Transparent := True;
  S_P.Marks.Font.Size := 9;

  // 에너지 시리즈
  S_E := EnsureBarSeries(Chart, '에너지');
  S_E.Clear;
  S_E.MultiBar := mbNone;
  S_E.BarWidthPercent := BAR_WIDTH_PCT;
  S_E.Marks.Visible := True;            // ★ 막대 위 값 표시
  S_E.Marks.Style := smsValue;
  S_E.Marks.ArrowLength := 10;
  S_E.Marks.Transparent := True;
  S_E.Marks.Font.Size := 9;

  // 데이터 읽기
  Read_Power;
  Read_Energy;

  // === X 배치: 왼쪽(평균전력) 5개 / 오른쪽(에너지) 5개 ===
  leftStart := 0.0;

  // 전력 묶음: 0, 0+STEP, 0+2*STEP, ...
  for i := 0 to 4 do
    S_P.AddXY(leftStart + i*BAR_STEP, valsP[i], lbls[i], clTeeColor);

  // 에너지 묶음 시작점 = (전력 마지막 X) + STEP + GROUP_GAP
  rightStart := leftStart + (4*BAR_STEP) + BAR_STEP + GROUP_GAP;

  for i := 0 to 4 do
    S_E.AddXY(rightStart + i*BAR_STEP, valsE[i], lbls[i], clTeeColor);

  // 보기 좋은 축 범위
  xMin := leftStart - 0.5;
  xMax := (rightStart + 4*BAR_STEP) + 0.5;
  Chart.BottomAxis.Automatic := False;
  Chart.BottomAxis.Minimum := xMin;
  Chart.BottomAxis.Maximum := xMax;

  Chart.Invalidate;
end;



{ =============== Weekly =============== }

class procedure TEnergyBars.FillBars_Weekly(Conn: TUniConnection; Chart: TChart;
  const DayTable: string; AnchorDate: TDate);
const
  BAR_WIDTH_PCT = 18;    // 막대 폭 (작을수록 얇음; 16~22 권장)
  BAR_STEP      = 0.35;  // 같은 묶음 내 막대 간 X 간격(작을수록 촘촘)
  GROUP_GAP     = 1.00;  // 두 묶음 간 간격(클수록 더 벌어짐)
var
  Q: TUniQuery;
  S_P, S_E: TBarSeries;
  today, wk0, wk0e, wk1, wk1e, wkm, wkme, wky, wkye: TDate;
  lbls: array[0..3] of string;         // 금주/전주/전월동주/전년동주
  valsP, valsE: array[0..3] of Double; // 평균전력/에너지
  i: Integer;
  // 축 배치
  leftStart, rightStart, xMin, xMax: Double;

  // 주간 합계로 에너지/가용초를 구해 p_avg_kw_obs를 계산하는 쿼리(UNION ALL 유지)
  procedure Read_Weekly_Summary;
  var
    sW0, sW0e, sW1, sW1e, sWM, sWMe, sWY, sWYe: string;
  begin
    sW0  := DateToStr(wk0);   sW0e := DateToStr(wk0e);
    sW1  := DateToStr(wk1);   sW1e := DateToStr(wk1e);
    sWM  := DateToStr(wkm);   sWMe := DateToStr(wkme);
    sWY  := DateToStr(wky);   sWYe := DateToStr(wkye);

    Q := TUniQuery.Create(nil);
    try
      Q.Connection := Conn;
      Q.SQL.Text :=
        'SELECT lbl,' + sLineBreak +
        '       COALESCE(e_kwh,0) AS e_kwh,' + sLineBreak +
        '       CASE WHEN COALESCE(valid_sec,0)>0' + sLineBreak +
        '            THEN COALESCE(e_kwh,0) / (valid_sec/3600.0)' + sLineBreak +
        '            ELSE 0 END AS p_avg_kw_obs' + sLineBreak +
        'FROM (' + sLineBreak +
        // 금주
        '  SELECT ''금주'' AS lbl,' + sLineBreak +
        '         (SELECT COALESCE(SUM(e_kwh),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sW0 + ''' AND `day` < ''' + sW0e + ''') AS e_kwh,' + sLineBreak +
        '         (SELECT COALESCE(SUM(valid_span_s),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sW0 + ''' AND `day` < ''' + sW0e + ''') AS valid_sec' + sLineBreak +
        '  UNION ALL' + sLineBreak +
        // 전주
        '  SELECT ''전주'',' + sLineBreak +
        '         (SELECT COALESCE(SUM(e_kwh),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sW1 + ''' AND `day` < ''' + sW1e + '''),' + sLineBreak +
        '         (SELECT COALESCE(SUM(valid_span_s),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sW1 + ''' AND `day` < ''' + sW1e + ''')' + sLineBreak +
        '  UNION ALL' + sLineBreak +
        // 전월 동일주간
        '  SELECT ''전월동주'',' + sLineBreak +
        '         (SELECT COALESCE(SUM(e_kwh),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sWM + ''' AND `day` < ''' + sWMe + '''),' + sLineBreak +
        '         (SELECT COALESCE(SUM(valid_span_s),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sWM + ''' AND `day` < ''' + sWMe + ''')' + sLineBreak +
        '  UNION ALL' + sLineBreak +
        // 전년 동일주간
        '  SELECT ''전년동주'',' + sLineBreak +
        '         (SELECT COALESCE(SUM(e_kwh),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sWY + ''' AND `day` < ''' + sWYe + '''),' + sLineBreak +
        '         (SELECT COALESCE(SUM(valid_span_s),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sWY + ''' AND `day` < ''' + sWYe + ''')' + sLineBreak +
        ') w';

      Q.Open;
      i := 0;
      while not Q.Eof and (i < 4) do
      begin
        valsE[i] := Q.FieldByName('e_kwh').AsFloat;
        valsP[i] := Q.FieldByName('p_avg_kw_obs').AsFloat;
        Inc(i); Q.Next;
      end;
      while i < 4 do begin valsE[i] := 0; valsP[i] := 0; Inc(i); end;
    finally
      Q.Free;
    end;
  end;

begin
  // 기준일
  if AnchorDate = 0 then today := Date else today := AnchorDate;

  // 주 경계(월요일 시작 고정)
  wk0  := MondayOf(today);
  wk0e := IncDay(wk0, 7);

  // 전주
  wk1  := IncDay(wk0, -7);
  wk1e := IncDay(wk1, 7);

  // 전월 동일 주(기준일 -1개월의 월요일~7일)
  wkm  := MondayOf(IncMonth(today, -1));
  wkme := IncDay(wkm, 7);

  // 전년 동일 주(기준일 -1년의 월요일~7일)
  wky  := MondayOf(IncYear(today, -1));
  wkye := IncDay(wky, 7);

  // 라벨
  lbls[0] := '금주';
  lbls[1] := '전주';
  lbls[2] := '전월동주';
  lbls[3] := '전년동주';

  // 차트 공통 스타일
  ApplyCommonChartStyle(Chart);
  Chart.BottomAxis.Labels := True;            // X축 라벨 보이기
  Chart.BottomAxis.LabelsMultiLine := False;  // 한 줄
  Chart.BottomAxis.Title.Caption := '';       // X축 타이틀 제거
  Chart.LeftAxis.Automatic := True;
  Chart.LeftAxis.MaximumOffset := 50;         // 상단 여백

  // 시리즈
  S_P := EnsureBarSeries(Chart, '평균전력');
  S_P.Clear;
  S_P.MultiBar := mbNone;
  S_P.BarWidthPercent := BAR_WIDTH_PCT;
  S_P.Marks.Visible := True;                  // 필요 시 False
  S_P.Marks.Style := smsValue;
  S_P.Marks.ArrowLength := 10;
  S_P.Marks.Transparent := True;
  S_P.Marks.Font.Size := 9;
  S_P.ValueFormat := '#,##0.##'; //'#,##0.##" kW"';

  S_E := EnsureBarSeries(Chart, '에너지');
  S_E.Clear;
  S_E.MultiBar := mbNone;
  S_E.BarWidthPercent := BAR_WIDTH_PCT;
  S_E.Marks.Visible := True;                  // 필요 시 False
  S_E.Marks.Style := smsValue;
  S_E.Marks.ArrowLength := 10;
  S_E.Marks.Transparent := True;
  S_E.Marks.Font.Size := 9;
  S_E.ValueFormat := '#,##0.##'; //'#,##0.##" kWh"';

  // 데이터 읽기(UNION ALL 형태 유지)
  Read_Weekly_Summary;

  // 배치: 왼쪽(평균전력 4개) / 오른쪽(에너지 4개)
  leftStart := 0.0;

  for i := 0 to 3 do
    S_P.AddXY(leftStart + i*BAR_STEP, valsP[i], lbls[i], clTeeColor);

  // 에너지 묶음 시작점 = 전력 마지막 + STEP + 그룹 갭
  rightStart := leftStart + (3*BAR_STEP) + BAR_STEP + GROUP_GAP;

  for i := 0 to 3 do
    S_E.AddXY(rightStart + i*BAR_STEP, valsE[i], lbls[i], clTeeColor);

  // 축 범위
  xMin := leftStart - 1.0;
  xMax := (rightStart + 3*BAR_STEP) + 1.0;
  Chart.BottomAxis.Automatic := False;
  Chart.BottomAxis.Minimum := xMin;
  Chart.BottomAxis.Maximum := xMax;

  Chart.Invalidate;
end;


{ =============== Monthly =============== }

class procedure TEnergyBars.FillBars_Monthly(Conn: TUniConnection; Chart: TChart;
  const DayTable: string; AnchorDate: TDate);
const
  BAR_WIDTH_PCT = 18;    // 막대 폭 (작을수록 얇음; 16~22 권장)
  BAR_STEP      = 0.35;  // 같은 묶음 내 막대 간 X 간격(작을수록 촘촘)
  GROUP_GAP     = 1.00;  // 두 묶음 간 간격(클수록 더 벌어짐)
  INCLUDE_Y2    = False; // ★ 전전년동월 포함 여부 (원하면 True 로)
var
  Q: TUniQuery;
  S_P, S_E: TBarSeries;
  today, m0, m0e, m1, m1e, y1, y1e, y2, y2e: TDate;
  lbls: array[0..3] of string;         // 금월/전월/전년동월/전전년동월
  valsP, valsE: array[0..3] of Double; // 평균전력/에너지
  i, N: Integer;                        // N = 사용할 항목 개수 (3 or 4)
  leftStart, rightStart, xMin, xMax: Double;

  procedure Read_Monthly_Summary;
  var
    sM0, sM0e, sM1, sM1e, sY1, sY1e, sY2, sY2e: string;
    sql: string;
  begin
    sM0  := DateToStr(m0);   sM0e := DateToStr(m0e);
    sM1  := DateToStr(m1);   sM1e := DateToStr(m1e);
    sY1  := DateToStr(y1);   sY1e := DateToStr(y1e);
    sY2  := DateToStr(y2);   sY2e := DateToStr(y2e);

    // UNION ALL 골격은 유지하되, 전전년동월 블록만 토글로 붙이기
    sql :=
      'SELECT lbl,' + sLineBreak +
      '       COALESCE(e_kwh,0) AS e_kwh,' + sLineBreak +
      '       CASE WHEN COALESCE(valid_sec,0)>0' + sLineBreak +
      '            THEN COALESCE(e_kwh,0) / (valid_sec/3600.0)' + sLineBreak +
      '            ELSE 0 END AS p_avg_kw_obs' + sLineBreak +
      'FROM (' + sLineBreak +
      // 금월
      '  SELECT ''금월'' AS lbl,' + sLineBreak +
      '         (SELECT COALESCE(SUM(e_kwh),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sM0 + ''' AND `day` < ''' + sM0e + ''') AS e_kwh,' + sLineBreak +
      '         (SELECT COALESCE(SUM(valid_span_s),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sM0 + ''' AND `day` < ''' + sM0e + ''') AS valid_sec' + sLineBreak +
      '  UNION ALL' + sLineBreak +
      // 전월
      '  SELECT ''전월'',' + sLineBreak +
      '         (SELECT COALESCE(SUM(e_kwh),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sM1 + ''' AND `day` < ''' + sM1e + '''),' + sLineBreak +
      '         (SELECT COALESCE(SUM(valid_span_s),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sM1 + ''' AND `day` < ''' + sM1e + ''')' + sLineBreak +
      '  UNION ALL' + sLineBreak +
      // 전년 동월
      '  SELECT ''전년동월'',' + sLineBreak +
      '         (SELECT COALESCE(SUM(e_kwh),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sY1 + ''' AND `day` < ''' + sY1e + '''),' + sLineBreak +
      '         (SELECT COALESCE(SUM(valid_span_s),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sY1 + ''' AND `day` < ''' + sY1e + ''')';

    if INCLUDE_Y2 then
      sql := sql + sLineBreak + '  UNION ALL' + sLineBreak +
        // 전전년 동월 (예약)
        '  SELECT ''전전년동월'',' + sLineBreak +
        '         (SELECT COALESCE(SUM(e_kwh),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sY2 + ''' AND `day` < ''' + sY2e + '''),' + sLineBreak +
        '         (SELECT COALESCE(SUM(valid_span_s),0) FROM ' + DayTable + ' WHERE `day` >= ''' + sY2 + ''' AND `day` < ''' + sY2e + ''')';

    sql := sql + sLineBreak + ') m';

    Q := TUniQuery.Create(nil);
    try
      Q.Connection := Conn;
      Q.SQL.Text := sql;
      Q.Open;

      i := 0;
      while not Q.Eof and (i < N) do
      begin
        valsE[i] := Q.FieldByName('e_kwh').AsFloat;
        valsP[i] := Q.FieldByName('p_avg_kw_obs').AsFloat;
        Inc(i); Q.Next;
      end;
      while i < N do begin valsE[i] := 0; valsP[i] := 0; Inc(i); end;
    finally
      Q.Free;
    end;
  end;

begin
  // 기준일
  if AnchorDate = 0 then today := Date else today := AnchorDate;

  // 월 경계(1일~다음달 1일)
  m0  := EncodeDate(YearOf(today), MonthOf(today), 1);
  m0e := IncMonth(m0, 1);

  m1  := IncMonth(m0, -1);
  m1e := m0;

  // 전년 동월
  y1  := IncYear(m0, -1);
  y1e := IncMonth(y1, 1);

  // 전전년 동월(예약)
  y2  := IncYear(m0, -2);
  y2e := IncMonth(y2, 1);

  // 라벨 (필요 개수만 사용)
  lbls[0] := '금월';
  lbls[1] := '전월';
  lbls[2] := '전년동월';
  lbls[3] := '전전년동월';

  // 사용할 항목 수
  if INCLUDE_Y2 then N := 4 else N := 3;

  // 차트 공통 스타일
  ApplyCommonChartStyle(Chart);
  Chart.BottomAxis.Labels := True;            // X축 라벨 보이기
  Chart.BottomAxis.LabelsMultiLine := False;  // 한 줄
  Chart.BottomAxis.Title.Caption := '';       // X축 타이틀 제거
  Chart.LeftAxis.Automatic := True;
  Chart.LeftAxis.MaximumOffset := 50;         // 상단 여백

  // 시리즈
  S_P := EnsureBarSeries(Chart, '평균전력');
  S_P.Clear;
  S_P.MultiBar := mbNone;
  S_P.BarWidthPercent := BAR_WIDTH_PCT;
  S_P.Marks.Visible := True;                  // 필요 시 False
  S_P.Marks.Style := smsValue;
  S_P.Marks.ArrowLength := 10;
  S_P.Marks.Transparent := True;
  S_P.Marks.Font.Size := 9;
  S_P.ValueFormat := '#,##0.##'; // '#,##0.##" kW"';

  S_E := EnsureBarSeries(Chart, '에너지');
  S_E.Clear;
  S_E.MultiBar := mbNone;
  S_E.BarWidthPercent := BAR_WIDTH_PCT;
  S_E.Marks.Visible := True;                  // 필요 시 False
  S_E.Marks.Style := smsValue;
  S_E.Marks.ArrowLength := 10;
  S_E.Marks.Transparent := True;
  S_E.Marks.Font.Size := 9;
  S_E.ValueFormat := '#,##0.##'; // '#,##0.##" kWh"';

  // 데이터 읽기(UNION ALL 형태 유지, 전전년동월은 토글)
  Read_Monthly_Summary;

  // 배치: 왼쪽(평균전력 N개) / 오른쪽(에너지 N개)
  leftStart := 0.0;

  for i := 0 to N-1 do
    S_P.AddXY(leftStart + i*BAR_STEP, valsP[i], lbls[i], clTeeColor);

  // 에너지 묶음 시작점 = 전력 마지막 + STEP + 그룹 갭
  rightStart := leftStart + ((N-1)*BAR_STEP) + BAR_STEP + GROUP_GAP;

  for i := 0 to N-1 do
    S_E.AddXY(rightStart + i*BAR_STEP, valsE[i], lbls[i], clTeeColor);

  // 축 범위
  xMin := leftStart - 0.5;
  xMax := (rightStart + (N-1)*BAR_STEP) + 0.5;
  Chart.BottomAxis.Automatic := False;
  Chart.BottomAxis.Minimum := xMin;
  Chart.BottomAxis.Maximum := xMax;

  Chart.Invalidate;
end;


end.

