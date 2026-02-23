unit CommonTypes;

interface

type
  TTPElec = record
    TblName: string;
    Rec: TDateTime;

    V1n, V2n, V3n: Single;
    I1, I2, I3: Single;
    Act1, Act2, Act3: Single;
    Rec1, Rec2, Rec3: Single;
    App1, App2, App3: Single;
    pf1, pf2, pf3: Single;
    Ang1, Ang2, Ang3: Single;
    V12, V23, V31: Single;
    Freq, TotAct, TotRec: Single;
    TotApp, TotPF, TotAng: Single;
    SumI, AvgVLN, AvgVLL: Single;
    AvgI, INeut: Single;
    ThdV1, ThdV2, ThdV3: Single;
    ThdI1, ThdI2, ThdI3: Single;
    ThdVAvg, ThdIAvg: Single;
    TotActEng, TotRecEng, TotAppEng: Single;
  end;

  TTPEtc = record
    TblName: string;
    Rec: TDateTime;

    TEMP11, TEMP12, FLOW1: Single;
    TEMP21, TEMP22, FLOW2: Single;
    TEMP31, TEMP32, FLOW3: Single;
    TEMP41, TEMP42, FLOW4: Single;
    EC, PH: Single;
  end;

  TTPElecArr = array of TTPElec;
  TTPEtcArr = array of TTPEtc;

  TSensorInfo = record
    TAG_NAME: string;
    TBL_NAME: string;
    TAG_TYPE: Integer;
    TAG_SEQ: Byte;
    TAG_LOC: Byte;
    TAG_GROUP: Byte;
    IP_ADDR: string;
    TAG_PORT: Integer;
    TAG_ID: Byte;
  end;


  TLogEventType = (etInfo, etError, etData);

  TLogEvent = record
    EventType: TLogEventType;
    Message: string;
    Data: string;
    Timestamp: TDateTime;
  end;

  TLogProc = procedure(const LogEvent: TLogEvent) of object;


  TUpdateSourceType = (ustLocal, ustRemote); // 구분용 열거형 추가

  TTableUpdateEvent = record
    TableName: string;
    Timestamp: TDateTime;
    SourceType: TUpdateSourceType;  // 이벤트 출처 정보
  end;

  TTableUpdateProc = procedure(const UpdateEvent: TTableUpdateEvent) of object;


implementation

end.
