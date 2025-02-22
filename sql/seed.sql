INSERT INTO gs_scholar_journey_ledger.scholars (full_name, email, program)
VALUES
  ('Ava James', 'ava.james@groupscholar.org', 'STEM Scholars'),
  ('Miguel Torres', 'miguel.torres@groupscholar.org', 'Leadership Fellows'),
  ('Priya Singh', 'priya.singh@groupscholar.org', 'Community Catalyst');

INSERT INTO gs_scholar_journey_ledger.events (scholar_id, event_type, event_date, notes)
VALUES
  (1, 'checkin', '2026-01-15', 'Mid-year check-in and goal reset.'),
  (1, 'milestone', '2026-02-03', 'Accepted to summer research program.'),
  (2, 'application', '2026-01-20', 'Submitted scholarship application.'),
  (2, 'award', '2026-02-05', 'Awarded travel grant for conference.'),
  (3, 'checkin', '2026-01-28', 'Discussed mentorship pairing options.');
