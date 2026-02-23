
select * from t0102001 order by rec limit 10;
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-09', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-10', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-11', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-12', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-13', 0);

CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-14', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-15', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-16', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-17', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-18', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-19', 0);
CALL Calc_COP_Hourly_For_Date('t0188001','t0188002','t0102001','2025-07-20', 0);

select * from thourcop order by rec;
select * from thourcop where cop <> cop_row order by rec;
