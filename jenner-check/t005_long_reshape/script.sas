/*****************************************************************************************
BS 805 Final Project  -- Author: Jay Sminchak
Data prep from Full_Regression_Project.sas (external file reads replaced with a
small mock cohort so the bundle is self-contained; author's logic unchanged).
*****************************************************************************************/

/*******************Format Logic******************************/
proc format;
VALUE SEX1F 1="Male" 2="Female"; /*For Original SEX Codes*/
VALUE SEX2F 0="Male" 1="Female"; /*For Analysis SEX Codes*/
VALUE EXAMF 0="Baseline" 1="Follow-up"; /*Exam coding for final long Dataset*/
/*************************************************************/

data baseline; /*baseline exam results*/
	infile datalines missover;
	input #1 ID SEX /*Line 1 of file contains ID & SEX*/
	  #2 AGE BMI CIGS SMOKER DIABETES DIABP SYSBP; /*Line 2 of file contains the rest*/

	 	SEX=SEX-1;	/*Re-coding SEX variable for easier potential regression analysis*/
	    format SEX SEX2f.;
datalines;
1001 1
31 33.1 5 1 0 68 147
1002 1
65 22.8 20 1 0 88 137
1003 1
43 37.2 15 1 0 65 124
1004 1
65 24.6 15 1 1 72 145
1005 2
47 27.6 15 1 0 83 122
1006 1
40 27.8 10 1 1 74 143
1007 2
34 23.0 15 1 0 91 125
1008 2
39 24.0 5 1 1 94 116
1009 2
35 33.4 0 0 0 100 110
1010 2
63 23.8 0 0 0 94 148
1011 1
46 37.5 0 0 1 66 155
1012 1
50 28.3 0 0 0 79 115
1013 1
38 31.5 0 0 0 93 155
1014 2
58 36.1 25 1 0 75 114
1015 1
44 20.3 0 0 0 64 132
1016 2
56 22.6 0 0 0 82 127
1017 2
36 23.7 5 1 1 88 108
1018 1
33 31.4 0 0 0 75 110
1019 2
30 37.7 10 1 0 78 127
1020 1
33 30.1 0 0 0 92 105
1021 1
34 31.8 5 1 0 67 160
1022 1
32 30.8 20 1 1 96 133
1023 2
38 31.8 10 1 0 80 159
1024 1
62 24.0 15 1 0 75 123
1025 2
36 36.8 0 0 0 67 156
1026 2
43 32.1 10 1 1 91 116
1027 1
35 31.1 10 1 0 60 121
1028 1
39 29.4 15 1 1 95 109
1029 1
45 31.7 15 1 1 86 139
1030 1
41 33.0 15 1 0 75 117
1031 2
52 24.8 5 1 0 61 142
1032 2
64 25.3 0 0 0 76 111
1033 2
57 30.5 0 0 0 96 112
1034 2
34 37.0 15 1 1 80 142
1035 2
65 21.4 20 1 0 71 139
1036 2
59 27.4 5 1 1 90 150
1037 1
35 24.4 15 1 0 75 143
1038 2
42 32.6 20 1 0 85 115
1039 1
63 27.8 5 1 0 89 108
1040 2
40 33.1 25 1 0 76 148
;
run;

data follow_up; /*Follow-up exam results*/
	infile datalines missover;
	input ID AGE_f BMI_f CIGS_f SMOKER_f DIABETES_f DIABP_f SYSBP_f;
datalines;
1001 35 34.6 0 0 0 66 144
1002 69 25.4 0 0 0 90 135
1003 49 38.8 15 1 0 60 126
1004 70 27.2 15 1 1 71 138
1005 53 29.8 15 1 0 80 129
1006 44 27.2 0 0 1 76 145
1008 46 27.4 5 1 1 93 110
1009 42 35.0 0 0 0 104 119
1010 69 22.5 0 0 0 91 152
1011 51 36.4 0 0 1 63 162
1012 54 26.8 0 0 0 73 122
1013 43 35.1 0 0 0 94 157
1014 62 37.6 0 0 0 67 106
1015 51 19.6 0 0 0 71 129
1016 60 24.6 0 0 0 75 129
1017 42 24.5 5 1 1 82 112
1018 40 30.7 0 0 0 68 105
1019 37 36.6 0 0 0 71 127
1022 38 30.0 20 1 1 95 131
1023 42 29.9 10 1 1 75 151
1024 69 27.0 15 1 1 83 113
1025 41 36.4 0 0 1 65 168
1027 41 30.1 10 1 0 52 114
1028 43 29.2 15 1 1 88 110
1029 50 34.9 15 1 1 83 142
1030 45 33.3 0 0 0 74 113
1031 58 24.5 0 0 0 64 152
1032 70 23.5 0 0 1 81 112
1033 64 28.5 0 0 1 94 113
1034 40 38.0 15 1 1 82 144
1035 72 22.7 0 0 0 69 142
1037 40 23.3 0 0 0 69 147
1038 46 36.0 20 1 0 90 112
1039 69 31.5 5 1 1 97 111
1040 46 35.7 25 1 0 76 152
;
run;

proc sort data=baseline; by id; run;
proc sort data=follow_up; by id; run;

DATA DATA;
	MERGE BASELINE (IN=BASE) FOLLOW_UP (IN=INFUP);
	BY ID;
		IF (INFUP=1) THEN FUP_COMPLETE=1; /*Flag if subject completed follow-up exam*/
		ELSE FUP_COMPLETE=0;
RUN;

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
