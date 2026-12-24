-- ============================================================
-- 046_special_match_griffin_vs_frank.sql
-- Creates a special Sparring category & match:
-- Griffin Nyongesa vs Frank Moen (2 rounds x 2 min, 30s break).
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_eid UUID;
  v_griffin_id UUID;
  v_frank_id UUID;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RETURN;
  END IF;

  -- 1. Create the special category if it does not exist
  INSERT INTO events (
    tournament_id, name, category, gender, age_group, division,
    rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, bracket_status
  )
  SELECT
    v_tid,
    'Individual Sparring — Boys Special Match',
    'sparring_kumite',
    'male'::gender_type,
    'junior',
    'Special Match',
    2, 120, 30, 120, 'published'
  WHERE NOT EXISTS (
    SELECT 1 FROM events e
    WHERE e.tournament_id = v_tid
      AND e.name = 'Individual Sparring — Boys Special Match'
  );

  SELECT id INTO v_eid FROM events
  WHERE tournament_id = v_tid
    AND name = 'Individual Sparring — Boys Special Match'
  LIMIT 1;

  -- 2. Register Griffin Nyongesa and Frank Moen in this special category
  SELECT id INTO v_griffin_id FROM athletes
  WHERE event_id = v_eid AND lower(name) = 'griffin nyongesa' LIMIT 1;

  IF v_griffin_id IS NULL THEN
    INSERT INTO athletes (event_id, name, team, country_code, lot_number)
    VALUES (v_eid, 'Griffin Nyongesa', 'Kenya', 'KE', 1)
    RETURNING id INTO v_griffin_id;
  END IF;

  SELECT id INTO v_frank_id FROM athletes
  WHERE event_id = v_eid AND lower(name) = 'frank moen' LIMIT 1;

  IF v_frank_id IS NULL THEN
    INSERT INTO athletes (event_id, name, team, country_code, lot_number)
    VALUES (v_eid, 'Frank Moen', 'Kenya', 'KE', 2)
    RETURNING id INTO v_frank_id;
  END IF;

  -- 3. Create the scheduled match if not already created
  IF NOT EXISTS (
    SELECT 1 FROM matches WHERE event_id = v_eid
  ) THEN
    INSERT INTO matches (
      event_id, court_number, round, match_number, current_round, total_rounds,
      blue_athlete_id, red_athlete_id, status,
      timer_seconds, max_time, break_timer_seconds, takedown_timer_seconds
    ) VALUES (
      v_eid, NULL, 'final', 1, 1, 2,
      v_griffin_id, v_frank_id, 'scheduled',
      120, 120, 30, 30
    );
  END IF;

  UPDATE events SET bracket_status = 'published' WHERE id = v_eid;
END;
$$;
