-- ============================================================
-- 041_third_place_playoff.sql
-- 1. Updates end_match() so when a semi_final completes, the
--    loser is automatically placed into the event's third_place
--    match (SF1 loser -> blue, SF2 loser -> red).
-- 2. Backfills a third_place match for any existing Sparring
--    event that has semi_final matches and no third_place yet,
--    and populates any already-completed semi_final losers.
-- ============================================================

CREATE OR REPLACE FUNCTION end_match(
  p_match_id UUID, p_winner_side player_side, p_win_method win_method DEFAULT 'points'
)
RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
  v_match RECORD; v_winner_id UUID; v_loser_id UUID; v_court INT;
  v_tournament UUID; v_next_scheduled RECORD; v_result JSONB;
  v_third_id UUID;
BEGIN
  SELECT * INTO v_match FROM matches WHERE id = p_match_id;
  IF v_match.status IN ('completed', 'scheduled') THEN
    RETURN jsonb_build_object('success', false, 'error', 'Match already ended or not started');
  END IF;

  v_court := v_match.court_number;
  v_tournament := COALESCE(v_match.tournament_id,
    (SELECT tournament_id FROM events WHERE id = v_match.event_id));

  IF p_winner_side = 'blue' THEN
    v_winner_id := v_match.blue_athlete_id;
    v_loser_id := v_match.red_athlete_id;
  ELSIF p_winner_side = 'red' THEN
    v_winner_id := v_match.red_athlete_id;
    v_loser_id := v_match.blue_athlete_id;
  ELSE
    v_winner_id := NULL;
    v_loser_id := NULL;
  END IF;

  UPDATE matches
  SET status = 'completed', winner_id = v_winner_id, win_method = p_win_method,
      ended_at = NOW(), timer_seconds = 0,
      round_scores = COALESCE(round_scores, '{}') || jsonb_build_object(
        'final', jsonb_build_object('blue', blue_score, 'red', red_score)),
      updated_at = NOW()
  WHERE id = p_match_id;

  IF v_match.next_match_id IS NOT NULL AND v_winner_id IS NOT NULL THEN
    IF v_match.next_match_position = 'blue' THEN
      UPDATE matches SET blue_athlete_id = v_winner_id, updated_at = NOW() WHERE id = v_match.next_match_id;
    ELSIF v_match.next_match_position = 'red' THEN
      UPDATE matches SET red_athlete_id = v_winner_id, updated_at = NOW() WHERE id = v_match.next_match_id;
    END IF;
  END IF;

  -- Send semi-final loser to the 3rd-place playoff match
  IF v_match.round = 'semi_final' AND v_loser_id IS NOT NULL THEN
    SELECT id INTO v_third_id
    FROM matches
    WHERE event_id = v_match.event_id AND round = 'third_place'
    LIMIT 1;

    IF v_third_id IS NOT NULL THEN
      IF v_match.next_match_position = 'blue' THEN
        UPDATE matches SET blue_athlete_id = v_loser_id, updated_at = NOW() WHERE id = v_third_id;
      ELSE
        UPDATE matches SET red_athlete_id = v_loser_id, updated_at = NOW() WHERE id = v_third_id;
      END IF;
    END IF;
  END IF;

  SELECT * INTO v_next_scheduled
  FROM matches
  WHERE COALESCE(tournament_id, (SELECT tournament_id FROM events e WHERE e.id = matches.event_id)) = v_tournament
    AND status = 'scheduled' AND court_number IS NULL AND event_id = v_match.event_id
  ORDER BY match_number ASC, created_at ASC LIMIT 1;

  IF v_next_scheduled IS NOT NULL THEN
    UPDATE matches SET court_number = v_court, status = 'assigned', updated_at = NOW()
    WHERE id = v_next_scheduled.id;
    v_result := jsonb_build_object('success', true, 'match_id', p_match_id, 'winner_id', v_winner_id,
      'win_method', p_win_method, 'auto_advanced', true, 'next_match_id', v_next_scheduled.id,
      'next_match_number', v_next_scheduled.match_number, 'court', v_court,
      'message', 'Match ended. Next match auto-loaded to Court ' || v_court);
  ELSE
    v_result := jsonb_build_object('success', true, 'match_id', p_match_id, 'winner_id', v_winner_id,
      'win_method', p_win_method, 'auto_advanced', false,
      'message', 'Match ended. No more matches for this event.');
  END IF;

  RETURN v_result;
END;
$$;

GRANT EXECUTE ON FUNCTION end_match(UUID, player_side, win_method) TO anon, authenticated, service_role;

-- Backfill third_place matches for existing Sparring brackets that have semi_finals
DO $$
DECLARE
  v_ev RECORD;
  v_final RECORD;
  v_third_id UUID;
  v_sf RECORD;
  v_loser UUID;
BEGIN
  FOR v_ev IN
    SELECT DISTINCT e.id, COALESCE(e.rounds, 2) AS rounds,
           COALESCE(e.round_duration_seconds, 120) AS dur,
           COALESCE(e.break_duration_seconds, 30) AS brk
    FROM events e
    JOIN matches m ON m.event_id = e.id
    WHERE e.category IN ('sparring_kumite', 'team_sparring_5_person')
      AND m.round = 'semi_final'
      AND NOT EXISTS (
        SELECT 1 FROM matches m2 WHERE m2.event_id = e.id AND m2.round = 'third_place'
      )
  LOOP
    SELECT id, match_number INTO v_final
    FROM matches
    WHERE event_id = v_ev.id AND round = 'final'
    LIMIT 1;

    IF v_final IS NOT NULL THEN
      -- Bump Final match_number by 1 so third_place sits right before Final
      UPDATE matches SET match_number = v_final.match_number + 1 WHERE id = v_final.id;

      INSERT INTO matches (
        event_id, court_number, round, match_number, current_round, total_rounds,
        status, timer_seconds, max_time, break_timer_seconds, takedown_timer_seconds
      ) VALUES (
        v_ev.id, NULL, 'third_place', v_final.match_number, 1, v_ev.rounds,
        'scheduled', v_ev.dur, v_ev.dur, v_ev.brk, 30
      )
      RETURNING id INTO v_third_id;

      -- Populate any already-completed semi_final losers
      FOR v_sf IN
        SELECT blue_athlete_id, red_athlete_id, winner_id, next_match_position
        FROM matches
        WHERE event_id = v_ev.id AND round = 'semi_final' AND status = 'completed' AND winner_id IS NOT NULL
      LOOP
        v_loser := CASE WHEN v_sf.winner_id = v_sf.blue_athlete_id THEN v_sf.red_athlete_id ELSE v_sf.blue_athlete_id END;
        IF v_loser IS NOT NULL THEN
          IF v_sf.next_match_position = 'blue' THEN
            UPDATE matches SET blue_athlete_id = v_loser WHERE id = v_third_id;
          ELSE
            UPDATE matches SET red_athlete_id = v_loser WHERE id = v_third_id;
          END IF;
        END IF;
      END LOOP;
    END IF;
  END LOOP;
END;
$$;
