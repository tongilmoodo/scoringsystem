-- ============================================================
-- 036_seed_forms_brackets_pdf.sql
-- Adds all Forms athletes from the 3-page "Forms Brackets" PDF
-- (Junior Boys, Junior Girls, Youth Male, Youth Female,
--  Adult Male Below Black Belt, Adult Female Below Black Belt)
-- without duplicating names in the same event, and creates
-- scheduled solo Form matches for newly added athletes.
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_rec RECORD;
  v_eid UUID;
  v_aid UUID;
  v_lot INT;
  v_max_match INT;
  v_dur INT;
  v_rounds INT;
  v_break INT;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RAISE NOTICE 'No tournament found. Skipping Forms PDF seed.';
    RETURN;
  END IF;

  CREATE TEMP TABLE _seed_forms_pdf (
    name TEXT,
    team TEXT,
    country_code CHAR(2),
    event_name TEXT
  ) ON COMMIT DROP;

  INSERT INTO _seed_forms_pdf (name, team, country_code, event_name) VALUES
  -- JUNIOR BOYS - FORMS (White Belt)
  ('Harvey Christopher Wanjala', 'Kenya', 'KE', 'Junior Boys — Forms — White Belt'),
  ('Carbriel Mukatia',           'Kenya', 'KE', 'Junior Boys — Forms — White Belt'),
  ('Elvis Wekesa',               'Kenya', 'KE', 'Junior Boys — Forms — White Belt'),
  ('Oscar Wekesa',               'Kenya', 'KE', 'Junior Boys — Forms — White Belt'),
  ('Fidelius Wanjala',           'Kenya', 'KE', 'Junior Boys — Forms — White Belt'),
  ('Darren Wenani',              'Kenya', 'KE', 'Junior Boys — Forms — White Belt'),
  ('Hosea Misiko',               'Kenya', 'KE', 'Junior Boys — Forms — White Belt'),
  ('Griffin Nyongesa',           'Kenya', 'KE', 'Junior Boys — Forms — White Belt'),
  ('Calstars Waiswa',            'Kenya', 'KE', 'Junior Boys — Forms — White Belt'),
  -- JUNIOR BOYS - FORMS (Yellow Belt)
  ('Suleiman Mazera Hassan',     'Kenya', 'KE', 'Junior Boys — Forms — Yellow Belt'),
  ('Ian Mwita',                  'Kenya', 'KE', 'Junior Boys — Forms — Yellow Belt'),
  -- JUNIOR BOYS - FORMS (Green Belt)
  ('Reagan Wekesa Karani',       'Kenya', 'KE', 'Junior Boys — Forms — Green Belt'),

  -- JUNIOR GIRLS - FORMS (Yellow Belt)
  ('Esther Sifuna',              'Kenya', 'KE', 'Junior Girls — Forms — Yellow Belt'),
  ('Zulpha Kadzo Hassan',        'Kenya', 'KE', 'Junior Girls — Forms — Yellow Belt'),

  -- YOUTH MALE - FORMS (White Belt)
  ('Liam Mwangecho',             'Kenya', 'KE', 'Youth Male — Forms — White Belt'),
  ('Eliud Wangila',              'Kenya', 'KE', 'Youth Male — Forms — White Belt'),
  ('Levy Mukhwana',              'Kenya', 'KE', 'Youth Male — Forms — White Belt'),
  ('Nicodemus Wafula',           'Kenya', 'KE', 'Youth Male — Forms — White Belt'),
  ('Clinton Wafula',             'Kenya', 'KE', 'Youth Male — Forms — White Belt'),
  ('Erick Wekesa',               'Kenya', 'KE', 'Youth Male — Forms — White Belt'),
  -- YOUTH MALE - FORMS (Yellow Belt)
  ('Felix Bakari',               'Kenya', 'KE', 'Youth Male — Forms — Yellow Belt'),

  -- YOUTH FEMALE - FORMS (White Belt)
  ('Angel Riziki',               'Kenya', 'KE', 'Youth Female — Forms — White Belt'),
  ('Belinda Nelima',             'Kenya', 'KE', 'Youth Female — Forms — White Belt'),
  ('Branice Naliaka',            'Kenya', 'KE', 'Youth Female — Forms — White Belt'),
  ('Ledisha Mukhwana',           'Kenya', 'KE', 'Youth Female — Forms — White Belt'),
  ('Purity Wanjala',             'Kenya', 'KE', 'Youth Female — Forms — White Belt'),
  ('Abigael Nangila',            'Kenya', 'KE', 'Youth Female — Forms — White Belt'),
  -- YOUTH FEMALE - FORMS (Yellow Belt)
  ('Aisha Swalleh Mwakauzwa',    'Kenya', 'KE', 'Youth Female — Forms — Yellow Belt'),
  -- YOUTH FEMALE - FORMS (Green Belt)
  ('Lavender Andika',            'Kenya', 'KE', 'Youth Female — Forms — Green Belt'),
  ('Nicole Imily',               'Kenya', 'KE', 'Youth Female — Forms — Green Belt'),
  -- YOUTH FEMALE - FORMS (Blue Belt)
  ('Hafswa Musa',                'Kenya', 'KE', 'Youth Female — Forms — Blue Belt'),
  ('Nina Inan',                  'Kenya', 'KE', 'Youth Female — Forms — Blue Belt'),

  -- ADULT MALE - FORMS BELOW BLACK BELT (25 athletes)
  ('Hamad Swaleh Mwakauzwa',     'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Joseph Mumba',               'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Aluanos Muloma',             'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Andrew Barasa',              'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('John Mbaya',                 'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Preston Mwakio',             'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Samuel Odhiambo',            'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Tonex Masika',               'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Tony Simiyu',                'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Wafula Mark',                'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Aggrey Okeyo',               'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Daniel Chege',               'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Emmanuel Mwadime',           'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Ezekiel Simiyu',             'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Hussein Ali Bedzame',        'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Mark Salim',                 'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Mohammad Charo',             'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Salim Mwakauzwa',            'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Suleiman Kuvyoda',           'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Daniel Simiyu',              'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Dennis Wekesa',              'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Isaac Odiere',               'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Joseph Mutua',               'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('John Mbagi',                 'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Peter Kazungu',              'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),
  ('Bumsan Ntahonkuriye',        'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt'),

  -- ADULT FEMALE - FORMS BELOW BLACK BELT (2 athletes)
  ('Deborah Machuma',            'Kenya', 'KE', 'Adult Female — Forms — Below Black Belt'),
  ('Metrine Gimogi',             'Kenya', 'KE', 'Adult Female — Forms — Below Black Belt');

  FOR v_rec IN SELECT * FROM _seed_forms_pdf LOOP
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

      SELECT COALESCE(MAX(match_number), 0) + 1 INTO v_max_match FROM matches WHERE event_id = v_eid;

      INSERT INTO matches (
        event_id, court_number, round, match_number, current_round, total_rounds,
        blue_athlete_id, red_athlete_id, blue_score, red_score, blue_fouls, red_fouls,
        status, timer_seconds, max_time, break_timer_seconds, takedown_timer_seconds
      ) VALUES (
        v_eid, NULL, 'final', v_max_match, 1, v_rounds,
        v_aid, NULL, 0, 0, 0, 0,
        'scheduled', v_dur, v_dur, v_break, 30
      );

      UPDATE events SET bracket_status = 'published' WHERE id = v_eid;
    END IF;
  END LOOP;
END;
$$;
