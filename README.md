# GroupScholar Scholar Journey Ledger

An R-based CLI for tracking scholar milestones, check-ins, and outcomes in a shared Postgres ledger. It captures structured event data for reporting and operational follow-up.

## Features
- Initialize and seed a dedicated Postgres schema
- Add scholar milestone events with notes
- List events for a scholar or across the program
- Summarize activity by event type and date range

## Tech Stack
- R (base CLI + DBI)
- PostgreSQL (production data store)

## Setup
1. Install R packages:
   - `DBI`
   - `RPostgres`
2. Set `DATABASE_URL` in your deployment environment (production only).

Example `DATABASE_URL` format:
```
postgresql://USER:PASSWORD@HOST:PORT/DBNAME
```

## Usage
Run commands from the project root:

```
Rscript bin/gs_scholar_journey_ledger.R init-db
Rscript bin/gs_scholar_journey_ledger.R seed-db
Rscript bin/gs_scholar_journey_ledger.R add-event --scholar-name "Ava James" --scholar-email "ava@example.com" --program "STEM Scholars" --type "checkin" --event-date 2026-02-01 --notes "Mid-year check-in"
Rscript bin/gs_scholar_journey_ledger.R list-events --scholar-email "ava@example.com"
Rscript bin/gs_scholar_journey_ledger.R summary --since 2026-01-01
```

## Schema
All data lives in the `gs_scholar_journey_ledger` schema.

- `scholars`: one row per scholar
- `events`: milestone events for scholars

## Testing
```
Rscript -e 'testthat::test_dir("tests/testthat")'
```

## Notes
- This tool is intended for production use only. Do not point it at local databases.
- Always run `init-db` before `seed-db`.
