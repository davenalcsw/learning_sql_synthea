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

---------------------
/* FIRST ATTEMPT */
---------------------

-- if there are multiple rows for a description for one patient, takes the most recent and creates one row per patient. 
with latest_status as (
    select distinct on (patient, description)
        patient, description, value
    from observations
    order by patient, description, date desc nulls last
),
-- create grouping
select 
case 
when description = 'Tobacco smoking status NHIS' and
value = 'Current every day smoker' OR value =  'Former smoker' then 'smoker'
else 'non-smoker'
end as smoker_status,
case
when description = 'Glucose' and value::decimal >= 126 then 'diabetes'
else 'not diabetes'
end as diabetes_status,
case
when description = 'Systolic Blood Pressure' and 
value::decimal >= 130 then 'hypertension'
else 'not hypertension'
end as systolic_bp,
case
when description = 'Diastolic Blood Pressure' and
value::decimal >= 80 then 'hypertension'
else 'not hypertension'
end as diastolic_bp,
count(distinct patient) as num_patients
from latest_status
group by 
smoker_status,
diabetes_status,
systolic_bp,
diastolic_bp

/*
"non-smoker"	"diabetes"	"not hypertension"	"not hypertension"	4
"non-smoker"	"not diabetes"	"hypertension"	"not hypertension"	233
"non-smoker"	"not diabetes"	"not hypertension"	"hypertension"	605
"non-smoker"	"not diabetes"	"not hypertension"	"not hypertension"	1171
"smoker"	"not diabetes"	"not hypertension"	"not hypertension"	303
*/


----------------------
/* TROUBLESHOOTING */
---------------------

/* previous code generated numbers that exceeded what they should be. consulted claude. essentially need to convert long
dataset into wide dataset. was given the following to try */

-- if there are multiple rows for a patient, orders so that most recent is used to select row. 
with latest_status as (
    select distinct on (patient, description)
        patient, description, value
    from observations
    order by patient, description, date desc nulls last
),
--create columns for each risk factor for each patient
patient_risk as (
select
patient,
max(case when description = 'Tobacco smoking status NHIS' and
value in ('Current every day smoker', 'Former smoker')
then 1 else 0 end) as is_smoker,
max(case when description = 'Glucose' and
value::decimal >= 126 then 1 else 0 end) as has_diabetes,
max(case when description ='Systolic Blood Pressure' and 
value::decimal >= 130 then 1 else 0 end) as high_systolic,
max(case when description = 'Diastolic Blood Pressure' and 
value::decimal >= 80 then 1 else 0 end) as high_diastolic
from latest_status
group by patient
)
--check output 
select
    count(*)            as total_patients,
    sum(is_smoker)      as smokers,
    sum(has_diabetes)   as diabetes,
    sum(high_systolic)  as high_systolic,
    sum(high_diastolic) as high_diastolic,
    count(*) filter (where high_systolic = 1 or high_diastolic = 1) as high_bp_either
from patient_risk;

---------------------
/* SECOND ATTEMPT */
---------------------

-- if there are multiple rows for a patient, orders so that most recent is used to select row. 
with latest_status as (
    select distinct on (patient, description)
        patient, description, value
    from observations
    order by patient, description, date desc nulls last
),
--create columns for each risk factor for each patient
patient_risk as (
select
patient,
max(case when description = 'Tobacco smoking status NHIS' and
value in ('Current every day smoker', 'Former smoker')
then 1 else 0 end) as is_smoker,
max(case when description = 'Glucose' and
value::decimal >= 126 then 1 else 0 end) as has_diabetes,
max(case when description ='Systolic Blood Pressure' and 
value::decimal >= 130 then 1 else 0 end) as high_systolic,
max(case when description = 'Diastolic Blood Pressure' and 
value::decimal >= 80 then 1 else 0 end) as high_diastolic
from latest_status
group by patient
)
--create risk groups
select
case when is_smoker = 1
AND (high_systolic = 1 OR high_diastolic = 1 or has_diabetes = 1) then 'high risk'
when is_smoker = 0 
AND (high_systolic = 1 OR high_diastolic = 1 or has_diabetes = 1) then 'medium risk'
else 'low risk'
end as risk_category,
count(patient) as num_patients
from patient_risk
group by risk_category

/* RESULTS

"high risk"	180
"low risk"	480
"medium risk"	511

*/