본 프로젝트는 
- 한개의 IP에 세개의 전력센서가 연결 
- 한개의 IP에 온도센서2개, 유량센서 1개가  연결된 IP 5개
- 한개의 IP에 Ecph 센서가 연결된 IP1개

로 부터 데이터를 수집하여 localhost와 원격 Db에 데이터를 저장하고 Cop를 계산하는 프로그램입니다.

현재 전력 센서는 데이터 전달 방식을 메모리 테이블로 부터 테이블 큐로  변경하여 저장 중이고
온도센서는 아직 메모리 큐를 그대로 사용하 고 있습니다.

Db 버전 : MySql 5.7.44  

Db Table의 규격은 다음과 같습니다

CREATE TABLE `atag` (
  `EQCD` char(4) CHARACTER SET latin1 DEFAULT NULL,
  `TAG_NAME` varchar(30) NOT NULL DEFAULT 't',
  `TBL_NAME` varchar(30) DEFAULT NULL,
  `TAG_TYPE` smallint(2) NOT NULL COMMENT 'Tag Type  01 ~ 99 : 1p2w, 3p3w, 3p4w',
  `TAG_SEQ` smallint(3) NOT NULL DEFAULT '1',
  `TAG_LOC` smallint(3) DEFAULT '1',
  `TAG_GROUP` smallint(3) DEFAULT '1',
  `IP_ADDR` varchar(15) DEFAULT NULL,
  `TAG_PORT` int(11) DEFAULT NULL,
  `TAG_ID` smallint(3) DEFAULT '1',
  `TI_DATE` datetime NOT NULL DEFAULT '2024-06-01 00:00:00' COMMENT 'SmartTag install date',
  `RCV_LENGTH` int(11) DEFAULT '1' COMMENT 'Receive Length (Byte)',
  `TAG_USE` tinyint(1) DEFAULT '1' COMMENT 'USE사용중 =1 ,  Not use 사용안함 = 0',
  `CLS_ENG` smallint(2) DEFAULT '0',
  `CLS_ENV` smallint(2) DEFAULT '0',
  `CLS_CTL` smallint(2) DEFAULT '0',
  PRIMARY KEY (`TAG_SEQ`),
  UNIQUE KEY `UQ_TagName` (`TAG_NAME`),
  KEY `TagName` (`TAG_NAME`),
  KEY `TableName` (`TBL_NAME`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `hevent` (
  `logid` int(11) NOT NULL AUTO_INCREMENT,
  `evtime` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `evcls` varchar(10) DEFAULT NULL,
  `evsrc` varchar(20) DEFAULT NULL,
  `evrem` varchar(512) DEFAULT NULL,
  PRIMARY KEY (`logid`)
) ENGINE=InnoDB AUTO_INCREMENT=2905432 DEFAULT CHARSET=utf8;

CREATE TABLE `cds` (
  `cdno` char(4) NOT NULL,
  `cdnm` varchar(30) DEFAULT NULL,
  `cduse` char(1) DEFAULT '0',
  `sysuse` int(11) DEFAULT '0',
  PRIMARY KEY (`cdno`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `iptable` (
  `IPADDR` varchar(15) NOT NULL,
  `EQCD` char(4) NOT NULL,
  `EQNAME` varchar(30) NOT NULL,
  `IPCLS` varchar(30) NOT NULL,
  `SENSOR` smallint(3) DEFAULT '0',
  `IPUSE` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`EQCD`),
  UNIQUE KEY `UQ_IpAddr` (`IPADDR`),
  UNIQUE KEY `UQ_IpName` (`EQNAME`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `q_elec` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `tbl_name` varchar(64) NOT NULL,
  `Rec` datetime NOT NULL,
  `V1n` float DEFAULT NULL,
  `V2n` float DEFAULT NULL,
  `V3n` float DEFAULT NULL,
  `I1` float DEFAULT NULL,
  `I2` float DEFAULT NULL,
  `I3` float DEFAULT NULL,
  `Act1` float DEFAULT NULL,
  `Act2` float DEFAULT NULL,
  `Act3` float DEFAULT NULL,
  `Rec1` float DEFAULT NULL,
  `Rec2` float DEFAULT NULL,
  `Rec3` float DEFAULT NULL,
  `App1` float DEFAULT NULL,
  `App2` float DEFAULT NULL,
  `App3` float DEFAULT NULL,
  `pf1` float DEFAULT NULL,
  `pf2` float DEFAULT NULL,
  `pf3` float DEFAULT NULL,
  `Ang1` float DEFAULT NULL,
  `Ang2` float DEFAULT NULL,
  `Ang3` float DEFAULT NULL,
  `V12` float DEFAULT NULL,
  `V23` float DEFAULT NULL,
  `V31` float DEFAULT NULL,
  `Freq` float DEFAULT NULL,
  `TotAct` float DEFAULT NULL,
  `TotRec` float DEFAULT NULL,
  `TotApp` float DEFAULT NULL,
  `TotPF` float DEFAULT NULL,
  `TotAng` float DEFAULT NULL,
  `SumI` float DEFAULT NULL,
  `AvgVLN` float DEFAULT NULL,
  `AvgVLL` float DEFAULT NULL,
  `AvgI` float DEFAULT NULL,
  `INeut` float DEFAULT NULL,
  `ThdV1` float DEFAULT NULL,
  `ThdV2` float DEFAULT NULL,
  `ThdV3` float DEFAULT NULL,
  `ThdI1` float DEFAULT NULL,
  `ThdI2` float DEFAULT NULL,
  `ThdI3` float DEFAULT NULL,
  `ThdVAvg` float DEFAULT NULL,
  `ThdIAvg` float DEFAULT NULL,
  `TotActEng` float DEFAULT NULL,
  `TotRecEng` float DEFAULT NULL,
  `TotAppEng` float DEFAULT NULL,
  `sent` tinyint(1) NOT NULL DEFAULT '0',
  `enq_ts` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `sent_ts` datetime DEFAULT NULL,
  `err_cnt` int(11) NOT NULL DEFAULT '0',
  `last_err` varchar(255) DEFAULT NULL,
  `sent_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tbl_rec` (`tbl_name`,`Rec`),
  KEY `ix_sent_rec` (`sent`,`Rec`),
  KEY `ix_sent_enq` (`sent`,`enq_ts`),
  KEY `ix_q_elec_sent_at` (`sent_at`),
  KEY `ix_q_elec_rec` (`Rec`)
) ENGINE=InnoDB AUTO_INCREMENT=11173 DEFAULT CHARSET=utf8;

CREATE TABLE `scop` (
  `Rec` timestamp NOT NULL DEFAULT '2025-01-01 00:00:00',
  `SCAL` float DEFAULT NULL,
  `COP` float DEFAULT NULL,
  PRIMARY KEY (`Rec`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `t0102001` (
  `Rec` timestamp NOT NULL DEFAULT '2025-01-01 00:00:00',
  `V1n` float DEFAULT NULL,
  `V2n` float DEFAULT NULL,
  `V3n` float DEFAULT NULL,
  `I1` float DEFAULT NULL,
  `I2` float DEFAULT NULL,
  `I3` float DEFAULT NULL,
  `Act1` float DEFAULT NULL,
  `Act2` float DEFAULT NULL,
  `Act3` float DEFAULT NULL,
  `Rec1` float DEFAULT NULL,
  `Rec2` float DEFAULT NULL,
  `Rec3` float DEFAULT NULL,
  `App1` float DEFAULT NULL,
  `App2` float DEFAULT NULL,
  `App3` float DEFAULT NULL,
  `pf1` float DEFAULT NULL,
  `pf2` float DEFAULT NULL,
  `pf3` float DEFAULT NULL,
  `Ang1` float DEFAULT NULL,
  `Ang2` float DEFAULT NULL,
  `Ang3` float DEFAULT NULL,
  `V12` float DEFAULT NULL,
  `V23` float DEFAULT NULL,
  `V31` float DEFAULT NULL,
  `Freq` float DEFAULT NULL,
  `TotAct` float DEFAULT NULL,
  `TotRec` float DEFAULT NULL,
  `TotApp` float DEFAULT NULL,
  `TotPF` float DEFAULT NULL,
  `TotAng` float DEFAULT NULL,
  `SumI` float DEFAULT NULL,
  `AvgVLN` float DEFAULT NULL,
  `AvgVLL` float DEFAULT NULL,
  `AvgI` float DEFAULT NULL,
  `INeut` float DEFAULT NULL,
  `ThdV1` float DEFAULT NULL,
  `ThdV2` float DEFAULT NULL,
  `ThdV3` float DEFAULT NULL,
  `ThdI1` float DEFAULT NULL,
  `ThdI2` float DEFAULT NULL,
  `ThdI3` float DEFAULT NULL,
  `ThdVAvg` float DEFAULT NULL,
  `ThdIAvg` float DEFAULT NULL,
  `TotActEng` float DEFAULT NULL,
  `TotRecEng` float DEFAULT NULL,
  `TotAppEng` float DEFAULT NULL,
  PRIMARY KEY (`Rec`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `t0102001_day` (
  `day` date NOT NULL,
  `e_kwh` double NOT NULL COMMENT 'Σ(양수 ΔTotActEng)',
  `p_avg_kw_24h` double DEFAULT NULL COMMENT '24시간 평균 = e_kwh / 24',
  `p_avg_kw_obs` double DEFAULT NULL COMMENT '관측시간 평균 kW = e_kwh / (valid_span_s/3600)',
  `p_min_kw` double DEFAULT NULL,
  `p_max_kw` double DEFAULT NULL,
  `coverage_ratio` double DEFAULT NULL COMMENT 'valid_span_s / 86400',
  `valid_samples` int(11) NOT NULL COMMENT '유효 샘플 수',
  `valid_span_s` int(11) NOT NULL COMMENT '관측 커버 시간(초) = 마지막Rec - 첫Rec',
  `max_gap_s` int(11) DEFAULT NULL COMMENT '최대 공백(초)',
  `reset_events` int(11) NOT NULL COMMENT '음수 Δ(리셋/롤오버) 건수',
  `note` varchar(200) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`day`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `t0102001_hour` (
  `hour` datetime NOT NULL COMMENT '시각: 해당 시간의 00분 (예: 2025-08-28 13:00:00)',
  `e_kwh` double NOT NULL COMMENT 'Σ(양수 ΔTotActEng) in that hour',
  `p_avg_kw_60m` double DEFAULT NULL COMMENT '= e_kwh / 1h',
  `p_avg_kw_obs` double DEFAULT NULL COMMENT '관측시간 평균 = e_kwh / (valid_span_s/3600)',
  `p_min_kw` double DEFAULT NULL,
  `p_max_kw` double DEFAULT NULL,
  `valid_samples` int(11) NOT NULL COMMENT '유효 샘플 수',
  `valid_span_s` int(11) NOT NULL COMMENT '관측 커버 시간(초) = last_rec - first_rec (해당 시간 내부)',
  `coverage_ratio` double DEFAULT NULL COMMENT 'valid_span_s / 3600',
  `max_gap_s` int(11) DEFAULT NULL COMMENT '해당 시간 내부의 최대 공백(초)',
  `reset_events` int(11) NOT NULL COMMENT '시간 내부 음수 Δ 건수',
  `note` varchar(200) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`hour`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

t0102002, t0102002_day, t0102003_hour
t0102003, t0102003_day, t0102003_hour  규격은 T0102001과 동일합니다

CREATE TABLE `t0188001` (
  `Rec` timestamp NOT NULL DEFAULT '2025-01-01 00:00:00',
  `TEMP1` float DEFAULT NULL,
  `TEMP2` float DEFAULT NULL,
  `TEMP3` float DEFAULT NULL,
  `TEMP4` float DEFAULT NULL,
  `TEMP5` float DEFAULT NULL,
  `TEMP6` float DEFAULT NULL,
  `TEMP7` float DEFAULT NULL,
  `TEMP8` float DEFAULT NULL,
  `TEMP9` float DEFAULT NULL,
  `TEMP10` float DEFAULT NULL,
  `DTIME` float DEFAULT NULL,
  `DTEMP` float DEFAULT NULL,
  `DFLOW` float DEFAULT NULL,
  `DENG` float DEFAULT NULL,
  `SCAL` float DEFAULT NULL,
  `COP` float DEFAULT NULL,
  PRIMARY KEY (`Rec`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `t0188002` (
  `Rec` timestamp NOT NULL DEFAULT '2025-01-01 00:00:00',
  `FLOW1` float DEFAULT NULL,
  `FLOW2` float DEFAULT NULL,
  `FLOW3` float DEFAULT NULL,
  `FLOW4` float DEFAULT NULL,
  `FLOW5` float DEFAULT NULL,
  `AFLOW1` float DEFAULT NULL,
  `AFLOW2` float DEFAULT NULL,
  `AFLOW3` float DEFAULT NULL,
  `AFLOW4` float DEFAULT NULL,
  `AFLOW5` float DEFAULT NULL,
  `EC` float DEFAULT NULL,
  `PH` float DEFAULT NULL,
  PRIMARY KEY (`Rec`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE `thourcop` (
  `Rec` datetime NOT NULL COMMENT 'Ref Time',
  `Rec_Prev` datetime DEFAULT NULL COMMENT 'Base Time',
  `DTIME` float DEFAULT NULL,
  `DTEMP` float DEFAULT NULL,
  `DFLOW` float DEFAULT NULL,
  `DENG` float DEFAULT NULL,
  `SCAL` float DEFAULT NULL,
  `COP` float DEFAULT NULL,
  `COP_ROW` float DEFAULT NULL,
  PRIMARY KEY (`Rec`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

주요 테이블 데이터는 다음과 같습니다
[atag]
EQCD	TAG_NAME	TBL_NAME	TAG_TYPE	TAG_SEQ	TAG_LOC	TAG_GROUP	IP_ADDR	TAG_PORT	TAG_ID	TI_DATE	RCV_LENGTH	TAG_USE	CLS_ENG	CLS_ENV	CLS_CTL
E101	전체전력	t0102001	2	1	1	1	172.30.1.86	8899	31	2025-04-22 오전 12:00:00	46	1	1		0
E101	열풍기	t0102002	2	2	1	1	172.30.1.86	8899	32	2025-04-22 오전 12:00:00	46	1	1		0
E101	히트펌프	t0102003	2	3	1	1	172.30.1.86	8899	33	2025-04-22 오전 12:00:00	46	1	1		0
E102	온도센서1	t0188001	7	4	1	2	172.30.1.95	8899	1	2025-04-22 오전 12:00:00	1	1		1	0
E102	온도센서2	t0188001	7	5	1	2	172.30.1.95	8899	2	2025-04-22 오전 12:00:00	1	1		1	0
E102	유량센서1	t0188002	4	6	1	2	172.30.1.95	8899	11	2025-04-22 오전 12:00:00	2	1		1	0
E103	온도센서3	t0188001	7	7	1	3	172.30.1.92	8899	1	2025-04-22 오전 12:00:00	1	1		2	0
E103	온도센서4	t0188001	7	8	1	3	172.30.1.92	8899	2	2025-04-22 오전 12:00:00	1	1		2	0
E103	유량센서2	t0188002	4	9	1	3	172.30.1.92	8899	11	2025-04-22 오전 12:00:00	2	1		2	0
E104	온도센서5	t0188001	7	10	1	4	172.30.1.93	8899	1	2025-04-22 오전 12:00:00	1	1		3	0
E104	온도센서6	t0188001	7	11	1	4	172.30.1.93	8899	2	2025-04-22 오전 12:00:00	1	1		3	0
E104	유량센서3	t0188002	4	12	1	4	172.30.1.93	8899	11	2025-04-22 오전 12:00:00	2	1		3	0
E105	온도센서7	t0188001	7	13	1	5	172.30.1.91	8899	1	2025-04-22 오전 12:00:00	1	1		4	0
E105	온도센서8	t0188001	7	14	1	5	172.30.1.91	8899	2	2025-04-22 오전 12:00:00	1	1		4	0
E105	유량센서4	t0188002	4	15	1	5	172.30.1.91	8899	11	2025-04-22 오전 12:00:00	2	1		4	0
E106	온도센서9	t0188001	7	16	1	6	172.30.1.90	8899	1	2025-04-22 오전 12:00:00	1	1		5	0
E106	온도센서10	t0188001	7	17	1	6	172.30.1.90	8899	2	2025-04-22 오전 12:00:00	1	1		5	0
E106	유량센서5	t0188002	4	18	1	6	172.30.1.90	8899	11	2025-04-22 오전 12:00:00	2	1		5	0
E107	EC/PH센서	t0188002	11	19	1	7	172.30.1.94	8899	21	2025-04-22 오전 12:00:00	2	1		6	0

[iptable]
IPADDR	EQCD	EQNAME	IPCLS	SENSOR	IPUSE
172.30.1.86	E101	전기판넬	전력센서	3	1
172.30.1.95	E102	히트펌프	온도/유량센서	3	1
172.30.1.92	E103	지중배관1	온도/유량센서	3	1
172.30.1.93	E104	지중배관2	온도/유량센서	3	1
172.30.1.91	E105	지중배관3	온도/유량센서	3	1
172.30.1.90	E106	지중배관4	온도/유량센서	3	1
172.30.1.94	E107	배지	EC/PH센서	1	1



이벤트 스케쥴은 다음과 같습니다
SELECT 
    event_schema,
    event_name,
    event_definition,
    interval_value,
    interval_field,
    starts,
    ends,
    status
FROM
    information_schema.EVENTS
ORDER BY
    event_schema, event_name

event_schema	event_name	event_definition	interval_value	interval_field	starts	ends	status
yj2503	evt_reset_high_flow	BEGIN
  UPDATE t0188002
  SET
    FLOW1 = IF(FLOW1 > 1000000, NULL, FLOW1),
    FLOW2 = IF(FLOW2 > 1000000, NULL, FLOW2),
    FLOW3 = IF(FLOW3 > 1000000, NULL, FLOW3),
    FLOW4 = IF(FLOW4 > 1000000, NULL, FLOW4),
    FLOW5 = IF(FLOW5 > 1000000, NULL, FLOW5)
  WHERE
    FLOW1 > 1000000 OR
    FLOW2 > 1000000 OR
    FLOW3 > 1000000 OR
    FLOW4 > 1000000 OR
    FLOW5 > 1000000;
END	1	DAY	2025-07-28 오전 12:10:00		ENABLED
yj2503	ev_calc_cop_hourly_at_02	BEGIN
    -- 이번 시간의 정각(HH:00:00)
    CALL Calc_COP_Hourly(
        't0188001',     -- 온도/결과 테이블
        't0188002',     -- 누적유량 테이블(AFLOW1)
        't0102003',     -- 누적에너지 테이블(TotActEng)
        DATE_FORMAT(NOW(), '%Y-%m-%d %H:00:00')
    );
END	1	HOUR	2025-08-15 오후 12:02:00		ENABLED
yj2503	ev_calc_cop_hourly_at_58	BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM thourcop
        WHERE Rec = DATE_FORMAT(NOW(), '%Y-%m-%d %H:00:00')
    ) THEN
        CALL Calc_COP_Hourly(
            't0188001',
            't0188002',
            't0102003',
            DATE_FORMAT(NOW(), '%Y-%m-%d %H:00:00')
        );
    END IF;
END	1	HOUR	2025-08-15 오후 12:58:00		ENABLED
yj2503	ev_purge_hevent	DELETE FROM hevent
  WHERE evtime < (CURRENT_DATE - INTERVAL 7 DAY)	1	DAY	2025-07-22 오전 12:07:00		ENABLED
yj2503	ev_q_elec_purge_sent_3d	DELETE FROM q_elec
    WHERE sent_at IS NOT NULL
      AND sent_at < NOW() - INTERVAL 3 DAY	1	WEEK	2025-12-29 오전 12:00:00		ENABLED
yj2503	ev_summarize_day_energy_daily	BEGIN
  -- 전일(어제) 집계
  CALL SummarizeDayEnergy('t0102001', CURDATE() - INTERVAL 1 DAY);
  CALL SummarizeDayEnergy('t0102002', CURDATE() - INTERVAL 1 DAY);
  CALL SummarizeDayEnergy('t0102003', CURDATE() - INTERVAL 1 DAY);
END	1	DAY	2025-08-29 오전 12:05:00		ENABLED
yj2503	ev_summarize_hour_energy_hourly	BEGIN
  /* 직전 시각(정각) 계산 */
  SET @prev_hour := DATE_FORMAT(DATE_SUB(NOW(), INTERVAL 1 HOUR), '%Y-%m-%d %H:00:00');

  /* 필요한 테이블들을 호출 */
  CALL yj2503.SummarizeHourEnergy('t0102001', @prev_hour);
  CALL yj2503.SummarizeHourEnergy('t0102002', @prev_hour);
  CALL yj2503.SummarizeHourEnergy('t0102003', @prev_hour);
END	1	HOUR	2025-08-30 오전 12:10:00		ENABLED


DROP PROCEDURE IF EXISTS yj2503.Calc_COP_Hourly;
CREATE PROCEDURE yj2503.`Calc_COP_Hourly`(
    IN p_temp_tbl   VARCHAR(64),  -- 예: 't0188001' (TEMP1, TEMP2, Rec)
    IN p_flow_tbl   VARCHAR(64),  -- 예: 't0188002' (AFLOW1, Rec)
    IN p_energy_tbl VARCHAR(64),  -- 예: 't0102001' 또는 't0102003' (TotActEng, Rec)
    IN p_hour       DATETIME      -- 기준 정각; NULL이면 현재시각의 정각
)
proc: BEGIN
    DECLARE v_now      DATETIME;
    DECLARE v_base     DATETIME;

    DECLARE v_r_now    DATETIME;  DECLARE v_af_now DOUBLE;  DECLARE v_en_now DOUBLE;
    DECLARE v_r_base   DATETIME;  DECLARE v_af_base DOUBLE; DECLARE v_en_base DOUBLE;

    DECLARE v_t1_avg DOUBLE; DECLARE v_t2_avg DOUBLE;
    DECLARE v_dtime  DOUBLE; DECLARE v_dtemp  DOUBLE; DECLARE v_dflow DOUBLE; DECLARE v_deng  DOUBLE;
    DECLARE v_heat   DOUBLE; DECLARE v_cop    DOUBLE; DECLARE v_cop_raw DOUBLE; DECLARE v_cop_row DOUBLE;

    -- 0) 기준 정각 결정
    IF p_hour IS NULL THEN
      SET v_now := DATE_FORMAT(NOW(), '%Y-%m-%d %H:00:00');
    ELSE
      SET v_now := p_hour;
    END IF;
    SET v_base := DATE_SUB(v_now, INTERVAL 1 HOUR);

    /* 1) now 경계: 정각 이상(>=)에서 둘 다 >0인 "최초 1건" */
    SET @r_now := NULL; SET @af_now := NULL; SET @en_now := NULL;
    SET @sql := CONCAT(
      'SELECT a.Rec, a.AFLOW1, b.TotActEng ',
      'INTO @r_now, @af_now, @en_now ',
      'FROM `', p_flow_tbl, '` a JOIN `', p_energy_tbl, '` b ON a.Rec=b.Rec ',
      'WHERE a.Rec >= ? AND IFNULL(a.AFLOW1,0) > 0 AND IFNULL(b.TotActEng,0) > 0 ',
      'ORDER BY a.Rec ASC LIMIT 1'
    );
    PREPARE s1 FROM @sql; SET @p1 := v_now; EXECUTE s1 USING @p1; DEALLOCATE PREPARE s1;

    SET v_r_now := @r_now; SET v_af_now := @af_now; SET v_en_now := @en_now;
    IF v_r_now IS NULL THEN
        LEAVE proc;  -- 정각 이후 데이터가 없으면 계산/기록 안 함
    END IF;

    /* 2) base 경계: [v_base, v_r_now] 내 둘 다 >0인 "최초 1건" */
    SET @r_base := NULL; SET @af_base := NULL; SET @en_base := NULL;
    SET @sql := CONCAT(
      'SELECT a.Rec, a.AFLOW1, b.TotActEng ',
      'INTO @r_base, @af_base, @en_base ',
      'FROM `', p_flow_tbl, '` a JOIN `', p_energy_tbl, '` b ON a.Rec=b.Rec ',
      'WHERE a.Rec >= ? AND a.Rec <= ? ',
      '  AND IFNULL(a.AFLOW1,0) > 0 AND IFNULL(b.TotActEng,0) > 0 ',
      'ORDER BY a.Rec ASC LIMIT 1'
    );
    PREPARE s2 FROM @sql; SET @p1 := v_base; SET @p2 := v_r_now; EXECUTE s2 USING @p1, @p2; DEALLOCATE PREPARE s2;

    SET v_r_base := @r_base; SET v_af_base := @af_base; SET v_en_base := @en_base;
    IF v_r_base IS NULL THEN
        LEAVE proc;  -- 시작 경계 없으면 계산/기록 안 함
    END IF;

    /* 3) 온도 평균: [v_r_base, v_r_now] */
    SET @t1 := NULL; SET @t2 := NULL;
    SET @sql := CONCAT(
      'SELECT AVG(TEMP1), AVG(TEMP2) ',
      'INTO @t1, @t2 ',
      'FROM `', p_temp_tbl, '` ',
      'WHERE Rec >= ? AND Rec <= ?'
    );
    PREPARE s3 FROM @sql; SET @p1 := v_r_base; SET @p2 := v_r_now; EXECUTE s3 USING @p1, @p2; DEALLOCATE PREPARE s3;
    SET v_t1_avg := @t1; SET v_t2_avg := @t2;

    SET v_dtemp := NULL;
    IF v_t1_avg IS NOT NULL AND v_t2_avg IS NOT NULL THEN
        SET v_dtemp := (v_t2_avg - v_t1_avg);
    END IF;

    /* 4) 델타 및 COP */
    SET v_dflow := v_af_now - v_af_base;
    SET v_deng  := v_en_now  - v_en_base;
    SET v_dtime := TIMESTAMPDIFF(SECOND, v_r_base, v_r_now) / 60.0;

    SET v_heat := NULL; SET v_cop := 0; SET v_cop_raw := NULL; SET v_cop_row := NULL;

    IF v_dflow > 0 AND v_deng > 0 AND v_dtemp IS NOT NULL THEN
        SET v_heat    := v_dtemp * v_dflow;           -- kcal
        SET v_cop_raw := (v_heat / 860.0) / v_deng;   -- 원래 COP
        IF v_cop_raw > 0 AND v_cop_raw <= 10 THEN
            SET v_cop     := v_cop_raw;   -- 최종 COP
            SET v_cop_row := v_cop_raw;   -- 컷 전 실제값
        ELSE
            SET v_cop     := 0;
            SET v_cop_row := NULL;
        END IF;
    END IF;

    /* 5) 결과 기록 (Upsert) */
    INSERT INTO thourcop
        (Rec,  Rec_Prev,  DTime,  DTemp,  DFlow,  DEng,  SCal,  COP,  COP_ROW)
    VALUES
        (v_now, v_r_base, v_dtime, v_dtemp, v_dflow, v_deng, v_heat, v_cop, v_cop_row)
    ON DUPLICATE KEY UPDATE
        Rec_Prev = VALUES(Rec_Prev),
        DTime    = VALUES(DTime),
        DTemp    = VALUES(DTemp),
        DFlow    = VALUES(DFlow),
        DEng     = VALUES(DEng),
        SCal     = VALUES(SCal),
        COP      = VALUES(COP),
        COP_ROW  = VALUES(COP_ROW);
END;

DROP PROCEDURE IF EXISTS yj2503.Calc_COP_Hourly_Auto;
CREATE PROCEDURE yj2503.`Calc_COP_Hourly_Auto`(
  IN p_temp_tbl   VARCHAR(64),
  IN p_flow_tbl   VARCHAR(64),
  IN p_energy_tbl VARCHAR(64)
)
BEGIN
  CALL Calc_COP_Hourly(
    p_temp_tbl, p_flow_tbl, p_energy_tbl,
    DATE_FORMAT(NOW(), '%Y-%m-%d %H:00:00')
  );
END;

DROP PROCEDURE IF EXISTS yj2503.Calc_COP_Hourly_For_Date;
CREATE PROCEDURE yj2503.`Calc_COP_Hourly_For_Date`(
    IN p_temp_tbl         VARCHAR(64),
    IN p_flow_tbl         VARCHAR(64),
    IN p_energy_tbl       VARCHAR(64),
    IN p_date             DATE,
    IN p_skip_existing    TINYINT,     -- 1이면 "완전한" 행(DTime>=기준)만 스킵
    IN p_min_ok_minutes   INT          -- NULL이면 59로 처리
)
BEGIN
    DECLARE t DATETIME;
    DECLARE next_day DATETIME;
    DECLARE v_dtime FLOAT;
    DECLARE v_min_ok INT;

    SET v_min_ok := IFNULL(p_min_ok_minutes, 59);

    SET t := TIMESTAMP(p_date, '00:00:00');
    SET next_day := DATE_ADD(t, INTERVAL 1 DAY);

    WHILE t < next_day DO
        IF p_skip_existing = 1 THEN
            SET v_dtime := NULL;
            SELECT DTime INTO v_dtime FROM thourcop WHERE Rec = t;

            IF v_dtime IS NOT NULL AND v_dtime >= v_min_ok THEN
                DO 0;  -- 스킵 (빈 THEN 금지)
            ELSE
                CALL Calc_COP_Hourly(p_temp_tbl, p_flow_tbl, p_energy_tbl, t);
            END IF;
        ELSE
            CALL Calc_COP_Hourly(p_temp_tbl, p_flow_tbl, p_energy_tbl, t);
        END IF;

        SET t := DATE_ADD(t, INTERVAL 1 HOUR);
    END WHILE;
END;

DROP PROCEDURE IF EXISTS yj2503.Calc_Heat_COP_ByDate10;
CREATE PROCEDURE yj2503.`Calc_Heat_COP_ByDate10`(IN p_date DATE)
BEGIN

-- ===========================
-- 10분(윈도우) 하루 배치
-- ===========================

    DECLARE v_rec DATETIME;
    DECLARE done INT DEFAULT FALSE;

    -- 지정 날짜의 t0188001 Rec 목록
    DECLARE cur CURSOR FOR
        SELECT Rec
        FROM t0188001
        WHERE DATE(Rec) = p_date
        ORDER BY Rec;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_rec;
        IF done THEN
            LEAVE read_loop;
        END IF;

        CALL yj2503.Calc_Heat_COP_ByRec10(v_rec);
    END LOOP;
    CLOSE cur;
END;

DROP PROCEDURE IF EXISTS yj2503.Calc_Heat_COP_ByDate30;
CREATE PROCEDURE yj2503.`Calc_Heat_COP_ByDate30`(IN p_date DATE)
BEGIN
    DECLARE v_rec DATETIME;
    DECLARE done INT DEFAULT FALSE;

    -- 커서: 지정한 날짜에 해당하는 Rec 목록
    DECLARE cur CURSOR FOR
        SELECT Rec
        FROM t0188001
        WHERE DATE(Rec) = p_date
        ORDER BY Rec;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur;

    read_loop: LOOP
        FETCH cur INTO v_rec;
        IF done THEN
            LEAVE read_loop;
        END IF;

        -- 기존 단일 시점 계산 프로시저 호출
        CALL Calc_Heat_COP_ByRec30(v_rec);
    END LOOP;

    CLOSE cur;
END;

DROP PROCEDURE IF EXISTS yj2503.Calc_Heat_COP_ByRange10;
CREATE PROCEDURE yj2503.`Calc_Heat_COP_ByRange10`(
    IN p_start_date DATE,
    IN p_end_date   DATE
)
BEGIN

-- ===========================
-- 10분(윈도우) 날짜 구간 배치
-- ===========================

    DECLARE v_cur_date DATE;

    SET v_cur_date = p_start_date;

    WHILE v_cur_date <= p_end_date DO
        -- (선택) 기존 계산값 초기화
        UPDATE t0188001
        SET dtime = NULL,
            dtemp = NULL,
            dFlow = NULL,
            Deng  = NULL,
            scal  = NULL,
            cop   = NULL
        WHERE DATE(rec) = v_cur_date;

        -- 하루치 계산 실행 (10분 윈도우)
        CALL yj2503.Calc_Heat_COP_ByDate10(v_cur_date);

        -- 다음 날짜
        SET v_cur_date = DATE_ADD(v_cur_date, INTERVAL 1 DAY);
    END WHILE;
END;

DROP PROCEDURE IF EXISTS yj2503.Calc_Heat_COP_ByRange30;
CREATE PROCEDURE yj2503.`Calc_Heat_COP_ByRange30`(
    IN p_start_date DATE,
    IN p_end_date   DATE
)
BEGIN
    DECLARE v_cur_date DATE;

    -- 시작 날짜 설정
    SET v_cur_date = p_start_date;

    WHILE v_cur_date <= p_end_date DO
        -- 지정일의 기존 계산값 초기화
        UPDATE t0188001
        SET dtime = NULL,
            dtemp = NULL,
            dFlow = NULL,
            Deng  = NULL,
            scal  = NULL,
            cop   = NULL
        WHERE DATE(rec) = v_cur_date;

        -- 하루치 계산 실행
        CALL yj2503.Calc_Heat_COP_ByDate30(v_cur_date);

        -- 다음 날짜로 이동
        SET v_cur_date = DATE_ADD(v_cur_date, INTERVAL 1 DAY);
    END WHILE;
END;


DROP PROCEDURE IF EXISTS yj2503.Calc_Heat_COP_ByRec;
CREATE PROCEDURE yj2503.`Calc_Heat_COP_ByRec`(IN Rec1 DATETIME)
proc_block: BEGIN
  DECLARE v_Rec_now DATETIME;
  DECLARE v_Rec_prev DATETIME;

  DECLARE v_TEMP2_now DOUBLE;
  DECLARE v_TEMP1_prev DOUBLE;
  DECLARE v_AFLOW_now DOUBLE;
  DECLARE v_AFLOW_prev DOUBLE;
  DECLARE v_ENG_now DOUBLE;
  DECLARE v_ENG_prev DOUBLE;

  DECLARE v_DeltaFlow DOUBLE;
  DECLARE v_DeltaEng DOUBLE;
  DECLARE v_HeatKcal DOUBLE;
  DECLARE v_COP DOUBLE;

  DECLARE v_DTime DOUBLE;
  DECLARE v_DTemp DOUBLE;
  DECLARE v_DFlow DOUBLE;
  DECLARE v_DEng DOUBLE;

  -- 1. Rec1 이하에서 최근 2개의 Rec를 조회
  SELECT Rec INTO v_Rec_now
  FROM (
    SELECT A.Rec
    FROM t0188001 A
    JOIN t0188002 B ON A.Rec = B.Rec
    JOIN t0102003 C ON A.Rec = C.Rec
    WHERE A.Rec <= Rec1
    ORDER BY A.Rec DESC
    LIMIT 1 OFFSET 0
  ) AS t1;

  SELECT Rec INTO v_Rec_prev
  FROM (
    SELECT A.Rec
    FROM t0188001 A
    JOIN t0188002 B ON A.Rec = B.Rec
    JOIN t0102003 C ON A.Rec = C.Rec
    WHERE A.Rec <= Rec1
    ORDER BY A.Rec DESC
    LIMIT 1 OFFSET 1
  ) AS t2;

  IF v_Rec_now IS NULL OR v_Rec_prev IS NULL THEN
    LEAVE proc_block;
  END IF;

  -- 2. 데이터 조회
  SELECT TEMP2 INTO v_TEMP2_now FROM t0188001 WHERE Rec = v_Rec_now;
  SELECT TEMP1 INTO v_TEMP1_prev FROM t0188001 WHERE Rec = v_Rec_prev;

  SELECT AFLOW1 INTO v_AFLOW_now FROM t0188002 WHERE Rec = v_Rec_now;
  SELECT AFLOW1 INTO v_AFLOW_prev FROM t0188002 WHERE Rec = v_Rec_prev;

  SELECT TotActEng INTO v_ENG_now FROM t0102003 WHERE Rec = v_Rec_now;
  SELECT TotActEng INTO v_ENG_prev FROM t0102003 WHERE Rec = v_Rec_prev;

  -- 3. 증분 계산
  SET v_DTime := TIMESTAMPDIFF(SECOND, v_Rec_prev, v_Rec_now) / 60.0;
  SET v_DTemp := v_TEMP2_now - v_TEMP1_prev;
  SET v_DFlow := v_AFLOW_now - v_AFLOW_prev;
  SET v_DEng  := v_ENG_now - v_ENG_prev;

  -- 4. 조건부 열량 계산
  IF v_DFlow > 0 AND v_DEng > 0 THEN
    SET v_HeatKcal := v_DTemp * v_DFlow;
    SET v_COP := (v_HeatKcal / 860.0) / v_DEng;
  
    IF v_HeatKcal <= 0 OR v_HeatKcal > 10 THEN
      SET v_COP := 0;
    END IF;

  ELSE
    SET v_HeatKcal := NULL;
    SET v_COP := 0;
  END IF;

  -- 5. 결과 저장
  UPDATE t0188001
  SET
    DTime = v_DTime,
    DTemp = v_DTemp,
    DFlow = v_DFlow,
    DEng  = v_DEng,
    Scal  = v_HeatKcal,
    Cop   = v_COP
  WHERE Rec = v_Rec_now;

END proc_block;


DROP PROCEDURE IF EXISTS yj2503.Calc_Heat_COP_ByRec10;
CREATE PROCEDURE yj2503.`Calc_Heat_COP_ByRec10`(IN Rec1 DATETIME)
proc_block: BEGIN

-- ==============================
-- 10분(윈도우) 단일 시점 계산
-- ==============================

  -- 시각
  DECLARE v_Rec_now        DATETIME;
  DECLARE v_Rec_now_used   DATETIME;
  DECLARE v_Rec_base       DATETIME;   -- 이론적 10분 전 시각
  DECLARE v_Rec_base_used  DATETIME;   -- 실제로 선택된 10분 기준 시각(유량 기준)

  -- 온도(평균)
  DECLARE v_TEMP1_avg DOUBLE;
  DECLARE v_TEMP2_avg DOUBLE;

  -- 누적유량
  DECLARE v_AFLOW_now  DOUBLE;
  DECLARE v_AFLOW_base DOUBLE;

  -- 누적에너지 (kWh 가정: TotActEng)
  DECLARE v_ENG_now    DOUBLE;
  DECLARE v_ENG_base   DOUBLE;

  -- 델타/산출
  DECLARE v_DTime    DOUBLE;  -- 분
  DECLARE v_DTemp    DOUBLE;
  DECLARE v_DFlow    DOUBLE;
  DECLARE v_DEng     DOUBLE;

  DECLARE v_HeatKcal DOUBLE;
  DECLARE v_COP      DOUBLE;

  -- 단위보정 계수(필요 시 조정)
  DECLARE v_k DOUBLE DEFAULT 1.0;

  -- 분모 보호 임계값
  DECLARE v_DEngMin DOUBLE DEFAULT 0.01;

  -- 1) 기준 시각: Rec1 이하에서 세 테이블 모두 존재하는 가장 최근 Rec
  SELECT A.Rec
    INTO v_Rec_now
  FROM t0188001 A
  JOIN t0188002 B ON B.Rec = A.Rec
  JOIN t0102003 C ON C.Rec = A.Rec
  WHERE A.Rec <= Rec1
  ORDER BY A.Rec DESC
  LIMIT 1;

  IF v_Rec_now IS NULL THEN
    LEAVE proc_block;
  END IF;

  SET v_Rec_base := v_Rec_now - INTERVAL 10 MINUTE;

  -- 2) 10분 구간 평균 온도
  SELECT AVG(TEMP1), AVG(TEMP2)
    INTO v_TEMP1_avg, v_TEMP2_avg
  FROM t0188001
  WHERE Rec BETWEEN v_Rec_base AND v_Rec_now;

  -- 3) 누적유량(now) 보정: 현재값이 NULL/0이면 이전에서 >0인 가장 최근값
  SELECT B.Rec, B.AFLOW1
    INTO v_Rec_now_used, v_AFLOW_now
  FROM t0188002 B
  WHERE B.Rec = v_Rec_now;

  IF v_AFLOW_now IS NULL OR v_AFLOW_now = 0 THEN
    SELECT B.Rec, B.AFLOW1
      INTO v_Rec_now_used, v_AFLOW_now
    FROM t0188002 B
    WHERE B.Rec <= v_Rec_now AND B.AFLOW1 > 0
    ORDER BY B.Rec DESC
    LIMIT 1;
  END IF;

  -- 4) 누적유량(base) 보정: [v_Rec_base, v_Rec_now_used]에서 >0인 가장 이른값
  IF v_Rec_now_used IS NOT NULL THEN
    SELECT B.Rec, B.AFLOW1
      INTO v_Rec_base_used, v_AFLOW_base
    FROM t0188002 B
    WHERE B.Rec >= v_Rec_base AND B.Rec <= v_Rec_now_used AND B.AFLOW1 > 0
    ORDER BY B.Rec ASC
    LIMIT 1;
  END IF;

  -- 5) 누적에너지(now) 보정
  IF v_Rec_now_used IS NOT NULL THEN
    SELECT C.TotActEng
      INTO v_ENG_now
    FROM t0102003 C
    WHERE C.Rec = v_Rec_now_used;
  ELSE
    SET v_ENG_now := NULL;
  END IF;

  IF v_ENG_now IS NULL OR v_ENG_now = 0 THEN
    SELECT C.TotActEng, C.Rec
      INTO v_ENG_now, v_Rec_now_used
    FROM t0102003 C
    WHERE C.Rec <= v_Rec_now AND C.TotActEng > 0
    ORDER BY C.Rec DESC
    LIMIT 1;
  END IF;

  -- 6) 누적에너지(base) 보정: [v_Rec_base, v_Rec_now_used]에서 >0인 가장 이른값
  IF v_Rec_now_used IS NOT NULL THEN
    SELECT C.TotActEng
      INTO v_ENG_base
    FROM t0102003 C
    WHERE C.Rec >= v_Rec_base AND C.Rec <= v_Rec_now_used AND C.TotActEng > 0
    ORDER BY C.Rec ASC
    LIMIT 1;
  END IF;

  -- 7) 유효 기준점 확인
  IF v_Rec_now_used IS NULL OR v_Rec_base_used IS NULL THEN
    SET v_DTime    := NULL;
    SET v_DTemp    := IFNULL(v_TEMP2_avg, NULL) - IFNULL(v_TEMP1_avg, NULL);
    SET v_DFlow    := NULL;
    SET v_DEng     := NULL;
    SET v_HeatKcal := NULL;
    SET v_COP      := 0;

    UPDATE t0188001
    SET DTime = v_DTime,
        DTemp = v_DTemp,
        DFlow = v_DFlow,
        DEng  = v_DEng,
        Scal  = v_HeatKcal,
        Cop   = v_COP
    WHERE Rec = v_Rec_now;

    LEAVE proc_block;
  END IF;

  -- 8) 델타 계산
  SET v_DTime := TIMESTAMPDIFF(SECOND, v_Rec_base_used, v_Rec_now_used) / 60.0;
  SET v_DTemp := v_TEMP2_avg - v_TEMP1_avg;      -- 출수 - 입수 (부호 허용)
  SET v_DFlow := v_AFLOW_now  - v_AFLOW_base;
  SET v_DEng  := v_ENG_now    - v_ENG_base;

  -- 9) 열량/ COP 계산 (부호 허용, 최종 COP는 -10~+10으로 제한)
  IF v_DFlow > 0 AND v_DEng > 0 AND v_DTemp IS NOT NULL THEN
    SET v_HeatKcal := v_k * v_DTemp * v_DFlow;           -- 부호 포함 (냉방시 음수 가능)

    IF v_DEng < v_DEngMin THEN
      SET v_COP := 0;                                    -- 분모 보호
    ELSE
      SET v_COP := (v_HeatKcal / 860.0) / v_DEng;        -- 1 kWh ≈ 860 kcal

      -- 현장 정책: COP ∈ [-10, +10]
      IF v_COP < -10 THEN SET v_COP := -10; END IF;
      IF v_COP >  10 THEN SET v_COP :=  10; END IF;
    END IF;
  ELSE
    SET v_HeatKcal := NULL;
    SET v_COP := 0;
  END IF;

  -- 10) 결과 기록
  UPDATE t0188001
  SET
    DTime = v_DTime,
    DTemp = v_DTemp,
    DFlow = v_DFlow,
    DEng  = v_DEng,
    Scal  = v_HeatKcal,
    Cop   = v_COP
  WHERE Rec = v_Rec_now;

END proc_block;

DROP PROCEDURE IF EXISTS yj2503.Calc_Heat_COP_ByRec30;
CREATE PROCEDURE yj2503.`Calc_Heat_COP_ByRec30`(IN Rec1 DATETIME)
proc_block: BEGIN
  -- 시각
  DECLARE v_Rec_now        DATETIME;
  DECLARE v_Rec_now_used   DATETIME;
  DECLARE v_Rec_base       DATETIME;   -- 이론적 30분 전 시각
  DECLARE v_Rec_base_used  DATETIME;   -- 실제로 선택된 30분 기준 시각(유량 기준)

  -- 온도(평균)
  DECLARE v_TEMP1_avg DOUBLE;
  DECLARE v_TEMP2_avg DOUBLE;

  -- 누적유량
  DECLARE v_AFLOW_now  DOUBLE;
  DECLARE v_AFLOW_base DOUBLE;

  -- 누적에너지 (kWh 가정: TotActEng)
  DECLARE v_ENG_now    DOUBLE;
  DECLARE v_ENG_base   DOUBLE;

  -- 델타/산출
  DECLARE v_DTime    DOUBLE;  -- 분
  DECLARE v_DTemp    DOUBLE;
  DECLARE v_DFlow    DOUBLE;
  DECLARE v_DEng     DOUBLE;

  DECLARE v_HeatKcal DOUBLE;
  DECLARE v_COP      DOUBLE;

  -- 물리계수(필요 시 단위보정 상수; 기본 1.0)
  DECLARE v_k DOUBLE DEFAULT 1.0;

  -- 분모 안전장치(아주 작은 에너지 증분 방지)
  DECLARE v_DEngMin DOUBLE DEFAULT 0.01;

  -- 1) 기준 시각: Rec1 이하에서 세 테이블 모두 존재하는 가장 최근 Rec
  SELECT A.Rec
    INTO v_Rec_now
  FROM t0188001 A
  JOIN t0188002 B ON B.Rec = A.Rec
  JOIN t0102003 C ON C.Rec = A.Rec
  WHERE A.Rec <= Rec1
  ORDER BY A.Rec DESC
  LIMIT 1;

  IF v_Rec_now IS NULL THEN
    LEAVE proc_block;
  END IF;

  SET v_Rec_base := v_Rec_now - INTERVAL 30 MINUTE;

  -- 2) 30분 구간 평균 온도: TEMP2_avg - TEMP1_avg
  SELECT AVG(TEMP1), AVG(TEMP2)
    INTO v_TEMP1_avg, v_TEMP2_avg
  FROM t0188001
  WHERE Rec BETWEEN v_Rec_base AND v_Rec_now;

  -- 3) 누적유량(now) 보정 선택
  --    현재시각 값이 NULL/0이면: 그 이전(<= v_Rec_now)에서 >0인 가장 최근 값 사용
  SELECT B.Rec, B.AFLOW1
    INTO v_Rec_now_used, v_AFLOW_now
  FROM t0188002 B
  WHERE B.Rec = v_Rec_now;

  IF v_AFLOW_now IS NULL OR v_AFLOW_now = 0 THEN
    SELECT B.Rec, B.AFLOW1
      INTO v_Rec_now_used, v_AFLOW_now
    FROM t0188002 B
    WHERE B.Rec <= v_Rec_now AND B.AFLOW1 > 0
    ORDER BY B.Rec DESC
    LIMIT 1;
  END IF;

  -- 4) 누적유량(30분 기준) 보정 선택: [v_Rec_base, v_Rec_now_used]에서 >0인 가장 이른 값
  IF v_Rec_now_used IS NOT NULL THEN
    SELECT B.Rec, B.AFLOW1
      INTO v_Rec_base_used, v_AFLOW_base
    FROM t0188002 B
    WHERE B.Rec >= v_Rec_base AND B.Rec <= v_Rec_now_used AND B.AFLOW1 > 0
    ORDER BY B.Rec ASC
    LIMIT 1;
  END IF;

  -- 5) 누적에너지(now) 보정 선택
  --    기본: v_Rec_now_used 시각의 값
  --    NULL/0이면: 그 이전(<= v_Rec_now)에서 >0인 가장 최근 값
  IF v_Rec_now_used IS NOT NULL THEN
    SELECT C.TotActEng
      INTO v_ENG_now
    FROM t0102003 C
    WHERE C.Rec = v_Rec_now_used;
  ELSE
    SET v_ENG_now := NULL;
  END IF;

  IF v_ENG_now IS NULL OR v_ENG_now = 0 THEN
    SELECT C.TotActEng, C.Rec
      INTO v_ENG_now, v_Rec_now_used
    FROM t0102003 C
    WHERE C.Rec <= v_Rec_now AND C.TotActEng > 0
    ORDER BY C.Rec DESC
    LIMIT 1;
  END IF;

  -- 6) 누적에너지(30분 기준) 보정 선택: [v_Rec_base, v_Rec_now_used]에서 >0인 가장 이른 값
  IF v_Rec_now_used IS NOT NULL THEN
    SELECT C.TotActEng
      INTO v_ENG_base
    FROM t0102003 C
    WHERE C.Rec >= v_Rec_base AND C.Rec <= v_Rec_now_used AND C.TotActEng > 0
    ORDER BY C.Rec ASC
    LIMIT 1;
  END IF;

  -- 7) 유효 기준점 확인: 유량 기준 두 시점(현재/기준)이 없으면 계산 중단
  IF v_Rec_now_used IS NULL OR v_Rec_base_used IS NULL THEN
    SET v_DTime    := NULL;
    SET v_DTemp    := IFNULL(v_TEMP2_avg, NULL) - IFNULL(v_TEMP1_avg, NULL);
    SET v_DFlow    := NULL;
    SET v_DEng     := NULL;
    SET v_HeatKcal := NULL;
    SET v_COP      := 0;

    UPDATE t0188001
    SET DTime = v_DTime,
        DTemp = v_DTemp,
        DFlow = v_DFlow,
        DEng  = v_DEng,
        Scal  = v_HeatKcal,
        Cop   = v_COP
    WHERE Rec = v_Rec_now;

    LEAVE proc_block;
  END IF;

  -- 8) 델타 계산
  SET v_DTime := TIMESTAMPDIFF(SECOND, v_Rec_base_used, v_Rec_now_used) / 60.0;
  SET v_DTemp := v_TEMP2_avg - v_TEMP1_avg;      -- 출수 - 입수
  SET v_DFlow := v_AFLOW_now  - v_AFLOW_base;
  SET v_DEng  := v_ENG_now    - v_ENG_base;

  -- 9) 열량/ COP 계산 (현장 정책: COP 0~10)
  --    ΔT ≤ 0 → 난방 COP 관점에서 0 처리
  --    v_DEng 매우 작을 때 숫자 폭주 방지
  IF v_DFlow > 0 AND v_DEng > 0 AND v_DTemp IS NOT NULL THEN
    IF v_DTemp <= 0 THEN
      SET v_HeatKcal := NULL;
      SET v_COP := 0;
    ELSE
      SET v_HeatKcal := v_k * v_DTemp * v_DFlow;

      IF v_DEng < v_DEngMin THEN
        SET v_COP := 0;
      ELSE
        SET v_COP := (v_HeatKcal / 860.0) / v_DEng;

        -- COP는 0~10으로 제한
        IF v_COP < 0 THEN SET v_COP := 0; END IF;
        IF v_COP > 10 THEN SET v_COP := 10; END IF;
      END IF;
    END IF;
  ELSE
    SET v_HeatKcal := NULL;
    SET v_COP := 0;
  END IF;

  -- 10) 결과 기록 (기준은 원래 v_Rec_now)
  UPDATE t0188001
  SET
    DTime = v_DTime,
    DTemp = v_DTemp,
    DFlow = v_DFlow,
    DEng  = v_DEng,
    Scal  = v_HeatKcal,
    Cop   = v_COP
  WHERE Rec = v_Rec_now;

END proc_block;

DROP PROCEDURE IF EXISTS yj2503.Calc_SCal_COP;
CREATE PROCEDURE yj2503.`Calc_SCal_COP`()
proc_block: BEGIN
  -- 변수 선언
  DECLARE done INT DEFAULT FALSE;
  DECLARE v_Rec_now, v_Rec_prev DATETIME;
  DECLARE v_TEMP1_now, v_TEMP1_prev, v_TEMP2_now DOUBLE;
  DECLARE v_AFLOW_now, v_AFLOW_prev DOUBLE;
  DECLARE v_ENG_now, v_ENG_prev DOUBLE;
  DECLARE v_DTime, v_DTemp, v_DFlow, v_DEng, v_SCal, v_COP DOUBLE;

  DECLARE cur CURSOR FOR
    SELECT A.Rec, A.Temp1, A.Temp2, B.AFlow1, C.TotActEng
    FROM t0188001 A
    JOIN t0188002 B ON A.Rec = B.Rec
    JOIN t0102003 C ON A.Rec = C.Rec
    WHERE A.DTime IS NULL AND A.DTemp IS NULL AND A.DFlow IS NULL AND A.DEng IS NULL
    ORDER BY A.Rec;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

  -- 커서 열기
  OPEN cur;
  SET v_Rec_prev := NULL;

  FETCH_LOOP: LOOP
    FETCH cur INTO v_Rec_now, v_TEMP1_now, v_TEMP2_now, v_AFLOW_now, v_ENG_now;
    IF done THEN
      LEAVE FETCH_LOOP;
    END IF;

    -- 첫 회차는 초기값 저장만
    IF v_Rec_prev IS NULL THEN
      SET v_Rec_prev := v_Rec_now;
      SET v_TEMP1_prev := v_TEMP1_now;
      SET v_AFLOW_prev := v_AFLOW_now;
      SET v_ENG_prev := v_ENG_now;
      ITERATE FETCH_LOOP;
    END IF;

    -- 차이 계산
    SET v_DTime := TIMESTAMPDIFF(SECOND, v_Rec_prev, v_Rec_now) / 60.0;
    SET v_DTemp := v_TEMP2_now - v_TEMP1_prev;
    SET v_DFlow := v_AFLOW_now - v_AFLOW_prev;
    SET v_DEng  := v_ENG_now - v_ENG_prev;

    -- 계산 조건: 양의 값, COP 범위
    IF v_DFlow > 0 AND v_DEng > 0 THEN
      SET v_SCal := v_DTemp * v_DFlow;
      SET v_COP := (v_SCal / 860.0) / v_DEng;

      IF v_COP <= 0 OR v_COP > 10 THEN
        SET v_COP := 0;
      END IF;
    ELSE
      SET v_SCal := NULL;
      SET v_COP := 0;
    END IF;

    -- 결과 저장
    UPDATE t0188001
    SET
      DTime = v_DTime,
      DTemp = v_DTemp,
      DFlow = v_DFlow,
      DEng  = v_DEng,
      SCal  = v_SCal,
      Cop   = v_COP
    WHERE Rec = v_Rec_now;

    -- 이전값 갱신
    SET v_Rec_prev := v_Rec_now;
    SET v_TEMP1_prev := v_TEMP1_now;
    SET v_AFLOW_prev := v_AFLOW_now;
    SET v_ENG_prev := v_ENG_now;
  END LOOP;

  CLOSE cur;

END;

DROP PROCEDURE IF EXISTS yj2503.Fix_Elecs_With_Rules_OnDate;
CREATE PROCEDURE yj2503.`Fix_Elecs_With_Rules_OnDate`(
    IN p_TblName   VARCHAR(255),
    IN p_Date      DATE,
    IN p_MaxGapSec INT
)
proc_main:BEGIN
    -- ===== 공통 변수(외부 블록) =====
    DECLARE v_prevRec DATETIME;
    DECLARE v_prV1n, v_prV2n, v_prV3n DOUBLE;
    DECLARE v_prI1,  v_prI2,  v_prI3  DOUBLE;
    DECLARE v_prAct1, v_prAct2, v_prAct3 DOUBLE;
    DECLARE v_prRec1, v_prRec2, v_prRec3 DOUBLE;
    DECLARE v_prApp1, v_prApp2, v_prApp3 DOUBLE;
    DECLARE v_prTotActEng, v_prTotRecEng, v_prTotAppEng DOUBLE;
    DECLARE v_can_use_prev TINYINT(1);

    -- 오류시 롤백 및 정리
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        DROP TEMPORARY TABLE IF EXISTS tmp_fix_elec_recs;
        RESIGNAL;
    END;

    -- 파라미터/테이블 검사
    IF p_TblName IS NULL OR p_TblName = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '테이블 이름은 비어 있을 수 없습니다';
    END IF;
    IF p_TblName NOT REGEXP '^[0-9A-Za-z_]+$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '허용되지 않는 테이블명 형식';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = DATABASE() AND table_name = p_TblName
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '지정한 테이블이 존재하지 않습니다';
    END IF;

    IF p_MaxGapSec IS NULL OR p_MaxGapSec <= 0 THEN
        SET p_MaxGapSec := 120;
    END IF;

    START TRANSACTION;

    -- 당일 Rec 목록을 임시테이블에 적재(커서 데이터 소스)
    DROP TEMPORARY TABLE IF EXISTS tmp_fix_elec_recs;
    CREATE TEMPORARY TABLE tmp_fix_elec_recs (
        Rec DATETIME NOT NULL PRIMARY KEY
    ) ENGINE=MEMORY;

    SET @sql := CONCAT(
        'INSERT INTO tmp_fix_elec_recs (Rec) ',
        'SELECT Rec FROM `', p_TblName, '` ',
        'WHERE DATE(Rec) = ? ORDER BY Rec'
    );
    PREPARE s_fill FROM @sql;
    SET @p_date := p_Date;
    EXECUTE s_fill USING @p_date;
    DEALLOCATE PREPARE s_fill;

    -- ===== 커서/핸들러는 내부 블록 맨 앞에 선언 =====
    BEGIN
        DECLARE done INT DEFAULT 0;
        DECLARE v_rec_now DATETIME;

        DECLARE cur CURSOR FOR
            SELECT Rec FROM tmp_fix_elec_recs ORDER BY Rec;
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

        OPEN cur;
        read_loop: LOOP
            FETCH cur INTO v_rec_now;
            IF done = 1 THEN
                LEAVE read_loop;
            END IF;

            -- 1) 직전 레코드 조회 (Rec < v_rec_now)
            SET
              @prRec := NULL,
              @prV1n := NULL, @prV2n := NULL, @prV3n := NULL,
              @prI1  := NULL, @prI2  := NULL, @prI3  := NULL,
              @prAct1:= NULL, @prAct2:= NULL, @prAct3:= NULL,
              @prRec1:= NULL, @prRec2:= NULL, @prRec3:= NULL,
              @prApp1:= NULL, @prApp2:= NULL, @prApp3:= NULL,
              @prTotActEng := NULL, @prTotRecEng := NULL, @prTotAppEng := NULL;

            SET @sql := CONCAT(
              'SELECT Rec, ',
                     'V1n, V2n, V3n, ',
                     'I1, I2, I3, ',
                     'Act1, Act2, Act3, ',
                     'Rec1, Rec2, Rec3, ',
                     'App1, App2, App3, ',
                     'TotActEng, TotRecEng, TotAppEng ',
              'INTO @prRec, ',
                   '@prV1n, @prV2n, @prV3n, ',
                   '@prI1,  @prI2,  @prI3, ',
                   '@prAct1,@prAct2,@prAct3, ',
                   '@prRec1,@prRec2,@prRec3, ',
                   '@prApp1,@prApp2,@prApp3, ',
                   '@prTotActEng, @prTotRecEng, @prTotAppEng ',
              'FROM `', p_TblName, '` ',
              'WHERE Rec < ? ORDER BY Rec DESC LIMIT 1'
            );
            PREPARE s_prev FROM @sql;
            SET @p_now := v_rec_now;
            EXECUTE s_prev USING @p_now;
            DEALLOCATE PREPARE s_prev;

            -- 2) 지역변수로 복사 및 간격판정
            SET v_prevRec       := @prRec;
            SET v_prV1n         := @prV1n;        SET v_prV2n        := @prV2n;        SET v_prV3n        := @prV3n;
            SET v_prI1          := @prI1;         SET v_prI2         := @prI2;         SET v_prI3         := @prI3;
            SET v_prAct1        := @prAct1;       SET v_prAct2       := @prAct2;       SET v_prAct3       := @prAct3;
            SET v_prRec1        := @prRec1;       SET v_prRec2       := @prRec2;       SET v_prRec3       := @prRec3;
            SET v_prApp1        := @prApp1;       SET v_prApp2       := @prApp2;       SET v_prApp3       := @prApp3;
            SET v_prTotActEng   := @prTotActEng;  SET v_prTotRecEng  := @prTotRecEng;  SET v_prTotAppEng  := @prTotAppEng;

            IF v_prevRec IS NOT NULL
               AND TIMESTAMPDIFF(SECOND, v_prevRec, v_rec_now) <= p_MaxGapSec
            THEN
                SET v_can_use_prev := 1;
            ELSE
                SET v_can_use_prev := 0;
            END IF;
            SET @can := v_can_use_prev;

            -- 3) 보정 규칙 적용 UPDATE
            SET @sql := CONCAT(
              'UPDATE `', p_TblName, '` SET ',
                'V1n = IF(@can=1 AND V1n IS NULL, @prV1n, V1n), ',
                'V2n = IF(@can=1 AND V2n IS NULL, @prV2n, V2n), ',
                'V3n = IF(@can=1 AND V3n IS NULL, @prV3n, V3), ',  -- V3 오타 주의: V3n
                'I1  = IF(@can=1 AND I1  IS NULL, @prI1 , I1 ), ',
                'I2  = IF(@can=1 AND I2  IS NULL, @prI2 , I2 ), ',
                'I3  = IF(@can=1 AND I3  IS NULL, @prI3 , I3 ), ',
                'Act1= IF(@can=1 AND Act1 IS NULL, @prAct1, Act1), ',
                'Act2= IF(@can=1 AND Act2 IS NULL, @prAct2, Act2), ',
                'Act3= IF(@can=1 AND Act3 IS NULL, @prAct3, Act3), ',
                'Rec1= IF(@can=1 AND Rec1 IS NULL, @prRec1, Rec1), ',
                'Rec2= IF(@can=1 AND Rec2 IS NULL, @prRec2, Rec2), ',
                'Rec3= IF(@can=1 AND Rec3 IS NULL, @prRec3, Rec3), ',
                'App1= IF(@can=1 AND App1 IS NULL, @prApp1, App1), ',
                'App2= IF(@can=1 AND App2 IS NULL, @prApp2, App2), ',
                'App3= IF(@can=1 AND App3 IS NULL, @prApp3, App3), ',

                'TotActEng = CASE ',
                  'WHEN @can=1 AND TotActEng IS NULL THEN @prTotActEng ',
                  'WHEN @can=1 AND TotActEng IS NOT NULL AND @prTotActEng IS NOT NULL AND TotActEng < @prTotActEng THEN @prTotActEng ',
                  'ELSE TotActEng END, ',
                'TotRecEng = CASE ',
                  'WHEN @can=1 AND TotRecEng IS NULL THEN @prTotRecEng ',
                  'WHEN @can=1 AND TotRecEng IS NOT NULL AND @prTotRecEng IS NOT NULL AND TotRecEng < @prTotRecEng THEN @prTotRecEng ',
                  'ELSE TotRecEng END, ',
                'TotAppEng = CASE ',
                  'WHEN @can=1 AND TotAppEng IS NULL THEN @prTotAppEng ',
                  'WHEN @can=1 AND TotAppEng IS NOT NULL AND @prTotAppEng IS NOT NULL AND TotAppEng < @prTotAppEng THEN @prTotAppEng ',
                  'ELSE TotAppEng END ',
              'WHERE Rec = ?'
            );
            -- 위에서 'V3' 오타 방지용 교정
            SET @sql := REPLACE(@sql, 'V3),', 'V3n),');

            PREPARE s_upd FROM @sql;
            SET @p_now2 := v_rec_now;
            EXECUTE s_upd USING @p_now2;
            DEALLOCATE PREPARE s_upd;

        END LOOP;
        CLOSE cur;
    END; -- 내부 블록 끝 (DECLARE들이 블록 맨 앞에 위치)

    DROP TEMPORARY TABLE IF EXISTS tmp_fix_elec_recs;
    COMMIT;
END;

DROP PROCEDURE IF EXISTS yj2503.Fix_Flows_With_Rules_OnDate;
CREATE PROCEDURE yj2503.`Fix_Flows_With_Rules_OnDate`(
    IN p_date DATE,
    IN p_max_gap_sec INT -- 기본은 120을 권장; 호출 시 조절
)
BEGIN
/* Usage:
-- 기존과 동일한 2분 제한
CALL yj2503.Fix_Flows_With_Rules_OnDate('2025-07-09', 120);

-- 10분 제한
CALL yj2503.Fix_Flows_With_Rules_OnDate('2025-07-09', 600);

-- 예시처럼 5분·3분18초 간격도 채우고 싶다면 (하루 전체 채우기)
CALL yj2503.Fix_Flows_With_Rules_OnDate('2025-07-09', 999999);
*/

    DECLARE done INT DEFAULT 0;

    DECLARE v_rec DATETIME;
    DECLARE f1 DOUBLE; DECLARE f2 DOUBLE; DECLARE f3 DOUBLE; DECLARE f4 DOUBLE; DECLARE f5 DOUBLE;
    DECLARE af1 DOUBLE; DECLARE af2 DOUBLE; DECLARE af3 DOUBLE; DECLARE af4 DOUBLE; DECLARE af5 DOUBLE;
    DECLARE v_ec DOUBLE; DECLARE v_ph DOUBLE;

    DECLARE prev_rec DATETIME;
    DECLARE prev_f1 DOUBLE; DECLARE prev_f2 DOUBLE; DECLARE prev_f3 DOUBLE; DECLARE prev_f4 DOUBLE; DECLARE prev_f5 DOUBLE;
    DECLARE prev_af1 DOUBLE; DECLARE prev_af2 DOUBLE; DECLARE prev_af3 DOUBLE; DECLARE prev_af4 DOUBLE; DECLARE prev_af5 DOUBLE;
    DECLARE prev_ec DOUBLE;  DECLARE prev_ph DOUBLE;

    DECLARE use_prev TINYINT DEFAULT 0;
    DECLARE day_first_rec DATETIME;
    DECLARE table_first_rec DATETIME;

    DECLARE cur CURSOR FOR
        SELECT Rec, FLOW1, FLOW2, FLOW3, FLOW4, FLOW5,
               AFLOW1, AFLOW2, AFLOW3, AFLOW4, AFLOW5,
               EC, PH
          FROM t0188002
         WHERE DATE(Rec) = p_date
         ORDER BY Rec;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    -- 날짜 첫 Rec 및 테이블 첫 Rec
    SELECT MIN(Rec) INTO day_first_rec
      FROM t0188002
     WHERE DATE(Rec) = p_date;

    SELECT MIN(Rec) INTO table_first_rec
      FROM t0188002;

    -- prev 초기화
    SET prev_rec = NULL;
    SET prev_f1 = NULL; SET prev_f2 = NULL; SET prev_f3 = NULL; SET prev_f4 = NULL; SET prev_f5 = NULL;
    SET prev_af1 = NULL; SET prev_af2 = NULL; SET prev_af3 = NULL; SET prev_af4 = NULL; SET prev_af5 = NULL;
    SET prev_ec = NULL;  SET prev_ph = NULL;

    -- 날짜 첫 레코드 직전값 로드(테이블 첫 행이 아니면)
    IF day_first_rec IS NOT NULL AND day_first_rec <> table_first_rec THEN
        SELECT Rec, FLOW1, FLOW2, FLOW3, FLOW4, FLOW5,
               AFLOW1, AFLOW2, AFLOW3, AFLOW4, AFLOW5,
               EC, PH
          INTO prev_rec, prev_f1, prev_f2, prev_f3, prev_f4, prev_f5,
               prev_af1, prev_af2, prev_af3, prev_af4, prev_af5,
               prev_ec, prev_ph
          FROM t0188002
         WHERE Rec < day_first_rec
         ORDER BY Rec DESC
         LIMIT 1;
    END IF;

    -- 루프
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_rec, f1, f2, f3, f4, f5,
                          af1, af2, af3, af4, af5,
                          v_ec, v_ph;
        IF done = 1 THEN LEAVE read_loop; END IF;

        -- p_max_gap_sec 이내만 직전값 사용
        SET use_prev = 0;
        IF prev_rec IS NOT NULL
           AND TIMESTAMPDIFF(SECOND, prev_rec, v_rec) <= p_max_gap_sec THEN
            SET use_prev = 1;
        END IF;

        -- (1)(2) 비누적: 현재 NULL이고 use_prev=1이며 prev값 비NULL일 때만 prev로 대체
        IF use_prev = 1 AND f1 IS NULL AND prev_f1 IS NOT NULL THEN SET f1 = prev_f1; END IF;
        IF use_prev = 1 AND f2 IS NULL AND prev_f2 IS NOT NULL THEN SET f2 = prev_f2; END IF;
        IF use_prev = 1 AND f3 IS NULL AND prev_f3 IS NOT NULL THEN SET f3 = prev_f3; END IF;
        IF use_prev = 1 AND f4 IS NULL AND prev_f4 IS NOT NULL THEN SET f4 = prev_f4; END IF;
        IF use_prev = 1 AND f5 IS NULL AND prev_f5 IS NOT NULL THEN SET f5 = prev_f5; END IF;

        IF use_prev = 1 AND v_ec IS NULL AND prev_ec IS NOT NULL THEN SET v_ec = prev_ec; END IF;
        IF use_prev = 1 AND v_ph IS NULL AND prev_ph IS NOT NULL THEN SET v_ph = prev_ph; END IF;

        -- (3) 누적: use_prev=1이고 prev값 비NULL이며 (현재 NULL 또는 현재<직전) 이면 prev로 대체
        IF use_prev = 1 THEN
            IF prev_af1 IS NOT NULL AND (af1 IS NULL OR af1 < prev_af1) THEN SET af1 = prev_af1; END IF;
            IF prev_af2 IS NOT NULL AND (af2 IS NULL OR af2 < prev_af2) THEN SET af2 = prev_af2; END IF;
            IF prev_af3 IS NOT NULL AND (af3 IS NULL OR af3 < prev_af3) THEN SET af3 = prev_af3; END IF;
            IF prev_af4 IS NOT NULL AND (af4 IS NULL OR af4 < prev_af4) THEN SET af4 = prev_af4; END IF;
            IF prev_af5 IS NOT NULL AND (af5 IS NULL OR af5 < prev_af5) THEN SET af5 = prev_af5; END IF;
        END IF;

        UPDATE t0188002
           SET FLOW1  = f1,  FLOW2  = f2,  FLOW3  = f3,  FLOW4  = f4,  FLOW5  = f5,
               AFLOW1 = af1, AFLOW2 = af2, AFLOW3 = af3, AFLOW4 = af4, AFLOW5 = af5,
               EC     = v_ec, PH     = v_ph
         WHERE Rec = v_rec;

        -- 다음 prev 갱신(보정 후 값)
        SET prev_rec = v_rec;
        SET prev_f1 = f1;  SET prev_f2 = f2;  SET prev_f3 = f3;  SET prev_f4 = f4;  SET prev_f5 = f5;
        SET prev_af1 = af1; SET prev_af2 = af2; SET prev_af3 = af3; SET prev_af4 = af4; SET prev_af5 = af5;
        SET prev_ec = v_ec; SET prev_ph = v_ph;
    END LOOP;
    CLOSE cur;
END;

DROP PROCEDURE IF EXISTS yj2503.Fix_Temps_With_Rules_OnDate;
CREATE PROCEDURE yj2503.`Fix_Temps_With_Rules_OnDate`(
    IN input_date DATE,
    IN p_max_gap_sec INT
)
    SQL SECURITY INVOKER
proc_block: BEGIN
  /* Usage:
  -- 10분(600초) 이내일 때만 직전값으로 NULL 보정
  CALL yj2503.Fix_Temps_With_Rules_OnDate('2025-07-10', 600);

  */
    DECLARE cur_done INT DEFAULT 0;

    -- 현재 행
    DECLARE v_rec DATETIME;
    DECLARE v1 DOUBLE; DECLARE v2 DOUBLE; DECLARE v3 DOUBLE; DECLARE v4 DOUBLE; DECLARE v5 DOUBLE;
    DECLARE v6 DOUBLE; DECLARE v7 DOUBLE; DECLARE v8 DOUBLE; DECLARE v9 DOUBLE; DECLARE v10 DOUBLE;

    -- 직전(보정 후) 값
    DECLARE prev_rec DATETIME;
    DECLARE p1 DOUBLE; DECLARE p2 DOUBLE; DECLARE p3 DOUBLE; DECLARE p4 DOUBLE; DECLARE p5 DOUBLE;
    DECLARE p6 DOUBLE; DECLARE p7 DOUBLE; DECLARE p8 DOUBLE; DECLARE p9 DOUBLE; DECLARE p10 DOUBLE;

    DECLARE gap_sec INT;

    -- 당일 레코드 커서
    DECLARE cur CURSOR FOR
        SELECT Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5,
               TEMP6, TEMP7, TEMP8, TEMP9, TEMP10
          FROM t0188001
         WHERE DATE(Rec) = input_date
         ORDER BY Rec;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET cur_done = 1;

    OPEN cur;

    /* ----- 첫 행 처리 ----- */
    FETCH cur INTO v_rec, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10;
    IF cur_done = 1 THEN
        CLOSE cur;
        LEAVE proc_block;  -- 라벨 사용
    END IF;

    /* 첫 행의 직전 레코드(없으면 NULL들) - 단일 쿼리 */
    SELECT p.Rec, p.TEMP1, p.TEMP2, p.TEMP3, p.TEMP4, p.TEMP5,
           p.TEMP6, p.TEMP7, p.TEMP8, p.TEMP9, p.TEMP10
    INTO   prev_rec, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10
    FROM (SELECT 1) d
    LEFT JOIN (
      SELECT Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5,
             TEMP6, TEMP7, TEMP8, TEMP9, TEMP10
      FROM t0188001
      WHERE Rec < v_rec
      ORDER BY Rec DESC
      LIMIT 1
    ) AS p ON 1=1;

    IF prev_rec IS NOT NULL THEN
        SET gap_sec = TIMESTAMPDIFF(SECOND, prev_rec, v_rec);
        IF gap_sec <= p_max_gap_sec THEN
            SET v1  = IFNULL(v1 , p1);
            SET v2  = IFNULL(v2 , p2);
            SET v3  = IFNULL(v3 , p3);
            SET v4  = IFNULL(v4 , p4);
            SET v5  = IFNULL(v5 , p5);
            SET v6  = IFNULL(v6 , p6);
            SET v7  = IFNULL(v7 , p7);
            SET v8  = IFNULL(v8 , p8);
            SET v9  = IFNULL(v9 , p9);
            SET v10 = IFNULL(v10, p10);
        END IF;
    END IF;

    UPDATE t0188001
       SET TEMP1=v1, TEMP2=v2, TEMP3=v3, TEMP4=v4, TEMP5=v5,
           TEMP6=v6, TEMP7=v7, TEMP8=v8, TEMP9=v9, TEMP10=v10
     WHERE Rec=v_rec;

    -- 직전값 갱신(보정 후)
    SET prev_rec = v_rec;
    SET p1=v1; SET p2=v2; SET p3=v3; SET p4=v4; SET p5=v5;
    SET p6=v6; SET p7=v7; SET p8=v8; SET p9=v9; SET p10=v10;

    /* ----- 나머지 행 처리 ----- */
    read_loop: LOOP
        FETCH cur INTO v_rec, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10;
        IF cur_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET gap_sec = TIMESTAMPDIFF(SECOND, prev_rec, v_rec);

        IF gap_sec <= p_max_gap_sec THEN
            SET v1  = IFNULL(v1 , p1);
            SET v2  = IFNULL(v2 , p2);
            SET v3  = IFNULL(v3 , p3);
            SET v4  = IFNULL(v4 , p4);
            SET v5  = IFNULL(v5 , p5);
            SET v6  = IFNULL(v6 , p6);
            SET v7  = IFNULL(v7 , p7);
            SET v8  = IFNULL(v8 , p8);
            SET v9  = IFNULL(v9 , p9);
            SET v10 = IFNULL(v10, p10);
        END IF;

        UPDATE t0188001
           SET TEMP1=v1, TEMP2=v2, TEMP3=v3, TEMP4=v4, TEMP5=v5,
               TEMP6=v6, TEMP7=v7, TEMP8=v8, TEMP9=v9, TEMP10=v10
         WHERE Rec=v_rec;

        SET prev_rec = v_rec;
        SET p1=v1; SET p2=v2; SET p3=v3; SET p4=v4; SET p5=v5;
        SET p6=v6; SET p7=v7; SET p8=v8; SET p9=v9; SET p10=v10;
    END LOOP;

    CLOSE cur;
END;


DROP PROCEDURE IF EXISTS yj2503.InitElecSnapshot;
CREATE PROCEDURE yj2503.`InitElecSnapshot`(
  IN p_TblName  VARCHAR(255),
  IN p_UptoRec  DATETIME  -- NULL이면 테이블의 MAX(Rec)까지로 간주
)
proc_block: BEGIN
  DECLARE v_sql TEXT;
  DECLARE v_lastRec DATETIME;

  -- 존재/형식 검증
  IF p_TblName IS NULL OR p_TblName = '' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '테이블 이름은 비어 있을 수 없습니다';
  END IF;
  IF p_TblName NOT REGEXP '^[0-9A-Za-z_]+$' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '허용되지 않는 테이블명 형식';
  END IF;
  IF NOT EXISTS (
      SELECT 1 FROM information_schema.tables
      WHERE table_schema = DATABASE() AND table_name = p_TblName
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '지정한 테이블이 존재하지 않습니다';
  END IF;

  -- 1) 기준 시각: p_UptoRec 미지정 시 테이블의 최신 Rec 사용
  SET @sql := CONCAT(
    'SELECT MAX(Rec) INTO @mxRec FROM `', p_TblName, '` ',
    IF(p_UptoRec IS NULL, '', 'WHERE Rec < ?')
  );
  PREPARE s_mx FROM @sql;
  IF p_UptoRec IS NULL THEN EXECUTE s_mx; ELSE SET @p1 := p_UptoRec; EXECUTE s_mx USING @p1; END IF;
  DEALLOCATE PREPARE s_mx;

  SET v_lastRec := @mxRec;

  -- 데이터가 전혀 없으면 최소 행만 upsert 후 종료
  IF v_lastRec IS NULL THEN
    INSERT INTO LastElecSnapshot (TblName, LastRec)
    VALUES (p_TblName, NULL)
    ON DUPLICATE KEY UPDATE LastRec = VALUES(LastRec);
    LEAVE proc_block;
  END IF;

  -- 2) 직전값(=마지막 행 값) 읽기
  SET @sql := CONCAT(
    'SELECT ',
    'V1n,V2n,V3n, I1,I2,I3, Act1,Act2,Act3, Rec1,Rec2,Rec3, App1,App2,App3, ',
    'TotActEng, TotRecEng, TotAppEng ',
    'INTO @prV1n,@prV2n,@prV3n, @prI1,@prI2,@prI3, @prA1,@prA2,@prA3, ',
         '@prR1,@prR2,@prR3, @prP1,@prP2,@prP3, ',
         '@prTA,@prTR,@prTP ',
    'FROM `', p_TblName, '` WHERE Rec = ? LIMIT 1'
  );
  PREPARE s_prev FROM @sql; SET @p2 := v_lastRec; EXECUTE s_prev USING @p2; DEALLOCATE PREPARE s_prev;

  -- 3) 평균/개수 계산 (전압: 음수 제외, 나머지 허용) - 최신시각까지
  SET @sql := CONCAT(
    'SELECT ',
    'AVG(CASE WHEN V1n >= 0 THEN V1n END), COUNT(CASE WHEN V1n >= 0 THEN 1 END),',
    'AVG(CASE WHEN V2n >= 0 THEN V2n END), COUNT(CASE WHEN V2n >= 0 THEN 1 END),',
    'AVG(CASE WHEN V3n >= 0 THEN V3n END), COUNT(CASE WHEN V3n >= 0 THEN 1 END),',
    'AVG(I1), COUNT(I1), AVG(I2), COUNT(I2), AVG(I3), COUNT(I3),',
    'AVG(Act1), COUNT(Act1), AVG(Act2), COUNT(Act2), AVG(Act3), COUNT(Act3),',
    'AVG(Rec1), COUNT(Rec1), AVG(Rec2), COUNT(Rec2), AVG(Rec3), COUNT(Rec3),',
    'AVG(App1), COUNT(App1), AVG(App2), COUNT(App2), AVG(App3), COUNT(App3) ',
    'INTO ',
    '@avV1,@cnV1,@avV2,@cnV2,@avV3,@cnV3,',
    '@avI1,@cnI1,@avI2,@cnI2,@avI3,@cnI3,',
    '@avA1,@cnA1,@avA2,@cnA2,@avA3,@cnA3,',
    '@avR1,@cnR1,@avR2,@cnR2,@avR3,@cnR3,',
    '@avP1,@cnP1,@avP2,@cnP2,@avP3,@cnP3 ',
    'FROM `', p_TblName, '` WHERE Rec <= ?'
  );
  PREPARE s_avg FROM @sql; SET @p3 := v_lastRec; EXECUTE s_avg USING @p3; DEALLOCATE PREPARE s_avg;

  -- 4) 누적치 증분 평균/개수 (양의 Δ만, 최신시각까지)
  SET @sql := CONCAT(
    'SELECT ',
    'AVG(dAct), SUM(dAct IS NOT NULL), ',
    'AVG(dRec), SUM(dRec IS NOT NULL), ',
    'AVG(dApp), SUM(dApp IS NOT NULL) ',
    'INTO @avDA,@cnDA, @avDR,@cnDR, @avDP,@cnDP ',
    'FROM ( ',
    '  SELECT ',
    '    CASE WHEN @pA IS NULL OR TotActEng IS NULL THEN NULL ',
    '         ELSE GREATEST(TotActEng - @pA, 0) END AS dAct, ',
    '    CASE WHEN @pR IS NULL OR TotRecEng IS NULL THEN NULL ',
    '         ELSE GREATEST(TotRecEng - @pR, 0) END AS dRec, ',
    '    CASE WHEN @pP IS NULL OR TotAppEng IS NULL THEN NULL ',
    '         ELSE GREATEST(TotAppEng - @pP, 0) END AS dApp, ',
    '    @pA := TotActEng, @pR := TotRecEng, @pP := TotAppEng ',
    '  FROM `', p_TblName, '`, (SELECT @pA:=NULL, @pR:=NULL, @pP:=NULL) init ',
    '  WHERE Rec <= ? ORDER BY Rec ',
    ') z'
  );
  PREPARE s_davg FROM @sql; SET @p4 := v_lastRec; EXECUTE s_davg USING @p4; DEALLOCATE PREPARE s_davg;

  -- 5) UPSERT 스냅샷
  INSERT INTO LastElecSnapshot (
    TblName, LastRec,
    Prev_V1n,Prev_V2n,Prev_V3n,
    Prev_I1,Prev_I2,Prev_I3,
    Prev_Act1,Prev_Act2,Prev_Act3,
    Prev_Rec1,Prev_Rec2,Prev_Rec3,
    Prev_App1,Prev_App2,Prev_App3,
    Prev_TotActEng, Prev_TotRecEng, Prev_TotAppEng,

    Avg_V1n, Cnt_V1n, Avg_V2n, Cnt_V2n, Avg_V3n, Cnt_V3n,
    Avg_I1,  Cnt_I1,  Avg_I2,  Cnt_I2,  Avg_I3,  Cnt_I3,
    Avg_Act1, Cnt_Act1, Avg_Act2, Cnt_Act2, Avg_Act3, Cnt_Act3,
    Avg_Rec1, Cnt_Rec1, Avg_Rec2, Cnt_Rec2, Avg_Rec3, Cnt_Rec3,
    Avg_App1, Cnt_App1, Avg_App2, Cnt_App2, Avg_App3, Cnt_App3,

    AvgDA_TotActEng, CntDA_TotActEng,
    AvgDA_TotRecEng, CntDA_TotRecEng,
    AvgDA_TotAppEng, CntDA_TotAppEng
  ) VALUES (
    p_TblName, v_lastRec,
    @prV1n,@prV2n,@prV3n,
    @prI1,@prI2,@prI3,
    @prA1,@prA2,@prA3,
    @prR1,@prR2,@prR3,
    @prP1,@prP2,@prP3,
    @prTA,@prTR,@prTP,

    @avV1,@cnV1, @avV2,@cnV2, @avV3,@cnV3,
    @avI1,@cnI1, @avI2,@cnI2, @avI3,@cnI3,
    @avA1,@cnA1, @avA2,@cnA2, @avA3,@cnA3,
    @avR1,@cnR1, @avR2,@cnR2, @avR3,@cnR3,
    @avP1,@cnP1, @avP2,@cnP2, @avP3,@cnP3,

    @avDA,@cnDA, @avDR,@cnDR, @avDP,@cnDP
  )
  ON DUPLICATE KEY UPDATE
    LastRec = VALUES(LastRec),

    Prev_V1n = VALUES(Prev_V1n), Prev_V2n = VALUES(Prev_V2n), Prev_V3n = VALUES(Prev_V3n),
    Prev_I1  = VALUES(Prev_I1),  Prev_I2  = VALUES(Prev_I2),  Prev_I3  = VALUES(Prev_I3),
    Prev_Act1= VALUES(Prev_Act1),Prev_Act2= VALUES(Prev_Act2),Prev_Act3= VALUES(Prev_Act3),
    Prev_Rec1= VALUES(Prev_Rec1),Prev_Rec2= VALUES(Prev_Rec2),Prev_Rec3= VALUES(Prev_Rec3),
    Prev_App1= VALUES(Prev_App1),Prev_App2= VALUES(Prev_App2),Prev_App3= VALUES(Prev_App3),

    Prev_TotActEng = VALUES(Prev_TotActEng),
    Prev_TotRecEng = VALUES(Prev_TotRecEng),
    Prev_TotAppEng = VALUES(Prev_TotAppEng),

    Avg_V1n = VALUES(Avg_V1n), Cnt_V1n = VALUES(Cnt_V1n),
    Avg_V2n = VALUES(Avg_V2n), Cnt_V2n = VALUES(Cnt_V2n),
    Avg_V3n = VALUES(Avg_V3n), Cnt_V3n = VALUES(Cnt_V3n),

    Avg_I1  = VALUES(Avg_I1),  Cnt_I1  = VALUES(Cnt_I1),
    Avg_I2  = VALUES(Avg_I2),  Cnt_I2  = VALUES(Cnt_I2),
    Avg_I3  = VALUES(Avg_I3),  Cnt_I3  = VALUES(Cnt_I3),

    Avg_Act1 = VALUES(Avg_Act1), Cnt_Act1 = VALUES(Cnt_Act1),
    Avg_Act2 = VALUES(Avg_Act2), Cnt_Act2 = VALUES(Cnt_Act2),
    Avg_Act3 = VALUES(Avg_Act3), Cnt_Act3 = VALUES(Cnt_Act3),

    Avg_Rec1 = VALUES(Avg_Rec1), Cnt_Rec1 = VALUES(Cnt_Rec1),
    Avg_Rec2 = VALUES(Avg_Rec2), Cnt_Rec2 = VALUES(Cnt_Rec2),
    Avg_Rec3 = VALUES(Avg_Rec3), Cnt_Rec3 = VALUES(Cnt_Rec3),

    Avg_App1 = VALUES(Avg_App1), Cnt_App1 = VALUES(Cnt_App1),
    Avg_App2 = VALUES(Avg_App2), Cnt_App2 = VALUES(Cnt_App2),
    Avg_App3 = VALUES(Avg_App3), Cnt_App3 = VALUES(Cnt_App3),

    AvgDA_TotActEng = VALUES(AvgDA_TotActEng), CntDA_TotActEng = VALUES(CntDA_TotActEng),
    AvgDA_TotRecEng = VALUES(AvgDA_TotRecEng), CntDA_TotRecEng = VALUES(CntDA_TotRecEng),
    AvgDA_TotAppEng = VALUES(AvgDA_TotAppEng), CntDA_TotAppEng = VALUES(CntDA_TotAppEng);

END;

DROP PROCEDURE IF EXISTS yj2503.SaveElecData;
CREATE PROCEDURE yj2503.`SaveElecData`(
    IN p_TblName VARCHAR(255),
    IN p_Rec DATETIME,

    -- ====== TTPElec 전 컬럼 ======
    IN p_V1n FLOAT, IN p_V2n FLOAT, IN p_V3n FLOAT,
    IN p_I1  FLOAT, IN p_I2  FLOAT, IN p_I3  FLOAT,
    IN p_Act1 FLOAT, IN p_Act2 FLOAT, IN p_Act3 FLOAT,
    IN p_Rec1 FLOAT, IN p_Rec2 FLOAT, IN p_Rec3 FLOAT,
    IN p_App1 FLOAT, IN p_App2 FLOAT, IN p_App3 FLOAT,
    IN p_pf1  FLOAT, IN p_pf2  FLOAT, IN p_pf3  FLOAT,
    IN p_Ang1 FLOAT, IN p_Ang2 FLOAT, IN p_Ang3 FLOAT,
    IN p_V12  FLOAT, IN p_V23  FLOAT, IN p_V31  FLOAT,
    IN p_Freq FLOAT, IN p_TotAct FLOAT, IN p_TotRec FLOAT,
    IN p_TotApp FLOAT, IN p_TotPF FLOAT, IN p_TotAng FLOAT,
    IN p_SumI FLOAT, IN p_AvgVLN FLOAT, IN p_AvgVLL FLOAT,
    IN p_AvgI FLOAT, IN p_INeut FLOAT,
    IN p_ThdV1 FLOAT, IN p_ThdV2 FLOAT, IN p_ThdV3 FLOAT,
    IN p_ThdI1 FLOAT, IN p_ThdI2 FLOAT, IN p_ThdI3 FLOAT,
    IN p_ThdVAvg FLOAT, IN p_ThdIAvg FLOAT,
    IN p_TotActEng FLOAT, IN p_TotRecEng FLOAT, IN p_TotAppEng FLOAT
)
    SQL SECURITY INVOKER
proc_block: BEGIN
    -- 직전 레코드 시각/값
    DECLARE v_prevRec DATETIME;
    DECLARE v_prV1n DOUBLE; DECLARE v_prV2n DOUBLE; DECLARE v_prV3n DOUBLE;
    DECLARE v_prI1  DOUBLE; DECLARE v_prI2  DOUBLE; DECLARE v_prI3  DOUBLE;
    DECLARE v_prAct1 DOUBLE; DECLARE v_prAct2 DOUBLE; DECLARE v_prAct3 DOUBLE;
    DECLARE v_prRec1 DOUBLE; DECLARE v_prRec2 DOUBLE; DECLARE v_prRec3 DOUBLE;
    DECLARE v_prApp1 DOUBLE; DECLARE v_prApp2 DOUBLE; DECLARE v_prApp3 DOUBLE;
    DECLARE v_prTotActEng DOUBLE; DECLARE v_prTotRecEng DOUBLE; DECLARE v_prTotAppEng DOUBLE;

    -- 보정 결과
    DECLARE v_newV1n DOUBLE; DECLARE v_newV2n DOUBLE; DECLARE v_newV3n DOUBLE;
    DECLARE v_newI1  DOUBLE; DECLARE v_newI2  DOUBLE; DECLARE v_newI3  DOUBLE;
    DECLARE v_newAct1 DOUBLE; DECLARE v_newAct2 DOUBLE; DECLARE v_newAct3 DOUBLE;
    DECLARE v_newRec1 DOUBLE; DECLARE v_newRec2 DOUBLE; DECLARE v_newRec3 DOUBLE;
    DECLARE v_newApp1 DOUBLE; DECLARE v_newApp2 DOUBLE; DECLARE v_newApp3 DOUBLE;
    DECLARE v_newTotActEng DOUBLE; DECLARE v_newTotRecEng DOUBLE; DECLARE v_newTotAppEng DOUBLE;

    -- 보정 적용 가능 여부(직전~현재 2분 이내)
    DECLARE v_can_use_prev TINYINT(1) DEFAULT 0;

    -- 오류 시 롤백
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    /* 0) 테이블명 검증 */
    IF p_TblName IS NULL OR p_TblName = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '테이블 이름은 비어 있을 수 없습니다';
    END IF;
    IF p_TblName NOT REGEXP '^[0-9A-Za-z_]+$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '허용되지 않는 테이블명 형식';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = DATABASE() AND table_name = p_TblName
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '지정한 테이블이 존재하지 않습니다';
    END IF;

    START TRANSACTION;

    /* 1) 직전 레코드 1건 조회 (동적 SQL: 반드시 @sql 사용) */
    SET
      @prRec := NULL,
      @prV1n := NULL, @prV2n := NULL, @prV3n := NULL,
      @prI1  := NULL, @prI2  := NULL, @prI3  := NULL,
      @prAct1:= NULL, @prAct2:= NULL, @prAct3:= NULL,
      @prRec1:= NULL, @prRec2:= NULL, @prRec3:= NULL,
      @prApp1:= NULL, @prApp2:= NULL, @prApp3:= NULL,
      @prTotActEng := NULL, @prTotRecEng := NULL, @prTotAppEng := NULL;

    SET @sql := CONCAT(
      'SELECT Rec, ',
             'V1n, V2n, V3n, ',
             'I1, I2, I3, ',
             'Act1, Act2, Act3, ',
             'Rec1, Rec2, Rec3, ',
             'App1, App2, App3, ',
             'TotActEng, TotRecEng, TotAppEng ',
      'INTO @prRec, ',
           '@prV1n, @prV2n, @prV3n, ',
           '@prI1,  @prI2,  @prI3, ',
           '@prAct1,@prAct2,@prAct3, ',
           '@prRec1,@prRec2,@prRec3, ',
           '@prApp1,@prApp2,@prApp3, ',
           '@prTotActEng, @prTotRecEng, @prTotAppEng ',
      'FROM `', p_TblName, '` ',
      'WHERE Rec < ? ORDER BY Rec DESC LIMIT 1'
    );
    PREPARE s_prev FROM @sql;
    SET @p1 := p_Rec;
    EXECUTE s_prev USING @p1;
    DEALLOCATE PREPARE s_prev;

    SET v_prevRec      = @prRec;
    SET v_prV1n        = @prV1n;        SET v_prV2n        = @prV2n;        SET v_prV3n        = @prV3n;
    SET v_prI1         = @prI1;         SET v_prI2         = @prI2;         SET v_prI3         = @prI3;
    SET v_prAct1       = @prAct1;       SET v_prAct2       = @prAct2;       SET v_prAct3       = @prAct3;
    SET v_prRec1       = @prRec1;       SET v_prRec2       = @prRec2;       SET v_prRec3       = @prRec3;
    SET v_prApp1       = @prApp1;       SET v_prApp2       = @prApp2;       SET v_prApp3       = @prApp3;
    SET v_prTotActEng  = @prTotActEng;  SET v_prTotRecEng  = @prTotRecEng;  SET v_prTotAppEng  = @prTotAppEng;

    /* 2) 보정 적용 가능 여부: 직전레코드 존재 + 2분(<=120초) 이내 */
    IF v_prevRec IS NOT NULL AND TIMESTAMPDIFF(SECOND, v_prevRec, p_Rec) <= 120 THEN
        SET v_can_use_prev = 1;
    ELSE
        SET v_can_use_prev = 0;
    END IF;

    /* 3) 새 보정 규칙 적용 */
    -- 3-1) 순시치: (v_can_use_prev=1 AND 현재값 IS NULL) -> 직전값, 그 외 그대로
    SET v_newV1n = IF(v_can_use_prev=1 AND p_V1n IS NULL, v_prV1n, p_V1n);
    SET v_newV2n = IF(v_can_use_prev=1 AND p_V2n IS NULL, v_prV2n, p_V2n);
    SET v_newV3n = IF(v_can_use_prev=1 AND p_V3n IS NULL, v_prV3n, p_V3n);

    SET v_newI1  = IF(v_can_use_prev=1 AND p_I1  IS NULL, v_prI1 , p_I1 );
    SET v_newI2  = IF(v_can_use_prev=1 AND p_I2  IS NULL, v_prI2 , p_I2 );
    SET v_newI3  = IF(v_can_use_prev=1 AND p_I3  IS NULL, v_prI3 , p_I3 );

    SET v_newAct1= IF(v_can_use_prev=1 AND p_Act1 IS NULL, v_prAct1, p_Act1);
    SET v_newAct2= IF(v_can_use_prev=1 AND p_Act2 IS NULL, v_prAct2, p_Act2);
    SET v_newAct3= IF(v_can_use_prev=1 AND p_Act3 IS NULL, v_prAct3, p_Act3);

    SET v_newRec1= IF(v_can_use_prev=1 AND p_Rec1 IS NULL, v_prRec1, p_Rec1);
    SET v_newRec2= IF(v_can_use_prev=1 AND p_Rec2 IS NULL, v_prRec2, p_Rec2);
    SET v_newRec3= IF(v_can_use_prev=1 AND p_Rec3 IS NULL, v_prRec3, p_Rec3);

    SET v_newApp1= IF(v_can_use_prev=1 AND p_App1 IS NULL, v_prApp1, p_App1);
    SET v_newApp2= IF(v_can_use_prev=1 AND p_App2 IS NULL, v_prApp2, p_App2);
    SET v_newApp3= IF(v_can_use_prev=1 AND p_App3 IS NULL, v_prApp3, p_App3);

    -- 3-2) 누적치: (v_can_use_prev=1 AND 현재 NULL) -> 직전값
    --                (v_can_use_prev=1 AND 현재 < 직전) -> 직전값
    --                그 외 그대로
    SET v_newTotActEng = CASE
        WHEN v_can_use_prev=1 AND p_TotActEng IS NULL THEN v_prTotActEng
        WHEN v_can_use_prev=1 AND p_TotActEng IS NOT NULL AND v_prTotActEng IS NOT NULL AND p_TotActEng < v_prTotActEng THEN v_prTotActEng
        ELSE p_TotActEng END;

    SET v_newTotRecEng = CASE
        WHEN v_can_use_prev=1 AND p_TotRecEng IS NULL THEN v_prTotRecEng
        WHEN v_can_use_prev=1 AND p_TotRecEng IS NOT NULL AND v_prTotRecEng IS NOT NULL AND p_TotRecEng < v_prTotRecEng THEN v_prTotRecEng
        ELSE p_TotRecEng END;

    SET v_newTotAppEng = CASE
        WHEN v_can_use_prev=1 AND p_TotAppEng IS NULL THEN v_prTotAppEng
        WHEN v_can_use_prev=1 AND p_TotAppEng IS NOT NULL AND v_prTotAppEng IS NOT NULL AND p_TotAppEng < v_prTotAppEng THEN v_prTotAppEng
        ELSE p_TotAppEng END;

    /* 4) INSERT (동적 테이블명, 보정 결과 반영) */
    SET @sql := CONCAT(
      'INSERT INTO `', p_TblName, '` (',
      'Rec, V1n, V2n, V3n, I1, I2, I3, Act1, Act2, Act3, Rec1, Rec2, Rec3, ',
      'App1, App2, App3, pf1, pf2, pf3, Ang1, Ang2, Ang3, V12, V23, V31, ',
      'Freq, TotAct, TotRec, TotApp, TotPF, TotAng, SumI, AvgVLN, AvgVLL, ',
      'AvgI, INeut, ThdV1, ThdV2, ThdV3, ThdI1, ThdI2, ThdI3, ThdVAvg, ThdIAvg, ',
      'TotActEng, TotRecEng, TotAppEng) ',
      'VALUES (',
      '?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ',
      '?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ',
      '?, ?, ?, ?, ?, ?, ?, ?, ?, ',
      '?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ',
      '?, ?, ?)',
      ''  -- no-op, for clean CONCAT ending
    );

    -- 매핑 변수 설정
    SET @p_Rec  = p_Rec;

    SET @p_V1n  = v_newV1n;  SET @p_V2n  = v_newV2n;  SET @p_V3n  = v_newV3n;
    SET @p_I1   = v_newI1;   SET @p_I2   = v_newI2;   SET @p_I3   = v_newI3;

    SET @p_Act1 = v_newAct1; SET @p_Act2 = v_newAct2; SET @p_Act3 = v_newAct3;
    SET @p_Rec1 = v_newRec1; SET @p_Rec2 = v_newRec2; SET @p_Rec3 = v_newRec3;
    SET @p_App1 = v_newApp1; SET @p_App2 = v_newApp2; SET @p_App3 = v_newApp3;

    SET @p_pf1  = p_pf1;     SET @p_pf2  = p_pf2;     SET @p_pf3  = p_pf3;
    SET @p_Ang1 = p_Ang1;    SET @p_Ang2 = p_Ang2;    SET @p_Ang3 = p_Ang3;
    SET @p_V12  = p_V12;     SET @p_V23  = p_V23;     SET @p_V31  = p_V31;

    SET @p_Freq   = p_Freq;
    SET @p_TotAct = p_TotAct; SET @p_TotRec = p_TotRec;
    SET @p_TotApp = p_TotApp; SET @p_TotPF  = p_TotPF; SET @p_TotAng = p_TotAng;

    SET @p_SumI   = p_SumI;
    SET @p_AvgVLN = p_AvgVLN; SET @p_AvgVLL = p_AvgVLL;
    SET @p_AvgI   = p_AvgI;   SET @p_INeut  = p_INeut;

    SET @p_ThdV1 = p_ThdV1; SET @p_ThdV2 = p_ThdV2; SET @p_ThdV3 = p_ThdV3;
    SET @p_ThdI1 = p_ThdI1; SET @p_ThdI2 = p_ThdI2; SET @p_ThdI3 = p_ThdI3;
    SET @p_ThdVAvg = p_ThdVAvg; SET @p_ThdIAvg = p_ThdIAvg;

    SET @p_TotActEng = v_newTotActEng;
    SET @p_TotRecEng = v_newTotRecEng;
    SET @p_TotAppEng = v_newTotAppEng;

    PREPARE stmt FROM @sql;
    EXECUTE stmt USING
      @p_Rec,
      @p_V1n, @p_V2n, @p_V3n,
      @p_I1, @p_I2, @p_I3,
      @p_Act1, @p_Act2, @p_Act3,
      @p_Rec1, @p_Rec2, @p_Rec3,
      @p_App1, @p_App2, @p_App3,
      @p_pf1, @p_pf2, @p_pf3,
      @p_Ang1, @p_Ang2, @p_Ang3,
      @p_V12, @p_V23, @p_V31,
      @p_Freq, @p_TotAct, @p_TotRec, @p_TotApp, @p_TotPF, @p_TotAng,
      @p_SumI, @p_AvgVLN, @p_AvgVLL,
      @p_AvgI, @p_INeut,
      @p_ThdV1, @p_ThdV2, @p_ThdV3,
      @p_ThdI1, @p_ThdI2, @p_ThdI3,
      @p_ThdVAvg, @p_ThdIAvg,
      @p_TotActEng, @p_TotRecEng, @p_TotAppEng;
    DEALLOCATE PREPARE stmt;

    COMMIT;
END;

DROP PROCEDURE IF EXISTS yj2503.SaveFlowData;
CREATE PROCEDURE yj2503.`SaveFlowData`(
    IN p_TblName VARCHAR(255),
    IN p_Rec DATETIME,
    IN p_FLOW1  FLOAT, IN p_FLOW2  FLOAT, IN p_FLOW3  FLOAT, IN p_FLOW4  FLOAT, IN p_FLOW5  FLOAT,
    IN p_AFLOW1 FLOAT, IN p_AFLOW2 FLOAT, IN p_AFLOW3 FLOAT, IN p_AFLOW4 FLOAT, IN p_AFLOW5 FLOAT,
    IN p_EC     FLOAT, IN p_PH     FLOAT
)
    SQL SECURITY INVOKER
proc_block: BEGIN
    DECLARE v_prev_rec DATETIME;

    DECLARE v_prF1, v_prF2, v_prF3, v_prF4, v_prF5 DOUBLE;
    DECLARE v_prA1, v_prA2, v_prA3, v_prA4, v_prA5 DOUBLE;
    DECLARE v_prEC, v_prPH DOUBLE;

    DECLARE v_use_prev TINYINT DEFAULT 0;

    DECLARE v_newF1, v_newF2, v_newF3, v_newF4, v_newF5 DOUBLE;
    DECLARE v_newA1, v_newA2, v_newA3, v_newA4, v_newA5 DOUBLE;
    DECLARE v_newEC, v_newPH DOUBLE;

    -- 테이블명 검증
    IF p_TblName IS NULL OR p_TblName = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '테이블 이름은 비어 있을 수 없습니다';
    END IF;
    IF p_TblName NOT REGEXP '^[0-9A-Za-z_]+$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '허용되지 않는 테이블명 형식';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = DATABASE() AND table_name = p_TblName
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '지정한 테이블이 존재하지 않습니다';
    END IF;

    -- ===== 직전 레코드 조회 (INTO는 SELECT문 안에!) =====
    -- 먼저 사용자 변수 초기화(조회 실패 시 이전 값 잔존 방지)
    SET @prev_rec := NULL,
        @prF1 := NULL, @prF2 := NULL, @prF3 := NULL, @prF4 := NULL, @prF5 := NULL,
        @prA1 := NULL, @prA2 := NULL, @prA3 := NULL, @prA4 := NULL, @prA5 := NULL,
        @prEC := NULL, @prPH := NULL;

    SET @sql_prev := CONCAT(
        'SELECT Rec, Flow1, Flow2, Flow3, Flow4, Flow5, ',
               'AFlow1, AFlow2, AFlow3, AFlow4, AFlow5, EC, PH ',
        'INTO @prev_rec, ',
             '@prF1, @prF2, @prF3, @prF4, @prF5, ',
             '@prA1, @prA2, @prA3, @prA4, @prA5, ',
             '@prEC, @prPH ',
        'FROM `', p_TblName, '` ',
        'WHERE Rec < ? ',
        'ORDER BY Rec DESC LIMIT 1'
    );
    PREPARE s_prev FROM @sql_prev;
    SET @p1 := p_Rec;
    EXECUTE s_prev USING @p1;     -- <-- EXECUTE 뒤에 INTO 없음!
    DEALLOCATE PREPARE s_prev;

    -- 사용자 변수 → 지역 변수
    SET v_prev_rec := @prev_rec;
    SET v_prF1 := @prF1; SET v_prF2 := @prF2; SET v_prF3 := @prF3; SET v_prF4 := @prF4; SET v_prF5 := @prF5;
    SET v_prA1 := @prA1; SET v_prA2 := @prA2; SET v_prA3 := @prA3; SET v_prA4 := @prA4; SET v_prA5 := @prA5;
    SET v_prEC := @prEC; SET v_prPH := @prPH;

    -- ===== 직전값 사용 여부: 2분(120초) 이내만 허용 =====
    IF v_prev_rec IS NOT NULL AND TIMESTAMPDIFF(SECOND, v_prev_rec, p_Rec) <= 120 THEN
        SET v_use_prev := 1;
    END IF;

    -- ===== 최종값 산정 (규칙 3개만 적용) =====
    -- 1) 일반값: 현재가 NULL이고 v_use_prev=1이면 직전값, 아니면 현재 그대로
    SET v_newF1 := IF(v_use_prev=1 AND p_FLOW1 IS NULL, v_prF1, p_FLOW1);
    SET v_newF2 := IF(v_use_prev=1 AND p_FLOW2 IS NULL, v_prF2, p_FLOW2);
    SET v_newF3 := IF(v_use_prev=1 AND p_FLOW3 IS NULL, v_prF3, p_FLOW3);
    SET v_newF4 := IF(v_use_prev=1 AND p_FLOW4 IS NULL, v_prF4, p_FLOW4);
    SET v_newF5 := IF(v_use_prev=1 AND p_FLOW5 IS NULL, v_prF5, p_FLOW5);
    SET v_newEC := IF(v_use_prev=1 AND p_EC   IS NULL, v_prEC, p_EC);
    SET v_newPH := IF(v_use_prev=1 AND p_PH   IS NULL, v_prPH, p_PH);

    -- 2) 누적값: v_use_prev=1 이고 (현재 NULL 또는 현재<직전) 이면 직전값, 아니면 현재값
    SET v_newA1 := CASE WHEN v_use_prev=1 AND (p_AFLOW1 IS NULL OR (v_prA1 IS NOT NULL AND p_AFLOW1 < v_prA1)) THEN v_prA1 ELSE p_AFLOW1 END;
    SET v_newA2 := CASE WHEN v_use_prev=1 AND (p_AFLOW2 IS NULL OR (v_prA2 IS NOT NULL AND p_AFLOW2 < v_prA2)) THEN v_prA2 ELSE p_AFLOW2 END;
    SET v_newA3 := CASE WHEN v_use_prev=1 AND (p_AFLOW3 IS NULL OR (v_prA3 IS NOT NULL AND p_AFLOW3 < v_prA3)) THEN v_prA3 ELSE p_AFLOW3 END;
    SET v_newA4 := CASE WHEN v_use_prev=1 AND (p_AFLOW4 IS NULL OR (v_prA4 IS NOT NULL AND p_AFLOW4 < v_prA4)) THEN v_prA4 ELSE p_AFLOW4 END;
    SET v_newA5 := CASE WHEN v_use_prev=1 AND (p_AFLOW5 IS NULL OR (v_prA5 IS NOT NULL AND p_AFLOW5 < v_prA5)) THEN v_prA5 ELSE p_AFLOW5 END;

    -- ===== INSERT (동적) =====
    SET @sql_ins := CONCAT(
        'INSERT INTO `', p_TblName, '` (',
        'Rec, Flow1, Flow2, Flow3, Flow4, Flow5, ',
        'AFlow1, AFlow2, AFlow3, AFlow4, AFlow5, EC, PH) ',
        'VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)'
    );
    PREPARE s_ins FROM @sql_ins;

    SET @iRec := p_Rec;
    SET @iF1 := v_newF1; SET @iF2 := v_newF2; SET @iF3 := v_newF3; SET @iF4 := v_newF4; SET @iF5 := v_newF5;
    SET @iA1 := v_newA1; SET @iA2 := v_newA2; SET @iA3 := v_newA3; SET @iA4 := v_newA4; SET @iA5 := v_newA5;
    SET @iEC := v_newEC; SET @iPH := v_newPH;

    EXECUTE s_ins USING
        @iRec, @iF1, @iF2, @iF3, @iF4, @iF5,
        @iA1, @iA2, @iA3, @iA4, @iA5, @iEC, @iPH;

    DEALLOCATE PREPARE s_ins;
END;


DROP PROCEDURE IF EXISTS yj2503.SaveTempAndCalcCOP;
CREATE PROCEDURE yj2503.`SaveTempAndCalcCOP`(
    IN p_TblName VARCHAR(255),
    IN p_Rec DATETIME,
    IN p_TEMP1  FLOAT, IN p_TEMP2  FLOAT, IN p_TEMP3  FLOAT, IN p_TEMP4  FLOAT, IN p_TEMP5  FLOAT,
    IN p_TEMP6  FLOAT, IN p_TEMP7  FLOAT, IN p_TEMP8  FLOAT, IN p_TEMP9  FLOAT, IN p_TEMP10 FLOAT
)
    SQL SECURITY INVOKER
proc_block: BEGIN
    -- 오류시 롤백
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- 테이블명 검증
    IF p_TblName IS NULL OR p_TblName = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '테이블 이름은 비어 있을 수 없습니다';
    END IF;
    IF p_TblName NOT REGEXP '^[0-9A-Za-z_]+$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '허용되지 않는 테이블명 형식';
    END IF;
    IF NOT EXISTS (
        SELECT 1
          FROM information_schema.tables
         WHERE table_schema = DATABASE()
           AND table_name   = p_TblName
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '지정한 테이블이 존재하지 않습니다';
    END IF;

    START TRANSACTION;

    /* 1) 직전 레코드 읽기 */
    SET @prev_rec := NULL;
    SET @pr1 := NULL;  SET @pr2 := NULL;  SET @pr3 := NULL;  SET @pr4 := NULL;  SET @pr5 := NULL;
    SET @pr6 := NULL;  SET @pr7 := NULL;  SET @pr8 := NULL;  SET @pr9 := NULL;  SET @pr10 := NULL;

    SET @sql_prev := CONCAT(
        'SELECT Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5, TEMP6, TEMP7, TEMP8, TEMP9, TEMP10 ',
        'INTO @prev_rec, @pr1, @pr2, @pr3, @pr4, @pr5, @pr6, @pr7, @pr8, @pr9, @pr10 ',
        'FROM `', p_TblName, '` ',
        'WHERE Rec < ? ORDER BY Rec DESC LIMIT 1'
    );
    PREPARE s_prev FROM @sql_prev;
    SET @p_rec_param := p_Rec;
    EXECUTE s_prev USING @p_rec_param;
    DEALLOCATE PREPARE s_prev;

    /* 2) 현재가 NULL이면 직전값으로 대체(직전도 NULL이면 그대로 NULL) */
    SET @i1  := COALESCE(p_TEMP1 , @pr1);
    SET @i2  := COALESCE(p_TEMP2 , @pr2);
    SET @i3  := COALESCE(p_TEMP3 , @pr3);
    SET @i4  := COALESCE(p_TEMP4 , @pr4);
    SET @i5  := COALESCE(p_TEMP5 , @pr5);
    SET @i6  := COALESCE(p_TEMP6 , @pr6);
    SET @i7  := COALESCE(p_TEMP7 , @pr7);
    SET @i8  := COALESCE(p_TEMP8 , @pr8);
    SET @i9  := COALESCE(p_TEMP9 , @pr9);
    SET @i10 := COALESCE(p_TEMP10, @pr10);

    /* 3) INSERT */
    SET @sql_ins := CONCAT(
        'INSERT INTO `', p_TblName, '` ',
        '(Rec, TEMP1, TEMP2, TEMP3, TEMP4, TEMP5, TEMP6, TEMP7, TEMP8, TEMP9, TEMP10) ',
        'VALUES (?,?,?,?,?,?,?,?,?,?,?)'
    );
    PREPARE s_ins FROM @sql_ins;
    SET @p_Rec := p_Rec;
    EXECUTE s_ins USING
        @p_Rec, @i1, @i2, @i3, @i4, @i5, @i6, @i7, @i8, @i9, @i10;
    DEALLOCATE PREPARE s_ins;

    /* 4) Heat/COP 계산 호출 (동일 스키마에 존재한다고 가정) */
    CALL Calc_Heat_COP_ByRec10(p_Rec);

    COMMIT;
END;

DROP PROCEDURE IF EXISTS yj2503.SummarizeDayEnergy;
CREATE PROCEDURE yj2503.`SummarizeDayEnergy`(
    IN p_src VARCHAR(64),   -- 예: 't0102001'
    IN p_day DATE           -- 예: '2025-08-28'
)
BEGIN
  /* 세션 문자셋/콜레이션을 utf8로 고정 */
  SET NAMES utf8 COLLATE utf8_general_ci;
  SET collation_connection = 'utf8_general_ci';

  /* 동적 SQL에 들어갈 값들도 utf8로 통일 */
  SET @p_src := CONVERT(p_src USING utf8) COLLATE utf8_general_ci;
  SET @dst   := CONCAT(@p_src, '_day');
  SET @q_day := QUOTE(DATE(p_day));

  /* 동적 SQL 생성 (콜레이션 지정 없이, 위에서 세션/유저변수만 통일) */
  SET @sql := CONCAT(
  'INSERT INTO ', @dst, '
     (day,e_kwh,p_avg_kw_obs,p_avg_kw_24h,p_min_kw,p_max_kw,
      valid_samples,valid_span_s,coverage_ratio,max_gap_s,reset_events,note)
   SELECT
     d.day,
     d.e_kwh,
     CASE WHEN d.valid_span_s>0
          THEN d.e_kwh/(d.valid_span_s/3600.0) ELSE NULL END AS p_avg_kw_obs,
     d.e_kwh/24.0 AS p_avg_kw_24h,
     d.p_min_kw, d.p_max_kw,
     d.valid_samples,
     d.valid_span_s,
     CASE WHEN d.valid_span_s IS NULL THEN NULL ELSE d.valid_span_s/86400.0 END AS coverage_ratio,
     d.max_gap_s,
     d.reset_events,
     d.note
   FROM (
     SELECT
       ', QUOTE(p_day), ' AS day,
       IFNULL(base.valid_samples,0)                   AS valid_samples,
       base.p_min_kw,
       base.p_max_kw,
       IFNULL(base.valid_span_s,0)                    AS valid_span_s,

       /* 최대 공백(초) */
       IFNULL((
         SELECT MAX(gap_s) FROM (
           SELECT
             @pr := IF(@d<>DATE(Rec), NULL, @pr) AS _r1,
             @d  := DATE(Rec) AS _r2,
             TIMESTAMPDIFF(SECOND, @pr, Rec) AS gap_s,
             @pr := Rec AS _u
           FROM (SELECT Rec FROM ', p_src, '
                 WHERE DATE(Rec)=', QUOTE(p_day), ' AND TotAct IS NOT NULL
                 ORDER BY Rec) q
           CROSS JOIN (SELECT @pr:=NULL, @d:=NULL) vars
         ) gaps
       ), 0) AS max_gap_s,

       /* 에너지(kWh): 양수 Δ 합산 */
       IFNULL((
         SELECT SUM(GREATEST(delta_eng,0))
         FROM (
           SELECT
             t.Rec,
             CASE WHEN @prev_day = ', QUOTE(p_day), '
                  THEN t.TotActEng - @prev_eng
                  ELSE NULL END AS delta_eng,
             (@prev_eng := t.TotActEng) AS _u1,
             (@prev_day := ', QUOTE(p_day), ') AS _u2
           FROM (SELECT Rec, TotActEng
                 FROM ', p_src, '
                 WHERE DATE(Rec)=', QUOTE(p_day), ' AND TotActEng IS NOT NULL
                 ORDER BY Rec) t
           CROSS JOIN (SELECT @prev_eng:=NULL, @prev_day:=NULL) v
         ) z
       ), 0) AS e_kwh,

       /* 리셋(음수 Δ) 카운트 */
       IFNULL((
         SELECT SUM(CASE WHEN delta_eng < 0 THEN 1 ELSE 0 END)
         FROM (
           SELECT
             t.Rec,
             CASE WHEN @prev_day2 = ', QUOTE(p_day), '
                  THEN t.TotActEng - @prev_eng2
                  ELSE NULL END AS delta_eng,
             (@prev_eng2 := t.TotActEng) AS _u1,
             (@prev_day2 := ', QUOTE(p_day), ') AS _u2
           FROM (SELECT Rec, TotActEng
                 FROM ', p_src, '
                 WHERE DATE(Rec)=', QUOTE(p_day), ' AND TotActEng IS NOT NULL
                 ORDER BY Rec) t
           CROSS JOIN (SELECT @prev_eng2:=NULL, @prev_day2:=NULL) v2
         ) z2
       ), 0) AS reset_events,

       CASE WHEN IFNULL(base.valid_samples,0)=0 THEN ''no data'' ELSE NULL END AS note

     FROM (
       SELECT
         COUNT(*) AS valid_samples,
         MIN(TotAct) AS p_min_kw,
         MAX(TotAct) AS p_max_kw,
         TIMESTAMPDIFF(SECOND, MIN(Rec), MAX(Rec)) AS valid_span_s
       FROM ', p_src, '
       WHERE DATE(Rec)=', QUOTE(p_day), '
         AND TotAct IS NOT NULL
         AND TotActEng IS NOT NULL
     ) base
   ) d
   ON DUPLICATE KEY UPDATE
     e_kwh=VALUES(e_kwh),
     p_avg_kw_obs=VALUES(p_avg_kw_obs),
     p_avg_kw_24h=VALUES(p_avg_kw_24h),
     p_min_kw=VALUES(p_min_kw),
     p_max_kw=VALUES(p_max_kw),
     valid_samples=VALUES(valid_samples),
     valid_span_s=VALUES(valid_span_s),
     coverage_ratio=VALUES(coverage_ratio),
     max_gap_s=VALUES(max_gap_s),
     reset_events=VALUES(reset_events),
     note=VALUES(note),
     updated_at=CURRENT_TIMESTAMP;'
  );

  PREPARE stmt FROM @sql;
  EXECUTE stmt;
  DEALLOCATE PREPARE stmt;
END;

DROP PROCEDURE IF EXISTS yj2503.SummarizeDayEnergyRange;
CREATE PROCEDURE yj2503.`SummarizeDayEnergyRange`(
    IN p_src  VARCHAR(64),   -- 예: 't0102001'
    IN p_from DATE,          -- 포함 (>=)
    IN p_to   DATE           -- 제외 (<)  ← [p_from, p_to) 형태 권장
)
BEGIN
  DECLARE d DATE;
  SET d = p_from;

  range_loop: LOOP
    IF d >= p_to THEN
      LEAVE range_loop;
    END IF;

    CALL SummarizeDayEnergy(p_src, d);
    SET d = DATE_ADD(d, INTERVAL 1 DAY);
  END LOOP;
END;

DROP PROCEDURE IF EXISTS yj2503.SummarizeHourEnergy;
CREATE PROCEDURE yj2503.`SummarizeHourEnergy`(
    IN p_src VARCHAR(64),   -- 원본 테이블 (예: 't0102001')
    IN p_hour DATETIME      -- 대상 시각 (예: '2025-08-28 13:00:00')
)
BEGIN
-- 시간요약 저장 프로시저 (UpSert 방식)
-- 데이터가 없으면 INSERT를 건너뛰도록 수정.
  DECLARE v_data_exists INT DEFAULT 0;
  
  SET NAMES utf8 COLLATE utf8_general_ci;
  SET collation_connection = 'utf8_general_ci';

  SET @p_src := CONVERT(p_src USING utf8) COLLATE utf8_general_ci;
  SET @dst := CONCAT(@p_src, '_hour');

  -- 데이터 존재 여부 확인
  SET @sql_check := CONCAT(
    'SELECT COUNT(*) INTO @v_data_exists
     FROM ', @p_src, '
     WHERE Rec >= ', QUOTE(p_hour), ' AND Rec < DATE_ADD(', QUOTE(p_hour), ', INTERVAL 1 HOUR)
       AND TotAct IS NOT NULL AND TotActEng IS NOT NULL'
  );
  PREPARE stmt_check FROM @sql_check;
  EXECUTE stmt_check;
  SET v_data_exists = @v_data_exists;
  DEALLOCATE PREPARE stmt_check;

  -- 데이터가 있으면 요약 수행
  IF v_data_exists > 0 THEN
    SET @sql := CONCAT(
    'INSERT INTO ', @dst, '
       (hour, e_kwh, p_avg_kw_60m, p_avg_kw_obs, p_min_kw, p_max_kw,
        valid_samples, valid_span_s, coverage_ratio, max_gap_s, reset_events, note)
     SELECT
       d.hour,
       d.e_kwh,
       d.e_kwh AS p_avg_kw_60m,
       CASE WHEN d.valid_span_s > 0
            THEN d.e_kwh / (d.valid_span_s / 3600.0) ELSE NULL END AS p_avg_kw_obs,
       d.p_min_kw,
       d.p_max_kw,
       d.valid_samples,
       d.valid_span_s,
       CASE WHEN d.valid_span_s IS NULL THEN NULL ELSE d.valid_span_s / 3600.0 END AS coverage_ratio,
       d.max_gap_s,
       d.reset_events,
       d.note
     FROM (
       SELECT
         ', QUOTE(p_hour), ' AS hour,
         IFNULL(base.valid_samples, 0) AS valid_samples,
         base.p_min_kw,
         base.p_max_kw,
         IFNULL(base.valid_span_s, 0) AS valid_span_s,
         IFNULL((
           SELECT MAX(gap_s)
           FROM (
             SELECT TIMESTAMPDIFF(SECOND, @prev, Rec) AS gap_s,
                    @prev := Rec
             FROM ', @p_src, '
             CROSS JOIN (SELECT @prev := NULL) vars
             WHERE Rec >= ', QUOTE(p_hour), ' AND Rec < DATE_ADD(', QUOTE(p_hour), ', INTERVAL 1 HOUR)
               AND TotAct IS NOT NULL
               ORDER BY Rec
           ) gaps
           WHERE gap_s IS NOT NULL
         ), 0) AS max_gap_s,
         IFNULL((
           SELECT SUM(GREATEST(delta_eng, 0))
           FROM (
             SELECT
               t.Rec,
               CASE WHEN @prev_hour = ', QUOTE(p_hour), '
                    THEN t.TotActEng - @prev_eng
                    ELSE NULL END AS delta_eng,
               @prev_eng := t.TotActEng,
               @prev_hour := ', QUOTE(p_hour), '
             FROM (SELECT Rec, TotActEng
                   FROM ', @p_src, '
                   WHERE Rec >= ', QUOTE(p_hour), ' AND Rec < DATE_ADD(', QUOTE(p_hour), ', INTERVAL 1 HOUR)
                   AND TotActEng IS NOT NULL
                   ORDER BY Rec) t
             CROSS JOIN (SELECT @prev_eng := NULL, @prev_hour := NULL) v
           ) z
         ), 0) AS e_kwh,
         IFNULL((
           SELECT SUM(CASE WHEN delta_eng < 0 THEN 1 ELSE 0 END)
           FROM (
             SELECT
               t.Rec,
               CASE WHEN @prev_hour2 = ', QUOTE(p_hour), '
                    THEN t.TotActEng - @prev_eng2
                    ELSE NULL END AS delta_eng,
               @prev_eng2 := t.TotActEng,
               @prev_hour2 := ', QUOTE(p_hour), '
             FROM (SELECT Rec, TotActEng
                   FROM ', @p_src, '
                   WHERE Rec >= ', QUOTE(p_hour), ' AND Rec < DATE_ADD(', QUOTE(p_hour), ', INTERVAL 1 HOUR)
                   AND TotActEng IS NOT NULL
                   ORDER BY Rec) t
             CROSS JOIN (SELECT @prev_eng2 := NULL, @prev_hour2 := NULL) v2
           ) z2
         ), 0) AS reset_events,
         CASE WHEN IFNULL(base.valid_samples, 0) = 0 THEN ''no data'' ELSE NULL END AS note
       FROM (
         SELECT
           COUNT(*) AS valid_samples,
           MIN(TotAct) AS p_min_kw,
           MAX(TotAct) AS p_max_kw,
           TIMESTAMPDIFF(SECOND, MIN(Rec), MAX(Rec)) AS valid_span_s
         FROM ', @p_src, '
         WHERE Rec >= ', QUOTE(p_hour), ' AND Rec < DATE_ADD(', QUOTE(p_hour), ', INTERVAL 1 HOUR)
           AND TotAct IS NOT NULL AND TotActEng IS NOT NULL
       ) base
     ) d
     ON DUPLICATE KEY UPDATE
       e_kwh = VALUES(e_kwh),
       p_avg_kw_60m = VALUES(p_avg_kw_60m),
       p_avg_kw_obs = VALUES(p_avg_kw_obs),
       p_min_kw = VALUES(p_min_kw),
       p_max_kw = VALUES(p_max_kw),
       valid_samples = VALUES(valid_samples),
       valid_span_s = VALUES(valid_span_s),
       coverage_ratio = VALUES(coverage_ratio),
       max_gap_s = VALUES(max_gap_s),
       reset_events = VALUES(reset_events),
       note = VALUES(note),
       updated_at = CURRENT_TIMESTAMP;'
    );

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
    
    -- 일 요약 호출
    CALL yj2503.SummarizeDayEnergy(p_src, DATE(p_hour)); 
    
  END IF;
END;

DROP PROCEDURE IF EXISTS yj2503.SummarizeHours_ByRange;
CREATE PROCEDURE yj2503.`SummarizeHours_ByRange`(
    IN p_src       VARCHAR(64),  -- 예: 't0102003'
    IN p_start_day DATE,         -- 예: '2025-07-09'
    IN p_end_day   DATE          -- 예: CURDATE()
)
BEGIN
  DECLARE v_day DATE;

  -- 유효성 검사: 종료일이 시작일보다 빠른 경우 에러 발생
  IF p_end_day < p_start_day THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'p_end_day must be >= p_start_day';
  END IF;

  SET v_day = p_start_day;
  WHILE v_day <= p_end_day DO
    CALL yj2503.SummarizeHours_OneDate(p_src, v_day);
    SET v_day = DATE_ADD(v_day, INTERVAL 1 DAY);
  END WHILE;
END;

DROP PROCEDURE IF EXISTS yj2503.SummarizeHours_OneDate;
CREATE PROCEDURE yj2503.`SummarizeHours_OneDate`(
    IN p_src  VARCHAR(64),  -- 예: 't0102003'
    IN p_day  DATE          -- 예: '2025-07-09'
)
BEGIN
  DECLARE v_h INT DEFAULT 0;
  DECLARE v_hour DATETIME;

  WHILE v_h <= 23 DO
    SET v_hour = STR_TO_DATE(CONCAT(DATE_FORMAT(p_day, '%Y-%m-%d'),' ',LPAD(v_h,2,'0'),':00:00'), '%Y-%m-%d %H:%i:%s');
    CALL yj2503.SummarizeHourEnergy(p_src, v_hour);
    SET v_h = v_h + 1;
  END WHILE;
END;

DROP PROCEDURE IF EXISTS yj2503.UpdateRecordToNull;
CREATE PROCEDURE yj2503.`UpdateRecordToNull`(
    IN tableName VARCHAR(64),
    IN recTimestamp TIMESTAMP
)
BEGIN
    SET @sql = CONCAT('UPDATE ', tableName, ' SET ',
        'V1n = NULL, ',
        'V2n = NULL, ',
        'V3n = NULL, ',
        'I1 = NULL, ',
        'I2 = NULL, ',
        'I3 = NULL, ',
        'Act1 = NULL, ',
        'Act2 = NULL, ',
        'Act3 = NULL, ',
        'Rec1 = NULL, ',
        'Rec2 = NULL, ',
        'Rec3 = NULL, ',
        'App1 = NULL, ',
        'App2 = NULL, ',
        'App3 = NULL, ',
        'pf1 = NULL, ',
        'pf2 = NULL, ',
        'pf3 = NULL, ',
        'Ang1 = NULL, ',
        'Ang2 = NULL, ',
        'Ang3 = NULL, ',
        'V12 = NULL, ',
        'V23 = NULL, ',
        'V31 = NULL, ',
        'Freq = NULL, ',
        'TotAct = NULL, ',
        'TotRec = NULL, ',
        'TotApp = NULL, ',
        'TotPF = NULL, ',
        'TotAng = NULL, ',
        'SumI = NULL, ',
        'AvgVLN = NULL, ',
        'AvgVLL = NULL, ',
        'AvgI = NULL, ',
        'INeut = NULL, ',
        'ThdV1 = NULL, ',
        'ThdV2 = NULL, ',
        'ThdV3 = NULL, ',
        'ThdI1 = NULL, ',
        'ThdI2 = NULL, ',
        'ThdI3 = NULL, ',
        'ThdVAvg = NULL, ',
        'ThdIAvg = NULL, ',
        'TotActEng = NULL, ',
        'TotRecEng = NULL, ',
        'TotAppEng = NULL ',
        'WHERE Rec = ?');

    PREPARE stmt FROM @sql;
    SET @rec = recTimestamp;
    EXECUTE stmt USING @rec;
    DEALLOCATE PREPARE stmt;
END;













