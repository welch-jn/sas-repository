/* cap input rows for the captured run */
options obs=100;
/* stand-in for the DB2 warehouse table and the Snowflake library, so the balance query runs on local data */
%let SasDateCurr=21184;
libname IGRP "." ;
libname snow "." ;
data IGRP.SETTLEMENT_ACCRUAL;
  length PRODUCT_NM_TX $20 SETL_PROG_CUST_NM $20 CUST_CONTR_NR $8 AGREEMENT_SETL_NR $8;
  input CUST_CONTR_NR $ SETL_PROG_CUST_NM $ AGREEMENT_SETL_NR $ PRODUCT_NM_TX & $20.
        DCF_NO_BEG_BAL_AT DCF_PAY_BEG_BAL_AT PCF_BEG_BAL_AT CFR_BEG_BAL_AT RFRSH_DT :yymmdd10.;
  format RFRSH_DT yymmdd10.;
  datalines;
C100 CFR_PLAN A1 Credit Life  100 50 25 10 2018-12-31
C100 CFR_PLAN A1 Credit Life  200 60 35 20 2018-12-31
C200 STD_PLAN A2 Credit Disability  300 70 45 30 2018-12-31
C300 CFR_PLAN A3 Debt Protection  400 80 55 40 2018-12-31
C400 STD_PLAN A4 Debt Protection  500 90 65 50 2018-12-31
C500 STD_PLAN A5 Auto Warranty  600 10 75 60 2018-12-31
;
run;
data snow.CFR_DCF_PCFBALANCES_STAGE_CLONE;
  length AcctgYearQtr $8 CUST_CONTR_NR $8 SETL_PROG_CUST_NM $20 AGREEMENT_SETL_NR $8;
  length DCF_NoPayUp DCF_PayUp PCF_Balance CFR_Balance 8; format RFRSH_DT yymmdd10.; length RFRSH_DT 8;
  stop;
run;
