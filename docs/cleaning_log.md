# Cleaning log

| # | Problem | Raw rows | Decision | Reason |
|---|---|---|---|---|
| 1 | Missing phone | 22 | Keep the row, phone empty | The trainee is real, only the contact is missing |
| 2 | Phone is not 10 digits | 15 | Set phone to empty | A wrong number is worse than no number |
| 3 | Repeated trainee | 18 | Keep the lowest trainee_id, move registrations to it | Same email means same person, and no registration is lost |
| 4 | Impossible birth year | 6 | Set to empty | The true value is unknown, so it is not guessed |
| 5 | City spelled differently | 70 | Map to 5 standard names | Otherwise one city is counted as several |
| 6 | Repeated registration row | 25 | Keep one | The rows are identical |
| 7 | Trainee does not exist | 9 | Move to rejected_registrations | Cannot be linked, but the source owner should review it |
| 8 | Attendance above 100 | 5 | Set to empty | Capping at 100 would invent a value |
| 9 | Mixed date formats | 120 | Convert to YYYY-MM-DD | Text dates only compare correctly in one format |
| 10 | Completed before registered | 7 | Set completed_on to empty, keep status | One date is wrong, and the data does not show which |
| 11 | Status spelled differently | 110 | Map to 3 standard names | Otherwise the rates are wrong |

**Found after cleaning:** merging repeated trainees left 11 extra registrations for a program the same trainee was already in.
They have different registration codes, so they may be real repeats. They were kept and flagged here.
