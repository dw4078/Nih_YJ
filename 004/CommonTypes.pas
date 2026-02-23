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

  TTPTemp = record
    TblName: string;
    Rec: TDateTime;

    TEMP1, TEMP2: Single;
    TEMP3, TEMP4: Single;
    TEMP5, TEMP6: Single;
    TEMP7, TEMP8: Single;
    TEMP9, TEMP10: Single;
  end;

  TTPFlow = record
    TblName: string;
    Rec: TDateTime;

    FLOW1: Single;
    FLOW2: Single;
    FLOW3: Single;
    FLOW4: Single;
    FLOW5: Single;
    EC, PH: Single;
  end;


  TTPElecArr = array of TTPElec;      // Queue 작성 용도
  TTPTempArr = array of TTPTemp;
  TTPFlowpArr = array of TTPFlow;

  TSensorInfo = record
    EQUIP_NO: string;
    TAG_NAME: string;
    TBL_NAME: string;
    TAG_TYPE: Integer;
    TAG_SEQ: Byte;
    TAG_LOC: Byte;
    TAG_GROUP: Byte;
    IP_ADDR: string;
    TAG_PORT: Integer;
    TAG_ID: Byte;
    ERRCNT: Integer;
    NetError: Boolean; // 추가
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
