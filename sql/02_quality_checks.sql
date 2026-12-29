-- Step 2: measure the problems before fixing anything.
-- 1. Missing phone
SELECT COUNT(*) FROM raw_trainees WHERE phone IS NULL OR phone = '';
-- 2. Phone is not 10 digits
SELECT COUNT(*) FROM raw_trainees WHERE phone <> '' AND length(phone) <> 10;
-- 3. Repeated trainee rows (same email)
SELECT COUNT(*) - COUNT(DISTINCT email) FROM raw_trainees;
-- 4. Birth year outside 1950 to 2010
SELECT COUNT(*) FROM raw_trainees WHERE CAST(birth_year AS INTEGER) NOT BETWEEN 1950 AND 2010;
-- 5. City name is not standard
SELECT COUNT(*) FROM raw_trainees WHERE city NOT IN ('Riyadh','Jeddah','Dammam','Makkah','Madinah');
-- 6. Repeated registration rows
SELECT COUNT(*) - COUNT(DISTINCT registration_id) FROM raw_registrations;
-- 7. Registration for a trainee who does not exist
SELECT COUNT(*) FROM raw_registrations r LEFT JOIN raw_trainees t ON t.trainee_id = r.trainee_id WHERE t.trainee_id IS NULL;
-- 8. Attendance above 100
SELECT COUNT(*) FROM raw_registrations WHERE CAST(attendance_pct AS INTEGER) > 100;
-- 9. Date is not YYYY-MM-DD
SELECT COUNT(*) FROM raw_registrations WHERE registered_on LIKE '%/%';
-- 10. Completed before registered (dates are converted to one format first)
SELECT COUNT(*) FROM raw_registrations WHERE completed_on <> '' AND completed_on <
  CASE WHEN registered_on LIKE '%/%'
       THEN substr(registered_on,7,4) || '-' || substr(registered_on,4,2) || '-' || substr(registered_on,1,2)
       ELSE registered_on END;
-- 11. Status is not standard
SELECT COUNT(*) FROM raw_registrations WHERE status NOT IN ('Completed','Withdrawn','In Progress');
