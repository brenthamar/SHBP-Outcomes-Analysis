*BLOOD PRESSURE RISK MEASURE;

*714,884 RECORDS PULLED - SYSTOLIC OR DIASTOLIC BP;
proc sql;
create table SHBP_BP_records as
select distinct GUID, CustomerId, MemberUniqueId, TestName, TestResultValue, UnitOfMeasure,
       input(DateOfService, anydtdte24.) as DOS format=mmddyy10.,
	   year(calculated DOS) as year
from SHBP2.Shbp_lab_14_18
where TestName = 'BPDIA'
or TestName = 'BPSYS'
order by calculated DOS
;
quit;

****************************************************************;
*GET FIRST AND LAST SYSTOLIC BP READINGS;
Data systolic1;
set SHBP_BP_records;

if TestName = 'BPSYS';

proc sort data=systolic1;
by GUID DOS;
run;

*154,511 RECORDS;
Data systolic_first;
set systolic1;
by guid;
if first.guid;
run;

*154,511 RECORDS;
Data systolic_last;
set systolic1;
by guid;
if last.guid;
run;

*98,405 RECORDS;
proc sql;
create table SYSTOLIC_first_last as
select 	a.guid, 
		a.TestName,
		a.DOS as Date_First,
		a.Year as Year_First,
		input(a.TestResultValue, 5.) as Sys_First,
		0 as Risk_First,
		b.DOS as Date_Last,
		b.Year as Year_Last,
		input(b.TestResultValue, 5.) as Sys_Last,
		0 as Risk_Last
from systolic_first a inner join systolic_last b
on a.guid = b.guid
where a.DOS <> b.DOS;
quit;


*****************************************************************;
*GET FIRST AND LAST DIASTOLIC BP READINGS;

Data diastolic1;
set SHBP_BP_records;

if TestName = 'BPDIA';

proc sort data=diastolic1;
by GUID DOS;
run;

*154,504 RECORDS;
Data diastolic_first;
set diastolic1;
by guid;
if first.guid;
run;

*154,504 RECORDS;
Data diastolic_last;
set diastolic1;
by guid;
if last.guid;
run;

*98,415 RECORDS;
proc sql;
create table DIASTOLIC_first_last as
select 	a.guid, a.guid*1 as Guid_num,
		a.TestName,
		a.DOS as Date_First,
		a.Year as Year_First,
		input(a.TestResultValue, 5.)as Dias_First,
		0 as Risk_First,
		b.DOS as Date_Last,
		b.Year as Year_Last,
		input(b.TestResultValue, 5.) as Dias_Last,
		0 as Risk_Last
from diastolic_first a inner join diastolic_last b
on a.guid = b.guid
where a.DOS <> b.DOS;
quit;

*****************************************************************;
*BRING SYSTOLIC AND DIASTOLIC READINGS TOGETHER;

*97,761 RECORDS;
proc sql;
create table bp_summary1 as
select a.Guid, a.date_first, a.Year_first, a.Sys_first, b.Dias_first, a.Risk_First,
               a.date_last, a.Year_last, a.Sys_last, b.Dias_last, a.Risk_Last  
from SYSTOLIC_first_last a, DIASTOLIC_first_last b
where a.Guid = b.Guid
and a.Date_First = b.Date_First
and a.Date_Last = b.Date_Last
and a.year_first <> a.year_last
;
quit;


proc sql;
select count(distinct guid) as member_count
from bp_summary1
;
quit;

*RECORDS ARE FROM 2014 TO 2018, SO NO RECORDS IN 2019 THAT HAVE TO BE DELETED;
proc freq data=bp_summary1;
table Year_first Year_last;
run;
