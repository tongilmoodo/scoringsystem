-- ============================================================
-- 044_mark_wafula_third_place.sql
-- Adds Mark Wafula (75 kgs, 18 yrs, Green Belt) to
-- "Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs"
-- and sets up the 3rd-place match: Preston Mwakio vs Mark Wafula.
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_eid UUID;
  v_mark_id UUID;
  v_preston_id UUID;
  v_third_id UUID;
  v_final_num INT;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RETURN;
  END IF;

  SELECT id INTO v_eid FROM events
  WHERE tournament_id = v_tid
    AND name = 'Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs'
  LIMIT 1;

  IF v_eid IS NULL THEN
    RAISE EXCEPTION 'Event "Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs" not found';
  END IF;

  -- Ensure Mark Wafula is registered in this event
  SELECT id INTO v_mark_id FROM athletes
  WHERE event_id = v_eid AND lower(name) = 'mark wafula' LIMIT 1;

  IF v_mark_id IS NULL THEN
    INSERT INTO athletes (event_id, name, team, country_code)
    VALUES (v_eid, 'Mark Wafula', 'Kenya', 'KE')
    RETURNING id INTO v_mark_id;
  END IF;

  -- Find Preston Mwakio in this event
  SELECT id INTO v_preston_id FROM athletes
  WHERE event_id = v_eid AND lower(name) = 'preston mwakio' LIMIT 1;

  -- Find or create the third_place match for this event
  SELECT id INTO v_third_id FROM matches
  WHERE event_id = v_eid AND round = 'third_place' LIMIT 1;

  IF v_third_id IS NOT NULL THEN
    UPDATE matches
    SET blue_athlete_id = COALESCE(v_preston_id, blue_athlete_id),
        red_athlete_id  = v_mark_id,
        status          = CASE WHEN status = 'completed' THEN status ELSE 'scheduled' END,
        updated_at      = NOW()
    WHERE id = v_third_id;
  ELSE
    SELECT COALESCE(MAX(match_number), 0) + 1 INTO v_final_num FROM matches WHERE event_id = v_eid;
    INSERT INTO matches (
      event_id, court_number, round, match_number, current_round, total_rounds,
      blue_athlete_id, red_athlete_id, status,
      timer_seconds, max_time, break_timer_seconds, takedown_timer_seconds
    ) VALUES (
      v_eid, NULL, 'third_place', v_final_num, 1, 2,
      v_preston_id, v_mark_id, 'scheduled',
      120, 120, 30, 30
    );
  END IF;
END;
$$;
