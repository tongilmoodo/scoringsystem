-- ============================================================
-- 038_seed_additional_adults.sql
-- Adds the 6 adult athletes (Forms + Sparring) if not already
-- present in the live database (idempotent, no duplicates).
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
    RAISE NOTICE 'No tournament found. Skipping additional adults seed.';
    RETURN;
  END IF;

  -- Ensure Female Adult Below Black Belt White 56–65 Kgs event exists
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status)
  SELECT v_tid, 'Individual Sparring — Female Adult Below Black Belt — White — 56–65 Kgs', 'sparring_kumite', 'female'::gender_type, 'adult', 'White Belt', '56–65 Kgs', 2, 120, 30, 120, 'live'
  WHERE NOT EXISTS (
    SELECT 1 FROM events e
    WHERE e.tournament_id = v_tid
      AND e.name = 'Individual Sparring — Female Adult Below Black Belt — White — 56–65 Kgs'
  );

  CREATE TEMP TABLE _seed_extra_adults (
    name TEXT,
    team TEXT,
    country_code CHAR(2),
    forms_event TEXT,
    sparring_event TEXT
  ) ON COMMIT DROP;

  INSERT INTO _seed_extra_adults (name, team, country_code, forms_event, sparring_event) VALUES
  ('Gain Martina Muruka',    'Kenya', 'KE', 'Adult Female — Forms — Below Black Belt', 'Individual Sparring — Female Adult Below Black Belt — Green — 66–75 Kgs'),
  ('Jungsoo Ouda Odhiambo',  'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',   'Individual Sparring — Male Adult Below Black Belt — Blue — 66–75 Kgs'),
  ('Shukurani Katana Charo', 'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',   'Individual Sparring — Male Adult Below Black Belt — Blue — 56–65 Kgs'),
  ('Bumsan Ntahonkuriye',    'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',   'Individual Sparring — Male Adult Below Black Belt — Green — 56–65 Kgs'),
  ('Sharon Kosgey Jebet',    'Kenya', 'KE', 'Adult Female — Forms — Below Black Belt', 'Individual Sparring — Female Adult Below Black Belt — Green — 56–65 Kgs'),
  ('Viva Hyeon Wangowe',     'Kenya', 'KE', 'Adult Female — Forms — Below Black Belt', 'Individual Sparring — Female Adult Below Black Belt — White — 56–65 Kgs');

  FOR v_rec IN SELECT * FROM _seed_extra_adults LOOP
    -- 1. Forms (insert + create solo scheduled match if not already in Forms event)
    SELECT id, COALESCE(round_duration_seconds, 420), COALESCE(rounds, 1), COALESCE(break_duration_seconds, 0)
    INTO v_eid, v_dur, v_rounds, v_break
    FROM events
    WHERE tournament_id = v_tid AND name = v_rec.forms_event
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

    -- 2. Sparring (insert only if not already in any sparring event)
    SELECT id INTO v_eid FROM events
    WHERE tournament_id = v_tid AND name = v_rec.sparring_event LIMIT 1;

    IF v_eid IS NOT NULL AND NOT EXISTS (
      SELECT 1
      FROM athletes a
      JOIN events e ON e.id = a.event_id
      WHERE e.tournament_id = v_tid
        AND e.category = 'sparring_kumite'
        AND lower(a.name) = lower(v_rec.name)
    ) THEN
      INSERT INTO athletes (event_id, name, team, country_code)
      VALUES (v_eid, v_rec.name, v_rec.team, v_rec.country_code);
    END IF;
  END LOOP;
END;
$$;
