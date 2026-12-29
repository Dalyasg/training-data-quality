-- Step 3: move data from raw_ tables to clean tables. Raw tables are never edited.
-- The reason for each rule is in docs/cleaning_log.md.

INSERT INTO programs
SELECT program_id, program_name, department, CAST(hours AS INTEGER) FROM raw_programs;

-- One row per email: keep the lowest trainee_id.
INSERT INTO trainees
SELECT trainee_id,
  CASE WHEN lower(city) IN ('riyadh','ar riyadh') THEN 'Riyadh'
       WHEN lower(city) IN ('jeddah','jedda')     THEN 'Jeddah'
       WHEN lower(city) IN ('dammam','ad dammam') THEN 'Dammam'
       WHEN lower(city) IN ('makkah','mecca')     THEN 'Makkah'
       WHEN lower(city) IN ('madinah','medina')   THEN 'Madinah' END,
  CASE WHEN CAST(birth_year AS INTEGER) BETWEEN 1950 AND 2010 THEN CAST(birth_year AS INTEGER) END,
  CASE WHEN length(phone) = 10 THEN phone END,
  email
FROM raw_trainees
WHERE trainee_id IN (SELECT MIN(trainee_id) FROM raw_trainees GROUP BY email);

-- Maps every raw trainee_id to the one that was kept.
CREATE VIEW trainee_map AS
SELECT r.trainee_id AS raw_id, t.trainee_id AS kept_id
FROM raw_trainees r JOIN trainees t ON t.email = r.email;

INSERT INTO rejected_registrations
SELECT DISTINCT r.registration_id, r.trainee_id, r.program_id, r.registered_on, 'Trainee does not exist'
FROM raw_registrations r LEFT JOIN trainee_map m ON m.raw_id = r.trainee_id
WHERE m.kept_id IS NULL;

INSERT INTO registrations
WITH fixed AS (
  SELECT DISTINCT r.registration_id, m.kept_id, r.program_id,
    CASE WHEN r.registered_on LIKE '%/%'
         THEN substr(r.registered_on,7,4) || '-' || substr(r.registered_on,4,2) || '-' || substr(r.registered_on,1,2)
         ELSE r.registered_on END AS registered_on,
    NULLIF(r.completed_on, '') AS completed_on,
    CASE WHEN lower(r.status) IN ('completed','complete')     THEN 'Completed'
         WHEN lower(r.status) IN ('withdrawn','dropped')      THEN 'Withdrawn'
         WHEN lower(r.status) IN ('in progress','in-progress') THEN 'In Progress' END AS status,
    CAST(r.attendance_pct AS INTEGER) AS att
  FROM raw_registrations r JOIN trainee_map m ON m.raw_id = r.trainee_id
)
SELECT registration_id, kept_id, program_id, registered_on,
  CASE WHEN completed_on >= registered_on THEN completed_on END,
  status,
  CASE WHEN att BETWEEN 0 AND 100 THEN att END
FROM fixed;
