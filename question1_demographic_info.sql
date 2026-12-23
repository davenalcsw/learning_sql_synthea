--Question: What is the demographic profile of Synthea dataset, including age and gender distribuiton? 


--postgresql doesn't have datediff function
--test to make sure function works 

select extract(YEAR from age (current_date, birthdate::date)) as age from patients;


-- Get age and gender distribution
SELECT 
gender,
case
when extract(YEAR from age (current_date, birthdate::date)) between 0 and 17 then 'Pediatric'
when extract(YEAR from age (current_date, birthdate::date)) between 18 and 64 then 'Adult'
else 'Senior'
end as age_group,
count(*) as patient_count
from patients
group by
gender,
case
when extract(YEAR from age (current_date, birthdate::date)) between 0 and 17 then 'Pediatric'
when extract(YEAR from age (current_date, birthdate::date)) between 18 and 64 then 'Adult'
else 'Senior'
end