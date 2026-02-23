object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 570
  ClientWidth = 1125
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object LbTime: TLabel
    Left = 51
    Top = 12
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
  object LblUscroll: TLabel
    Left = 840
    Top = 40
    Width = 44
    Height = 13
    Caption = 'LblUscroll'
  end
  object LblUscroll1: TLabel
    Left = 728
    Top = 40
    Width = 44
    Height = 13
    Caption = 'LblUscroll'
  end
  object Dbg1: TDBGridEh
    Left = 0
    Top = 59
    Width = 1125
    Height = 511
    DynProps = <>
    TabOrder = 0
    object RowDetailData: TRowDetailPanelControlEh
    end
  end
  object Navi1: TDBNavigator
    Left = 937
    Top = 28
    Width = 180
    Height = 25
    VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbRefresh]
    TabOrder = 1
    OnClick = Navi1Click
  end
  object RadioButton1: TRadioButton
    Left = 456
    Top = 8
    Width = 113
    Height = 17
    Caption = 'RadioButton1'
    TabOrder = 2
  end
  object RadioButton2: TRadioButton
    Left = 456
    Top = 31
    Width = 113
    Height = 17
    Caption = 'RadioButton2'
    TabOrder = 3
  end
  object MySQLUniProvider1: TMySQLUniProvider
    Left = 32
    Top = 40
  end
  object TimerWatch: TTimer
    OnTimer = TimerWatchTimer
    Left = 256
    Top = 16
  end
end
