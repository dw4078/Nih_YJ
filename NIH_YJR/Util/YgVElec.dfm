object EDataF: TEDataF
  Left = 0
  Top = 0
  Caption = 'EDataF'
  ClientHeight = 891
  ClientWidth = 1634
  Color = clCream
  Font.Charset = ANSI_CHARSET
  Font.Color = clWindowText
  Font.Height = -15
  Font.Name = #44404#47548
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 15
  object LbTimeT: TLabel
    Left = 56
    Top = 32
    Width = 146
    Height = 35
    Caption = '00:00:00'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -32
    Font.Name = #45208#45588#49828#53272#50612' ExtraBold'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Shape1: TShape
    Left = 223
    Top = 42
    Width = 28
    Height = 15
    Brush.Color = clCream
    Shape = stCircle
  end
  object Shape2: TShape
    Left = 256
    Top = 42
    Width = 28
    Height = 15
    Brush.Color = clCream
    Shape = stCircle
  end
  object LbDataAbs: TLabel
    Left = 326
    Top = 42
    Width = 84
    Height = 18
    Caption = 'LbDataAbs'
    Font.Charset = ANSI_CHARSET
    Font.Color = clRed
    Font.Height = -16
    Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object MCardPn: TCardPanel
    Left = 24
    Top = 120
    Width = 1602
    Height = 763
    ActiveCard = SCard11
    BevelOuter = bvNone
    Caption = 'MCardPn'
    Color = clCream
    ParentBackground = False
    TabOrder = 0
    object SCard11: TCard
      Left = 0
      Top = 0
      Width = 1602
      Height = 763
      Caption = 'SCard11'
      CardIndex = 0
      TabOrder = 0
      object Chart1: TChart
        Left = 60
        Top = 5
        Width = 250
        Height = 225
        BackWall.Brush.Gradient.Direction = gdBottomTop
        BackWall.Brush.Gradient.EndColor = clWhite
        BackWall.Brush.Gradient.StartColor = 15395562
        BackWall.Brush.Gradient.Visible = True
        BackWall.Transparent = False
        Foot.Font.Color = clBlue
        Foot.Font.Name = 'Verdana'
        Gradient.Direction = gdBottomTop
        Gradient.EndColor = clWhite
        Gradient.MidColor = 15395562
        Gradient.StartColor = 15395562
        LeftWall.Color = 14745599
        Legend.Font.Name = 'Verdana'
        Legend.Shadow.Transparency = 0
        Legend.Visible = False
        RightWall.Color = 14745599
        Title.Font.Name = 'Verdana'
        Title.Text.Strings = (
          'TChart')
        Title.Visible = False
        BottomAxis.Automatic = False
        BottomAxis.AutomaticMaximum = False
        BottomAxis.AutomaticMinimum = False
        BottomAxis.Axis.Color = 4210752
        BottomAxis.Grid.Color = 11119017
        BottomAxis.LabelsFormat.Font.Color = clSilver
        BottomAxis.LabelsFormat.Font.Style = [fsBold]
        BottomAxis.Maximum = 350.000000000000000000
        BottomAxis.MinorTickLength = 1
        BottomAxis.MinorTicks.Color = 6579300
        BottomAxis.TickLength = 10
        BottomAxis.Ticks.Color = 6579300
        BottomAxis.TicksInner.Color = 11119017
        BottomAxis.Title.Font.Color = 6579300
        BottomAxis.Title.Font.Name = 'Verdana'
        BottomAxis.Title.Visible = False
        DepthAxis.Axis.Color = 4210752
        DepthAxis.Grid.Color = 11119017
        DepthAxis.LabelsFormat.Font.Name = 'Verdana'
        DepthAxis.TicksInner.Color = 11119017
        DepthAxis.Title.Font.Name = 'Verdana'
        DepthTopAxis.Axis.Color = 4210752
        DepthTopAxis.Grid.Color = 11119017
        DepthTopAxis.LabelsFormat.Font.Name = 'Verdana'
        DepthTopAxis.TicksInner.Color = 11119017
        DepthTopAxis.Title.Font.Name = 'Verdana'
        LeftAxis.Axis.Color = 4210752
        LeftAxis.Grid.Color = 11119017
        LeftAxis.LabelsFormat.Font.Name = 'Verdana'
        LeftAxis.TicksInner.Color = 11119017
        LeftAxis.Title.Font.Name = 'Verdana'
        RightAxis.Axis.Color = 4210752
        RightAxis.Grid.Color = 11119017
        RightAxis.LabelsFormat.Font.Name = 'Verdana'
        RightAxis.TicksInner.Color = 11119017
        RightAxis.Title.Font.Name = 'Verdana'
        TopAxis.Axis.Color = 4210752
        TopAxis.Grid.Color = 11119017
        TopAxis.LabelsFormat.Font.Name = 'Verdana'
        TopAxis.TicksInner.Color = 11119017
        TopAxis.Title.Font.Name = 'Verdana'
        View3D = False
        BevelOuter = bvNone
        Color = clCream
        TabOrder = 0
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object CircularGauge1: TCircularGauge
          ShowInLegend = True
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
          Center.Brush.Gradient.Angle = 314
          Center.Brush.Gradient.EndColor = clDefault
          Center.Brush.Gradient.Visible = True
          Center.Gradient.Angle = 314
          Center.Gradient.EndColor = clDefault
          Center.Gradient.Visible = True
          Center.HorizSize = 16
          Center.InflateMargins = True
          Center.Pen.Visible = False
          Center.Shadow.HorizSize = 2
          Center.Shadow.VertSize = 2
          Center.Shadow.Visible = True
          Center.Style = psCircle
          Center.VertSize = 16
          Center.GaugeStyle = gpCenter
          DisplayTotalAngle = 360
          DisplayRotationAngle = 0
          EndPoint.InflateMargins = True
          EndPoint.Style = psCircle
          Face.ShapeStyle = fosEllipse
          Frame.InnerBrush.BackColor = clRed
          Frame.InnerBrush.Gradient.EndColor = clGray
          Frame.InnerBrush.Gradient.MidColor = clWhite
          Frame.InnerBrush.Gradient.StartColor = 4210752
          Frame.InnerBrush.Gradient.Visible = True
          Frame.MiddleBrush.BackColor = clYellow
          Frame.MiddleBrush.Gradient.EndColor = 8553090
          Frame.MiddleBrush.Gradient.MidColor = clWhite
          Frame.MiddleBrush.Gradient.StartColor = clGray
          Frame.MiddleBrush.Gradient.Visible = True
          Frame.OuterBrush.BackColor = clGreen
          Frame.OuterBrush.Gradient.EndColor = 4210752
          Frame.OuterBrush.Gradient.MidColor = clWhite
          Frame.OuterBrush.Gradient.StartColor = clSilver
          Frame.OuterBrush.Gradient.Visible = True
          Frame.Visible = False
          Frame.Width = 6
          HandOffset = 80
          Hands = <
            item
              Format.Brush.Color = clBlue
              Format.Brush.Gradient.EndColor = clBlue
              Format.Brush.Gradient.Visible = False
              Format.Gradient.EndColor = clBlue
              Format.Gradient.Visible = False
              Format.InflateMargins = True
              Format.Shadow.HorizSize = 3
              Format.Shadow.VertSize = 2
              Format.Style = psRectangle
              Format.Transparency = 70
              Format.VertSize = 19
              Format.Distance = 25
              Format.Value = 236.000000000000000000
            end>
          Maximum = 350.000000000000000000
          MinorTicks.Brush.Color = clNone
          MinorTicks.HorizSize = 1
          MinorTicks.InflateMargins = True
          MinorTicks.Pen.Color = 6579300
          MinorTicks.Style = psRectangle
          MinorTicks.VertSize = 1
          MinorTicks.GaugeStyle = gpMinorTick
          Ranges = <
            item
              Format.Brush.Color = 2017310
              Format.Brush.Gradient.Angle = -35
              Format.Brush.Gradient.Direction = gdBottomTop
              Format.Brush.Gradient.EndColor = 2017310
              Format.Brush.Gradient.StartColor = 6579300
              Format.Brush.Gradient.Visible = True
              Format.Gradient.Angle = -35
              Format.Gradient.Direction = gdBottomTop
              Format.Gradient.EndColor = 2017310
              Format.Gradient.StartColor = 6579300
              Format.Gradient.Visible = True
              Format.InflateMargins = True
              Format.Pen.Visible = False
              Format.Style = psRectangle
              Format.VertSize = 5
              Format.GaugeStyle = gpColorLine
              Format.EndValue = 200.000000000000000000
            end
            item
              Format.Brush.Color = clRed
              Format.Brush.Gradient.Angle = 108
              Format.Brush.Gradient.Direction = gdBottomTop
              Format.Brush.Gradient.EndColor = 6579300
              Format.Brush.Gradient.StartColor = clRed
              Format.Brush.Gradient.Visible = True
              Format.Gradient.Angle = 108
              Format.Gradient.Direction = gdBottomTop
              Format.Gradient.EndColor = 6579300
              Format.Gradient.StartColor = clRed
              Format.Gradient.Visible = True
              Format.InflateMargins = True
              Format.Pen.Visible = False
              Format.Style = psRectangle
              Format.VertSize = 5
              Format.GaugeStyle = gpColorLine
              Format.EndValue = 350.000000000000000000
              Format.StartValue = 200.000000000000000000
            end>
          RotateLabels = False
          Ticks.Brush.Style = bsClear
          Ticks.InflateMargins = True
          Ticks.Pen.Color = 6579300
          Ticks.Shadow.HorizSize = 1
          Ticks.Shadow.VertSize = 1
          Ticks.Style = psRectangle
          Ticks.VertSize = 10
          Ticks.GaugeStyle = gpTick
          TotalAngle = 250.000000000000000000
          Value = 236.000000000000000000
        end
      end
      object Panel1: TPanel
        Left = 60
        Top = 197
        Width = 250
        Height = 83
        BevelOuter = bvNone
        TabOrder = 1
        object Label3: TLabel
          Left = 84
          Top = 16
          Width = 68
          Height = 21
          Alignment = taCenter
          Caption = #54633#49328#51204#47448
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView1: TLabel
          Left = 59
          Top = 43
          Width = 112
          Height = 30
          Alignment = taRightJustify
          Caption = 'LbView1'
          Font.Charset = ANSI_CHARSET
          Font.Color = clBlue
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Label5: TLabel
          Left = 188
          Top = 47
          Width = 14
          Height = 23
          Caption = 'A'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Panel3: TPanel
        Left = 364
        Top = 77
        Width = 434
        Height = 45
        BevelOuter = bvLowered
        Color = 16577259
        ParentBackground = False
        TabOrder = 3
        object Label9: TLabel
          Left = 10
          Top = 12
          Width = 68
          Height = 21
          Alignment = taCenter
          Caption = #54217#44512#51204#50517
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView3: TLabel
          Left = 283
          Top = 7
          Width = 84
          Height = 30
          Alignment = taRightJustify
          Caption = 'Label4'
          Font.Charset = ANSI_CHARSET
          Font.Color = clNavy
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Label11: TLabel
          Left = 385
          Top = 11
          Width = 15
          Height = 23
          Caption = 'V'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Panel4: TPanel
        Left = 815
        Top = 77
        Width = 434
        Height = 45
        BevelOuter = bvLowered
        Color = 16577259
        ParentBackground = False
        TabOrder = 4
        object Label12: TLabel
          Left = 10
          Top = 12
          Width = 68
          Height = 21
          Caption = #54633#49328#50669#47456
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView4: TLabel
          Left = 275
          Top = 7
          Width = 84
          Height = 30
          Alignment = taRightJustify
          Caption = 'Label4'
          Font.Charset = ANSI_CHARSET
          Font.Color = clNavy
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Panel5: TPanel
        Left = 815
        Top = 145
        Width = 434
        Height = 45
        Color = 16577259
        ParentBackground = False
        TabOrder = 5
        object Label15: TLabel
          Left = 10
          Top = 16
          Width = 85
          Height = 21
          Caption = #50976#54952#51204#47141#47049
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView8: TLabel
          Left = 275
          Top = 11
          Width = 84
          Height = 30
          Alignment = taRightJustify
          Caption = 'Label4'
          Font.Charset = ANSI_CHARSET
          Font.Color = clNavy
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Label17: TLabel
          Left = 370
          Top = 15
          Width = 46
          Height = 23
          Caption = 'kWh'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Panel6: TPanel
        Left = 364
        Top = 145
        Width = 434
        Height = 45
        Color = 16577259
        ParentBackground = False
        TabOrder = 6
        object Label18: TLabel
          Left = 10
          Top = 16
          Width = 68
          Height = 21
          Alignment = taCenter
          Caption = #50976#54952#51204#47141
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView5: TLabel
          Left = 283
          Top = 11
          Width = 84
          Height = 30
          Alignment = taRightJustify
          Caption = 'Label4'
          Font.Charset = ANSI_CHARSET
          Font.Color = clNavy
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Label20: TLabel
          Left = 385
          Top = 15
          Width = 21
          Height = 23
          Caption = 'W'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Panel7: TPanel
        Left = 815
        Top = 190
        Width = 434
        Height = 45
        Color = 16577259
        ParentBackground = False
        TabOrder = 7
        object Label21: TLabel
          Left = 10
          Top = 16
          Width = 85
          Height = 21
          Caption = #47924#54952#51204#47141#47049
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView9: TLabel
          Left = 275
          Top = 11
          Width = 84
          Height = 30
          Alignment = taRightJustify
          Caption = 'Label4'
          Font.Charset = ANSI_CHARSET
          Font.Color = clNavy
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Label23: TLabel
          Left = 370
          Top = 15
          Width = 57
          Height = 23
          Caption = 'kvarh'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Panel8: TPanel
        Left = 364
        Top = 190
        Width = 434
        Height = 45
        Color = 16577259
        ParentBackground = False
        TabOrder = 8
        object Label24: TLabel
          Left = 10
          Top = 16
          Width = 68
          Height = 21
          Alignment = taCenter
          Caption = #47924#54952#51204#47141
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView6: TLabel
          Left = 283
          Top = 11
          Width = 84
          Height = 30
          Alignment = taRightJustify
          Caption = 'Label4'
          Font.Charset = ANSI_CHARSET
          Font.Color = clNavy
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Label26: TLabel
          Left = 385
          Top = 15
          Width = 32
          Height = 23
          Caption = 'var'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Panel9: TPanel
        Left = 815
        Top = 235
        Width = 434
        Height = 45
        Color = 16577259
        ParentBackground = False
        TabOrder = 9
        object Label27: TLabel
          Left = 10
          Top = 16
          Width = 85
          Height = 21
          Caption = #54588#49345#51204#47141#47049
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView10: TLabel
          Left = 275
          Top = 11
          Width = 84
          Height = 30
          Alignment = taRightJustify
          Caption = 'Label4'
          Font.Charset = ANSI_CHARSET
          Font.Color = clNavy
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Label29: TLabel
          Left = 370
          Top = 15
          Width = 53
          Height = 23
          Caption = 'kVAh'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Panel10: TPanel
        Left = 364
        Top = 235
        Width = 434
        Height = 45
        Color = 16577259
        ParentBackground = False
        TabOrder = 10
        object Label30: TLabel
          Left = 10
          Top = 16
          Width = 68
          Height = 21
          Alignment = taCenter
          Caption = #54588#49345#51204#47141
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView7: TLabel
          Left = 283
          Top = 11
          Width = 84
          Height = 30
          Alignment = taRightJustify
          Caption = 'Label4'
          Font.Charset = ANSI_CHARSET
          Font.Color = clNavy
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Label32: TLabel
          Left = 385
          Top = 15
          Width = 28
          Height = 23
          Caption = 'VA'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Panel11: TPanel
        Left = 364
        Top = 18
        Width = 434
        Height = 45
        BevelOuter = bvNone
        Color = clCream
        ParentBackground = False
        TabOrder = 11
        object Label33: TLabel
          Left = 5
          Top = 16
          Width = 68
          Height = 21
          Alignment = taCenter
          Caption = #52769#51221#49884#44033
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView0: TLabel
          Left = 136
          Top = 15
          Width = 198
          Height = 23
          Caption = '25-09-15  00:00:00'
          Font.Charset = ANSI_CHARSET
          Font.Color = clBlack
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object Chart2: TChart
        Left = 1311
        Top = 9
        Width = 250
        Height = 225
        BackWall.Brush.Gradient.Direction = gdBottomTop
        BackWall.Brush.Gradient.EndColor = clWhite
        BackWall.Brush.Gradient.StartColor = 15395562
        BackWall.Brush.Gradient.Visible = True
        BackWall.Transparent = False
        Foot.Font.Color = clBlue
        Foot.Font.Name = 'Verdana'
        Gradient.Direction = gdBottomTop
        Gradient.EndColor = clWhite
        Gradient.MidColor = 15395562
        Gradient.StartColor = 15395562
        LeftWall.Color = 14745599
        Legend.Font.Name = 'Verdana'
        Legend.Shadow.Transparency = 0
        Legend.Visible = False
        RightWall.Color = 14745599
        Title.Font.Name = 'Verdana'
        Title.Text.Strings = (
          'TChart')
        Title.Visible = False
        BottomAxis.Automatic = False
        BottomAxis.AutomaticMaximum = False
        BottomAxis.AutomaticMinimum = False
        BottomAxis.Axis.Color = 4210752
        BottomAxis.Grid.Color = 11119017
        BottomAxis.LabelsFormat.Font.Color = clSilver
        BottomAxis.LabelsFormat.Font.Name = 'Verdana'
        BottomAxis.LabelsFormat.Font.Style = [fsBold]
        BottomAxis.Maximum = 100.000000000000000000
        BottomAxis.MinorTickLength = 1
        BottomAxis.MinorTicks.Color = 6579300
        BottomAxis.TickLength = 10
        BottomAxis.Ticks.Color = 6579300
        BottomAxis.TicksInner.Color = 11119017
        BottomAxis.Title.Font.Color = 6579300
        BottomAxis.Title.Font.Name = 'Verdana'
        BottomAxis.Title.Visible = False
        DepthAxis.Axis.Color = 4210752
        DepthAxis.Grid.Color = 11119017
        DepthAxis.LabelsFormat.Font.Name = 'Verdana'
        DepthAxis.TicksInner.Color = 11119017
        DepthAxis.Title.Font.Name = 'Verdana'
        DepthTopAxis.Axis.Color = 4210752
        DepthTopAxis.Grid.Color = 11119017
        DepthTopAxis.LabelsFormat.Font.Name = 'Verdana'
        DepthTopAxis.TicksInner.Color = 11119017
        DepthTopAxis.Title.Font.Name = 'Verdana'
        LeftAxis.Axis.Color = 4210752
        LeftAxis.Grid.Color = 11119017
        LeftAxis.LabelsFormat.Font.Name = 'Verdana'
        LeftAxis.TicksInner.Color = 11119017
        LeftAxis.Title.Font.Name = 'Verdana'
        RightAxis.Axis.Color = 4210752
        RightAxis.Grid.Color = 11119017
        RightAxis.LabelsFormat.Font.Name = 'Verdana'
        RightAxis.TicksInner.Color = 11119017
        RightAxis.Title.Font.Name = 'Verdana'
        TopAxis.Axis.Color = 4210752
        TopAxis.Grid.Color = 11119017
        TopAxis.LabelsFormat.Font.Name = 'Verdana'
        TopAxis.TicksInner.Color = 11119017
        TopAxis.Title.Font.Name = 'Verdana'
        View3D = False
        BevelOuter = bvNone
        Color = clCream
        TabOrder = 12
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object CircularGauge2: TCircularGauge
          ShowInLegend = True
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
          Center.Brush.Gradient.Angle = 375
          Center.Brush.Gradient.EndColor = clDefault
          Center.Brush.Gradient.Visible = True
          Center.Gradient.Angle = 375
          Center.Gradient.EndColor = clDefault
          Center.Gradient.Visible = True
          Center.HorizSize = 16
          Center.InflateMargins = True
          Center.Pen.Visible = False
          Center.Shadow.HorizSize = 2
          Center.Shadow.VertSize = 2
          Center.Shadow.Visible = True
          Center.Style = psCircle
          Center.VertSize = 16
          Center.GaugeStyle = gpCenter
          DisplayTotalAngle = 360
          DisplayRotationAngle = 0
          EndPoint.InflateMargins = True
          EndPoint.Style = psCircle
          Face.ShapeStyle = fosEllipse
          Frame.InnerBrush.BackColor = clRed
          Frame.InnerBrush.Gradient.EndColor = clGray
          Frame.InnerBrush.Gradient.MidColor = clWhite
          Frame.InnerBrush.Gradient.StartColor = 4210752
          Frame.InnerBrush.Gradient.Visible = True
          Frame.MiddleBrush.BackColor = clYellow
          Frame.MiddleBrush.Gradient.EndColor = 8553090
          Frame.MiddleBrush.Gradient.MidColor = clWhite
          Frame.MiddleBrush.Gradient.StartColor = clGray
          Frame.MiddleBrush.Gradient.Visible = True
          Frame.OuterBrush.BackColor = clGreen
          Frame.OuterBrush.Gradient.EndColor = 4210752
          Frame.OuterBrush.Gradient.MidColor = clWhite
          Frame.OuterBrush.Gradient.StartColor = clSilver
          Frame.OuterBrush.Gradient.Visible = True
          Frame.Visible = False
          Frame.Width = 6
          HandOffset = 80
          Hands = <
            item
              Format.Brush.Color = clBlue
              Format.Brush.Gradient.EndColor = clBlue
              Format.Brush.Gradient.Visible = False
              Format.Gradient.EndColor = clBlue
              Format.Gradient.Visible = False
              Format.InflateMargins = True
              Format.Shadow.HorizSize = 3
              Format.Shadow.VertSize = 2
              Format.Style = psRectangle
              Format.Transparency = 70
              Format.VertSize = 19
              Format.Distance = 25
              Format.Value = 92.000000000000000000
            end>
          Maximum = 100.000000000000000000
          MinorTicks.Brush.Color = clNone
          MinorTicks.HorizSize = 1
          MinorTicks.InflateMargins = True
          MinorTicks.Pen.Color = 6579300
          MinorTicks.Style = psRectangle
          MinorTicks.VertSize = 1
          MinorTicks.GaugeStyle = gpMinorTick
          Ranges = <
            item
              Format.Brush.Color = 2017310
              Format.Brush.Gradient.Angle = -35
              Format.Brush.Gradient.Direction = gdBottomTop
              Format.Brush.Gradient.EndColor = 2017310
              Format.Brush.Gradient.StartColor = 6579300
              Format.Brush.Gradient.Visible = True
              Format.Gradient.Angle = -35
              Format.Gradient.Direction = gdBottomTop
              Format.Gradient.EndColor = 2017310
              Format.Gradient.StartColor = 6579300
              Format.Gradient.Visible = True
              Format.InflateMargins = True
              Format.Pen.Visible = False
              Format.Style = psRectangle
              Format.VertSize = 5
              Format.GaugeStyle = gpColorLine
              Format.EndValue = 80.000000000000000000
            end
            item
              Format.Brush.Color = 6579300
              Format.Brush.Gradient.Angle = 165
              Format.Brush.Gradient.Direction = gdBottomTop
              Format.Brush.Gradient.EndColor = 6579300
              Format.Brush.Gradient.StartColor = clRed
              Format.Brush.Gradient.Visible = True
              Format.Gradient.Angle = 165
              Format.Gradient.Direction = gdBottomTop
              Format.Gradient.EndColor = 6579300
              Format.Gradient.StartColor = clRed
              Format.Gradient.Visible = True
              Format.InflateMargins = True
              Format.Pen.Visible = False
              Format.Style = psRectangle
              Format.VertSize = 5
              Format.GaugeStyle = gpColorLine
              Format.EndValue = 100.000000000000000000
              Format.StartValue = 80.000000000000000000
            end>
          Ticks.Brush.Style = bsClear
          Ticks.InflateMargins = True
          Ticks.Pen.Color = 6579300
          Ticks.Style = psRectangle
          Ticks.VertSize = 10
          Ticks.GaugeStyle = gpTick
          TotalAngle = 250.000000000000000000
          Value = 67.000000000000000000
        end
      end
      object Panel2: TPanel
        Left = 1311
        Top = 197
        Width = 250
        Height = 83
        BevelOuter = bvNone
        TabOrder = 2
        object Label6: TLabel
          Left = 91
          Top = 16
          Width = 68
          Height = 21
          Alignment = taCenter
          Caption = #50976#54952#51204#47141
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -19
          Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbView2: TLabel
          Left = 84
          Top = 43
          Width = 87
          Height = 30
          Alignment = taRightJustify
          Caption = 'Label4'
          Font.Charset = ANSI_CHARSET
          Font.Color = clBlue
          Font.Height = -27
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Label8: TLabel
          Left = 188
          Top = 47
          Width = 33
          Height = 23
          Caption = 'kW'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -21
          Font.Name = #45208#45588#49828#53272#50612'OTF ExtraBold'
          Font.Style = [fsBold]
          ParentFont = False
        end
      end
      object DBChart1: TDBChart
        Left = 32
        Top = 312
        Width = 1540
        Height = 433
        AllowPanning = pmHorizontal
        BackWall.Brush.Gradient.Direction = gdBottomTop
        BackWall.Brush.Gradient.EndColor = clWhite
        BackWall.Brush.Gradient.StartColor = 15395562
        BackWall.Brush.Gradient.Visible = True
        BackWall.Transparent = False
        Foot.Font.Color = clBlue
        Foot.Font.Name = 'Verdana'
        Gradient.Direction = gdBottomTop
        Gradient.EndColor = clWhite
        Gradient.MidColor = 15395562
        Gradient.StartColor = 15395562
        LeftWall.Color = 14745599
        MarginRight = 10
        RightWall.Color = 14745599
        Title.Font.Height = -21
        Title.Font.Name = #45208#45588#49828#53272#50612
        Title.Font.Style = [fsBold]
        Title.Text.Strings = (
          'TDBChart')
        OnClickSeries = DBChart1ClickSeries
        OnScroll = DBChart1Scroll
        OnZoom = DBChart1Zoom
        BottomAxis.Axis.Color = 4210752
        BottomAxis.Grid.Color = 11119017
        BottomAxis.LabelsFormat.Font.Name = 'Verdana'
        BottomAxis.TicksInner.Color = 11119017
        BottomAxis.Title.Font.Name = 'Verdana'
        DepthAxis.Axis.Color = 4210752
        DepthAxis.Grid.Color = 11119017
        DepthAxis.LabelsFormat.Font.Name = 'Verdana'
        DepthAxis.TicksInner.Color = 11119017
        DepthAxis.Title.Font.Name = 'Verdana'
        DepthTopAxis.Axis.Color = 4210752
        DepthTopAxis.Grid.Color = 11119017
        DepthTopAxis.LabelsFormat.Font.Name = 'Verdana'
        DepthTopAxis.TicksInner.Color = 11119017
        DepthTopAxis.Title.Font.Name = 'Verdana'
        LeftAxis.Axis.Color = 4210752
        LeftAxis.Grid.Color = 11119017
        LeftAxis.LabelsFormat.Font.Name = 'Verdana'
        LeftAxis.TicksInner.Color = 11119017
        LeftAxis.Title.Font.Name = 'Verdana'
        Legend.CheckBoxes = True
        Legend.Font.Name = 'Verdana'
        Legend.HorizMargin = 30
        Legend.LegendStyle = lsSeries
        Legend.Shadow.Transparency = 0
        Legend.Visible = False
        RightAxis.Axis.Color = 4210752
        RightAxis.Grid.Color = 11119017
        RightAxis.LabelsFormat.Font.Name = 'Verdana'
        RightAxis.TicksInner.Color = 11119017
        RightAxis.Title.Font.Name = 'Verdana'
        TopAxis.Axis.Color = 4210752
        TopAxis.Grid.Color = 11119017
        TopAxis.LabelsFormat.Font.Name = 'Verdana'
        TopAxis.TicksInner.Color = 11119017
        TopAxis.Title.Font.Name = 'Verdana'
        View3D = False
        Zoom.Direction = tzdHorizontal
        Zoom.MinimumPixels = 12
        Zoom.MouseWheel = pmwNormal
        BevelOuter = bvNone
        Color = clCream
        TabOrder = 13
        OnMouseMove = DBChart1MouseMove
        OnMouseWheel = DBChart1MouseWheel
        DefaultCanvas = 'TGDIPlusCanvas'
        PrintMargins = (
          15
          36
          15
          36)
        ColorPaletteIndex = 13
        object sBtn1: TSpeedButton
          Left = 1400
          Top = 43
          Width = 32
          Height = 32
          Glyph.Data = {
            360C0000424D360C000000000000360000002800000020000000200000000100
            180000000000000C0000130B0000130B00000000000000000000FFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFEFEFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFF9F9F9F6060604040403F3F3F3030301F1F1F2020200000000000
            0000000000000000000000000000000000000000000010101020202021212120
            2020404040505050606060909090EFEFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            DFDFDF2020200000000000000000000101010000000000000000000000000000
            0000000001010100000000000000000000000000000000000000000000000000
            0000000000000000000000000000202020DFDFDFFFFFFFFFFFFFFFFFFFEFEFEF
            2020200000000000000000000000002020202020204040404040404040404040
            405050506060606060606060606060605F5F5F40404040404041414130303020
            2020202020000000000000000000010101202020FFFFFFFFFFFFFFFFFF8F8F8F
            000000000000505050DFDFDFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFEFEFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFEFEFEF505050000000000000A0A0A0FFFFFFFFFFFF5F5F5F
            000000000000EFEFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFDFDFDF000000000000606060FFFFFFFEFEFE505050
            000000000000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAFAFAFEFEF
            EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFEFEFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFF000000000000404040FFFFFFFFFFFF404040
            000000202020FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDFDFDF2020200000002020
            20FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFEFEFEFFFFFFFFFFFFFFFFFF202020000000404040FFFFFFFEFEFE212121
            000000202020FFFFFFFFFFFFFFFFFFFEFEFEBFBFBF1010100000000000000000
            00DFDFDFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFF202020000000303030FFFFFFFFFFFF1F1F1F
            000000303030FFFFFFFFFFFFFFFFFF9F9F9F0000000000000000000000000000
            002020202020203030303F3F3F404040505050606060606060606060909090EF
            EFEFFFFFFFFFFFFFFFFFFFFFFFFF404040000000202020FFFFFFFFFFFF202020
            000000404040FFFFFFFFFFFFBFBFBF0000000000000000000000000000000000
            0001010100000000000000000000000000000000000000000000000000000010
            1010AFAFAFFFFFFFFFFFFFFFFFFF404040000000202020FFFFFFFFFFFF101010
            000000404040FFFFFFFFFFFF4040400000000000000101010000000000000000
            0000000000000000000000000000000000000000000000000000000000000000
            0000101010E0E0E0FEFEFEFFFFFF404040000000000000FFFFFFFFFFFF000000
            000000414141FFFFFFFFFFFF4040400000000000000000000000000000000000
            0000000000000000000000000000000000000000000001010100000000000000
            0000000000606060FFFFFFFFFFFF404040000000000000FFFFFFFFFFFF000000
            000000606060FFFFFFFFFFFFDFDFDF2020200000000000000000000000000000
            0000000000000000000000000000000000000000000000000000000000000000
            0000000000303030FFFFFFFFFFFF505050000000000000FFFFFFFFFFFF010101
            000000606060FFFFFFFFFFFFFFFFFFCFCFCF2020200000000000000101010000
            003030304040403F3F3F40404040404060606060606050505001010100000000
            00000101011F1F1FFFFFFFFFFFFF5F5F5F000000000000FFFFFFFFFFFF000000
            000000606060FFFFFFFFFFFFFFFFFFFFFFFFDFDFDF2020200000000000000000
            00DFDFDFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDFDFDF00000000000000
            0000010101202020FFFFFFFFFFFF5F5F5F000000000000FFFFFFFFFFFF000000
            000000606060FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFEFEF4040400000002020
            20FFFFFFFEFEFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDFDFDF00000000000000
            0000000000202020FFFFFFFFFFFF5F5F5F000000000000FFFFFFFFFFFF000000
            000000606060FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDFDFDFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDFDFDF00000000000000
            0000000000202020FFFFFFFFFFFF5F5F5F000000000000FFFFFFFFFFFF000000
            0000004F4F4FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFEFEDFDFDF00000000000000
            00000000001F1F1FFFFFFFFFFFFF5F5F5F000000000000FFFFFFFFFFFF000000
            000000404040FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDFDFDF00000000000000
            0000000000202020FFFFFFFFFFFF404040000000000000FFFFFFFFFFFF000000
            000000404040FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFF9E9E9E60606060606060606050505000000000000000
            0000000000202020FFFFFFFFFFFF404040000000101010FFFFFFFEFEFE202020
            000000414141FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFF40404000000000000000000000000000000000000000000001
            0101000000303030FEFEFEFFFFFF404040000000202020FFFFFFFFFFFF202020
            000000404040FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFF00000000000000000000000000000000000000000000000000
            00000000007F7F7FFFFFFFFEFEFE303030000000202020FFFFFFFFFFFF303030
            000000202020FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFF20202000000000000000000000000000000000000000000000
            0000202020EFEFEFFFFFFFFFFFFF202020000000202020FFFFFFFFFFFF3F3F3F
            000000202020FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFF90909000000000000000000000000000000000000000000040
            4040DFDFDFFFFFFFFFFFFFFFFFFF202020000000404040FFFFFFFFFFFF404040
            000000000000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFEFEFFFFFFFFFFFFFFFF
            FFFEFEFEFFFFFFFFFFFFEFEFEFBFBFBF9F9F9F9F9F9F9F9F9FAFAFAFCFCFCFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFF0000000000004F4F4FFFFFFFFFFFFF5F5F5F
            000000000000DFDFDFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFEFEFEF000000000000606060FFFFFFFFFFFF9F9F9F
            000000000000505050EFEFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFDFDFDF5050500000000000008F8F8FFFFFFFFEFEFEFFFFFF
            2020200000000000000000000000002020202020203030304040403F3F3F4040
            406060606060606060606060606060605050503F3F3F4040404040404040401F
            1F1F202020000000000000000000000000202020EFEFEFFFFFFFFFFFFFFEFEFE
            DFDFDF2020200000000000000000000000000000000000000000000000000000
            0000000000000000000000000000000000000000000000000000000000000000
            0000000000000000010101000000202020DFDFDFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFEFEFEF9090906060605050504040402020202020202020201010100000
            0000000000000000000000000000000000000000000001010120202020202030
            30304040403F3F3F606060A0A0A0FFFFFFFFFFFFFFFFFFFEFEFEFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFEFEFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF}
          Visible = False
          OnClick = sBtn1Click
        end
        object LbDt: TLabel
          Left = 1408
          Top = 108
          Width = 136
          Height = 15
          AutoSize = False
          Caption = 'LbDt'
          Font.Charset = ANSI_CHARSET
          Font.Color = clWindowText
          Font.Height = -15
          Font.Name = #44404#47548
          Font.Style = [fsBold]
          ParentFont = False
        end
        object LbS1: TLabel
          Left = 1425
          Top = 129
          Width = 35
          Height = 17
          Caption = 'LbS1'
          Font.Charset = ANSI_CHARSET
          Font.Color = clRed
          Font.Height = -15
          Font.Name = #45208#45588#49828#53272#50612#46972#50868#46300' Bold'
          Font.Style = [fsBold]
          ParentFont = False
        end
        object Series1: TFastLineSeries
          Selected.Hover.Visible = True
          LinePen.Color = 10708548
          LinePen.EndStyle = esRound
          TreatNulls = tnDontPaint
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
        object Series2: TFastLineSeries
          Selected.Hover.Visible = True
          LinePen.Color = 3513587
          LinePen.EndStyle = esRound
          TreatNulls = tnDontPaint
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
        object Series3: TFastLineSeries
          LinePen.Color = 1330417
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
        object Series4: TFastLineSeries
          LinePen.Color = 11048782
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
        object Series5: TFastLineSeries
          LinePen.Color = 7028779
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
        object Series6: TFastLineSeries
          LinePen.Color = 6519581
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
        object Series7: TFastLineSeries
          LinePen.Color = 919731
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
        object Series8: TFastLineSeries
          LinePen.Color = 6144242
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
        object Series9: TFastLineSeries
          LinePen.Color = 10401629
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
      end
    end
    object SCard12: TCard
      Left = 0
      Top = 0
      Width = 1602
      Height = 763
      Caption = 'SCard12'
      CardIndex = 1
      TabOrder = 1
      object LbTagName: TLabel
        Left = 223
        Top = 7
        Width = 157
        Height = 23
        Caption = 'MCC-6P'#44277#51312#46041#47141
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -21
        Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object Dbg2: TDBGridEh
        Left = 0
        Top = 38
        Width = 1602
        Height = 725
        Align = alBottom
        DynProps = <>
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit]
        TabOrder = 0
        object RowDetailData: TRowDetailPanelControlEh
        end
      end
      object Dbn2: TDBNavigator
        Left = 0
        Top = 5
        Width = 200
        Height = 28
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        TabOrder = 1
      end
    end
    object SCard13: TCard
      Left = 0
      Top = 0
      Width = 1602
      Height = 763
      Caption = 'SCard13'
      CardIndex = 2
      TabOrder = 2
      object Label1: TLabel
        Left = 224
        Top = 8
        Width = 145
        Height = 23
        Caption = '15'#48516' '#54588#53356#51204#47141#47049
        Font.Charset = ANSI_CHARSET
        Font.Color = clWindowText
        Font.Height = -21
        Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object Dbg3: TDBGridEh
        Left = 0
        Top = 38
        Width = 1602
        Height = 725
        Align = alBottom
        DataSource = DS_Peak
        DynProps = <>
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit]
        TabOrder = 0
        object RowDetailData: TRowDetailPanelControlEh
        end
      end
      object Dbn3: TDBNavigator
        Left = 0
        Top = 5
        Width = 200
        Height = 28
        DataSource = DS_Peak
        VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast]
        TabOrder = 1
      end
    end
  end
  object PnView: TPanel
    Left = 55
    Top = 73
    Width = 97
    Height = 33
    Caption = 'VIEW'
    Color = 16577259
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
    Font.Style = [fsBold]
    ParentBackground = False
    ParentFont = False
    TabOrder = 1
    OnClick = PnViewClick
  end
  object PnData: TPanel
    Left = 200
    Top = 72
    Width = 148
    Height = 33
    Caption = 'DATA (Tag)'
    Color = 14803425
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
    Font.Style = [fsBold]
    ParentBackground = False
    ParentFont = False
    TabOrder = 2
    OnClick = PnDataClick
  end
  object Pn15m: TPanel
    Left = 350
    Top = 72
    Width = 148
    Height = 33
    Caption = 'DATA (15m PEAK)'
    Color = 14803425
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = #45208#45588#49828#53272#50612'OTF Bold'
    Font.Style = [fsBold]
    ParentBackground = False
    ParentFont = False
    TabOrder = 3
    OnClick = Pn15mClick
  end
  object Qry1: TUniQuery
    Left = 520
    Top = 8
  end
  object TimerDisp: TTimer
    Enabled = False
    Interval = 60000
    OnTimer = TimerDispTimer
    Left = 846
    Top = 8
  end
  object Timer1: TTimer
    OnTimer = Timer1Timer
    Left = 796
    Top = 8
  end
  object QryC: TUniQuery
    Left = 560
    Top = 8
  end
  object QryP: TUniQuery
    Left = 600
    Top = 8
  end
  object MT_Peak: TMemTableEh
    Params = <>
    Left = 663
    Top = 8
  end
  object DS_Peak: TUniDataSource
    DataSet = Dm.QryGL
    Left = 704
    Top = 8
  end
  object TimerPeak: TTimer
    OnTimer = TimerPeakTimer
    Left = 896
    Top = 8
  end
end
