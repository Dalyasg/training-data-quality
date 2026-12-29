# Training Data Quality Project

Measuring, cleaning and analysing training registration data with SQL.

**The data is synthetic.** It was generated for practice and contains no real people or organisations. The findings show the method, not real results.

![Dashboard](dashboard/dashboard.png)

## Problem
Registration data arrived in three CSV files with repeated trainees, mixed date formats and inconsistent names. Counting from it directly would give wrong totals and wrong completion rates.

## What was done
1. Loaded the files into raw tables that are never edited
2. Measured quality with 11 SQL checks
3. Cleaned the data into three linked tables whose rules block the same errors from returning
4. Recorded every decision and its reason in the [cleaning log](docs/cleaning_log.md)
5. Answered five questions in SQL and drew a dashboard

## Results
| | Raw | Clean |
|---|---|---|
| Trainees | 518 | 500 |
| Registrations | 1,225 | 1,191 (+ 9 rejected, kept for review) |
| City spellings | 15 | 5 |
| Status spellings | 9 | 3 |
| Rows with mixed date formats | 120 | 0 |

## Findings
- Practical AI Skills has the most registrations (188) and the lowest withdrawal rate (14.8%).
- 79.9% of finished registrations were completed.
- Average attendance was 87.7% for completed registrations and 37.5% for withdrawn ones.

## Run it
```
python run.py
python dashboard/build_dashboard.py
```
`run.py` needs Python only. The dashboard also needs `matplotlib`.

## Files
- `sql/` the four SQL steps
- `docs/` data dictionary and cleaning log
- `data/raw/`, `data/clean/` before and after

## Tools
SQL (SQLite), Python, matplotlib. Built with AI assistance (Claude).
