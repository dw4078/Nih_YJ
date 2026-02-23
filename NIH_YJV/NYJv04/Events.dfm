object EventF: TEventF
  Left = 0
  Top = 0
  Caption = #51060#48292#53944
  ClientHeight = 617
  ClientWidth = 1084
  Color = clBtnFace
  Font.Charset = ANSI_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = #44404#47548
  Font.Style = []
  OldCreateOrder = False
  OnActivate = FormActivate
  OnClose = FormClose
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object SpeedButton1: TSpeedButton
    Left = 506
    Top = 44
    Width = 23
    Height = 22
    Glyph.Data = {
      8A010000424D8A01000000000000760000002800000017000000170000000100
      0400000000001401000000000000000000001000000000000000000000000000
      80000080000000808000800000008000800080800000C0C0C000808080000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00777777777777
      7777777777707777777777777777777777707777777777777777700077707777
      777777777777C4C40770777777777777777C4CC4077077777777777777C4CC44
      07707777777777777C4CC4407770777777777777C4CC44077770777777777778
      7FC440777770777777000087F784077777707777006666007880777777707778
      7EFEFE660807777777707787EFEFEFE6607777777770778EFEFEFEFE60777777
      777078EFEFEFEFEFE6077777777078FEFEFEFEFEF6077777777078EFFFEFEFEF
      E60777777770778EFFFEFEFEF07777777770778FEFFFEFEF6077777777707778
      FEFEFEF6077777777770777788EFEF0077777777777077777788807777777777
      7770777777777777777777777770}
    OnClick = SpeedButton1Click
  end
  object Label1: TLabel
    Left = 20
    Top = 8
    Width = 74
    Height = 18
    Caption = #51060#48292#53944' '#51333#47448
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Label2: TLabel
    Left = 331
    Top = 8
    Width = 74
    Height = 18
    Caption = #51060#48292#53944' '#45236#50857
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Dbg1: TDBGridEh
    Left = 8
    Top = 80
    Width = 1068
    Height = 529
    DynProps = <>
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit]
    TabOrder = 0
    OnGetCellParams = Dbg1GetCellParams
    Columns = <
      item
        Alignment = taCenter
        CellButtons = <>
        DynProps = <>
        EditButtons = <>
        FieldName = 'logid'
        Footers = <>
        Width = 52
      end
      item
        Alignment = taCenter
        CellButtons = <>
        DisplayFormat = 'yy-mm-dd HH:nn:ss'
        DynProps = <>
        EditButtons = <>
        FieldName = 'evtime'
        Footers = <>
        Width = 138
      end
      item
        CellButtons = <>
        DynProps = <>
        EditButtons = <>
        FieldName = 'evcls'
        Footers = <>
        Width = 78
      end
      item
        CellButtons = <>
        DynProps = <>
        EditButtons = <>
        FieldName = 'evsrc'
        Footers = <>
        Width = 110
      end
      item
        CellButtons = <>
        DynProps = <>
        EditButtons = <>
        FieldName = 'evrem'
        Footers = <>
      end>
    object RowDetailData: TRowDetailPanelControlEh
    end
  end
  object DbN1: TDBNavigator
    Left = 688
    Top = 41
    Width = 220
    Height = 28
    VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbRefresh]
    TabOrder = 1
  end
  object BtnCls: TBitBtn
    Left = 971
    Top = 37
    Width = 105
    Height = 37
    Caption = #45803'  '#44592
    Font.Charset = HANGEUL_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = #44404#47548
    Font.Style = [fsBold]
    Glyph.Data = {
      DE010000424DDE01000000000000760000002800000024000000120000000100
      0400000000006801000000000000000000001000000000000000000000000000
      80000080000000808000800000008000800080800000C0C0C000808080000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF006FF00FF00FF0
      07700766666666666F6666660000F00FF00FF000800880666666666688F66666
      00000FF00FF00F0700800866666666668F8F66660000F00FF00FF007800880FF
      FFFFFFF68F68FFFF000000000000070788000088888888868F66888800006666
      660770078880666666668F668F6668F600006666660000078880666666668F66
      8F6668F600006666660888078880666666668F668F6668F60000666666088807
      888066666FFFFFF68F6668F6000066000000080708806666888888868F6668F6
      0000660999990807888066668F666F868F6668F6000060999990880788806668
      F6F6F8668F6668F6000060909908880788806668F8FF8F668F6668F600006000
      900888078880666888F88F668F6668F600006660060888807880666668868F66
      68F668F600006666660888880780666666668F66668F68F60000666666088888
      8070666666668FFFFFF8F8F60000666666000000000066666666888888888866
      0000}
    NumGlyphs = 2
    ParentFont = False
    TabOrder = 2
    OnClick = BtnClsClick
  end
  object ChkError: TCheckBox
    Left = 20
    Top = 30
    Width = 119
    Height = 17
    Caption = '  '#50724' '#47448' (Error)'
    Checked = True
    State = cbChecked
    TabOrder = 3
    OnClick = ChkErrorClick
  end
  object ChkWarn: TCheckBox
    Left = 161
    Top = 30
    Width = 119
    Height = 17
    Caption = '  '#44221' '#44256' (Warn)'
    Checked = True
    State = cbChecked
    TabOrder = 4
    OnClick = ChkErrorClick
  end
  object ChkInfo: TCheckBox
    Left = 20
    Top = 53
    Width = 119
    Height = 17
    Caption = '  '#50508'  '#47548' (Info)'
    Checked = True
    State = cbChecked
    TabOrder = 5
    OnClick = ChkErrorClick
  end
  object ChkData: TCheckBox
    Left = 286
    Top = 53
    Width = 119
    Height = 17
    Caption = '  '#45936#51060#53552' (Data)'
    TabOrder = 6
    Visible = False
    OnClick = ChkErrorClick
  end
  object ChkReport: TCheckBox
    Left = 161
    Top = 52
    Width = 119
    Height = 17
    Caption = '  '#48372' '#44256' (Report)'
    TabOrder = 7
    OnClick = ChkErrorClick
  end
  object EdSrc: TEdit
    Left = 331
    Top = 45
    Width = 169
    Height = 21
    TabOrder = 8
  end
  object Timer1: TTimer
    Interval = 30000
    OnTimer = Timer1Timer
    Left = 568
    Top = 8
  end
end
