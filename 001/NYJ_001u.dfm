object Form1: TForm1
  Left = 0
  Top = 0
  Caption = #46041#51652#48380#53944' TAG '#45936#51060#53552' '#49688#51665' '#49884#49828#53596
  ClientHeight = 1016
  ClientWidth = 1904
  Color = clBtnFace
  Font.Charset = ANSI_CHARSET
  Font.Color = clWindowText
  Font.Height = -15
  Font.Name = #44404#47548
  Font.Style = []
  OldCreateOrder = False
  WindowState = wsMaximized
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 15
  object LblExl: TLabel
    Left = 1133
    Top = 180
    Width = 32
    Height = 16
    Caption = 'LblExl'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentFont = False
  end
  object LblTag: TLabel
    Left = 821
    Top = 81
    Width = 126
    Height = 33
    Caption = 'TagName'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -29
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Label3: TLabel
    Left = 1109
    Top = 30
    Width = 85
    Height = 22
    Caption = #51204#47141#49324#50857#47049
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -19
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Label5: TLabel
    Left = 1705
    Top = 30
    Width = 127
    Height = 22
    Caption = #45572#51201' '#53444#49548' '#48176#52636#47049
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -19
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object LblKwh: TLabel
    Left = 1139
    Top = 76
    Width = 55
    Height = 43
    Alignment = taRightJustify
    Caption = '0.0'
    Font.Charset = ANSI_CHARSET
    Font.Color = clNavy
    Font.Height = -37
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object LblCo2: TLabel
    Left = 1689
    Top = 76
    Width = 143
    Height = 43
    Alignment = taRightJustify
    Caption = '0.00000'
    Font.Charset = ANSI_CHARSET
    Font.Color = clNavy
    Font.Height = -37
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Label9: TLabel
    Left = 1425
    Top = 30
    Width = 106
    Height = 22
    Caption = #49324#50857' '#50640#45320#51648#47049
    Font.Charset = ANSI_CHARSET
    Font.Color = clBlack
    Font.Height = -19
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Label7: TLabel
    Left = 1540
    Top = 89
    Width = 29
    Height = 22
    Caption = 'toe'
    Font.Charset = ANSI_CHARSET
    Font.Color = clBlack
    Font.Height = -19
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object LblToe: TLabel
    Left = 1388
    Top = 76
    Width = 143
    Height = 43
    Alignment = taRightJustify
    Caption = '0.00000'
    Font.Charset = ANSI_CHARSET
    Font.Color = clNavy
    Font.Height = -37
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Label6: TLabel
    Left = 1201
    Top = 89
    Width = 39
    Height = 22
    Caption = 'kWh'
    Font.Charset = ANSI_CHARSET
    Font.Color = clBlack
    Font.Height = -19
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Label8: TLabel
    Left = 1840
    Top = 89
    Width = 43
    Height = 22
    Caption = 'tCO2'
    Font.Charset = ANSI_CHARSET
    Font.Color = clBlack
    Font.Height = -19
    Font.Name = #45208#45588#48148#47480#44256#46357'OTF'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Dbg1: TDBGridEh
    Left = 498
    Top = 207
    Width = 1398
    Height = 801
    DataSource = DS1
    DynProps = <>
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit]
    TabOrder = 0
    object RowDetailData: TRowDetailPanelControlEh
    end
  end
  object ChView: TCheckBox
    Left = 700
    Top = 179
    Width = 116
    Height = 17
    Caption = 'View Db Data'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentFont = False
    TabOrder = 1
    OnClick = ChViewClick
  end
  object CBoxTable: TComboBox
    Left = 823
    Top = 173
    Width = 145
    Height = 23
    DropDownCount = 15
    Enabled = False
    TabOrder = 2
    Text = 'Data Table'
    OnClick = CBoxTableClick
  end
  object DBNavigator1: TDBNavigator
    Left = 498
    Top = 168
    Width = 175
    Height = 33
    DataSource = DS1
    VisibleButtons = [nbFirst, nbPrior, nbNext, nbLast, nbRefresh]
    TabOrder = 3
  end
  object Memo1: TMemo
    Left = 8
    Top = 207
    Width = 473
    Height = 801
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = #44404#47548
    Font.Style = []
    ParentFont = False
    ScrollBars = ssVertical
    TabOrder = 4
  end
  object Button1: TButton
    Left = 262
    Top = 160
    Width = 95
    Height = 33
    Caption = 'Clear  Log'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentFont = False
    TabOrder = 5
    OnClick = Button1Click
  end
  object BtnInitDb: TButton
    Left = 155
    Top = 160
    Width = 95
    Height = 33
    Caption = 'Initialize DB'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentFont = False
    TabOrder = 6
    OnClick = BtnInitDbClick
  end
  object GroupBox1: TGroupBox
    Left = 8
    Top = 8
    Width = 473
    Height = 137
    Caption = '[HMI]'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = #44404#47548
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 7
    object Label1: TLabel
      Left = 20
      Top = 37
      Width = 57
      Height = 13
      Caption = 'IP Addr.'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object Label4: TLabel
      Left = 48
      Top = 68
      Width = 29
      Height = 13
      Caption = 'Port'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object Label2: TLabel
      Left = 25
      Top = 101
      Width = 52
      Height = 13
      Caption = 'interval'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object edtIPAddress: TEdit
      Left = 80
      Top = 33
      Width = 105
      Height = 21
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      Text = '192.168.0.212'
    end
    object EdPort: TEdit
      Left = 80
      Top = 64
      Width = 105
      Height = 21
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      Text = '8000'
    end
    object BtnRd: TButton
      Left = 279
      Top = 26
      Width = 135
      Height = 33
      Caption = 'Read Tag Data'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 2
      OnClick = BtnRdClick
    end
    object ChkSaveToDB: TCheckBox
      Left = 299
      Top = 65
      Width = 94
      Height = 17
      Caption = 'Save to DB'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 3
    end
    object BtnStop: TButton
      Left = 279
      Top = 88
      Width = 135
      Height = 33
      Caption = 'Stop'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 4
      OnClick = BtnStopClick
    end
    object Rb20: TRadioButton
      Left = 85
      Top = 100
      Width = 45
      Height = 17
      Caption = '20'#52488
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 5
      OnClick = Rb20Click
    end
    object Rb30: TRadioButton
      Left = 140
      Top = 100
      Width = 45
      Height = 17
      Caption = '30'#52488
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 6
      OnClick = Rb20Click
    end
    object Rb60: TRadioButton
      Left = 196
      Top = 100
      Width = 45
      Height = 17
      Caption = '60'#52488
      Checked = True
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 7
      TabStop = True
      OnClick = Rb20Click
    end
  end
  object BtnExl: TButton
    Left = 993
    Top = 168
    Width = 117
    Height = 33
    Caption = 'Save to Excel'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentFont = False
    TabOrder = 8
    OnClick = BtnExlClick
  end
  object BtnExit: TButton
    Left = 368
    Top = 160
    Width = 95
    Height = 33
    Caption = 'Close'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = 'Tahoma'
    Font.Style = []
    ParentFont = False
    TabOrder = 9
    OnClick = BtnExitClick
  end
  object GroupBox2: TGroupBox
    Left = 498
    Top = 8
    Width = 287
    Height = 137
    Caption = '['#51204#47141#49324#50857#47049' '#50976#54952#48276#50948']'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #44404#47548
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 10
    object Label10: TLabel
      Left = 19
      Top = 39
      Width = 61
      Height = 13
      Alignment = taRightJustify
      Caption = #45800#49345' '#51204#47141
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object Label11: TLabel
      Left = 25
      Top = 72
      Width = 55
      Height = 13
      Alignment = taRightJustify
      Caption = '3'#49345' '#51204#47141
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object Label12: TLabel
      Left = 152
      Top = 37
      Width = 13
      Height = 16
      Caption = '~'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object Label13: TLabel
      Left = 152
      Top = 70
      Width = 13
      Height = 16
      Caption = '~'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -16
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object Label14: TLabel
      Left = 244
      Top = 72
      Width = 29
      Height = 13
      Caption = 'kWh'
      Font.Charset = ANSI_CHARSET
      Font.Color = clBlack
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object Label15: TLabel
      Left = 244
      Top = 39
      Width = 29
      Height = 13
      Caption = 'kWh'
      Font.Charset = ANSI_CHARSET
      Font.Color = clBlack
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object BtnKwhSet: TButton
      Left = 95
      Top = 98
      Width = 99
      Height = 33
      Caption = 'Set'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Tahoma'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 0
      OnClick = BtnKwhSetClick
    end
    object Ed1s: TEdit
      Left = 90
      Top = 35
      Width = 57
      Height = 21
      Alignment = taRightJustify
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      Text = '0'
    end
    object Ed1f: TEdit
      Left = 172
      Top = 35
      Width = 67
      Height = 21
      Alignment = taRightJustify
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 2
      Text = '100000'
    end
    object Ed3s: TEdit
      Left = 90
      Top = 68
      Width = 57
      Height = 21
      Alignment = taRightJustify
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 3
      Text = '0'
    end
    object Ed3f: TEdit
      Left = 172
      Top = 68
      Width = 67
      Height = 21
      Alignment = taRightJustify
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = []
      ParentFont = False
      TabOrder = 4
      Text = '100000'
    end
  end
  object PnNet: TPanel
    Left = 13
    Top = 177
    Width = 119
    Height = 28
    BevelOuter = bvLowered
    Caption = 'Network  OK!!'
    Color = clMoneyGreen
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #44404#47548
    Font.Style = [fsBold]
    ParentBackground = False
    ParentFont = False
    TabOrder = 11
  end
  object PnData: TPanel
    Left = 13
    Top = 148
    Width = 119
    Height = 28
    BevelOuter = bvLowered
    Caption = 'Data  OK!!'
    Color = clMoneyGreen
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #44404#47548
    Font.Style = [fsBold]
    ParentBackground = False
    ParentFont = False
    TabOrder = 12
  end
  object BtnSetup: TButton
    Left = 818
    Top = 11
    Width = 129
    Height = 33
    Caption = #49468#49436' '#49444#51221
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 13
    OnClick = BtnSetupClick
  end
  object PnTag: TPanel
    Left = 588
    Top = 255
    Width = 577
    Height = 538
    Caption = 'PnTag'
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = #44404#47548
    Font.Style = []
    ParentFont = False
    TabOrder = 14
    Visible = False
    object Label16: TLabel
      Left = 27
      Top = 444
      Width = 61
      Height = 13
      Alignment = taRightJustify
      Caption = #49324#50857#50668#48512' '
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentFont = False
    end
    object DBGridEh1: TDBGridEh
      Left = 9
      Top = 44
      Width = 554
      Height = 385
      AutoFitColWidths = True
      DataSource = DsT
      DynProps = <>
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgConfirmDelete, dgCancelOnExit]
      TabOrder = 0
      Columns = <
        item
          Alignment = taCenter
          CellButtons = <>
          Checkboxes = False
          DynProps = <>
          EditButtons = <>
          FieldName = 'TAG_USE'
          Footers = <>
          Title.Alignment = taCenter
          Title.Caption = #49324#50857#50668#48512
          Title.Font.Charset = ANSI_CHARSET
          Title.Font.Color = clWindowText
          Title.Font.Height = -15
          Title.Font.Name = #44404#47548
          Title.Font.Style = [fsBold]
          Width = 70
        end
        item
          Alignment = taCenter
          CellButtons = <>
          DynProps = <>
          EditButtons = <>
          FieldName = 'TAG_ID'
          Footers = <>
          Title.Alignment = taCenter
          Title.Caption = 'TAG ID'
          Title.Font.Charset = ANSI_CHARSET
          Title.Font.Color = clWindowText
          Title.Font.Height = -15
          Title.Font.Name = #44404#47548
          Title.Font.Style = [fsBold]
          Width = 90
        end
        item
          Alignment = taCenter
          CellButtons = <>
          DynProps = <>
          EditButtons = <>
          FieldName = 'TAG_TYPE'
          Footers = <>
          Title.Alignment = taCenter
          Title.Caption = 'TYPE'
          Title.Font.Charset = ANSI_CHARSET
          Title.Font.Color = clWindowText
          Title.Font.Height = -15
          Title.Font.Name = #44404#47548
          Title.Font.Style = [fsBold]
          Width = 80
        end
        item
          Alignment = taCenter
          CellButtons = <>
          DynProps = <>
          EditButtons = <>
          FieldName = 'TAG_SEQ'
          Footers = <>
          Title.Alignment = taCenter
          Title.Caption = #49692#49436
          Title.Font.Charset = ANSI_CHARSET
          Title.Font.Color = clWindowText
          Title.Font.Height = -15
          Title.Font.Name = #44404#47548
          Title.Font.Style = [fsBold]
          Width = 85
        end
        item
          Alignment = taCenter
          CellButtons = <>
          DynProps = <>
          EditButtons = <>
          FieldName = 'RCV_LENGTH'
          Footers = <>
          Title.Alignment = taCenter
          Title.Caption = 'Data'#44600#51060
          Title.Font.Charset = ANSI_CHARSET
          Title.Font.Color = clWindowText
          Title.Font.Height = -15
          Title.Font.Name = #44404#47548
          Title.Font.Style = [fsBold]
          Width = 85
        end
        item
          Alignment = taCenter
          CellButtons = <>
          DynProps = <>
          EditButtons = <>
          FieldName = 'UNIT_ID'
          Footers = <>
          Title.Alignment = taCenter
          Title.Caption = 'UNIT ID'
          Title.Font.Charset = ANSI_CHARSET
          Title.Font.Color = clWindowText
          Title.Font.Height = -15
          Title.Font.Name = #44404#47548
          Title.Font.Style = [fsBold]
          Width = 85
        end>
      object RowDetailData: TRowDetailPanelControlEh
      end
    end
    object BtnCc: TBitBtn
      Left = 453
      Top = 475
      Width = 106
      Height = 37
      Caption = #54869'  '#51064
      Font.Charset = HANGEUL_CHARSET
      Font.Color = clBlack
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      Glyph.Data = {
        DE010000424DDE01000000000000760000002800000024000000120000000100
        0400000000006801000000000000000000001000000010000000000000000000
        80000080000000808000800000008000800080800000C0C0C000808080000000
        FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00666666886666
        666666666666666666666666000066666CC8866666666666666888F666666666
        00006666C22C886666666666668F668F666666660000666A2222C88666666666
        68F66668F6666666000066A222222C88666666668F6666668F666666000066A2
        22A222C8866666668F668F6668F66666000066A22C2A222C866666688F68F8F6
        668F666600006AA22C22A22C8866668F8F68F68F668F666600006A2A2C222A22
        C886668F68F8F668F668F66600006A22AAA222A22C88668F688FF6668F668F66
        00006A22C86A22CA22C8868F68F68F6688F668F6000066A2C666A22CA22C8668
        F8F668F6668F668F0000666AA6666A22CA2C86668F66668F6668F68F00006666
        666666A22CAC666666666668F6688F86000066666666666A22C8666666666666
        8F6688660000666666666666A2C866666666666668F68F660000666666666666
        6AC6666666666666668F86660000666666666666666666666666666666686666
        0000}
      NumGlyphs = 2
      ParentFont = False
      TabOrder = 1
      OnClick = BtnCcClick
    end
    object Panel1: TPanel
      Tag = -98
      Left = 1
      Top = 1
      Width = 575
      Height = 30
      Align = alTop
      Alignment = taLeftJustify
      BevelOuter = bvLowered
      Caption = '  '#47196#44536#51064
      Color = clMenuHighlight
      Font.Charset = ANSI_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      ParentBackground = False
      ParentFont = False
      TabOrder = 2
      OnMouseDown = Panel1MouseDown
      object sBtn1: TSpeedButton
        Left = 548
        Top = 3
        Width = 23
        Height = 22
        Glyph.Data = {
          36050000424D3605000000000000360400002800000010000000100000000100
          080000000000000100000000000000000000000100000001000000000000061A
          AD00041CB000031CB400021DBF00062BBD002934B3002835BC003C41B6003F45
          BE00071DC1000A20C3000C22C5000E24C600052CC4000620CA00042CCF000631
          C1000632C5000832C2000934C2000932C6000632C9000632CD000E36C9000E36
          CF00042CD000042EDD00172FD1000532D2000532D5000F38D2000533DB000533
          DD001D35D3002B37C0002B38C0002D3AC3000433E2000534E3000433E4000331
          E9000736EB000232EF000434ED000333F0000635F1000334F6000835F6000335
          FA000436FA000836FB00093AFA000D3DFB001441F4001946FB001F4BFB00224B
          F5003D5EF000345CFB003A61FA005F7BD7005F7BDF006465C2006466C4004666
          E8004163EF005C79E6004161F0004163FC004366FC004568F8004268FC00466B
          FC00486CFC004D70FC005575F9005274FC005B7BFC006680D9006181FC007A94
          FC00829AFD00839CFD008EA2F2008EA2F5008CA3FD008EA4FD0090A4F50092A7
          FD0096ABFD00A5B4E900A7B7EC00ABB9EA00ACBAEE00A5B5F800A4B6FD00ABBB
          F900A8B9FD00BAC7F200BCC8F200B6C4FD00BBC8FD00FFFFFF00000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          0000000000000000000000000000000000000000000000000000000000000000
          000000000000000000000000000000000000000000000000000064646464643F
          060101063F64646464646464643F02111111111111023F6464646464080E1111
          11111111111105086464643F101E171111111111111111053F64640428211E3E
          191111153D15111102643F29292841676319155B674F1111113F0732322D2954
          67645B675D15111111060A37342D2D295467675D1511111111010B483732322D
          5F676764191711111101244E4832335F67615867631F171111063F4859384567
          61322954673E1E17113F641C5A5337453432322D4228211E0264643F3A655A3B
          343232322D2A28103F64646409425F6659504B4B3C361B0864646464643F224C
          5356514C390F3F64646464646464643F240D0D233F6464646464}
        OnClick = sBtn1Click
      end
    end
    object RbYes: TRadioButton
      Left = 112
      Top = 442
      Width = 49
      Height = 17
      Caption = 'YES'
      TabOrder = 3
    end
    object RbNO: TRadioButton
      Left = 167
      Top = 442
      Width = 49
      Height = 17
      Caption = 'NO'
      TabOrder = 4
    end
    object BtnCh1: TBitBtn
      Left = 76
      Top = 478
      Width = 125
      Height = 34
      Caption = 'SET'
      Font.Charset = ANSI_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = #44404#47548
      Font.Style = [fsBold]
      Glyph.Data = {
        42010000424D4201000000000000760000002800000011000000110000000100
        040000000000CC00000000000000000000001000000010000000000000000000
        80000080000000808000800000008000800080800000C0C0C000808080000000
        FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00666666666666
        6666600000006666666666666666600000006666666664F66666600000006666
        6666444F66666000000066666664444F666660000000600000444F44F6666000
        000060FFF444F0644F666000000060F8884FF0664F666000000060FFFFFFF066
        64F66000000060F88888F066664F6000000060FFFFFFF0666664F000000060F8
        8777F06666664000000060FFFF00006666666000000060F88707066666666000
        000060FFFF006666666660000000600000066666666660000000666666666666
        666660000000}
      ParentFont = False
      TabOrder = 5
      OnClick = BtnCh1Click
    end
  end
  object mctPLC: TIdModBusClient
    ConnectTimeout = 0
    Host = '192.168.0.212'
    IPVersion = Id_IPv4
    Port = 8000
    UnitID = 128
    Left = 48
    Top = 264
  end
  object Conn: TUniConnection
    ProviderName = 'MySQL'
    Port = 3306
    Database = 'swins_dj'
    Username = 'swins'
    Server = 'localhost'
    LoginPrompt = False
    Left = 48
    Top = 320
    EncryptedPassword = 'D5FF8CFF88FF96FF91FF8CFF'
  end
  object QryH: TUniQuery
    Connection = Conn
    Left = 88
    Top = 376
  end
  object Prov1: TMySQLUniProvider
    Left = 88
    Top = 320
  end
  object QryG: TUniQuery
    Connection = Conn
    Left = 48
    Top = 376
  end
  object DS1: TUniDataSource
    DataSet = QryI
    Left = 128
    Top = 432
  end
  object QryI: TUniQuery
    Connection = Conn
    AfterOpen = QryIAfterOpen
    Left = 128
    Top = 376
  end
  object ExlExp: TscExcelExport
    DataPipe = dpDataSet
    StyleColumnWidth = cwEnhAutoFit
    ColumnWidth = 0
    FontHeader.Charset = DEFAULT_CHARSET
    FontHeader.Color = clWindowText
    FontHeader.Height = 1
    FontHeader.Name = 'Tahoma'
    FontHeader.Orientation = 0
    FontHeader.Style = []
    FontHeader.Alignment = haGeneral
    FontHeader.VerticalAlignment = vaCenter
    FontHeader.WrapText = False
    BorderHeader.BackAlternateColor = clBlack
    MergeHeaderCells = True
    FontTitles.Charset = DEFAULT_CHARSET
    FontTitles.Color = clWindowText
    FontTitles.Height = 1
    FontTitles.Name = 'Tahoma'
    FontTitles.Orientation = 0
    FontTitles.Style = []
    FontTitles.Alignment = haGeneral
    FontTitles.VerticalAlignment = vaCenter
    FontTitles.WrapText = False
    BorderTitles.BackAlternateColor = clBlack
    AutoFilter = False
    FontData.Charset = DEFAULT_CHARSET
    FontData.Color = clWindowText
    FontData.Height = 1
    FontData.Name = 'Tahoma'
    FontData.Orientation = 0
    FontData.Style = []
    FontData.Alignment = haGeneral
    FontData.VerticalAlignment = vaCenter
    FontData.WrapText = False
    FontSummary.Charset = DEFAULT_CHARSET
    FontSummary.Color = clWindowText
    FontSummary.Height = 1
    FontSummary.Name = 'Tahoma'
    FontSummary.Orientation = 0
    FontSummary.Style = []
    FontSummary.Alignment = haGeneral
    FontSummary.VerticalAlignment = vaCenter
    FontSummary.WrapText = False
    BorderSummary.BackAlternateColor = clBlack
    SummarySelection = ssNone
    SummaryCalculation = scSUM
    FontFooter.Charset = DEFAULT_CHARSET
    FontFooter.Color = clWindowText
    FontFooter.Height = 1
    FontFooter.Name = 'Tahoma'
    FontFooter.Orientation = 0
    FontFooter.Style = []
    FontFooter.Alignment = haGeneral
    FontFooter.VerticalAlignment = vaCenter
    FontFooter.WrapText = False
    BorderFooter.BackAlternateColor = clBlack
    MergeFooterCells = True
    FontGroup.Charset = DEFAULT_CHARSET
    FontGroup.Color = clWindowText
    FontGroup.Height = 1
    FontGroup.Name = 'Tahoma'
    FontGroup.Orientation = 0
    FontGroup.Style = []
    FontGroup.Alignment = haGeneral
    FontGroup.VerticalAlignment = vaCenter
    FontGroup.WrapText = False
    BorderGroup.BackAlternateColor = clBlack
    GroupOptions.ClearContents = True
    GroupOptions.BorderRange = bsRow
    GroupOptions.IntervalFontSize = 2
    Left = 128
    Top = 320
  end
  object QryE: TUniQuery
    Connection = Conn
    AfterOpen = QryEAfterOpen
    Left = 168
    Top = 376
  end
  object DsT: TUniDataSource
    DataSet = TblT
    Left = 216
    Top = 432
  end
  object TblT: TUniTable
    TableName = 'atag'
    Connection = Conn
    IndexFieldNames = 'TAG_TYPE; TAG_SEQ'
    AfterPost = TblTAfterPost
    AfterScroll = TblTAfterScroll
    Left = 216
    Top = 376
    object TblTTAG_USE: TBooleanField
      FieldName = 'TAG_USE'
      DisplayValues = 'Yes;No'
    end
    object TblTTAG_ID: TStringField
      FieldName = 'TAG_ID'
      Required = True
      FixedChar = True
      Size = 16
    end
    object TblTTAG_TYPE: TSmallintField
      FieldName = 'TAG_TYPE'
      Required = True
      OnGetText = TblTTAG_TYPEGetText
    end
    object TblTTAG_SEQ: TSmallintField
      FieldName = 'TAG_SEQ'
    end
    object TblTRCV_LENGTH: TIntegerField
      FieldName = 'RCV_LENGTH'
    end
    object TblTUNIT_ID: TIntegerField
      FieldName = 'UNIT_ID'
    end
  end
  object Timer1: TTimer
    Enabled = False
    Interval = 10000
    OnTimer = Timer1Timer
    Left = 128
    Top = 264
  end
  object Timer2: TTimer
    Enabled = False
    OnTimer = Timer2Timer
    Left = 168
    Top = 264
  end
end
