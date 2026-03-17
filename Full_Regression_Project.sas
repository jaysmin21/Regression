/*****************************************************************************************
BS 805 Final Project
Author: Jay Sminchak
Date: 2025
*****************************************************************************************/
libname project "/home/u64140125/805/Project";
*****************************************************************
			Cohort study with 2 exams years apart
	 			- Predicting change in BMI over time
*****************************************************************;

/****************Reading in Data Files******************/
filename in1 "/home/u64140125/805/Project/final25a1.txt";
filename in2 "/home/u64140125/805/Project/final25a2.txt";

/*******************Format Logic******************************/
proc format;
VALUE SEX1F 1="Male" 2="Female"; /*For Original SEX Codes*/
VALUE SEX2F 0="Male" 1="Female"; /*For Analysis SEX Codes*/
VALUE EXAMF 0="Baseline" 1="Follow-up"; /*Exam coding for final long Dataset*/
/*************************************************************/

data baseline; /*baseline exam results*/
	infile in1 missover;
	input #1 ID SEX /*Line 1 of file contains ID & SEX*/
	  #2 AGE BMI CIGS SMOKER DIABETES DIABP SYSBP; /*Line 2 of file contains the rest*/

	 	SEX=SEX-1;	/*Re-coding SEX variable for easier potential regression analysis*/
	    format SEX SEX2f.;
run;
proc print data=baseline (obs=10);run;


data follow_up; /*Follow-up exam results*/
	infile in2 missover;
	input ID AGE_f BMI_f CIGS_f SMOKER_f DIABETES_f DIABP_f SYSBP_f;
run;
proc print data=follow_up (obs=10);
run;

/*******************************************************/
/**************Creating Data for Analysis***************/
/*******************************************************/
proc sort data=baseline;
	by id;
run;
proc sort data=follow_up;
	by id;
run;

DATA DATA;
	MERGE BASELINE (IN=BASE) FOLLOW_UP (IN=INFUP);
	BY ID;
		IF (INFUP=1) THEN FUP_COMPLETE=1; /*Flag if subject completed follow-up exam*/
		ELSE FUP_COMPLETE=0;
RUN;
proc print data=data (obs=10);
run;



/*** Analysis data set with difference variables from baseline to follow-up ***/
DATA project.Analysis;
SET data;
	
	ARRAY base (6) BMI CIGS SMOKER DIABETES DIABP SYSBP;
	ARRAY follow (6) BMI_f CIGS_f SMOKER_f DIABETES_f DIABP_f SYSBP_f;
	ARRAY diff (6) BMI_Diff CIGS_Diff SMOKER_Diff DIABETES_Diff DIABP_Diff SYSBP_Diff;
		
		DO i = 1 TO 6;
			diff(i)=follow(i)-base(i);
		end;
	drop i; 
run;
PROC PRINT DATA=PROJECT.ANALYSIS (OBS=10);RUN;


/****Reporting how many changed smoking status between tests****/
TITLE "Subjects Who Changed Smoking Status";
PROC FREQ DATA=PROJECT.ANALYSIS;
	WHERE FUP_COMPLETE=1 AND SMOKER_DIFF NE 0;	/*0 indicates no change in smoking status*/
		TABLE SMOKER_DIFF;
RUN;

/****Comparing baseline BMI between those who completed follow-up and those who did not****/
TITLE "Baseline BMI Comparison Between Subjects who Completed Follow-Up and Those who Did Not";
PROC TTEST DATA=PROJECT.ANALYSIS;
	CLASS FUP_COMPLETE;
	VAR BMI;
RUN;



/****************Descriptive Statistics******************/

********************
*******By SEX*******
********************;
PROC SORT DATA=PROJECT.ANALYSIS; BY SEX; RUN;
ODS SELECT PLOTS;/*Checking for normality of continuous variables*/
PROC UNIVARIATE DATA=PROJECT.ANALYSIS PLOTS;
	BY SEX;
		VAR  AGE BMI CIGS DIABP SYSBP;
RUN;QUIT;
ODS SELECT ALL;
/*Continuous descriptions*/
PROC MEANS DATA=PROJECT.ANALYSIS N MEAN CLM MEDIAN Q1 Q3 NDEC=2;
	BY SEX;
		VAR AGE BMI CIGS DIABP SYSBP SEX;
RUN;

/*Categorical Frequencies*/
PROC FREQ DATA=PROJECT.ANALYSIS;
	BY SEX;
		TABLES DIABETES SMOKER;
RUN;

*******************************
*****Baseline to Follow-Up*****
*******************************;
ODS SELECT PLOTS;/*Checking for normality of continuous variables*/
PROC UNIVARIATE DATA=PROJECT.ANALYSIS PLOTS;
		VAR  AGE BMI CIGS DIABP SYSBP;
RUN;QUIT;
ODS SELECT ALL;

ODS SELECT PLOTS;/*Checking for normality of continuous variables*/
PROC UNIVARIATE DATA=PROJECT.ANALYSIS PLOTS; WHERE FUP_COMPLETE=1;
		VAR  AGE_f BMI_f CIGS_f DIABP_f SYSBP_f;
RUN;QUIT;
ODS SELECT ALL;


**At Baseline**;
/*Continuous descriptions*/
TITLE "Descriptive Statistics at Baseline";
PROC MEANS DATA=project.Analysis N MEAN CLM MEDIAN Q1 Q3 NDEC=2;
		VAR AGE BMI CIGS DIABP SYSBP SEX;
RUN;

/*Categorical Frequencies*/
PROC FREQ DATA=project.Analysis;
	TABLES DIABETES SMOKER SEX;
RUN;

**At Follow_up**;
/*Continuous descriptions*/
TITLE "Descriptive Statistics at Follow-Up";
PROC MEANS DATA=project.Analysis N MEAN CLM MEDIAN Q1 Q3 NDEC=2;
		WHERE FUP_COMPLETE = 1;
		VAR AGE_f BMI_f CIGS_f DIABP_f SYSBP_f;
RUN;

/*Categorical Frequencies*/
PROC FREQ DATA=project.Analysis;
	WHERE FUP_COMPLETE=1;
	TABLES DIABETES_F SMOKER_F SEX;
RUN;


/****************Testing Models with BMI Difference as the Outcome******************/	
TITLE "Regression Model and Collinearity Diagnostics for Baseline Variables";
PROC REG DATA=PROJECT.ANALYSIS; WHERE FUP_COMPLETE=1;
	MODEL BMI_DIFF = SEX AGE BMI CIGS SMOKER DIABETES DIABP SYSBP/TOL VIF COLLIN;
RUN;

PROC REG DATA=PROJECT.ANALYSIS; WHERE FUP_COMPLETE=1;
	MODEL BMI_DIFF = SEX AGE BMI CIGS SMOKER DIABETES DIABP/TOL VIF COLLIN;
RUN;

PROC REG DATA=PROJECT.ANALYSIS; WHERE FUP_COMPLETE=1;
	MODEL BMI_DIFF = SEX AGE BMI CIGS SMOKER DIABETES SYSBP/TOL VIF COLLIN;
RUN;



/****************Finding Best Fit Model Including CIGS and SMOKER******************/	
TITLE "Best Fit Model Predicting BMI Difference With Smoking Status and Cigarettes Included";
PROC REG DATA=PROJECT.ANALYSIS;
	MODEL BMI_DIFF=CIGS SMOKER SEX AGE BMI DIABETES DIABP SYSBP/SELECTION=ADJRSQ CP AIC BIC BEST=10 include=2;
RUN;
PROC GLMSELECT DATA=PROJECT.ANALYSIS PLOTS=ALL;
	MODEL BMI_DIFF=CIGS SMOKER SEX AGE BMI DIABETES DIABP SYSBP/SELECTION=LASSO (STOP=NONE CHOOSE=CP);
RUN;

/****************Part 5 - Testing Effect Modification of SEX on AGE, BMI Difference as the Outcome******************/
TITLE "Predicting BMI Difference from Change Variables";
TITLE2 "Age*Sex Interaction";
PROC GLM DATA=PROJECT.ANALYSIS;
	CLASS SEX SMOKER_DIFF DIABETES_DIFF;
		MODEL BMI_DIFF=AGE|SEX CIGS_Diff SMOKER_Diff DIABETES_Diff DIABP_Diff SYSBP_Diff/SOLUTION;
		LSMEANS SMOKER_DIFF/ pdiff stderr adjust=tukey;
RUN;

*****************
Stratified by SEX
*****************;
PROC SORT DATA=PROJECT.ANALYSIS; BY SEX; RUN;
TITLE2 "Stratified by SEX";
PROC GLM DATA=PROJECT.ANALYSIS;
	BY SEX;
	CLASS SMOKER_DIFF DIABETES_DIFF (REF="0");
		MODEL BMI_DIFF=AGE CIGS_Diff SMOKER_Diff DIABETES_Diff DIABP_Diff SYSBP_Diff/SOLUTION;
		LSMEANS SMOKER_DIFF DIABETES_DIFF/ pdiff stderr adjust=tukey;
RUN;

/****************Creating Simplified Dataset w/ 2 Records per ID******************/
PROC SORT DATA=PROJECT.ANALYSIS;BY ID; RUN;
DATA PROJECT.LONG;
	SET PROJECT.ANALYSIS;
		
		SEX=SEX+1;	/*Re-establishing original SEX codes - 1=Male, 2=Female*/
		FORMAT SEX;	/*Removing SEX format*/
		FORMAT EXAM EXAMF.;
		
	ARRAY BMIS(2) BMI BMI_F;
	ARRAY AGES(2) AGE AGE_F;
	ARRAY CIG(2) CIGS CIGS_F;
	ARRAY SMOKERS(2) SMOKER SMOKER_F;
	ARRAY DIABS(2) DIABETES DIABETES_F;
	ARRAY SYSBPS(2) SYSBP SYSBP_F;
	ARRAY DIABPS(2) DIABP DIABP_F;
		
	DO i = 1 TO 2;
			EXAM=i-1;
			BMI=BMIS(i);
			AGE=AGES(i);
			CIGS=CIG(i);
			SMOKER=SMOKERS(i);
			DIABETES=DIABS(i);
			SYSBP=SYSBPS(i);
			DIABP=DIABPS(i);
			
		IF EXAM=1 AND FUP_COMPLETE=0 THEN DELETE;	/*Removes 2nd record if no follow-up data*/
		IF EXAM=1 AND SMOKER_DIFF=-1 THEN SMOKER=2;	/*If subject quit smoking by follow-up -> SMOKER=2*/
		OUTPUT;
	END;
 KEEP ID SEX EXAM BMI AGE CIGS SMOKER DIABETES SYSBP DIABP FUP_COMPLETE;
 RUN;
 PROC PRINT DATA=PROJECT.LONG (OBS=30);RUN;