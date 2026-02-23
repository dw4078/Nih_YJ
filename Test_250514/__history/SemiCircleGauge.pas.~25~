unit SemiCircleGauge;

interface

uses
  Windows, Messages, SysUtils, Classes, Controls, Graphics, Math, Types,
  Winapi.GDIPAPI, Winapi.GDIPOBJ, Winapi.GDIPUTIL;

type
  TSemiCircleGauge = class(TCustomControl)
  private
    FValue: Single;
    FMinValue: Single;
    FMaxValue: Single;
    FGaugeThickness: Integer;
    FBackgroundColor: TColor;
    FProgressColor: TColor;
    FNeedleColor: TColor;
    FCanvasColor: TColor;
    procedure SetValue(AValue: Single);
    procedure SetMinValue(AValue: Single);
    procedure SetMaxValue(AValue: Single);
    procedure SetGaugeThickness(AValue: Integer);
    procedure SetBackgroundColor(AValue: TColor);
    procedure SetProgressColor(AValue: TColor);
    procedure SetNeedleColor(AValue: TColor);
    procedure SetCanvasColor(AValue: TColor);
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Value: Single read FValue write SetValue;
    property MinValue: Single read FMinValue write SetMinValue;
    property MaxValue: Single read FMaxValue write SetMaxValue;
    property GaugeThickness: Integer read FGaugeThickness write SetGaugeThickness default 40;
    property BackgroundColor: TColor read FBackgroundColor write SetBackgroundColor default clSilver;
    property ProgressColor: TColor read FProgressColor write SetProgressColor default clBlue;
    property NeedleColor: TColor read FNeedleColor write SetNeedleColor default clBlack;
    property CanvasColor: TColor read FCanvasColor write SetCanvasColor default clWhite;
    property Align;
    property Visible;
    property Enabled;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Custom', [TSemiCircleGauge]);
end;

{ TSemiCircleGauge }

constructor TSemiCircleGauge.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := 200;
  Height := 100;
  FMinValue := 0;
  FMaxValue := 100;
  FValue := 0;
  FGaugeThickness := 40;
  FBackgroundColor := clSilver;
  FProgressColor := clBlue;
  FNeedleColor := clBlack;
  FCanvasColor := clWhite;
end;

destructor TSemiCircleGauge.Destroy;
begin
  inherited Destroy;
end;

procedure TSemiCircleGauge.SetValue(AValue: Single);
begin
  if not SameValue(AValue, FValue) then
  begin
    FValue := EnsureRange(AValue, FMinValue, FMaxValue);
    Invalidate;
  end;
end;

procedure TSemiCircleGauge.SetMinValue(AValue: Single);
begin
  if not SameValue(AValue, FMinValue) then
  begin
    FMinValue := AValue;
    if FValue < FMinValue then
      FValue := FMinValue;
    if FMaxValue < FMinValue then
      FMaxValue := FMinValue;
    Invalidate;
  end;
end;

procedure TSemiCircleGauge.SetMaxValue(AValue: Single);
begin
  if not SameValue(AValue, FMaxValue) then
  begin
    FMaxValue := AValue;
    if FValue > FMaxValue then
      FValue := FMaxValue;
    if FMinValue > FMaxValue then
      FMinValue := FMaxValue;
    Invalidate;
  end;
end;

procedure TSemiCircleGauge.SetGaugeThickness(AValue: Integer);
begin
  if (AValue <> FGaugeThickness) and (AValue >= 10) then
  begin
    FGaugeThickness := AValue;
    Invalidate;
  end;
end;

procedure TSemiCircleGauge.SetBackgroundColor(AValue: TColor);
begin
  if AValue <> FBackgroundColor then
  begin
    FBackgroundColor := AValue;
    Invalidate;
  end;
end;

procedure TSemiCircleGauge.SetProgressColor(AValue: TColor);
begin
  if AValue <> FProgressColor then
  begin
    FProgressColor := AValue;
    Invalidate;
  end;
end;

procedure TSemiCircleGauge.SetNeedleColor(AValue: TColor);
begin
  if AValue <> FNeedleColor then
  begin
    FNeedleColor := AValue;
    Invalidate;
  end;
end;

procedure TSemiCircleGauge.SetCanvasColor(AValue: TColor);
begin
  if AValue <> FCanvasColor then
  begin
    FCanvasColor := AValue;
    Invalidate;
  end;
end;

procedure TSemiCircleGauge.Paint;
var
  CenterX, CenterY: Integer;
  Radius, InnerRadius: Integer;
  Percent: Double;
  Graphics: TGPGraphics;
  Pen: TGPPen;
  Brush: TGPSolidBrush;
  GaugeRect, InnerRect, CenterCircle: TGPRectF;
  StartAngle, SweepAngle: Single;
  NeedlePoints: array[0..3] of TPoint;
  NeedleAngle: Double;
  X2, Y2: Integer;
  NeedleLength: Integer;
begin
  inherited;

  // GDI+ 초기화
  Graphics := TGPGraphics.Create(Canvas.Handle);
  try
    Graphics.SetSmoothingMode(SmoothingModeAntiAlias);
    Graphics.SetPixelOffsetMode(PixelOffsetModeHighQuality);

    // 캔버스 바탕색 채우기
    Brush := TGPSolidBrush.Create(MakeColor(255, GetRValue(ColorToRGB(FCanvasColor)),
                                           GetGValue(ColorToRGB(FCanvasColor)),
                                           GetBValue(ColorToRGB(FCanvasColor))));
    try
      Graphics.FillRectangle(Brush, 0, 0, Width, Height);
    finally
      Brush.Free;
    end;

    // 계산 기준점
    CenterX := Width div 2;
//    Radius := Round(Min(Width * 0.95 / 2, Height * 0.95)); // 여백 최소화
    Radius := Min(Width div 2, Round(Height * 0.9)) - 10; // 반지름을 높이에 맞춤
    InnerRadius := Radius - FGaugeThickness;
    CenterY := Height - 10 ; // 하단에 반원 밀착


    // 배경 반원
    Pen := TGPPen.Create(MakeColor(255, GetRValue(ColorToRGB(FBackgroundColor)),
                                  GetGValue(ColorToRGB(FBackgroundColor)),
                                  GetBValue(ColorToRGB(FBackgroundColor))), 1);
    Brush := TGPSolidBrush.Create(MakeColor(255, GetRValue(ColorToRGB(FBackgroundColor)),
                                           GetGValue(ColorToRGB(FBackgroundColor)),
                                           GetBValue(ColorToRGB(FBackgroundColor))));
    try
      GaugeRect.X := CenterX - Radius;
      GaugeRect.Y := CenterY - Radius;
      GaugeRect.Width := 2 * Radius;
      GaugeRect.Height := 2 * Radius;
      InnerRect.X := CenterX - InnerRadius;
      InnerRect.Y := CenterY - InnerRadius;
      InnerRect.Width := 2 * InnerRadius;
      InnerRect.Height := 2 * InnerRadius;

      Graphics.FillPie(Brush, GaugeRect, 180, 180);
      Brush.SetColor(MakeColor(255, 255, 255, 255));
      Graphics.FillEllipse(Brush, InnerRect);
    finally
      Pen.Free;
      Brush.Free;
    end;

    // 진행률 계산 (백분율로 환산)
    if FMaxValue - FMinValue > 0 then
      Percent := (FValue - FMinValue) / (FMaxValue - FMinValue)
    else
      Percent := 0;

    // 진행률 반원
    if Percent > 0 then
    begin
      Pen := TGPPen.Create(MakeColor(255, GetRValue(ColorToRGB(FProgressColor)),
                                    GetGValue(ColorToRGB(FProgressColor)),
                                    GetBValue(ColorToRGB(FProgressColor))), 1);
      Brush := TGPSolidBrush.Create(MakeColor(255, GetRValue(ColorToRGB(FProgressColor)),
                                             GetGValue(ColorToRGB(FProgressColor)),
                                             GetBValue(ColorToRGB(FProgressColor))));
      try
        StartAngle := 180;
        SweepAngle := Percent * 180;
        Graphics.FillPie(Brush, GaugeRect, StartAngle, SweepAngle);
        Brush.SetColor(MakeColor(255, 255, 255, 255));
        Graphics.FillEllipse(Brush, InnerRect);
      finally
        Pen.Free;
        Brush.Free;
      end;
    end;

    // 바늘 그리기
    Pen := TGPPen.Create(MakeColor(255, GetRValue(ColorToRGB(FNeedleColor)),
                                  GetGValue(ColorToRGB(FNeedleColor)),
                                  GetBValue(ColorToRGB(FNeedleColor))), 1);
    Brush := TGPSolidBrush.Create(MakeColor(255, GetRValue(ColorToRGB(FNeedleColor)),
                                           GetGValue(ColorToRGB(FNeedleColor)),
                                           GetBValue(ColorToRGB(FNeedleColor))));
    try
      NeedleAngle := DegToRad(180 - (Percent * 180));
      NeedleLength := Radius + 10;
      if CenterY - Round(Sin(DegToRad(180)) * NeedleLength) < 0 then
        NeedleLength := CenterY;
      X2 := CenterX + Round(Cos(NeedleAngle) * NeedleLength);
      Y2 := CenterY - Round(Sin(NeedleAngle) * NeedleLength);

      NeedlePoints[0] := Point(CenterX + Round(Cos(NeedleAngle + DegToRad(90)) * 5),
                              CenterY - Round(Sin(NeedleAngle + DegToRad(90)) * 5));
      NeedlePoints[1] := Point(CenterX + Round(Cos(NeedleAngle - DegToRad(90)) * 5),
                              CenterY - Round(Sin(NeedleAngle - DegToRad(90)) * 5));
      NeedlePoints[2] := Point(X2, Y2);
      NeedlePoints[3] := NeedlePoints[2];

      Graphics.FillPolygon(Brush, PGPPoint(@NeedlePoints), 4);
    finally
      Pen.Free;
      Brush.Free;
    end;

    // 중심 원 (흰색 바탕, 검정 테두리)
    Pen := TGPPen.Create(MakeColor(255, 0, 0, 0), 1);
    Brush := TGPSolidBrush.Create(MakeColor(255, 255, 255, 255));
    try
      CenterCircle.X := CenterX - 8;
      CenterCircle.Y := CenterY - 8;
      CenterCircle.Width := 16;
      CenterCircle.Height := 16;
      Graphics.FillEllipse(Brush, CenterCircle);
      Graphics.DrawEllipse(Pen, CenterCircle);
    finally
      Pen.Free;
      Brush.Free;
    end;
  finally
    Graphics.Free;
  end;
end;

end.
