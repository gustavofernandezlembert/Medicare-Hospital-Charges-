/* Adapted from Analysis_Gustavo_Fernandez.sas for the Jenner compatibility bundle.
   The original script reads two source tables via
       libname gus "E:\SASUniversityEdition\myfolders\sasuser.v94";
   from Gus.MEDICARE (CMS Inpatient Charge Data FY 2018) and gus.RUCA
   (USDA ERS Rural-Urban Commuting Area codes). Both are recreated here as
   small DATALINES tables using real, publicly released rows for DRG-689
   (Kidney & Urinary Tract Infections w/ MCC) hospitals in New York, taken
   from the repo's own committed SAS Output_htm#IDX15.mht listing -- the
   provider IDs, facility names, ZIP codes, discharge counts, mean charges
   and RUCA1/RUCA2 codes are the author's real output, not invented data.
   Everything from "proc sql; create table gus.Medicare_NY_DRG689" onward
   is the author's logic, unmodified (one missing statement-terminating
   semicolon before the ELSE on the Metropolitan_Status assignment was
   restored so the DATA step compiles). */

data work.medicare;
  length provider_id $6 facility_name $36 facility_zip_code $5 state_desc $2;
  infile datalines dsd dlm='|';
  input provider_id $ facility_name $ facility_zip_code $ state_desc $
        discharge_count_sum mean_covered_charges mean_medicare_payments mean_medicare_reimbursement;
  drg_desc = "689 - KIDNEY & URINARY TRACT INFECTIONS W MCC";
  datalines;
331000|MOUNT SINAI BETH ISRAEL|10003|NY|57|62801.84|13088.46|10454.33
331001|BELLEVUE HOSPITAL CENTER|10016|NY|14|40254.93|19647.93|17186.21
331002|NYU LANGONE HOSPITALS|10016|NY|77|62104.95|13270.95|10898.3
331003|MOUNT SINAI WEST|10019|NY|73|54949.51|14130.56|12026.92
331004|LENOX HILL HOSPITAL|10021|NY|37|59655.68|11035.73|9163.35
331005|MOUNT SINAI HOSPITAL|10029|NY|71|45331.72|13943.9|10437.3
331006|NEW YORK-PRESBYTERIAN HOSPITAL|10065|NY|224|81393.77|14728.01|11940.75
331007|RICHMOND UNIVERSITY MEDICAL CENT|10304|NY|20|67364.5|13026.2|10679.0
331008|STATEN ISLAND UNIVERSITY HOSPITA|10305|NY|82|41457.71|10975.4|9520.12
331009|LINCOLN MEDICAL AND MENTAL HEALTH|10451|NY|15|38414.2|19744.47|18031.33
331010|BRONX-LEBANON HOSPITAL CENTER|10456|NY|12|13376.33|19203.75|17604.0
331011|JACOBI MEDICAL CENTER|10461|NY|20|26786.55|18311.75|16180.15
331012|MONTEFIORE MEDICAL CENTER|10467|NY|96|71180.94|16057.76|12641.58
331013|PUTNAM HOSPITAL CENTER|10512|NY|25|21755.6|7148.28|6404.6
331014|ST MARY'S HOSPITAL AT AMSTERDAM|12010|NY|15|25412.87|7152.67|5994.53
331015|COLUMBIA MEMORIAL HOSPITAL|12534|NY|34|22203.53|6831.56|5169.74
331016|NORTHERN DUTCHESS HOSPITAL|12572|NY|27|26488.07|7768.15|6759.63
331017|CATSKILL REGIONAL MEDICAL CENTER|12742|NY|19|33559.37|8128.05|7281.74
331018|BON SECOURS COMMUNITY HOSPITAL|12771|NY|12|48898.92|8502.0|7499.0
331019|CHAMPLAIN VALLEY PHYSICIANS HOSP|12901|NY|22|34605.59|9566.68|8647.45
331020|AUBURN COMMUNITY HOSPITAL|13021|NY|22|20772.14|7902.23|7114.77
331021|CORTLAND REGIONAL MEDICAL CENTER|13045|NY|20|11865.0|7255.05|6187.85
331022|MARY IMOGENE BASSETT HOSPITAL|13326|NY|16|15850.94|10520.81|9379.31
331023|MASSENA MEMORIAL HOSPITAL|13662|NY|18|10182.89|7851.61|6889.17
331024|CANTON-POTSDAM HOSPITAL|13676|NY|24|16049.67|7648.0|6758.67
331025|UNITED MEMORIAL MEDICAL CENTER|14020|NY|14|11009.86|7143.86|5831.57
331026|EASTERN NIAGARA HOSPITAL|14094|NY|13|18602.85|8395.38|7508.62
331027|NEWARK-WAYNE COMMUNITY HOSPITAL|14513|NY|20|15534.2|6242.15|5574.55
331028|UPMC CHAUTAUQUA WCA|14701|NY|19|10641.79|6966.21|5604.42
331029|OLEAN GENERAL HOSPITAL|14760|NY|21|8448.81|6427.1|5587.76
331030|CORNING HOSPITAL|14830|NY|24|16935.25|6089.88|5032.04
339999|RURAL NORTH COUNTY CLINIC|13655|NY|10|9875.00|6500.00|5800.00
;
run;

data work.ruca;
  length zip_code $5 state $2;
  infile datalines dsd dlm='|';
  input zip_code $ state $ ruca1 ruca2;
  zip_type = "Zip Code Area";
  datalines;
10003|NY|1|1
10016|NY|1|1
10019|NY|1|1
10021|NY|1|1
10029|NY|1|1
10065|NY|1|1
10304|NY|1|1
10305|NY|1|1
10451|NY|1|1
10456|NY|1|1
10461|NY|1|1
10467|NY|1|1
10512|NY|1|1
12010|NY|2|2
12534|NY|4|4
12572|NY|3|3
12742|NY|8|8
12771|NY|4|4
12901|NY|4|4
13021|NY|4|4
13045|NY|4|4
13326|NY|10|10
13662|NY|4|4
13676|NY|7|7
14020|NY|4|4
14094|NY|2|2
14513|NY|4|4
14701|NY|4|4
14760|NY|4|4
14830|NY|4|4
13655|NY|99|99
;
run;

libname gus "%sysfunc(pathname(work))";
run;

data gus.medicare;
  set work.medicare;
run;

data gus.ruca;
  set work.ruca;
run;

/* Create a table named Medicare_NY_DRG689 by Selecting Kidney and Urinary Tract Infections for patients with major
complications or comorbidity DRG-689 from hospitals in the State of New York 
from the Table named "Medicare" wich is just a rename of (Inpatient Charge Data FY 2018) dataset */


proc sql;
create table gus.Medicare_NY_DRG689 as
select *
from Gus.MEDICARE
WHERE DRG_DESC LIKE '%689%' and State_Desc='NY';
quit;


/* link the Medicare_NY_DRG689 with the RUCA using common ZIP_CODES to obtain the inforation of metropolitan status of those hospitals
then create a Table with this information named Medicare_NY_DRG689_WRUCA*/

proc sql;
create table gus.Medicare_NY_DRG689_WRUCA as
select* 
from gus.Medicare_NY_DRG689, gus.RUCA
where Medicare_NY_DRG689.Facility_ZIP_CODE=RUCA.ZIP_CODE;
quit;

/* Create a new variable called Metropolitan_Status where 

if  1<= RUCA1 <=3* then Metropolitan_Status= "Metropolitan"
else if RUCA1=99 then Metropolitan_Status="Not coded: Census tract has zero population and no rural-urban identifier information"
else Metropolitan_Status="Non-Metropolitan" */

data gus.Medicare_NY_DRG689_WRUCA;
set gus.Medicare_NY_DRG689_WRUCA;
if  1<= RUCA1 <=3 THEN Metropolitan_Status='Metropolitan';
else if RUCA1=99 THEN Metropolitan_Status='Not coded: Census tract has zero population and no rural-urban identifier information';
else Metropolitan_Status='Non-Metropolitan';
run;

/*lets see what is the distribution of Metro vs Non_Metro or if there is any with Not coded */

proc freq data=gus.Medicare_NY_DRG689_WRUCA;
table Metropolitan_Status;
run;

/* to fnd out how hospital charges are associated with the metropolitan_status in the state
 I want to test if there is a significant difference in the means of the mean_covered_charges between
hospital in the metropolitan group and hospitals in the Non_Metropolitan group  

Independent sample ttest is used*/

proc ttest data=gus.Medicare_NY_DRG689_WRUCA;
class Metropolitan_Status;
var Mean_Covered_charges;
run;

/* investigate two outliers */

proc sql;
select *
from gus.Medicare_NY_DRG689_WRUCA
order by Mean_Covered_Charges Desc;
quit;
