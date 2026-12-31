options obs=100; /* cap input rows for the captured run */

libname SHBP2 '.';

data SHBP2.Shbp_realage;
 length customer $4 guid $8 fact_id 8 fact_value $12 valid_from_date $12 valid_to_date $12;
 infile datalines dsd;
 input customer $ guid $ fact_id fact_value $ valid_from_date $ valid_to_date $;
 datalines;
C1,0000,20508,excellent,2015-03-01,2099-12-31
C1,0001,20508,veryGood,2016-04-02,2099-12-31
C1,0002,20508,good ,2017-05-03,2099-12-31
C1,0003,20508,fair,2018-06-04,2099-12-31
C1,0004,20508,poor,2019-07-05,2099-12-31
C1,0005,20508,good ,2016-01-09,2099-12-31
C1,0006,20508,excellent,2015-03-01,2099-12-31
C1,0007,20508,veryGood,2016-04-02,2099-12-31
C1,0008,20508,good ,2017-05-03,2099-12-31
C1,0009,20508,fair,2018-06-04,2099-12-31
C1,0010,20508,poor,2019-07-05,2099-12-31
C1,0011,20508,good ,2016-01-09,2099-12-31
C1,9999,11111,other,2016-01-01,2099-12-31
;
run;

data SHBP2.WBA_Guid_workaround_2;
 length guid $8 asmnt_question_id 8 response_text $12 response_date $12;
 infile datalines dsd;
 input guid $ asmnt_question_id response_text $ response_date $;
 datalines;
W000,6844297340,Excellent,2015-02-01
W001,6844297340,Very Good,2016-02-02
W002,6844297340,Good,2017-02-03
W003,6844297340,Fair,2018-02-04
W004,6844297340,Poor,2018-08-05
W999,1,Other,2016-01-01
;
run;
