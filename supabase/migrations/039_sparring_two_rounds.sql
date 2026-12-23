-- ============================================================
-- 039_sparring_two_rounds.sql
-- Sets ALL fighting (sparring_kumite & team_sparring_5_person)
-- events and non-completed matches to 2 rounds (2 min + 30s break).
-- ============================================================

UPDATE events
SET rounds                 = 2,
    round_duration_seconds = 120,
    break_duration_seconds = 30,
    timer_duration_seconds = 120,
    description            = '2 rounds x 2 min / 30s break'
WHERE category IN ('sparring_kumite', 'team_sparring_5_person');

UPDATE matches m
SET total_rounds        = 2,
    break_timer_seconds = 30
FROM events e
WHERE m.event_id = e.id
  AND e.category IN ('sparring_kumite', 'team_sparring_5_person')
  AND m.status <> 'completed';
