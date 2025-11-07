capture noisily log close
capture noisily clear
**If on server must set directory for package;
sysdir set PLUS "Y:\Pelican\Breastfeeding\Stata Code"
**Install package;
ssc install table1_mc

** This program needs STATA 16 to load aha2018;
log using "Y:\Pelican\Breastfeeding\Stata Code\table1.log", replace

/****************************************************************************/
/* Program: GeoBirth- Postpartum visits 						 			*/
/* Created By: Rachel Ledyard												*/
/* Date: 	7/13/23											    			*/
/* Updated: 																*/
/* Purpose: This program creates table1 for demographics in STATA.			*/
/****************************************************************************/
/* Input: 																	*/
/****************************************************************************/
/* Output: 																	*/
/****************************************************************************/

**Load Data;
use "Y:\Pelican\Breastfeeding\Data\PeliCaN_breastfeeding_fortable1_20241203.dta", clear


**Add labels/values to variables;  
label variable randomization_group "Randomization group" 
label define cc 1 "Intervention" 2 "Control" 
label values randomization_group cc
tab randomization_group, m

label variable gen_info_age "Age (years, mean(SD))" 

label variable ga_calc_days "Gestational age, exact (days)" 

label variable randomins_pubpriv_schema1 "Insurance" 
label define ins 1 "Public" 2 "Private" 
label values randomins_pubpriv_schema1 ins
tab randomins_pubpriv_schema1, m

label variable primiparous "Primiparous" 

label variable race_cat "Race and Ethnicity" 
label define race 1 "Black, non-Hispanic" 2 "Hispanic" 3 "Multiple, non-Hispanic" 4 "Prefer not to answer, non-Hispanic" 5 "White, non-Hispanic"
label values race_cat race
tab race_cat, m

label variable partner "Married or Partnered" 
label define part 0 "Not partnered" 1 "Married or partnered"
label values partner part
tab partner, m

label variable galt29 "Gestational age category" 
label define galt 2 "29 weeks or older" 1 "Less than 29 weeks"
label values galt29 galt
tab galt29, m

label variable bf_6mo "Still Breastfeeding at 6 months" 
label define bf6m 0 "No" 1 "Yes"
label values bf_6mo bf6m
tab bf_6mo, m

label variable cesarean "Cesarean birth" 

label variable infant_1_length_of_stay "Infant length of stay, days" 
label variable age_bfs_days "Infant age at time of survey, days" 
label variable age_bfs_days_cor "Infant age at time of survey (corrected), days" 
 

**For use of table1_mc package see: https://blog.uvm.edu/tbplante/2019/07/11/make-a-table-1-in-stata-in-no-time-with-table1_mc/

** Prelim Data 1 - columns are intervention vs control
table1_mc, by(randomization_group) ///
  vars(	gen_info_age contn %4.2f \ ///	
		galt29 cat %4.2f \ ///	
		randomins_pubpriv_schema1 cat %4.2f \ ///
		primiparous bin %4.2f \ ///
		race_cat cat %4.2f \ ///	
		partner bin %4.2f \ ///	
		cesarean bin %4.2f \ ///
		bf_6mo bin %4.2f \ ///
		ga_calc_days contn %4.2f \ ///	
		infant_1_length_of_stay contn %4.2f \ ///
		age_bfs_days contn %4.2f \ ///
		age_bfs_days_cor contn %4.2f \ ///
		ga_calc_days conts %4.2f \ ///	
		infant_1_length_of_stay conts %4.2f \ ///
		age_bfs_days conts %4.2f \ ///		
		age_bfs_days_cor conts %4.2f \ ///	
		) ///
	nospace onecol missing total(before) test ///
	saving ("Y:\Pelican\Breastfeeding\Tables\PeliCaN_breastfeeding_table1_20241203.xlsx", replace)
	
	** Prelim Data 1 - columns are intervention vs control
table1_mc, by(bf_6mo) ///
  vars(	gen_info_age contn %4.2f \ ///	
		galt29 cat %4.2f \ ///	
		randomins_pubpriv_schema1 cat %4.2f \ ///
		primiparous bin %4.2f \ ///
		race_cat cat %4.2f \ ///	
		partner bin %4.2f \ ///	
		cesarean bin %4.2f \ ///
		ga_calc_days contn %4.2f \ ///	
		infant_1_length_of_stay contn %4.2f \ ///
		age_bfs_days contn %4.2f \ ///
		age_bfs_days_cor contn %4.2f \ ///
		ga_calc_days conts %4.2f \ ///	
		infant_1_length_of_stay conts %4.2f \ ///
		age_bfs_days conts %4.2f \ ///		
		age_bfs_days_cor conts %4.2f \ ///	
		) ///
	nospace onecol missing total(before) test ///
	saving ("Y:\Pelican\Breastfeeding\Tables\PeliCaN_breastfeeding_table1_bfc_20241203.xlsx", replace)
	
