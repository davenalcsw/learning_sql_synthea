/*Which diagnoses are most prevalent among patients, and how do they vary across the 
different demographic groups, including gender and age?
*/

select *
from encounters
limit 10;

select *
from conditions
limit 10;

--View using encounters data

SELECT 
gender,
reasondescription,
case
when extract(YEAR from age (current_date, birthdate)) between 0 and 17 then 'Pediatric'
when extract(YEAR from age (current_date, birthdate)) between 18 and 64 then 'Adult'
else 'Senior'
end as age_group,
count(*) as patient_count
from patients as p
Inner Join encounters as enc
on p.id = enc.patient
group by
gender,
reasondescription,
case
when extract(YEAR from age (current_date, birthdate)) between 0 and 17 then 'Pediatric'
when extract(YEAR from age (current_date, birthdate)) between 18 and 64 then 'Adult'
else 'Senior'
end

--View using conditions data

SELECT 
gender,
description,
case
when extract(YEAR from age (current_date, birthdate)) between 0 and 17 then 'Pediatric'
when extract(YEAR from age (current_date, birthdate)) between 18 and 64 then 'Adult'
else 'Senior'
end as age_group,
count(*) as patient_count
from patients as p
Inner Join conditions as con
on p.id = con.patient
group by
gender,
description,
case
when extract(YEAR from age (current_date, birthdate)) between 0 and 17 then 'Pediatric'
when extract(YEAR from age (current_date, birthdate)) between 18 and 64 then 'Adult'
else 'Senior'
end