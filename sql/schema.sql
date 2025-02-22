CREATE SCHEMA IF NOT EXISTS gs_scholar_journey_ledger;

CREATE TABLE IF NOT EXISTS gs_scholar_journey_ledger.scholars (
  scholar_id SERIAL PRIMARY KEY,
  full_name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  program TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS gs_scholar_journey_ledger.events (
  event_id SERIAL PRIMARY KEY,
  scholar_id INTEGER NOT NULL REFERENCES gs_scholar_journey_ledger.scholars (scholar_id),
  event_type TEXT NOT NULL,
  event_date DATE NOT NULL,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS events_event_date_idx
  ON gs_scholar_journey_ledger.events (event_date);

CREATE INDEX IF NOT EXISTS events_event_type_idx
  ON gs_scholar_journey_ledger.events (event_type);
