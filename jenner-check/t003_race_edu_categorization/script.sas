/** STUDY: PeliCaN
	PROGRAM: Dataset generation
	PROGRAMMER: RACHEL LEDYARD
	PI: HEATHER BURRIS, Lorelei Baumann
	DATE STARTED: 11/27/24
	THIS PROGRAM IS FOR: Creating and cleaning dataset for PeliCaN breastfeeding study

	Jenner compatibility bundle: this is the "Cleaning variables from
	REDCap format to Table 1 format" block from
	PeliCaN_breastfeeding_data_clean_20251107.sas. The original
	Pcl5_demo3 input is assembled earlier in that script from several
	merged REDCap CSV exports; here it is replaced with a small inline
	mock dataset carrying the raw REDCap fields this block actually
	reads (the demo_ethn___1-7 checkbox fields, hispanic_ethni,
	demo_highest_grade_level, demo_relat_stat, gen_info_infant_quantity,
	sr_parity, sr_num_pptb, birthmode_max, infant_sex_max, ga_calc,
	infantdob, matdob). The derivation logic itself is unmodified.
*/

data Pcl5_demo3;
	input studyid demo_ethn___1 demo_ethn___2 demo_ethn___3 demo_ethn___4 demo_ethn___5 demo_ethn___6 demo_ethn___7
		hispanic_ethni demo_highest_grade_level demo_relat_stat gen_info_infant_quantity
		sr_parity sr_num_pptb birthmode_max infant_sex_max ga_calc infantdob date9. matdob date9.;
	format infantdob matdob date9.;
	datalines;
1 1 0 0 0 0 0 0 2 3 1 1 0 0 1 2 27 01JAN2025 15MAR1995
2 0 0 0 0 1 0 0 2 6 2 1 1 0 2 1 32 05FEB2025 20JUN1990
3 0 0 0 0 0 1 0 2 4 3 1 0 0 1 1 30 10MAR2025 02AUG1992
4 0 1 0 0 0 0 0 1 3 1 1 1 1 2 2 26 15APR2025 11NOV1988
5 0 0 1 0 0 0 0 2 7 2 2 0 0 1 1 34 20MAY2025 30MAY1997
6 1 0 0 0 0 0 0 2 2 4 1 0 1 2 1 28 25JUN2025 18SEP1993
7 0 0 0 0 1 0 0 2 5 1 1 2 0 2 2 33 01JUL2025 09DEC1991
8 0 0 0 0 0 0 1 2 1 5 1 0 0 1 2 25 10AUG2025 14FEB1996
9 1 0 0 0 0 0 0 2 6 2 1 1 1 1 1 31 15SEP2025 22JUL1994
10 0 0 0 0 1 0 0 2 4 6 1 0 0 2 1 29 20OCT2025 04APR1989
;
run;

/*Cleaning variables from REDCap format to Table 1 format*/
data Pcl5_demo4;
	set Pcl5_demo3;

	*Race/eth (NHB, Hispanic, multiple NH, prefer not to answer NH, NHW) ;
	if demo_ethn___1 = 1 and demo_ethn___2 = 0 and demo_ethn___3 = 0 and demo_ethn___4 = 0 and demo_ethn___5 = 0 and demo_ethn___6 = 0
		and demo_ethn___7 = 0 and hispanic_ethni = 2 then race_cat = 1 ; *NHB;
	else if demo_ethn___1 = 0 and demo_ethn___2 = 0 and demo_ethn___3 = 0 and demo_ethn___4 = 0 and demo_ethn___5 = 1 and demo_ethn___6 = 0
		and demo_ethn___7 = 0 and hispanic_ethni = 2 then race_cat = 5 ; *NHW;
	else if demo_ethn___1 = 0 and demo_ethn___2 = 0 and demo_ethn___3 = 0 and demo_ethn___4 = 0 and demo_ethn___5 = 0 and demo_ethn___6 = 1
		and demo_ethn___7 = 0 and hispanic_ethni = 2 then race_cat = 4 ; *Prefer not to answer, NH;
	else if hispanic_ethni = 1 and (demo_ethn___1 = 1 or demo_ethn___2 = 1 or demo_ethn___3 = 1 or demo_ethn___4 = 1 or demo_ethn___5 = 1
									or demo_ethn___6 = 1 or demo_ethn___7 = 1)
	then race_cat = 2 ; *Hispanic;
	else race_cat = 3 ; *Multiple NH;

	*edu (<HS, HS grad, some college, college+);
	if demo_highest_grade_level in (1, 2) then edu_cat = 1 ;*<HS;
	else if demo_highest_grade_level = 3 then edu_cat = 2 ;*HS;
	else if demo_highest_grade_level in (4, 5) then edu_cat = 3 ;*Some college;
	else if demo_highest_grade_level in (6, 7) then edu_cat = 4 ;*College or more;

	*partnership (married or partnered, not partnered) ;
	if demo_relat_stat in (1, 2) then partner = 1 ;*partnered;
	else if demo_relat_stat in (3, 4, 5, 6, 7, 8) then partner = 0 ;*not partnered;

	*multiple gestation (y/n) ;
	if gen_info_infant_quantity = 2 then multiple = 1 ;
	else if gen_info_infant_quantity = 1 then multiple = 0 ;

	*primiparous (y/n) ;
	if sr_parity in (0, 1) then primiparous = 1 ;
	else primiparous = 0 ;

	*prior ptb among multiparous (y/n) ;
	if sr_num_pptb in (1, 2) then prior_ptb = 1 ;
	else if sr_num_pptb = 0 then prior_ptb = 0 ;

	*csection (y/n) ;
	if birthmode_max = 1 then cesarean = 1 ;
	else if birthmode_max = 2 then cesarean = 0 ;

	*male infant sex (y/n) ;
	if infant_sex_max = 2 then male_infant = 1 ;
	else if infant_sex_max = 1 then male_infant = 0 ;

	*gestational age;
	if ga_calc ne . and ga_calc lt 29 then galt29 = 1 ;
	else if ga_calc ge 29 then galt29 = 2 ;

	*mat dob/age;
	age = round(((infantdob - matdob)/365), 1) ;

run ;

proc print data=Pcl5_demo4;
	var studyid race_cat edu_cat partner multiple primiparous prior_ptb cesarean male_infant galt29 age;
run;
