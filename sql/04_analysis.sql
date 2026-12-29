-- Step 4: questions answered from the clean tables only.
-- Q1: Registrations per program
SELECT p.program_name, COUNT(*) AS registrations
FROM registrations r JOIN programs p USING (program_id) GROUP BY p.program_id ORDER BY registrations DESC;

-- Q2: Completion rate by department (registrations still in progress are left out)
SELECT p.department, COUNT(*) AS finished,
  ROUND(100.0 * SUM(r.status = 'Completed') / COUNT(*), 1) AS completion_pct
FROM registrations r JOIN programs p USING (program_id)
WHERE r.status <> 'In Progress' GROUP BY p.department ORDER BY completion_pct DESC;

-- Q3: Withdrawal rate by program (same rule)
SELECT p.program_name, COUNT(*) AS finished,
  ROUND(100.0 * SUM(r.status = 'Withdrawn') / COUNT(*), 1) AS withdrawal_pct
FROM registrations r JOIN programs p USING (program_id)
WHERE r.status <> 'In Progress' GROUP BY p.program_id ORDER BY withdrawal_pct DESC;

-- Q4: Registrations per month
SELECT substr(registered_on, 1, 7) AS month, COUNT(*) AS registrations
FROM registrations GROUP BY month ORDER BY month;

-- Q5: Average attendance by status
SELECT status, COUNT(attendance_pct) AS n, ROUND(AVG(attendance_pct), 1) AS avg_attendance
FROM registrations WHERE status <> 'In Progress' GROUP BY status;
