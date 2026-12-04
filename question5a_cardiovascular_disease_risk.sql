/*
Cardiovascular disease is linked to smoking, among other conditions. The hospital management
wants to prevent cardiovascular disease and they need to assess how many patients are considered
High, Medium, and Low Risk. Here is how you need to categorize patients into high, medium, and
low-risk groups:
High Risk: Patients who are smokers (‘Y’) and have been diagnosed with either
hypertension or diabetes.
Medium Risk: Patients who are non-smokers (‘N’) and have been diagnosed with either
hypertension or diabetes.
Low Risk: Patients who do not fall into the high or medium-risk categories. This includes
patients who are non-smokers and do not have a diagnosis of hypertension or diabetes
*/

--------Check to see if info is available to answer the question using Synthea dataset---------

select
description,
count(distinct patient) as num_patients
from observations
group by description
order by num_patients desc

/* 

Data exists and looks like I can answer the question but will need to perform a few additional steps 
since data is in a long format and risk factors are all listed in a single column with values in a separate column.

Description text: 
'Systolic Blood Pressure', 'Diastolic Blood Pressure', 'Tobacco smoking status NHIS' and 'Glucose'
SBP, DBP, and smoking have info for 1171 patients
Glucose only has 416
*/

/*the query above provides numbers but can be tedious since it was used to see all descriptions.
another way to check the number of patients with measures*/

--glucose 
select 
count( distinct patient) as num_patients
from observations
where description = 'Glucose'
--# of patients with glucose measures: 416


--smoking status
select 
count( distinct patient) as num_patients
from observations
where description = 'Tobacco smoking status NHIS'
--# of patients with smoking info: 1171


--systolic blood pressure
select 
count( distinct patient) as num_patients
from observations
where description = 'Systolic Blood Pressure'
--# of patients with systolic blood pressure: 1171

--diastolic blood pressure
select 
count( distinct patient) as num_patients
from observations
where description = 'Diastolic Blood Pressure'
--# of patients with diastolic blood pressure: 1171



---------Check number of patients----------

select
count( distinct patient) as num_patients
from observations

-- number unique = 1,171



--------Check values for smoking, glucose and BP---------

select 
value,
count(distinct patient) as num_patients
from observations
where description = 'Tobacco smoking status NHIS'
group by 
value
order by num_patients desc

/* 	RESULTS
"Never smoker"	884
"Former smoker"	296
"Current every day smoker"	23

There are more than 1171 suggesting that some patients are counted in more than one group
claude suggests using date to identify the most recent status
*/

--check to see if there is a date column 

select *
from observations

--date column does exist

--code suggested by claude to get most recent row for each patient--

with latest_status as (
    select distinct on (patient)
        patient,
        value
    from observations
    where description = 'Tobacco smoking status NHIS'
    order by patient, date desc nulls last
)
select
    value,
    count(*) as num_patients
from latest_status
group by value
order by num_patients desc;

/* the above worked and now there are only 1171 */

--check the minumum and maxium values to see if there are values that fall within risk ranges---

--glucose 
select 
min(value::decimal) as min_value,
max(value::decimal) as max_value
from observations
where description = 'Glucose'

/* value is text format and will affect analysis. need to cast using :: and desired format. 

RESULTS
min value: 64.0	
max value: 199.3

*/

--diastolic blood pressure 

select 
min(value::decimal) as min_value,
max(value::decimal) as max_value
from observations
where description = 'Diastolic Blood Pressure'

/* value is text format and will affect analysis. need to cast using :: and desired format. 

RESULTS
min value: 67.0	
max value: 121.0

*/

--systolic blood pressure 

select 
min(value::decimal) as min_value,
max(value::decimal) as max_value
from observations
where description = 'Systolic Blood Pressure'

/* value is text format and will affect analysis. need to cast using :: and desired format. 

RESULTS
min value: 98.0	
max value: 201.0

*/


-------Check the number of patients with measures indicating risk------------


--smoking status

with latest_status as (
    select distinct on (patient)
        patient,
        value
    from observations
    where description = 'Tobacco smoking status NHIS'
    order by patient, date desc nulls last
)
select 
case 
when 
value = 'Current every day smoker' OR value =  'Former smoker' then 'smoker'
else 'non-smoker'
end as smoker_status,
count(distinct patient) as num_patients
from latest_status
group by 
smoker_status

/* RESULTS
"non-smoker"	868
"smoker"	303
*/


--diabetes status

with latest_status as (
    select distinct on (patient)
        patient,
        value
    from observations
    where description = 'Glucose'
    order by patient, date desc nulls last
)
select
case 
when value::decimal >= 126 then 'diabetes'
else 'not diabetes'
end as diabetes_status,
count(distinct patient) as num_patients
from latest_status
group by 
diabetes_status

/* RESULTS
"diabetes"	4
"not diabetes"	412
*/

--hypertension 

--systolic 
with latest_status as (
    select distinct on (patient)
        patient,
        value
    from observations
    where description = 'Systolic Blood Pressure'
    order by patient, date desc nulls last
)
select 
case 
when
value::decimal >= 130 then 'hypertension'
else 'not hypertension'
end as systolic_bp,
count(distinct patient) as num_patients
from latest_status
group by 
systolic_bp

/*RESULTS
"hypertension"	233
"not hypertension"	938
*/

--diastolic
with latest_status as (
    select distinct on (patient)
        patient,
        value
    from observations
    where description = 'Diastolic Blood Pressure'
    order by patient, date desc nulls last
)
select 
case 
when
value::decimal >= 80 then 'hypertension'
else 'not hypertension'
end as diastolic_bp,
count(distinct patient) as num_patients
from latest_status
group by 
diastolic_bp

/* RESULTS
"hypertension"	605
"not hypertension"	566
*/


----------------
/*TROUBLESHOOTING */

---values weren't correct. used code below to check min and max. ---

with latest_status as (
    select distinct on (patient)
        patient,
        value
    from observations
    where description = 'Diastolic Blood Pressure'
    order by patient, date desc nulls last
)
select 
min(value::decimal) as min_value,
max(value::decimal) as max_value
from latest_status


/*

min: 67.0	
max: 119.0

*/

--after checking realized that I didn't change the diastolic value.


