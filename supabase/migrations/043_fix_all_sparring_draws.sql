-- ============================================================
-- 043_fix_all_sparring_draws.sql
-- Repairs Sparring brackets where matches show TBD despite
-- having athletes:
-- 1. Fixes bye winners that were accidentally placed into
--    third_place instead of final in 3-athlete brackets.
-- 2. Re-syncs any completed match whose winner was not
--    propagated to its next_match_id.
-- 3. Re-syncs any completed semi_final whose loser was not
--    propagated to third_place.
-- ============================================================

DO $$
DECLARE
  v_m RECORD;
  v_loser UUID;
  v_third_id UUID;
BEGIN
  -- 1. Clear any bye-match winners that were mistakenly placed in third_place
  UPDATE matches tp
  SET blue_athlete_id = NULL
  WHERE tp.round = 'third_place'
    AND tp.status = 'scheduled'
    AND tp.blue_athlete_id IS NOT NULL
    AND EXISTS (
      SELECT 1 FROM matches sf
      WHERE sf.event_id = tp.event_id
        AND sf.round = 'semi_final'
        AND sf.red_athlete_id IS NULL
        AND sf.winner_id = tp.blue_athlete_id
    );

  UPDATE matches tp
  SET red_athlete_id = NULL
  WHERE tp.round = 'third_place'
    AND tp.status = 'scheduled'
    AND tp.red_athlete_id IS NOT NULL
    AND EXISTS (
      SELECT 1 FROM matches sf
      WHERE sf.event_id = tp.event_id
        AND sf.round = 'semi_final'
        AND sf.red_athlete_id IS NULL
        AND sf.winner_id = tp.red_athlete_id
    );

  -- 2. Propagate every completed match's winner to its next_match_id
  FOR v_m IN
    SELECT id, event_id, round, blue_athlete_id, red_athlete_id, winner_id, next_match_id, next_match_position
    FROM matches
    WHERE status = 'completed'
      AND winner_id IS NOT NULL
  LOOP
    IF v_m.next_match_id IS NOT NULL THEN
      IF v_m.next_match_position = 'blue' THEN
        UPDATE matches SET blue_athlete_id = v_m.winner_id
        WHERE id = v_m.next_match_id AND blue_athlete_id IS DISTINCT FROM v_m.winner_id;
      ELSIF v_m.next_match_position = 'red' THEN
        UPDATE matches SET red_athlete_id = v_m.winner_id
        WHERE id = v_m.next_match_id AND red_athlete_id IS DISTINCT FROM v_m.winner_id;
      END IF;
    END IF;

    -- 3. Propagate semi_final losers (when not a bye) to third_place
    IF v_m.round = 'semi_final' AND v_m.blue_athlete_id IS NOT NULL AND v_m.red_athlete_id IS NOT NULL THEN
      v_loser := CASE WHEN v_m.winner_id = v_m.blue_athlete_id THEN v_m.red_athlete_id ELSE v_m.blue_athlete_id END;
      SELECT id INTO v_third_id FROM matches WHERE event_id = v_m.event_id AND round = 'third_place' LIMIT 1;
      IF v_third_id IS NOT NULL AND v_loser IS NOT NULL THEN
        IF v_m.next_match_position = 'blue' THEN
          UPDATE matches SET blue_athlete_id = v_loser WHERE id = v_third_id AND blue_athlete_id IS DISTINCT FROM v_loser;
        ELSE
          UPDATE matches SET red_athlete_id = v_loser WHERE id = v_third_id AND red_athlete_id IS DISTINCT FROM v_loser;
        END IF;
      END IF;
    END IF;
  END LOOP;
END;
$$;
