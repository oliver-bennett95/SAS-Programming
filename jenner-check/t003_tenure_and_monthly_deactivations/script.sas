LIBNAME TELECOM ".";

data telecom.Details;
input acctno 1-14
@15 actdt mmddyy10.
@26 Deactdt mmddyy10.
Deactreason $ 41-45
GoodCredit 53
Rateplan  $62-63
DealerType $65-66
Age 74 -75
Province $ 80-81
Sales dollar11.2
;
format acctno 14.0 actdt date9. Deactdt date9. ;
format Sales DOLLAR11.2;
datalines;
0200000000000006/05/2000                            0        P1 A1       41    QC     $45.50
0200000000013709/07/1999 07/03/2000     COMP        0        P1 B2       21    QC     $45.50
0200000000027404/21/1999                            1        S1 A1       20    QC     $99.99
0200000000041105/14/1999                            1        P1 A1       24    QC    $610.00
0200000000054811/07/2000 12/03/2000     CNCL        0        P1 A1       49    QC    $320.75
0200000000068506/15/2000 04/26/2000     COMP        0        S1 B2       51    ON    $150.25
0200000000082212/15/2000                            0        S1 B2       28    NS     $99.99
0200000000095908/14/1999                            0        P1 B2       39    NS    $610.00
0200000000109608/19/2000 02/09/2000     MOVE        0        S1 B2       59    QC    $899.90
0200000000123308/10/2000                            1        S1 B2       40    BC    $610.00
0200000000137002/16/1999 05/05/2000     CNCL        0        S2 B2       73    ON     $45.50
0200000000150703/15/2000                            0        S2 B2       63    ON    $150.25
0200000000164411/13/1999 03/05/2000     COMP        0        S1 B2       71    QC     $99.99
0200000000178105/10/1999 09/12/2000     CNCL        1        S1 A1       47    QC    $320.75
0200000000191807/13/2000 11/13/2000     COMP        0        S1 A1       46    BC     $45.50
0200000000205506/20/1999 10/05/2000     CNCL        0        S2 A1       22    BC    $610.00
0200000000219207/05/2000                            1        S2 A1       25    ON    $320.75
0200000000232908/16/2000 02/24/2000     MOVE        1        S2 A1       51    AB     $99.99
0200000000246609/12/1999                            0        P1 B2       59    AB    $899.90
0200000000260305/17/2000                            1        S1 B2       58    BC    $610.00
0200000000274004/26/1999                            0        S1 B2       40    AB     $45.50
0200000000287705/16/2000 10/12/2000     MOVE        1        S2 A1       32    AB     $99.99
0200000000301408/07/2000 10/20/2000     COMP        1        P1 B2       69    AB    $899.90
0200000000315102/13/1999                            0        S2 B2       23    ON    $320.75
0200000000328807/24/1999                            0        S1 A1       27    QC    $320.75
0200000000342511/05/2000                            1        S1 A1       19    AB    $899.90
0200000000356211/04/1999 04/27/2000     COMP        0        S2 A1       36    QC     $99.99
0200000000369910/11/2000                            0        S1 B2       75    ON    $899.90
0200000000383610/27/2000                            0        P1 A1       51    QC     $45.50
0200000000397308/25/1999                            0        S1 A1       48    QC    $899.90
0200000000411002/18/1999 09/17/2000     CNCL        1        S1 A1       33    BC    $150.25
0200000000424701/25/1999                            0        S1 B2       38    QC    $610.00
0200000000438410/17/1999                            1        P1 B2       50    BC    $899.90
0200000000452109/09/1999                            0        S2 A1       43    ON    $150.25
0200000000465802/22/1999 04/22/2000     MOVE        0        S1 B2       27    NS     $99.99
0200000000479508/08/1999 08/06/2000     CNCL        0        S1 B2       50    ON    $150.25
0200000000493207/07/2000 12/12/2000     COMP        1        P1 B2       46    AB    $320.75
0200000000506906/17/2000                            0        S1 A1       74    AB     $45.50
0200000000520605/09/1999                            0        S2 A1       70    ON    $899.90
0200000000534305/13/1999                            1        P1 B2       23    NS     $45.50
;
run;

proc sort data = telecom.Details out = telecom.Data nodupkey;
by Acctno;
run;

data telecom.tenure;
set telecom.Data;
if deactdt = '' then tenure_days = intck('day',actdt,"20JAN2001"d);
else
tenure_days = intck('day',actdt,deactdt);
run;

proc print data = telecom.tenure(obs = 50);
run;

proc means data = telecom.tenure  N NMISS MIN Q1 MEDIAN Q3 MAX qrange mean std cv clm;
var tenure_days;
run;

data telecom.deact_yrmonth;
set telecom.Data;
deact_year = year(deactdt);
deact_month = intnx('month',deactdt,0,'b');
run;

Title "Number of monthly deactivation";
proc freq data = telecom.deact_yrmonth;
table deact_month/NOCUM;
format deact_month monname3.;
run;

DATA telecom.deact_2000; 
   SET telecom.deact_yrmonth;
   KEEP acctno deactdt deact_year deact_month;
   where deact_year = 2000;
RUN;
proc sort data = telecom.deact_2000 out = telecom.deact1_2000;
 by deact_month;
run;
Title"Number Of Accounts Deactivated For Each Month In 2000";
proc sql;
create table telecom.deactNo_2000 as
select deact_month,
count(*) as Deact_Number
from telecom.deact1_2000
group by deact_month;
quit;

proc print data = telecom.deactNo_2000;
format deact_month  monname3.;
run;
