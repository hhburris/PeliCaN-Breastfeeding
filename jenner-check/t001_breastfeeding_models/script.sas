/** STUDY: PeliCaN
	PROGRAM: Dataset generation
	PROGRAMMER: RACHEL LEDYARD
	PI: HEATHER BURRIS, Lorelei Baumann
	DATE STARTED: 12/19/24
	THIS PROGRAM IS FOR: Analysis for PeliCaN breastfeeding study

	Jenner compatibility bundle: the original script reads
	peli_bf.pelican_breastfeeding_cleaned via a libname pointing at a
	network share (W:\Pelican\Breastfeeding\Data). That dataset is the
	output of PeliCaN_breastfeeding_data_clean_20251107.sas. Here it is
	replaced with a small inline mock dataset carrying the same columns
	the modeling step actually reads (studyid, race_cat,
	randomization_group, age_bfs_days, bf_6mo, primiparous). Everything
	from "creating dummy variables for analysis" onward is unmodified.
*/

data analysis_input;
	input studyid race_cat randomization_group age_bfs_days bf_6mo primiparous;
	datalines;
1 1 1 145 0 1
2 5 2 210 1 0
3 2 1 190 1 1
4 1 2 260 1 0
5 5 1 130 0 1
6 3 2 175 0 0
7 1 1 220 1 1
8 2 2 300 1 0
9 5 1 110 0 1
10 1 2 240 1 0
11 3 1 165 0 1
12 2 2 280 1 0
13 5 1 195 1 1
14 1 1 120 0 0
15 4 2 250 1 1
16 2 1 205 1 0
17 5 2 160 0 1
18 1 1 275 1 0
19 3 2 140 0 1
20 5 1 230 1 0
;
run;

/*creating dummy variables for analysis*/
data analysis ;
	set analysis_input ;

	if race_cat =1 then nhb = 1 ;
	else nhb = 0 ;

	if randomization_group = 1 then intervention = 1 ;
	else intervention = 0 ;

	if age_bfs_days ne . and age_bfs_days lt 200 then age_young = 1 ;
	else age_young = 0 ;
run ;

/*MODELING*/
*M0;
PROC GENMOD descending data=analysis;
	MODEL bf_6mo = intervention /DIST=bin LINK=log;
	ESTIMATE 'Intervention' intervention 1/EXP;
RUN;


*M1a;
PROC GENMOD descending data=analysis;
	MODEL bf_6mo = intervention primiparous /DIST=bin LINK=log;
	ESTIMATE 'Intervention' intervention 1/EXP;
	ESTIMATE 'Nulliparous' primiparous 1/EXP;
RUN;

*M1b;
PROC GENMOD descending data=analysis;
	MODEL bf_6mo = intervention age_bfs_days /DIST=bin LINK=log;
	ESTIMATE 'Intervention' intervention 1/EXP;
	ESTIMATE 'Age at time of survey' age_bfs_days 1/EXP;
RUN;

*M2;
PROC GENMOD descending data=analysis;
	MODEL bf_6mo = intervention primiparous age_bfs_days /DIST=bin LINK=log;
	ESTIMATE 'Intervention' intervention 1/EXP;
	ESTIMATE 'Nulliparous' primiparous 1/EXP;
	ESTIMATE 'Age at time of survey' age_bfs_days 1/EXP;
RUN;
