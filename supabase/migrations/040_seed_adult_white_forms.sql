-- ============================================================
-- 040_seed_adult_white_forms.sql
-- Adds the 5 Adult White Belt Forms athletes and creates
-- scheduled solo Form matches for them (idempotent).
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_rec RECORD;
  v_eid UUID;
  v_aid UUID;
  v_lot INT;
  v_match_num INT;
  v_dur INT;
  v_rounds INT;
  v_break INT;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RAISE NOTICE 'No tournament found. Skipping Adult White Belt Forms seed.';
    RETURN;
  END IF;

  CREATE TEMP TABLE _seed_adult_forms (
    name TEXT,
    team TEXT,
    country_code CHAR(2),
    event_name TEXT
  ) ON COMMIT DROP;

  INSERT INTO _seed_adult_forms (name, team, country_code, event_name) VALUES
  -- White belt ladies (19-20 yrs) -> Adult Female — Forms — Below Black Belt
  ('Mitchell Odero', 'Kenya', 'KE', 'Adult Female — Forms — Below Black Belt'),
  ('Amina Matano',   'Kenya', 'KE', 'Adult Female — Forms — Below Black Belt'),
  -- White belt men (21-23 yrs) -> Adult Male — Forms — Below Black Belt
  ('Emmanuel Vaati', 'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Ian Ragira',     'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Peter Ndungu',   'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt');

  FOR v_rec IN SELECT * FROM _seed_adult_forms LOOP
    SELECT id, COALESCE(round_duration_seconds, 420), COALESCE(rounds, 1), COALESCE(break_duration_seconds, 0)
    INTO v_eid, v_dur, v_rounds, v_break
    FROM events
    WHERE tournament_id = v_tid AND name = v_rec.event_name
    LIMIT 1;

    IF v_eid IS NOT NULL AND NOT EXISTS (
      SELECT 1 FROM athletes WHERE event_id = v_eid AND lower(name) = lower(v_rec.name)
    ) THEN
      SELECT COALESCE(MAX(lot_number), 0) + 1 INTO v_lot FROM athletes WHERE event_id = v_eid;

      INSERT INTO athletes (event_id, name, team, country_code, lot_number)
      VALUES (v_eid, v_rec.name, v_rec.team, v_rec.country_code, v_lot)
      RETURNING id INTO v_aid;

      SELECT COALESCE(MAX(match_number), 0) + 1 INTO v_match_num FROM matches WHERE event_id = v_eid;

      INSERT INTO matches (
        event_id, court_number, round, match_number, current_round, total_rounds,
        blue_athlete_id, red_athlete_id, blue_score, red_score, blue_fouls, red_fouls,
        status, timer_seconds, max_time, break_timer_seconds, takedown_timer_seconds
      ) VALUES (
        v_eid, NULL, 'final', v_match_num, 1, v_rounds,
        v_aid, NULL, 0, 0, 0, 0,
        'scheduled', v_dur, v_dur, v_break, 30
      );

      UPDATE events SET bracket_status = 'published' WHERE id = v_eid;
    END IF;
  END LOOP;
END;
$$;
