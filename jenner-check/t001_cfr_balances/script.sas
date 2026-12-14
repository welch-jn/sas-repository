PROC SQL;
	CREATE TABLE WORK.CFRandDCFandPCFBalances as
		SELECT 
			put(&SasDateCurr.,yyq.) as AcctgYearQtr,
/*			'2017Q1',*/
			CUST_CONTR_NR, 
			SETL_PROG_CUST_NM, 
/*			AGREEMENT_PLAN_NR,*/
			AGREEMENT_SETL_NR,
			Sum(DCF_NO_BEG_BAL_AT) AS DCF_NoPayUp, 
			Sum(DCF_PAY_BEG_BAL_AT) AS DCF_PayUp, 
			Sum(PCF_BEG_BAL_AT) AS PCF_Balance, 
			Sum(CFR_BEG_BAL_AT) AS CFR_Balance, 
			RFRSH_DT
		FROM 
		IGRP.SETTLEMENT_ACCRUAL
		WHERE 
		((TRIM(UPPER(PRODUCT_NM_TX))="CREDIT LIFE" Or TRIM(UPPER(PRODUCT_NM_TX))="CREDIT DISABILITY" Or TRIM(UPPER(PRODUCT_NM_TX))="DEBT PROTECTION"
			AND SETL_PROG_CUST_NM Like "%CFR%")
		OR
		(TRIM(UPPER(PRODUCT_NM_TX))="CREDIT LIFE" Or TRIM(UPPER(PRODUCT_NM_TX))="CREDIT DISABILITY")
		)
		GROUP BY CUST_CONTR_NR, AGREEMENT_SETL_NR, SETL_PROG_CUST_NM, RFRSH_DT	
;
QUIT;

/* -------------------------------------------------------------------- */
/* Put the current date in YYYYQ format into a variable                 */
/* -------------------------------------------------------------------- */
%macro ExtractCurrentYrQtr(rownum=1, VarName1=Acctg_Yr_Qtr);
	data _null_;
		set WORK.CFRandDCFandPCFBalances(obs=&rownum. firstobs=&rownum. keep = &VarName1.);	
		call symputx('AcctgYrQtr', &VarName1., "G");
	    stop;
	run;
%mend ExtractCurrentYrQtr;

%ExtractCurrentYrQtr(rownum=1, VarName1=AcctgYearQtr)

%put &AcctgYrQtr.;
%let AcctgYrQtr=%unquote(%str(%'&AcctgYrQtr%'));
%put &AcctgYrQtr.;


proc sql;

/*	 This command will copy new CFR balances from the SAS table to the Snowflake table */
/*   A clone version of the Snowflake table is used in DVLP SAS code                   */
	insert into snow.CFR_DCF_PCFBALANCES_STAGE_CLONE
		select * from work.CFRandDCFandPCFBalances; 

quit;
proc print data=snow.CFR_DCF_PCFBALANCES_STAGE_CLONE; run;
