select * from t0102001 order by rec desc limit 20;

select * from t0188002 where flow1 < 100  and flow1 <> 0 order by rec;

select * from t0188002 where rec <= '2025-07-10 11:28:01' order by rec;
update t0188002 set flow1 = null  where rec <= '2025-07-10 11:28:01';

update t0188002 set flow2 = null, flow3 = null, flow4 = null, flow5 = null, 
aflow1 = null, aflow2 = null, aflow3 = null, aflow4 = null, aflow5 = null 
where rec <= '2025-07-10 11:28:01';

select max(flow1),max(flow2), max(flow3), max(flow4),max(flow5) from t0188002;

select * from t0188002 where flow2 = 1.03665E+08;
update t0188002 set flow2 = null where flow2 = 1.03665E+08;

select * from t0188002 where flow3 = 3.18551E+08;
update t0188002 set flow3 = null where flow3 = 3.18551E+08;

SELECT *
FROM t0188002
WHERE flow3 = (SELECT MAX(flow3) FROM t0188002);


SELECT * FROM t0188001 WHERE temp1 = 0 order by rec;
update t0188001 set temp1 = null WHERE temp1 = 0;

SELECT * FROM t0188001 WHERE temp3 = 0 order by rec;

