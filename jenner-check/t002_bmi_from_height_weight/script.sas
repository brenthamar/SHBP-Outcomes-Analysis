
*BMI RISK MEASURE;

*714,996 RECORDS - HEIGHT AND WEIGHT;
proc sql;
create table SHBP_HT_WT_records as
select distinct GUID, CustomerId, MemberUniqueId, TestName, TestResultValue, UnitOfMeasure,
       input(DateOfService, anydtdte24.) as DOS format=mmddyy10.,
	   year(calculated DOS) as year
from SHBP2.Shbp_lab_14_18
where TestName = 'HEIGHT'
or TestName = 'WEIGHT'
order by calculated DOS
;
quit;




Data SHBP_HT_WT_records2 (keep=GUID DOS TestName TestResultValue year);
set SHBP_HT_WT_records;
run;

*RECORD COUNT, 714,996 TO 713,521;
proc sort nodupkey data=SHBP_HT_WT_records2 out=SHBP_HT_WT_records2_dedup;
by GUID DOS TestName;
run;



*TRANSPOSE TABLE TO GET DATA INTO PROPER FORMAT;
proc transpose data=SHBP_HT_WT_records2_dedup out=SHBP_HT_WT_records2_dedup_trans;
by GUID DOS year;
id TestName;
var TestResultValue;
run;



*PRODUCE BMI VALUE USING EQUATION;
Data SHBP_BMI;
set SHBP_HT_WT_records2_dedup_trans (drop = _name_);

BMI = (weight/(height*height))*703;

BMI2 = round(BMI,.1);

format BMI 4.1;

run;

****************************************************************;
*GET FIRST AND LAST SYSTOLIC TOTAL CHOLESTEROL READINGS;

proc sort data=SHBP_BMI;
by GUID DOS;
run;
