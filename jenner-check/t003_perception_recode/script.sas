
*SMOKING RISK MEASURE CODING;


*PULL 'PERCEPTI0N OF HEALTH' RISK RECORDS FROM REALAGE AND THE WBA;

*RealAge; *130,315 RECORDS;
proc sql;
create table PERCEPT_RealAge as
select customer, guid, fact_id, fact_value,
       valid_from_date, valid_to_date, 
       input(valid_from_date, anydtdte24.) as from_date format=mmddyy10.,
	   year(calculated from_date) as year
from SHBP2.Shbp_realage
where fact_id = 20508
order by guid, from_date 
;
quit;


*THIS PRODUCES COUNT, AND ALSO FORMATS DATE CORRECTLY, AND PRODUCES A 'YEAR' VARIABLE;
*WBA; *482,431 RECORDS;
proc sql;
create table PERCEPT_WBA as
select guid, asmnt_question_id, response_text, response_date,
       input(response_date, anydtdte24.) as response_date2 format=mmddyy10.,
	   year(calculated response_date2) as year
from SHBP2.WBA_Guid_workaround_2
where asmnt_question_id = 6844297340
;
quit;

*******************************************************************************************;

*GET DISTINCT FACT_VALUES AND RESPONSE_TEXTS FROM THE 2 DIFFERENT TABLES;
*RECODE NEEDED VARIABLE NAMES AND RESPONSES, SO THAT TABLES CAN BE MERGED TOGETHER;

proc sql;
create table percept_RealAge_reponses as
select distinct fact_value
from PERCEPT_RealAge;
quit;


proc sql;
create table percept_WBA_reponses as
select distinct response_text
from PERCEPT_WBA;
quit;

proc freq data=PERCEPT_RealAge;
table fact_value;
title 'Realage Responses for PERCEPTION OF HEALTH';
quit;

proc freq data=PERCEPT_WBA;
table response_text;
title 'WBA Responses for PERCEPTION OF HEALTH';
quit;

/* RealAge: fact_values 

excellent  
fair  
good   
poor  
veryGood 

 
WBA: Response Texts
Excellent 
Fair 
Good 
Poor 
Very Good 

*/


Data PERCEPT_RealAge_recode1;
set PERCEPT_RealAge;
if fact_value = 'excellent' then fact_value = 'Excellent';
if fact_value = 'veryGood' then fact_value = 'Very Good';
if fact_value = 'good ' then fact_value = 'Good';
if fact_value = 'fair' then fact_value = 'Fair';
if fact_value = 'poor' then fact_value = 'Poor';
run;


proc freq data=PERCEPT_RealAge_recode1;
table fact_value;
run;

proc freq data=PERCEPT_WBA;
table response_text;
run;


Data PERCEPT_RealAge_recode2 (rename =  (fact_id=asmnt_question_id fact_value=response_text from_date=response_date2)) ;
set PERCEPT_RealAge_recode1;
run;

proc freq data=PERCEPT_RealAge_recode2;
table year;
run;
 
