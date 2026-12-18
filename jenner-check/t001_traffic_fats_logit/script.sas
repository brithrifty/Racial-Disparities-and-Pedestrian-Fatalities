PROC FORMAT;
  VALUE PERFMT
  1 = 'Driver of a Motor Vehicle in Transport'
  2 = 'Passenger of a Motor Vehicle in Transport'
  3 = 'Occupant of a Motor Vehicle Not in Transport'
  5 = 'Pedestrian'
  6,7 = 'Pedalcyclist'
  9 = 'Unknown Occupant Type in a Motor Vehicle in Transport';

  VALUE LANDFMT
  1 = 'Rural'
  2 = 'Urban'
  3 = 'Unknown';

  VALUE SPDFMT
  0 = 'Not Speeding'
  1 = 'Speeding';

  VALUE ALCTFMT
  1 = 'Tested With Known Results'
  2 = 'Tested With Unknown Results'
  3 = 'Not Tested'
  4 = 'Unknown If Tested';

  VALUE BODYFMT
  1 = 'Passenger Car'
  2 = 'Light Truck - Pickup'
  3 = 'Light Truck - Utility'
  4 = 'Light Truck - Van'
  5 = 'Light Truck - Other'
  6 = 'Large Truck'
  7 = 'Motorcycle'
  8 = 'Bus'
  9 = 'Other/Unknown Vehicle'
  10 = 'Missing - No Striking Vehicle Match';

  VALUE RESTFMT
  1 = 'Restrained'
  2 = 'Unrestrained'
  3 = 'Unknown';

  VALUE RACEFMT
  1 = 'White'
  2 = 'Black'
  3 = 'American Indian (inc. Alaska Native)'
  4 = 'Asian'
  5 = 'Native Hawaiian or Other Pacific Islander'
  6 = 'Multiple Races'
  7 = 'All Other Races'
  8 = 'Unknown';

  VALUE HISPFMT
  1 = 'Non-Hispanic'
  2 = 'Hispanic'
  3 = 'Unknown';

  VALUE HRACEFMT  /* OMB CLASSIFICATIONS */
  1 = 'Hispanic'
  2 = 'White, Non-Hispanic'
  3 = 'Black, Non-Hispanic'
  4 = 'American Indian, Non-Hispanic/ Unknown'
  5 = 'Asian, Non-Hispanic/ Unknown'
  6 = 'Native Hawaiian or Other Pacific Islander, Non-Hispanic/ Unknown'
  7 = 'Multiple Races, Non-Hispanic/ Unknown'
  8 = 'All Others'
  9 = 'Unknown';
RUN;


Data Traffic_Fats;
	set OUT.PED_FATS;

*Clean Data;
	If TRAV_SP in (997 998 999) then TRAV_SP=.;
	If ALC_RES = 99 then ALC_RES=.;
	If SPD_LIM = 99 then SPD_LIM=.;
	If WEATHER = 9 then WEATHER=.;

*Create Function System Classification Variable;
	If ROAD_FNC=. then Func_System=.;
	else if ROAD_FNC= " " then Func_System=.;
	else If ROAD_FNC = 1 then Func_System=1;
	else if ROAD_FNC = 2 then Func_System=2;
	else if ROAD_FNC = 3 then Func_System=3;
	else if ROAD_FNC = 4 then Func_System=4;
	else if ROAD_FNC = 5 then Func_System=5;
	else if ROAD_FNC = 6 then Func_System=6;
	else if ROAD_FNC = 9 then Func_System=7;

	else if ROAD_FNC = 11 then Func_System=1;
	else if ROAD_FNC = 12 then Func_System=8;
	else if ROAD_FNC = 13 then Func_System=2;
	else if ROAD_FNC = 14 then Func_System=3;
	else if ROAD_FNC = 15 then Func_System=9;
	else if ROAD_FNC = 16 then Func_System=6;
	else if ROAD_FNC = 19 then Func_System=7;
	else if ROAD_FNC = 99 then Func_System=7;

* Create Census Urban/Rural Categories;
	If ROAD_FNC = . then Census_UR=.;
	else if ROAD_FNC = " " then Census_UR=.;
	else If ROAD_FNC = 1 then Census_UR=1;
	else if ROAD_FNC = 2 then Census_UR=1;
	else if ROAD_FNC = 3 then Census_UR=1;
	else if ROAD_FNC = 4 then Census_UR=1;
	else if ROAD_FNC = 5 then Census_UR=1;
	else if ROAD_FNC = 6 then Census_UR=1;
	else if ROAD_FNC = 9 then Census_UR=1;

	else if ROAD_FNC = 11 then Census_UR=2;
	else if ROAD_FNC = 12 then Census_UR=2;
	else if ROAD_FNC = 13 then Census_UR=2;
	else if ROAD_FNC = 14 then Census_UR=2;
	else if ROAD_FNC = 15 then Census_UR=2;
	else if ROAD_FNC = 16 then Census_UR=2;
	else if ROAD_FNC = 19 then Census_UR=2;
	else if ROAD_FNC = 99 then Census_UR=2;

*Specify Occupant vs. Non-Occupant;
	if per_typ in (5 6 7) then Motorist=0;
	else if per_typ in (1 2 3 9) then Motorist=1;

*Specify Functional Class;
	if Func_System=7 then Func_System=.;
	else if Func_System in (4 5 9) then Func_System=10;
	else if Func_System in (2 8) then Func_System=11;
*Specify Vehicle Body;

	IF BODY_TYP IN (1:11,17) THEN BODY=1;  /* PASSENGER CARS */
  /* LIGHT TRUCKS AND VANS */
  ELSE IF BODY_TYP IN (14,15,16,19,20,21,22,24,25,28,29,30,31,32,33,34,
    39,40,41,45,48,49) OR (BODY_TYP=79 AND TOW_VEH IN (0,9)) THEN DO;

    IF 30<=BODY_TYP<=39 THEN BODY=2;  /* PICKUP, 34 NEW IN 2017 */
    ELSE IF 14<=BODY_TYP<=19 THEN BODY=3;  /* SUV */

    ELSE IF BODY_TYP IN (20,21,22,24,25,28,29) THEN BODY=4;  /* VAN */
    ELSE BODY=5;  /* OTHER/UNKNOWN LIGHT TRUCK */
  END;
  ELSE IF BODY_TYP IN (60,61,62,63,64,66,67,71,72,78) OR
    (BODY_TYP=79 AND (1<=TOW_VEH<=4)) THEN BODY=6;  /* LARGE TRUCKS */
  ELSE IF BODY_TYP IN (80:89) THEN BODY=7;  /* MOTORCYCLES, 84-87 NEW IN  2017 */
  ELSE IF BODY_TYP IN (50,51,52,55,58,59) THEN BODY=8;  /* BUSES, 55 NEW IN 2011 */
  /* OTHER UNKNOWN VEHICLES */
  ELSE IF BODY_TYP IN (12,13,23,42,65,73,90,91,92,93,94,95,96,97,98,99) THEN BODY=9; /* 98 NEW IN 2010; 95 IN 2012; 96 NEW IN 2017 */
  ELSE IF BODY_TYP=. THEN BODY=.;  /* MISSING, NO MATCHING STRIKING VEHICLE*/

  If Body in (2 3 4 5) then body=11;
  else if body=6 then body=12;
  else if body in (7 8) then body=.; /*originally 7= Motorcycle and 8=Bus, but delete for analysis purposes*/
  else if body=9 then body=.;
*Cleaning Sex;
  if sex in (8 9) then Sex=.;

  if Trav_SP=99 then Trav_SP=.;

*Label Speeding Limit;
	label SPD_LIM="Recorded Speed Limit";

	If RCAT = . then POC=.;
	else if RCAT = 8 then POC=.;
	else If RCAT = 1 then POC=0; *White race;
	else POC=1; *People of color;

	If LGT_COND=1 then LIGHT=1;
	ELSE IF LGT_COND=2 THEN LIGHT=2;
	ELSE IF LGT_COND=3 THEN LIGHT=3;
	ELSE LIGHT =.;

*/Creating outcome variable for study, measuring risk for POC non-motorist, compared to white non-motorist/*;
	IF POC=0 AND MOTORIST=0 THEN OUTCOME=1; */WHITE NON-MOTORIST/*;
	ELSE IF POC=1 AND MOTORIST=0 THEN OUTCOME=2; */POC NON-MOTORIST/*;
	ELSE OUTCOME=.;

	IF POC=0 AND MOTORIST=1 THEN DEPENDENT=1; */WHITE MOTORIST/*;
	ELSE IF POC=1 AND MOTORIST=1 THEN DEPENDENT=2; */POC MOTORIST/*;
	ELSE DEPENDENT=.;

	IF HRACE IN (2 9) THEN MINORITY=.;  /* White, Non-Hispanic */
	ELSE IF HRACE IN (1) THEN MINORITY=0; /* Hispanic*/
	ELSE IF HRACE IN (3) THEN MINORITY=1; /* Black, Non-Hispanic */
 	ELSE IF HRACE IN (4) THEN MINORITY=2; /* American Indian, Non-Hispanic/Unknown */
	ELSE IF HRACE IN (5 6) THEN MINORITY=3; /* Asian/Pacific Islander, Non-Hispanic/Unknown */
	ELSE IF HRACE IN (7 8 9)THEN MINORITY=4; /*Other*/

Run;

DATA Traffic_Fats_1;
	SET Traffic_Fats;

	IF OUTCOME=. THEN DELETE;
RUN;

Proc format;

Value POC_fmt
	0 = "White"
	1 = "POC";

Value Func_fmt
	. = 'Missing'
	1 = 'Principal Arterial: Interstate'
	2 = 'Other Principal Arterials'
	3 = 'Minor Arterial'
	4 = 'Major Collector'
	5 = 'Minor Collector'
	6 = 'Local Road or Street'
	7 = 'Unknown'
	8 = 'Principal Arterial-Other Freeways or Expressways'
	9 = 'Non-specified Collector'
	10= 'Collector'
	11= 'Principal Arterial: Non-Interstate';

Value Census_UR_fmt
	. = 'Missing'
	1 = 'Rural'
	2 = 'Urban';

Value Motorist_fmt
	0 = 'Non-Motorist'
	1 = 'Motorist';

Value Bodyfmt
	1='Passanger Car'
	11= 'Light Truck'
	12='Large Truck'
	13= 'Motorcycle or Bus';

VALUE LIGHT_FMT
	1 = "Daylight"
	2 = "Dark, NO Lighting Available"
	3 = "Dark, Lighting Available";

VALUE OUTCOME_FMT
	1 = "White Non-Motorist"
	2 = "POC Non-Motorist";

VALUE DEPENDENT_FMT
	1 = "White Motorist"
	2 = "POC Motorist";

VALUE MINORITY_FMT
	0 = "Hispanic"
	1 = "Black, Non-Hispanic"
	2 = "American Indian, Non-Hispanic/Unknown"
	3 = "Asian/Pacific Islander, Non-Hispanic/Unknown"
	4 = "Other";

Run;
*
*
*
*
*
***** D E S C R I P T I V E 		S T A T I S T I C S *******
*
*
*
*
*Assess distribution of age;
Proc univariate data=Traffic_Fats;
var Age;
Histogram/Normal;
Run;

*Assess Means;
Proc means mean std median data=Traffic_Fats;
var AGE ALC_RES SPD_LIM TRAV_SP;
Run;

* Know that Alcohol Results need to be a percentage. So 98 = 0.098% BAC;
Proc Print data=Traffic_Fats;
var ALC_RES;
where ALC_RES=98;
Run;

Proc contents data=Traffic_Fats;
run;

*Look at frequencies of categorical variables
*Recognized that Census Rural/Urban are not available for years 2015-2017 ;

*Assessing Year of fatal crashes;
Title "Summary statistics for Occupant and Non-Occupant Fatalities in the US, 2001-2017";
Proc freq data=Traffic_Fats;
Tables Year;
Run;

Proc sort data=Traffic_Fats;
	by Motorist;
Run;

Title "Summary statistics for Occupant and Non-Occupant Fatalities in the US, 2001-2017";
Proc freq data=Traffic_Fats;
Tables Year;
By Motorist;
format Motorist Motorist_fmt.;
Run;

Proc sort data=Traffic_Fats;
	by POC;
Run;
Title "Summary statistics for Occupant and Non-Occupant Fatalities, by Race in the US, 2001-2017";
Proc freq data=Traffic_Fats;
Tables Year;
By POC;
where Motorist=0;
format POC POC_fmt. Motorist Motorist_fmt.;
Run;

*Assessing Person Type involved in fatal crash;
Proc freq data=Traffic_Fats;
	tables per_typ;
	format per_typ perfmt.;
Run;

*Assessing 'grouped' Person Type involved in fatal crash;
Proc freq data=Traffic_Fats;
	tables Motorist;
	format Motorist Motorist_fmt.;
Run;

*Assessing Sex of person involved in fatal crash;
Proc freq data=Traffic_Fats;
Tables Sex;
Run;

*Assessing hispanic race of person involved in fatal crash;
Proc freq data=Traffic_Fats;
Tables HRACE;
format hrace HRACEFMT.;
Run;

*Assessing Race of person involved in fatal crash;
Proc freq data=Traffic_Fats;
Tables RCAT;
format RCAT racefmt.;
Run;

*Assessing 'grouped' race of person involved in fatal crash;
Proc freq data=Traffic_Fats;
Tables POC;
FORMAT POC POC_fmt.;
Run;

Proc freq data=Traffic_Fats;
Tables Census_UR ;
FORMAT Census_UR Census_UR_fmt.;
Run;

Proc freq data=Traffic_Fats;
Tables BODY_TYP ;
Run;

Proc freq data=Traffic_Fats;
Tables Func_System;
FORMAT Func_System Func_fmt. ;
Run;

Proc freq data=Traffic_Fats;
Tables LGT_COND;
Run;

Proc Freq data = Traffic_Fats;
	tables Light;
	format Light Light_fmt.;
Run;

Proc freq data=Traffic_Fats;
Tables WEATHER;
Run;

PROC FREQ DATA= Traffic_Fats;
	TABLES OUTCOME;
	FORMAT OUTCOME OUTCOME_FMT.;
RUN;

PROC FREQ DATA= Traffic_Fats;
	TABLES DEPENDENT;
	FORMAT DEPENDENT DEPENDENT_FMT.;
RUN;

PROC FREQ DATA= Traffic_Fats;
	TABLES MINORITY;
	FORMAT MINORITY MINORITY_FMT.;
RUN;

** Exploratory Analysis**;

Proc sort data=Traffic_Fats;
	By POC;
Run;

*** Visualize Exploration ;
proc sgplot data=Traffic_Fats;
	scatter x=Year y=AGE;
run;

* Explore bi-variate analysis via chi-square test;

Proc freq data=Traffic_Fats;
	tables POC*Motorist/chisq;
	format POC POC_fmt. Motorist Motorist_fmt.;
Run;

Proc freq data=Traffic_Fats;
	tables POC*Func_System/chisq;
	format POC POC_fmt. Func_System Func_fmt.;
Run;

Proc freq data=Traffic_Fats;
	tables POC*Census_UR/chisq;
	format POC POC_fmt. Census_UR Census_UR_fmt.;
Run;

Proc freq data=Traffic_Fats;
	tables POC*Year/chisq;
	format POC POC_fmt.;
Run;

Proc freq data=Traffic_Fats;
	tables Motorist*Year/chisq;
	format Motorist Motorist_fmt.;
Run;

Proc sort data=Traffic_Fats;
	by POC;
Run;

Proc freq data=Traffic_Fats;
	tables Census_UR Func_System Light Sex;
	by POC;
	Where Motorist=0;
	format Census_UR Census_UR_fmt. Func_System Func_fmt. Light Light_fmt. POC POC_fmt. Motorist Motorist_fmt.;
Run;

Proc sort data=Traffic_Fats;
	by Motorist;
Run;

Proc freq data=Traffic_Fats;
	tables Year;
	by Motorist;
	format Motorist Motorist_fmt.;
Run;

Proc means mean data=Traffic_Fats;
	var age;
	by POC;
	Where Motorist=0;
format POC POC_fmt. ;
Run;



*/Visualize this data/;

Title "Trends of People of Color Fatalities per Year";
proc sgplot data=Traffic_Fats;
	VBAR Year/group=POC;
	format POC POC_fmt.;
	where POC=1;
Run;



*Logit Model predicting Non-motorist fatalities risks, BY RACE.;
title 'Stepwise Regression on Traffic Fatality Data';
proc logistic data= Traffic_Fats descending;
class OUTCOME (ref="White Non-Motorist") Census_UR (ref="Rural")Func_System (ref="Principal Arterial: Non-Interstate") Body (ref='Passanger Car') Sex (ref='Male') 
	  Light (ref="Daylight")/param=glm; 
model OUTCOME = Age Sex Census_UR Func_System TRAV_SP Light Year Census_UR*Func_System Age*TRAV_SP
/ firth lackfit;
oddsratio AGE;
oddsratio sex;
oddsratio Census_UR;
oddsratio Func_System;
oddsratio TRAV_SP;
oddsratio Light;
oddsratio Year;
format OUTCOME OUTCOME_FMT. Census_UR Census_UR_fmt. Func_System Func_fmt. Body Bodyfmt.  Light  Light_fmt.;
store logit_model;
output out = Racial_NMF pred= PredPOC_NMF;
ods output OddsRatiosWald= ORPlot;
run;


*Visualization of Odds Ratio;

proc logistic plots=oddsratio(logbase=10) /* specify log scale */

data= Traffic_Fats descending;
class OUTCOME (ref="White Non-Motorist") Census_UR (ref="Rural")Func_System (ref="Principal Arterial: Non-Interstate") Body (ref='Passanger Car') Sex (ref='Male') 
	  Light (ref="Daylight")/param=glm; 
model OUTCOME = Age Sex Census_UR Func_System TRAV_SP Light Year Census_UR*Func_System Age*TRAV_SP
/ firth lackfit;
oddsratio AGE;
oddsratio sex;
oddsratio Census_UR;
oddsratio Func_System;
oddsratio TRAV_SP;
oddsratio Light;
oddsratio Year;
format OUTCOME OUTCOME_FMT. Census_UR Census_UR_fmt. Func_System Func_fmt. Body Bodyfmt.  Light  Light_fmt.;
store logit_model;
output out = Racial_NMF pred= PredPOC_NMF;
ods output OddsRatiosWald= ORPlot2;
run;

title "Odds Ratios with 95% Wald Confidence Limits";
proc sgplot data=ORPlot2 noautolegend;
   scatter y=Effect x=OddsRatioEst / xerrorlower=LowerCL xerrorupper=UpperCL
           markerattrs=(symbol=diamondfilled);
   refline 1 / axis=x;
   xaxis grid type=log label="Odds Ratio (log scale 10)";  /* specify log scale */
   yaxis grid display=(nolabel) discreteorder=data reverse;
run;

*Visualize this model;
ods graphics  / width=8in height=6in border=off;
proc plm source = logit_model;
  effectplot fit (x=TRAV_SP plotby=LIGHT);
  title "Prediction of POC Non-Motorist Fatality Rates, Function of AGE, given Func_System.";
run;
ods graphics off;



*** Visualize predicted values. ;
proc sort data=Racial_NMF;
	by Census_UR;
Run;
proc sgplot data=Racial_NMF;
	scatter x=Year y=PredPOC_NMF;
	by Census_UR;
run;


*Visualize predictions with 95% CI;

proc sgplot data=Racial_NMF;
 pbspline x= Year
 y=PredPOC_NMF/group=Outcome
 CLM alpha=0.05 NKNOTS=20 NOLEGCLM;
 xaxis grid;
 yaxis grid;
 title Predicted Non-Motorist Fatality Incidence, as a Function of Year and Race;
run;
