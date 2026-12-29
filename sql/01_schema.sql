-- Step 1: raw tables. Each CSV is imported into its raw_ table.
-- Everything is TEXT on purpose: raw data stays exactly as received.
CREATE TABLE raw_trainees (trainee_id TEXT, city TEXT, birth_year TEXT, phone TEXT, email TEXT);
CREATE TABLE raw_programs (program_id TEXT, program_name TEXT, department TEXT, hours TEXT);
CREATE TABLE raw_registrations (registration_id TEXT, trainee_id TEXT, program_id TEXT,
  registered_on TEXT, completed_on TEXT, status TEXT, attendance_pct TEXT);

-- Clean tables, with types and rules.
CREATE TABLE programs (
  program_id   TEXT PRIMARY KEY,
  program_name TEXT NOT NULL,
  department   TEXT NOT NULL,
  hours        INTEGER NOT NULL CHECK (hours > 0)
);

CREATE TABLE trainees (
  trainee_id TEXT PRIMARY KEY,
  city       TEXT NOT NULL CHECK (city IN ('Riyadh','Jeddah','Dammam','Makkah','Madinah')),
  birth_year INTEGER CHECK (birth_year BETWEEN 1950 AND 2010),
  phone      TEXT CHECK (length(phone) = 10),
  email      TEXT NOT NULL UNIQUE
);

CREATE TABLE registrations (
  registration_id TEXT PRIMARY KEY,
  trainee_id      TEXT NOT NULL REFERENCES trainees(trainee_id),
  program_id      TEXT NOT NULL REFERENCES programs(program_id),
  registered_on   TEXT NOT NULL,
  completed_on    TEXT CHECK (completed_on >= registered_on),
  status          TEXT NOT NULL CHECK (status IN ('Completed','Withdrawn','In Progress')),
  attendance_pct  INTEGER CHECK (attendance_pct BETWEEN 0 AND 100)
);

-- Rows that cannot be trusted are kept here for follow-up, not deleted.
CREATE TABLE rejected_registrations (
  registration_id TEXT PRIMARY KEY, trainee_id TEXT, program_id TEXT, registered_on TEXT, reason TEXT NOT NULL
);
