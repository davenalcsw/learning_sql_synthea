/* Find out information about patients who had multiple visits within 30 days of their previous medical visit

-identify patients 
-date of initial visit
-reason for initial visit 
-readimssion date
-reason for readmission 
-number of dates between the initial visit and readmission
-readmission visit recorded must have happened after the initial visit */


/* The Synthea encounters table offers the most related data for this question */

--View data

select *
from encounters

--View # of encounters by date

select date(stop::timestamptz) as encounter_date,
count (*) as encounter_count
from encounters
group by 
encounter_date
order by encounter_count DESC
--4/20/2015 had the most encounters (21)


--view # of encounters by patient

select patient, 
count (*) as encounter_count
from encounters
group by 
patient
order by encounter_count DESC
--The highest number of encounters for a single patient was 2,006. This suggests data may be over several years and multiple encounters per day.


--view earliest and latest date for data 
select
min (stop::timestamptz) as earliest,
max (stop::timestamptz) as latest
from encounters
--earliest encounter date was 1920 and the latest was 2020


--View # of days per patient 

select patient, 
count (distinct date(stop::timestamptz)) as encounter_count
from encounters
group by 
patient
order by encounter_count DESC
--some patients had over 1,000 encounters

--30 day readmission 
select 
initial.patient,
initial.stop as initial_visit,
initial.reasondescription as reason_for_initial_visit,
readmit.stop as readmission_date,
readmit.reasondescription as reason_for_readmission,
date(readmit.stop::timestamptz)-date(initial.stop::timestamptz) as days_between_visits
from encounters as initial 
inner join encounters as readmit
on initial.patient = readmit.patient
where date(readmit.stop::timestamptz)-date(initial.stop::timestamptz) <= 30 
and date(readmit.stop::timestamptz) > date(initial.stop::timestamptz)
--This query takes a little while to run. Wanted to view data ordered by patient.


--30 day readmission sorted by patient

select 
initial.patient,
initial.stop as initial_visit,
initial.reasondescription as reason_for_initial_visit,
readmit.stop as readmission_date,
readmit.reasondescription as reason_for_readmission,
date(readmit.stop::timestamptz)-date(initial.stop::timestamptz) as days_between_visits
from encounters as initial 
inner join encounters as readmit
on initial.patient = readmit.patient
where date(readmit.stop::timestamptz)-date(initial.stop::timestamptz) <= 30 
and date(readmit.stop::timestamptz) > date(initial.stop::timestamptz)
order by initial.patient
/*there are a few patients with normal pregnancies. it is expected that pregnant patients would have a second encounter 
within 30 days so I would like to exclude them */



--30 day readmission sorted by patient and excluding normal pregnancy follow-up visits

select 
initial.patient,
initial.stop as initial_visit,
initial.reasondescription as reason_for_initial_visit,
readmit.stop as readmission_date,
readmit.reasondescription as reason_for_readmission,
date(readmit.stop::timestamptz)-date(initial.stop::timestamptz) as days_between_visits
from encounters as initial 
inner join encounters as readmit
on initial.patient = readmit.patient
where date(readmit.stop::timestamptz)-date(initial.stop::timestamptz) <= 30 
and date(readmit.stop::timestamptz) > date(initial.stop::timestamptz)
and readmit.reasondescription != 'Normal pregnancy' 
order by initial.patient

