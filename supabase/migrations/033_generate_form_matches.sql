-- ============================================================
-- 033_generate_form_matches.sql
-- Automatically generates and publishes solo Form matches for
-- every Form event that has registered athletes and no matches yet.
-- Run AFTER 031_update_event_catalog.sql and 032_seed_athletes.sql.
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_ev RECORD;
  v_ath RECORD;
  v_lot INT;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RAISE NOTICE 'No tournament found. Skipping form match generation.';
    RETURN;
  END IF;

  FOR v_ev IN
    SELECT e.id, e.name, e.rounds, e.round_duration_seconds, e.break_duration_seconds
    FROM events e
    WHERE e.tournament_id = v_tid
      AND (e.category::TEXT LIKE '%form_bon_kata%' OR e.category::TEXT LIKE '%special_techniques%')
      AND EXISTS (SELECT 1 FROM athletes a WHERE a.event_id = e.id)
      AND NOT EXISTS (SELECT 1 FROM matches m WHERE m.event_id = e.id)
    ORDER BY e.name
  LOOP
    v_lot := 0;

    -- Assign random lot numbers and create 1 solo match per athlete
    FOR v_ath IN
      SELECT a.id
      FROM athletes a
      WHERE a.event_id = v_ev.id
      ORDER BY random()
    LOOP
      v_lot := v_lot + 1;

      UPDATE athletes SET lot_number = v_lot WHERE id = v_ath.id;

      INSERT INTO matches (
        event_id,
        court_number,
        round,
        match_number,
        current_round,
        total_rounds,
        blue_athlete_id,
        red_athlete_id,
        blue_score,
        red_score,
        blue_fouls,
        red_fouls,
        status,
        timer_seconds,
        max_time,
        break_timer_seconds,
        takedown_timer_seconds,
        next_match_id,
        next_match_position
      ) VALUES (
        v_ev.id,
        NULL,
        'final',
        v_lot,
        1,
        COALESCE(v_ev.rounds, 1),
        v_ath.id,
        NULL,
        0,
        0,
        0,
        0,
        'scheduled',
        COALESCE(v_ev.round_duration_seconds, 420),
        COALESCE(v_ev.round_duration_seconds, 420),
        COALESCE(v_ev.break_duration_seconds, 0),
        30,
        NULL,
        NULL
      );
    END LOOP;

    UPDATE events SET bracket_status = 'published' WHERE id = v_ev.id;
    RAISE NOTICE 'Generated % form matches for %', v_lot, v_ev.name;
  END LOOP;
END;
$$;
