/** STUDY: PeliCaN
	PROGRAM: Dataset generation 
	PROGRAMMER: RACHEL LEDYARD
	PI: HEATHER BURRIS, Lorelei Baumann
	DATE STARTED: 12/19/24
	THIS PROGRAM IS FOR: Analysis for PeliCaN breastfeeding study
*/

libname peli_bf 'W:\Pelican\Breastfeeding\Data';

/*creating dummy variables for analysis*/
data analysis ;
	set peli_bf.pelican_breastfeeding_cleaned ;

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
