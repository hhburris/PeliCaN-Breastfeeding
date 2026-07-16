/** STUDY: PeliCaN
	PROGRAM: Dataset generation
	PROGRAMMER: RACHEL LEDYARD
	PI: HEATHER BURRIS, Lorelei Baumann
	DATE STARTED: 11/27/24
	THIS PROGRAM IS FOR: Creating and cleaning dataset for PeliCaN breastfeeding study

	Jenner compatibility bundle: this is the tail of
	PeliCaN_breastfeeding_data_clean_20251107.sas -- "Addtional code from
	10/30/25 to look at parity as a continuous variable per reviewer
	feedback". The original pelican_bf6 dataset is built earlier in that
	script from several merged REDCap CSV exports read off a W:\Pelican
	network share; here it is replaced with a small inline mock dataset
	carrying just the two columns this section actually reads
	(sr_parity, randomization_group). The four PROC steps below are
	unmodified.
*/

data pelican_bf6;
	input studyid sr_parity randomization_group;
	datalines;
1 0 1
2 1 2
3 2 1
4 0 2
5 3 1
6 1 2
7 0 1
8 2 2
9 1 1
10 0 2
11 4 1
12 1 2
13 0 1
14 2 2
15 1 1
16 0 2
17 3 1
18 1 2
19 0 1
20 2 2
;
run;

*Addtional code from 10/30/25 to look at parity as a continuous variable per reviewer feedback;
proc univariate data=pelican_bf6;
	var sr_parity ;
run;

proc ttest data=pelican_bf6;
	var sr_parity ;
	class randomization_group ;
run;

proc npar1way data=pelican_bf6 wilcoxon ;
	var sr_parity ;
	class randomization_group ;
	exact wilcoxon ;
run;

proc univariate data=pelican_bf6;
	var sr_parity ;
	class randomization_group ;
run;
