/** STUDY: PeliCaN
	PROGRAM: Dataset generation 
	PROGRAMMER: RACHEL LEDYARD
	PI: HEATHER BURRIS, Lorelei Baumann
	DATE STARTED: 11/27/24
	THIS PROGRAM IS FOR: Creating and cleaning dataset for PeliCaN breastfeeding study
*/

/*adding in and cleaning demographics*/
PROC IMPORT OUT= WORK.Pcl5_demo 
            DATAFILE= "W:\Pelican\PLC5\Data\PeliCaN-DemographicsRL_DATA_
2024-07-30_1246.csv" 
            DBMS=CSV REPLACE;
     GETNAMES=YES;
     DATAROW=2; 
RUN;
proc contents data=Pcl5_demo; run;

PROC IMPORT OUT= WORK.Pcl5_demo_more 
            DATAFILE= "W:\Pelican\PLC5\Data\PeliCaN-AdditionalDemoRL_DATA_2024-07-31_1502.csv" 
            DBMS=CSV REPLACE;
     GETNAMES=YES;
     DATAROW=2; 
RUN;
proc contents data=Pcl5_demo_more ; run ; 

proc sort data=Pcl5_demo_more ; by studyid ; run ;
proc means data= Pcl5_demo_more noprint;
	by studyid ;
	var mmri_birth_mode ppmmri_yn_htndiag_v2 imr_infant_sex ;
	output out=Pcl5_demo_more1 (drop=_TYPE_ _FREQ_)max= 
	max (mmri_birth_mode)= birthmode_max
	max (ppmmri_yn_htndiag_v2) = hypertension_max
	max (imr_infant_sex) = infant_sex_max
;
quit;
proc print data=Pcl5_demo_more1 ; run ; 

proc sort data=Pcl5_demo_more1 ; by studyid ; run ;
proc sort data=Pcl5_demo ; by studyid ; run ; 

data Pcl5_demo1;
	merge Pcl5_demo (in=a) Pcl5_demo_more1 ;
	by studyid ;
	if a ;
run ;

/*adding in infant LOS*/
PROC IMPORT OUT= WORK.infant_los 
            DATAFILE= "W:\Pelican\Breastfeeding\Data\PeliCaN-InfantLOSRL_DATA_2024-12-02_1716.csv" 
            DBMS=CSV REPLACE;
     GETNAMES=YES;
     DATAROW=2; 
RUN;
proc contents data=infant_los; run;

data infant_los1;
	set infant_los ;
	drop redcap_repeat_instance redcap_repeat_instrument;
run ; 

proc sort data=Pcl5_demo1 ; by studyid ; run ; 
proc sort data=infant_los1 ; by studyid ; run ; 

data Pcl5_demo2;
	merge Pcl5_demo1 (in=a) infant_los1 ;
	by studyid ;
	if a ;
run ;

/*adding in infant still in NICU*/
PROC IMPORT OUT= WORK.infant_nicu 
            DATAFILE= "W:\Pelican\Breastfeeding\Data\PeliCaN-InfantStillInNICURL_DATA_LABELS_2025-01-06_1121.csv" 
            DBMS=CSV REPLACE;
     GETNAMES=YES;
     DATAROW=2; 
RUN;
proc contents data=infant_nicu; run;
proc print data=infant_nicu ; run ;

data infant_nicu1 ;
	set infant_nicu ;
	drop rRepeat_Instrument Repeat_Instance ;
run ; 

data infant_nicu1a;
	set infant_nicu1 ;
	rename Study_ID = studyid ;
run ;

proc sort data=infant_nicu1a out=infant_nicu2 ; by studyid descending Is_the_infant_still_admitted_to ; run ;
proc print data=infant_nicu2 ; run ;
data infant_nicu2a;
	set infant_nicu2 ;
	by studyid ;
	if first.studyid then output ;
run ; 
proc print data=infant_nicu2a ; run ;

proc sort data=infant_nicu2a ; by studyid ; run ; 
proc sort data=Pcl5_demo2 ; by studyid ; run ; 

data Pcl5_demo2a;
	merge Pcl5_demo2 (in=a) infant_nicu2a ;
	by studyid ;
	if a ;
run ; 

/*adding in infant DOB*/
PROC IMPORT OUT= WORK.infant_dob 
            DATAFILE= "W:\Pelican\Breastfeeding\Data\PeliCaN-InfantDeliveryDateRL_DATA_2024-12-02_1719.csv" 
            DBMS=CSV REPLACE;
     GETNAMES=YES;
     DATAROW=2; 
RUN;
proc contents data=infant_dob; run;

data infant_dob1;
	set infant_dob ;
	drop redcap_repeat_instance redcap_repeat_instrument;
run ; 

proc sort data=Pcl5_demo2a ; by studyid ; run ; 
proc sort data=infant_dob1 ; by studyid ; run ; 

data Pcl5_demo3;
	merge Pcl5_demo2a (in=a) infant_dob1 ;
	by studyid ;
	if a ;
run ;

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

proc freq data=Pcl5_demo4;
	tables gen_info_age galt29 randomins_pubpriv_schema1 hypertension_max edu_cat partner multiple primiparous prior_ptb cesarean 
		   male_infant race_cat age;
run ; 

/*adding in Breastfeeding data*/
PROC IMPORT OUT= WORK.pelican_bf 
            DATAFILE= "W:\Pelican\Breastfeeding\Data\PeliCaN-Breastfeedi
ng_DATA_2024-10-25_0850.csv" 
            DBMS=CSV REPLACE;
     GETNAMES=YES;
     DATAROW=2; 
RUN;

proc contents data=pelican_bf ; run ; 
proc print data=pelican_bf ; run;

data pelican_bf1;
	set pelican_bf ;
	where randomization_group in (1, 2);
run ; 
proc print data=pelican_bf1 ; run;

data pelican_bf2 ;
	set pelican_bf1;
	where ever_breast_milk = 1 ;
run ; 

/*merging together*/
proc sort data=Pcl5_demo4; by studyid ; run ;
proc sort data=pelican_bf2; by studyid ; run ;

data pelican_bf3;
	merge pelican_bf2 (in=a) Pcl5_demo4 ;
	by studyid ;
	if a ;
run ; 

data pelican_bf4;
	set pelican_bf3;
	where infant_1_length_of_stay ne . ;
run ; 

proc sort data=pelican_bf4 out=pelican_bf5 nodupkey ; by studyid ; run ; 

proc print data=pelican_bf5 ; run ; 

data pelican_bf6;
	set pelican_bf5 ;
	
	*creating infant age at survey;
	age_bfs_days = bf_date - infantdob ;
	months_survey = round((age_bfs_days / 31), .01) ;

	*creating corrected infant age at survey;
	if ga_calc ne . then ga_calc_days = ga_calc*7 ;
	lmp_calc = infantdob - ga_calc_days ;
	edd_calc = lmp_calc + 280;

	age_bfs_days_cor = bf_date - edd_calc ;

	*creating breastfed at 6 mo;
	if age_stop_breast_milk_coded = 6666 then bf_6mo = 1 ;
	else bf_6mo = 0 ;

	*creating infant still in nicu at time of survey var;
	diff_suv_disch = bf_date - Infant_1_date_of_discharge ;

	if diff_suv_disch ne . and diff_suv_disch lt 0 then nicu_at_survey = 1 ; *infant still in the nicu at the time of the survey;
	else if diff_suv_disch ge 0 then nicu_at_survey = 0 ;
	else nicu_at_survey = . ;

	*creating age at stopped BF;
	if age_stop_breast_milk_coded ne 6666 then do ;
		if age_stop_breast_milk_unit = 1 then do ;
			age_bf_stop_days = age_stop_breast_milk;
		end ;
		else if age_stop_breast_milk_unit = 2 then do ;
			age_bf_stop_days = age_stop_breast_milk*7;
		end ;
		else if age_stop_breast_milk_unit = 3 then do ;
			age_bf_stop_days = age_stop_breast_milk*30 ;
		end ;
		else if age_stop_breast_milk_unit = 4 then do ;
			age_bf_stop_days = age_stop_breast_milk*365 ;
		end ;
		else if age_stop_breast_milk_unit in (., 9) then age_bf_stop_days = . ;
	end ;

	if age_bf_stop_days ne . then do;
		age_bf_stop_mo = round((age_bf_stop_days/30),0.1);
	end ;

	format lmp_calc edd_calc date9.;

run ;

/*importing demographics v2 - working for pay*/
PROC IMPORT OUT= WORK.workpay 
            DATAFILE= "W:\Pelican\Breastfeeding\Data\PeliCaN_demov2_2025
1030.xlsx" 
            DBMS=EXCEL REPLACE;
     RANGE="sheet1$"; 
     GETNAMES=YES;
     MIXED=NO;
     SCANTEXT=YES;
     USEDATE=YES;
     SCANTIME=YES;
RUN;

proc print data=workpay; run ;

data workpay1;
	set workpay ;

	if work_pay_v2 in ("0. Yes, working full hours", "1. Yes, but with reduced hours") then workpay2 = 1 ;
	else if work_pay_v2 in ("2. Yes, but on leave", "3. No, but looking for work", "4. No, not looking for work", 
							"5. Waiting to start a new job") then workpay2 = 0 ;
	else workpay2 = . ;

	rename Study_ID = studyid;
run ; 

proc sort data=workpay1 ; by studyid; run ;
proc sort data=pelican_bf6 ; by studyid; run ;

data pelican_bf7;
	merge pelican_bf6 (in=a) workpay1 ;
	by studyid ;
	if a ;
run ; 

proc freq data=pelican_bf7;
	tables workpay2*randomization_group / fisher ;
run ; 

proc means data=pelican_bf7 ;
	var age_bf_stop_mo;
run ; 

proc means data=pelican_bf7 ;
	var age_bf_stop_mo;
	class randomization_group ;
run ; 

proc ttest data=pelican_bf7;
	var age_bf_stop_mo;
	class randomization_group ;
run ; 


proc freq data=pelican_bf6 ;
	tables  galt29*randomization_group / fisher ;
	tables  randomins_pubpriv_schema1*randomization_group / fisher ;
	tables  primiparous*randomization_group / fisher ;
	tables  race_cat*randomization_group / fisher ;
	tables  partner*randomization_group / fisher ;
	tables  cesarean*randomization_group / fisher ;
	tables  bf_6mo*randomization_group / fisher ;
	tables  nicu_at_survey*randomization_group / fisher ;
run ; 

proc freq data=pelican_bf6 ;
	tables nicu_at_survey*bf_6mo / fisher;
run ; 

proc freq data=pelican_bf6 ;
	where bf_6mo = 1 ;
	tables  nicu_at_survey*randomization_group / fisher ;
run ; 

proc freq data=pelican_bf6 ;
	where bf_6mo = 0 ;
	tables  nicu_at_survey*randomization_group / fisher ;
run ; 


proc print data=pelican_bf6 ;
	var studyid ga_calc ga_calc_days infantdob lmp_calc edd_calc bf_date age_bfs_days age_bfs_days_cor ;
run ; 

data fortable1;
	set pelican_bf6 ;
	keep studyid randomization_group gen_info_age ga_calc_days randomins_pubpriv_schema1 primiparous race_cat partner cesarean infant_1_length_of_stay 
	age_bfs_days age_bfs_days_cor bf_6mo galt29 ;
run ; 
PROC EXPORT DATA= WORK.FORTABLE1 
            OUTFILE= "W:\Pelican\Breastfeeding\Data\PeliCaN_breastfeedin
g_fortable1_20241203.dta" 
            DBMS=STATA REPLACE;
RUN;

libname peli_bf 'W:\Pelican\Breastfeeding\Data';
data peli_bf.pelican_breastfeeding_cleaned ;
	set fortable1 ;
run ; 


proc univariate data=fortable1 ;
	var age_bfs_days age_bfs_days_cor ;
run ; 

proc univariate data=fortable1 ;
var age_bfs_days age_bfs_days_cor ;
class randomization_group ;
run ;

proc univariate data=fortable1 ;
var age_bfs_days age_bfs_days_cor ;
class bf_6mo ;
run ;  

*sr_parity;
proc univariate data=pelican_bf6;
	var sr_parity ;
run ; 

proc ttest data=pelican_bf6;
	var sr_parity ;
	class randomization_group ;
run ; 

proc npar1way data=pelican_bf6 wilcoxon ;
	var sr_parity ;
	class randomization_group ;
	exact wilcoxon ;
run ;

proc univariate data=pelican_bf6;
	var sr_parity ;
	class randomization_group ;
run ; 

