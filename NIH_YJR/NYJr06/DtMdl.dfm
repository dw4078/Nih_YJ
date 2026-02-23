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
    Left = 80
    Top = 24
  end
  object TblG: TUniTable
    Left = 128
    Top = 24
  end
  object QryH: TUniQuery
    Left = 80
    Top = 80
  end
  object TblH: TUniTable
    Left = 128
    Top = 80
  end
  object QryEvL: TUniQuery
    Left = 80
    Top = 136
  end
  object QryTag: TUniQuery
    SQL.Strings = (
      'SELECT * FROM atag a, iptable b'
      'WHERE a.eqcd = b.eqcd'
      'ORDER BY tag_group, tag_seq')
    Left = 216
    Top = 24
  end
  object QryEvR: TUniQuery
    Left = 80
    Top = 192
  end
  object ConnT: TUniConnection
    ProviderName = 'MySQL'
    Port = 3306
    Database = 'yj2503'
    Username = 'yj2503'
    Server = 'localhost'
    LoginPrompt = False
    Left = 24
    Top = 256
    EncryptedPassword = 'D5FF86FF95FFCDFFCAFFCFFFCCFF'
  end
  object QryGL: TUniQuery
    Connection = ConnT
    Left = 280
    Top = 24
  end
  object QryGR: TUniQuery
    Connection = ConnT
    Left = 280
    Top = 80
  end
  object QryEV: TUniQuery
    SQL.Strings = (
      'select * from hevent order by logid desc')
    Left = 80
    Top = 248
  end
end
