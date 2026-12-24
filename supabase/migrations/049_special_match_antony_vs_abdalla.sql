-- ============================================================
-- 049_special_match_antony_vs_abdalla.sql
-- Creates an Adult Special Match:
-- Antony (Blue) vs Abdalla (Red) (2 rounds x 2 min, 30s break).
-- Excluded from official Results & Medal Tables.
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_eid UUID;
  v_antony_id UUID;
  v_abdalla_id UUID;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RETURN;
  END IF;

  INSERT INTO events (
    tournament_id, name, category, gender, age_group, division,
    rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, bracket_status
  )
  SELECT
    v_tid,
    'Individual Sparring — Adult Special Match — Antony vs Abdalla',
    'sparring_kumite',
    'male'::gender_type,
    'adult',
    'Special Match',
    2, 120, 30, 120, 'published'
  WHERE NOT EXISTS (
    SELECT 1 FROM events e
    WHERE e.tournament_id = v_tid
      AND e.name = 'Individual Sparring — Adult Special Match — Antony vs Abdalla'
  );

  SELECT id INTO v_eid FROM events
  WHERE tournament_id = v_tid
    AND name = 'Individual Sparring — Adult Special Match — Antony vs Abdalla'
  LIMIT 1;

  SELECT id INTO v_antony_id FROM athletes
  WHERE event_id = v_eid AND lower(name) = 'antony' LIMIT 1;

  IF v_antony_id IS NULL THEN
    INSERT INTO athletes (event_id, name, team, country_code, lot_number)
    VALUES (v_eid, 'Antony', 'Kenya', 'KE', 1)
    RETURNING id INTO v_antony_id;
  END IF;

  SELECT id INTO v_abdalla_id FROM athletes
  WHERE event_id = v_eid AND lower(name) = 'abdalla' LIMIT 1;

  IF v_abdalla_id IS NULL THEN
    INSERT INTO athletes (event_id, name, team, country_code, lot_number)
    VALUES (v_eid, 'Abdalla', 'Kenya', 'KE', 2)
    RETURNING id INTO v_abdalla_id;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM matches WHERE event_id = v_eid
  ) THEN
    INSERT INTO matches (
      event_id, court_number, round, match_number, current_round, total_rounds,
      blue_athlete_id, red_athlete_id, status,
      timer_seconds, max_time, break_timer_seconds, takedown_timer_seconds
    ) VALUES (
      v_eid, NULL, 'final', 1, 1, 2,
      v_antony_id, v_abdalla_id, 'scheduled',
      120, 120, 30, 30
    );
  END IF;

  UPDATE events SET bracket_status = 'published' WHERE id = v_eid;
END;
$$;
