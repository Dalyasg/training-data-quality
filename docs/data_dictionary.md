# Data dictionary

Classification is my own simple scheme: **Personal** (points to a person) or **Internal** (does not, on its own).

| Table | Column | Meaning | Type | Allowed values | Classification |
|---|---|---|---|---|---|
| trainees | trainee_id | Unique trainee code | Text | T + 4 digits | Personal (links to a person) |
| trainees | city | City of residence | Text | 5 standard names | Personal |
| trainees | birth_year | Year of birth | Integer | 1950 to 2010, or empty | Personal |
| trainees | phone | Mobile number | Text | 10 digits, or empty | Personal |
| trainees | email | Email address | Text | Unique | Personal |
| programs | program_id | Unique program code | Text | P + 2 digits | Internal |
| programs | program_name | Program name | Text | Not empty | Internal |
| programs | department | Owning department | Text | Not empty | Internal |
| programs | hours | Program length in hours | Integer | Above 0 | Internal |
| registrations | registration_id | Unique registration code | Text | R + 5 digits | Internal |
| registrations | trainee_id | Who registered | Text | Must exist in trainees | Personal (links to a person) |
| registrations | program_id | Which program | Text | Must exist in programs | Internal |
| registrations | registered_on | Registration date | Text | YYYY-MM-DD | Internal |
| registrations | completed_on | Completion date | Text | Not before registered_on, or empty | Internal |
| registrations | status | Current state | Text | Completed, Withdrawn, In Progress | Internal |
| registrations | attendance_pct | Attendance percentage | Integer | 0 to 100, or empty | Internal |

`rejected_registrations` holds the rows that were not loaded, with the reason for each.
