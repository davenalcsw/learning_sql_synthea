/*
We’re investigating the lab dataset to examine patients’ blood sugar levels. Typically, fasting
blood sugar levels fall between 70–100 mg/dL. Our goal is to identify patients whose lab results
are outside this normal range to implement early interventions. How would you write a query
to identify those patients?
*/

select *
from observations;

select
description,
count (*) as observation_count
from observations
group by description 
order by observation_count desc

--blood sugar 

select 
p.id, 
concat (p.first, ' ', p.last) as full_name,
ob.value
from patients as p
inner join observations as ob
on p.id = ob.patient
where ob.description = 'Glucose'
AND (ob.value::decimal < 70 or ob.value::decimal >= 100);

--will also use with BMI 

select 
p.id, 
concat (p.first, ' ', p.last) as full_name,
ob.value
from patients as p
inner join observations as ob
on p.id = ob.patient
where ob.description = 'Body Mass Index'
AND (ob.value::decimal < 18.5 or ob.value::decimal >= 25);

--use DISTINCT to avoid listing repeated patients in output

select distinct
p.id, 
concat (p.first, ' ', p.last) as full_name
from patients as p
inner join observations as ob
on p.id = ob.patient
where ob.description = 'Body Mass Index'
AND (ob.value::decimal < 18.5 or ob.value::decimal >= 25);
