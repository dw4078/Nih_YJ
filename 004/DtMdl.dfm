object Dm: TDm
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  Height = 345
  Width = 518
  object MySQLProv: TMySQLUniProvider
    Left = 24
    Top = 24
  end
  object QryG: TUniQuery
    Connection = ConnT
    Left = 80
    Top = 24
  end
  object TblG: TUniTable
    Connection = ConnT
    Left = 128
    Top = 24
  end
  object TblTag: TUniTable
    TableName = 'atag'
    Connection = ConnT
    Left = 176
    Top = 24
  end
  object QryH: TUniQuery
    Connection = ConnT
    Left = 80
    Top = 80
  end
  object TblH: TUniTable
    Connection = ConnT
    Left = 128
    Top = 80
  end
  object ConnT: TUniConnection
    ProviderName = 'MySQL'
    Port = 3306
    Database = 'yj2503'
    Username = 'yj2503'
    Server = 'localhost'
    Connected = True
    LoginPrompt = False
    Left = 24
    Top = 88
    EncryptedPassword = 'D5FF86FF95FFCDFFCAFFCFFFCCFF'
  end
end
