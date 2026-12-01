/*What are the most common appointment times throughout the day, and how does the distribution
of appointment times vary across different hours?
*/

select *
from encounters;

select date_part ('hour', start::timestamptz) as appointment_hour,
count (*) as appointment_count
from encounters
group by 
date_part ('hour', start::timestamptz)
order by appointment_count DESC


/*The counts for these appointment times don't make sense. However, 
these are UTC and may map properly if converted to east coast time */

--What are the most common procedures?

select *
from procedures;

select
description,
count (*) as procedure_count
from procedures
group by description 
order by procedure_count desc

--What are the most common care plans?
select *
from careplans;

select
description,
count (*) as careplan_count
from careplans
group by description 
order by careplan_count desc

--What are the most common medications?

select *
from medications;

select
description,
count (*) as medication_count
from medications
group by description 
order by medication_count desc

--What are the most common imaging procedures?

select *
from imaging_studies;

select
modality_description,
count (*) as modality_count
from imaging_studies
group by modality_description 
order by modality_count desc