object MainF: TMainF
  Left = 0
  Top = 0
  Caption = 'MainF'
  ClientHeight = 1016
  ClientWidth = 1904
  Color = clBtnFace
  Font.Charset = ANSI_CHARSET
  Font.Color = clWindowText
  Font.Height = -15
  Font.Name = #44404#47548
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 15
  object BtnStart: TButton
    Left = 120
    Top = 96
    Width = 75
    Height = 25
    Caption = 'BtnStart'
    TabOrder = 0
    OnClick = BtnStartClick
  end
  object BtnPause: TButton
    Left = 201
    Top = 96
    Width = 75
    Height = 25
    Caption = 'BtnPause'
    TabOrder = 1
    OnClick = BtnPauseClick
  end
  object BtnResume: TButton
    Left = 297
    Top = 96
    Width = 75
    Height = 25
    Caption = 'BtnResume'
    TabOrder = 2
    OnClick = BtnResumeClick
  end
  object BtnStop: TButton
    Left = 378
    Top = 96
    Width = 75
    Height = 25
    Caption = 'BtnStop'
    TabOrder = 3
    OnClick = BtnStopClick
  end
  object PanelNetErr: TPanel
    Left = 104
    Top = 152
    Width = 185
    Height = 41
    Caption = 'PanelNetErr'
    TabOrder = 4
  end
  object PanelDataErr: TPanel
    Left = 104
    Top = 208
    Width = 185
    Height = 41
    Caption = 'PanelDataErr'
    TabOrder = 5
  end
  object MemoLog: TMemo
    Left = 104
    Top = 255
    Width = 937
    Height = 433
    TabOrder = 6
  end
  object Timer1: TTimer
    OnTimer = Timer1Timer
    Left = 472
    Top = 96
  end
end
