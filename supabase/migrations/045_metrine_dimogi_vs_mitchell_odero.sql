-- ============================================================
-- 045_metrine_dimogi_vs_mitchell_odero.sql
-- Adds Metrine Dimogi (and Mitchell Odero if missing) to
-- "Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs"
-- and creates a scheduled match: Mitchell Odero vs Metrine Dimogi.
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_eid UUID;
  v_metrine_id UUID;
  v_mitchell_id UUID;
  v_match_num INT;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RETURN;
  END IF;

  -- Ensure event exists
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds)
  SELECT v_tid, 'Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs', 'sparring_kumite', 'female'::gender_type, 'adult', 'White Belt', '45–55 Kgs', 2, 120, 30, 120
  WHERE NOT EXISTS (
    SELECT 1 FROM events e
    WHERE e.tournament_id = v_tid
      AND e.name = 'Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs'
  );

  SELECT id INTO v_eid FROM events
  WHERE tournament_id = v_tid
    AND name = 'Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs'
  LIMIT 1;

  -- Ensure Metrine Dimogi is registered
  SELECT id INTO v_metrine_id FROM athletes
  WHERE event_id = v_eid AND lower(name) = 'metrine dimogi' LIMIT 1;

  IF v_metrine_id IS NULL THEN
    INSERT INTO athletes (event_id, name, team, country_code)
    VALUES (v_eid, 'Metrine Dimogi', 'Kenya', 'KE')
    RETURNING id INTO v_metrine_id;
  END IF;

  -- Ensure Mitchell Odero is registered
  SELECT id INTO v_mitchell_id FROM athletes
  WHERE event_id = v_eid AND lower(name) = 'mitchell odero' LIMIT 1;

  IF v_mitchell_id IS NULL THEN
    INSERT INTO athletes (event_id, name, team, country_code)
    VALUES (v_eid, 'Mitchell Odero', 'Kenya', 'KE')
    RETURNING id INTO v_mitchell_id;
  END IF;

  -- Create the match if not already present
  IF NOT EXISTS (
    SELECT 1 FROM matches
    WHERE event_id = v_eid
      AND (
        (blue_athlete_id = v_mitchell_id AND red_athlete_id = v_metrine_id) OR
        (blue_athlete_id = v_metrine_id  AND red_athlete_id = v_mitchell_id)
      )
  ) THEN
    SELECT COALESCE(MAX(match_number), 0) + 1 INTO v_match_num FROM matches WHERE event_id = v_eid;

    INSERT INTO matches (
      event_id, court_number, round, match_number, current_round, total_rounds,
      blue_athlete_id, red_athlete_id, status,
      timer_seconds, max_time, break_timer_seconds, takedown_timer_seconds
    ) VALUES (
      v_eid, NULL, 'third_place', v_match_num, 1, 2,
      v_mitchell_id, v_metrine_id, 'scheduled',
      120, 120, 30, 30
    );
  END IF;

  UPDATE events SET bracket_status = 'published' WHERE id = v_eid;
END;
$$;
