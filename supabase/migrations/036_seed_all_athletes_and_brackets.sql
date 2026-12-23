-- ============================================================
-- 036_seed_all_athletes_and_brackets.sql
-- 1. Ensures Adult Below Black Belt White & Yellow Belt sparring events exist.
-- 2. Adds all athletes from the registration lists & Kickers Arts Club
--    without duplicating athletes in Forms or Sparring.
-- 3. Generates Form matches (1+ athletes) and single-elimination
--    Sparring brackets (2+ athletes) with bye auto-advancement,
--    and publishes all generated draws.
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_rec RECORD;
  v_eid UUID;
  v_ev RECORD;
  v_ath RECORD;
  v_lot INT;
  v_max_match INT;

  -- Bracket generation variables
  v_ids UUID[];
  v_n INT;
  v_size INT;
  v_byes INT;
  v_round_names TEXT[];
  v_num_rounds INT;
  v_r INT;
  v_i INT;
  v_match_count INT;
  v_next_id UUID;
  v_next_pos player_side;
  v_blue_id UUID;
  v_red_id UUID;
  v_pair_idx INT;
  v_match_num INT;
  v_pair_blue UUID[];
  v_pair_red UUID[];
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RAISE NOTICE 'No tournament found. Skipping.';
    RETURN;
  END IF;

  -- ============================================================
  -- 1. Ensure Adult Below Black Belt White & Yellow Belt Sparring events exist
  -- ============================================================
  FOR v_rec IN
    SELECT * FROM (VALUES
      ('Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs', 'male'::gender_type, 'White Belt', '45–55 Kgs'),
      ('Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs', 'male'::gender_type, 'White Belt', '56–65 Kgs'),
      ('Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs', 'male'::gender_type, 'White Belt', '66–75 Kgs'),
      ('Individual Sparring — Male Adult Below Black Belt — White — 76–85 Kgs', 'male'::gender_type, 'White Belt', '76–85 Kgs'),
      ('Individual Sparring — Male Adult Below Black Belt — White — 86–95 Kgs', 'male'::gender_type, 'White Belt', '86–95 Kgs'),
      ('Individual Sparring — Male Adult Below Black Belt — Yellow — 45–55 Kgs', 'male'::gender_type, 'Yellow Belt', '45–55 Kgs'),
      ('Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs', 'male'::gender_type, 'Yellow Belt', '56–65 Kgs'),
      ('Individual Sparring — Male Adult Below Black Belt — Yellow — 66–75 Kgs', 'male'::gender_type, 'Yellow Belt', '66–75 Kgs'),
      ('Individual Sparring — Male Adult Below Black Belt — Yellow — 76–85 Kgs', 'male'::gender_type, 'Yellow Belt', '76–85 Kgs'),
      ('Individual Sparring — Male Adult Below Black Belt — Yellow — 86–95 Kgs', 'male'::gender_type, 'Yellow Belt', '86–95 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs', 'female'::gender_type, 'White Belt', '45–55 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — White — 56–65 Kgs', 'female'::gender_type, 'White Belt', '56–65 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — White — 66–75 Kgs', 'female'::gender_type, 'White Belt', '66–75 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — White — 76–85 Kgs', 'female'::gender_type, 'White Belt', '76–85 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — White — 86–95 Kgs', 'female'::gender_type, 'White Belt', '86–95 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — Yellow — 45–55 Kgs', 'female'::gender_type, 'Yellow Belt', '45–55 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — Yellow — 56–65 Kgs', 'female'::gender_type, 'Yellow Belt', '56–65 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — Yellow — 66–75 Kgs', 'female'::gender_type, 'Yellow Belt', '66–75 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — Yellow — 76–85 Kgs', 'female'::gender_type, 'Yellow Belt', '76–85 Kgs'),
      ('Individual Sparring — Female Adult Below Black Belt — Yellow — 86–95 Kgs', 'female'::gender_type, 'Yellow Belt', '86–95 Kgs')
    ) AS t(ev_name, gender, belt_rank, division)
  LOOP
    IF NOT EXISTS (SELECT 1 FROM events WHERE tournament_id = v_tid AND name = v_rec.ev_name) THEN
      INSERT INTO events (
        tournament_id, name, category, gender, age_group, belt_rank, division, weight_class,
        rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, description
      ) VALUES (
        v_tid, v_rec.ev_name, 'sparring_kumite', v_rec.gender, 'adult', v_rec.belt_rank, v_rec.division, v_rec.division,
        2, 120, 30, 120, '2 rounds x 2 min / 30s break'
      );
    END IF;
  END LOOP;

  -- ============================================================
  -- 2. Stage all new athletes (Forms & Sparring)
  -- ============================================================
  CREATE TEMP TABLE IF NOT EXISTS _reg_athletes (
    name TEXT,
    team TEXT,
    country_code CHAR(2),
    forms_event TEXT,
    sparring_event TEXT
  ) ON COMMIT DROP;
  TRUNCATE _reg_athletes;

  INSERT INTO _reg_athletes (name, team, country_code, forms_event, sparring_event) VALUES
  -- Group 1
  ('Levy Mukhwana',               'Kenya', 'KE', 'Youth Male — Forms — White Belt',             'Individual Sparring — Male Youth — 15 Years'),
  ('Felix Bakari',                'Kenya', 'KE', 'Youth Male — Forms — Yellow Belt',            'Individual Sparring — Male Youth — 14 Years'),
  ('Dennis Wekesa',               'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs'),
  ('Andrew Barasa',               'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Green — 56–65 Kgs'),
  ('Wafula Mark',                 'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Green — 76–85 Kgs'),
  ('Ezekiel Simiyu',              'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Nicole Imily',                'Kenya', 'KE', 'Youth Female — Forms — Green Belt',           'Individual Sparring — Female Youth — 17 Years'),
  ('Lavender Andika',             'Kenya', 'KE', 'Youth Female — Forms — Green Belt',           'Individual Sparring — Female Youth — 14 Years'),
  ('Esther Sifuna',               'Kenya', 'KE', 'Junior Girls — Forms — Yellow Belt',          'Individual Sparring — Girls Junior — 12 Years'),
  ('Angel Riziki',                'Kenya', 'KE', 'Junior Girls — Forms — White Belt',           'Individual Sparring — Girls Junior — 12 Years'),
  ('Branice Naliaka',             'Kenya', 'KE', 'Junior Girls — Forms — White Belt',           'Individual Sparring — Girls Junior — 12 Years'),
  ('Ledisha Mukhwana',            'Kenya', 'KE', 'Junior Girls — Forms — White Belt',           'Individual Sparring — Girls Junior — 12 Years'),

  -- Group 2
  ('Salim Mwakauzwa',             'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Hussein Ali Bedzame',         'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('Hamisi Goga',                 'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs'),
  ('Emmanuel Mwadime',            'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs'),
  ('Suleiman Kuvyoda',            'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('Mohammad Charo',              'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('Hamad Swaleh Mwakauzwa',      'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Blue — 45–55 Kgs'),

  -- Group 3
  ('Hafswa Musa',                 'Kenya', 'KE', 'Youth Female — Forms — Blue Belt',            'Individual Sparring — Female Youth — 16 Years'),
  ('Zulpha Kadzo Hassan',         'Kenya', 'KE', 'Junior Girls — Forms — Yellow Belt',          'Individual Sparring — Girls Junior — 12 Years'),
  ('Suleiman Mazera Hassan',      'Kenya', 'KE', 'Junior Boys — Forms — Yellow Belt',           'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Aisha Swalleh Mwakauzwa',     'Kenya', 'KE', 'Youth Female — Forms — Yellow Belt',          'Individual Sparring — Female Youth — 13 Years'),

  -- Group 4
  ('Ian Mwita',                   'Kenya', 'KE', 'Junior Boys — Forms — Yellow Belt',           'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Aggrey Okeyo',                'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Carbriel Mukatia',            'Kenya', 'KE', 'Junior Boys — Forms — White Belt',            'Individual Sparring — Boys Junior — 7–8 Years'),
  ('Nicodemus Wafula',            'Kenya', 'KE', 'Youth Male — Forms — White Belt',             'Individual Sparring — Male Youth — 15 Years'),
  ('Deborah Machuma',             'Kenya', 'KE', 'Adult Female — Forms — Below Black Belt',     'Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs'),
  ('Belinda Nelima',              'Kenya', 'KE', 'Youth Female — Forms — White Belt',           'Individual Sparring — Female Youth — 13 Years'),
  ('Abigael Nangila',             'Kenya', 'KE', 'Youth Female — Forms — White Belt',           'Individual Sparring — Female Youth — 17 Years'),

  -- Group 5
  ('Tonex Masika',                'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Green — 56–65 Kgs'),
  ('Mark Salim',                  'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs'),
  ('John Mbaya',                  'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Green — 45–55 Kgs'),
  ('Clinton Wafula',              'Kenya', 'KE', 'Youth Male — Forms — White Belt',             'Individual Sparring — Male Youth — 17 Years'),
  ('Tony Simiyu',                 'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs'),

  -- Group 6
  ('Reagan Wekesa Karani',        'Kenya', 'KE', 'Junior Boys — Forms — Green Belt',            'Individual Sparring — Boys Junior — 11 Years'),
  ('Hosea Misiko',                'Kenya', 'KE', 'Junior Boys — Forms — White Belt',            'Individual Sparring — Boys Junior — 11 Years'),
  ('Eliud Wangila',               'Kenya', 'KE', 'Youth Male — Forms — White Belt',             'Individual Sparring — Male Youth — 15 Years'),
  ('Harvey Christopher Wanjala',  'Kenya', 'KE', 'Junior Boys — Forms — White Belt',            'Individual Sparring — Boys Junior — 5–6 Years'),
  ('Purity Wanjala',              'Kenya', 'KE', 'Youth Female — Forms — White Belt',           'Individual Sparring — Female Youth — 15 Years'),
  ('Fidelius Wanjala',            'Kenya', 'KE', 'Junior Boys — Forms — White Belt',            'Individual Sparring — Boys Junior — 9–10 Years'),

  -- Group 7
  ('Samuel Odhiambo',             'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs'),
  ('Aluanos Muloma',              'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Green — 56–65 Kgs'),
  ('Metrine Gimogi',              'Kenya', 'KE', 'Adult Female — Forms — Below Black Belt',     'Individual Sparring — Female Adult Below Black Belt — Yellow — 45–55 Kgs'),
  ('Isaac Odiere',                'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs'),
  ('Joseph Mutua',                'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Yellow — 45–55 Kgs'),

  -- Group 8
  ('Calstars Waiswa',             'Kenya', 'KE', 'Junior Boys — Forms — White Belt',            'Individual Sparring — Boys Junior — 11 Years'),
  ('Elvis Wekesa',                'Kenya', 'KE', 'Junior Boys — Forms — White Belt',            'Individual Sparring — Boys Junior — 7–8 Years'),
  ('Oscar Wekesa',                'Kenya', 'KE', 'Junior Boys — Forms — White Belt',            'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Darren Wenani',               'Kenya', 'KE', 'Junior Boys — Forms — White Belt',            'Individual Sparring — Boys Junior — 11 Years'),
  ('Griffin Nyongesa',            'Kenya', 'KE', 'Junior Boys — Forms — White Belt',            'Individual Sparring — Boys Junior — 12 Years'),
  ('Daniel Simiyu',               'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs'),
  ('Erick Wekesa',                'Kenya', 'KE', 'Youth Male — Forms — White Belt',             'Individual Sparring — Male Youth — 17 Years'),

  -- Group 9
  ('Daniel Chege',                'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Preston Mwakio',              'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs'),
  ('Joseph Mumba',                'Kenya', 'KE', 'Adult Male — Forms — Below Black Belt',       'Individual Sparring — Male Adult Below Black Belt — Blue — 45–55 Kgs'),

  -- Juniors
  ('Nina Inan',                   'Kenya', 'KE', NULL,                                          'Individual Sparring — Female Youth — 17 Years'),
  ('Liam Mwangecho',              'Kenya', 'KE', 'Youth Male — Forms — White Belt',             'Individual Sparring — Male Youth — 13 Years'),

  -- Kickers Arts Club (respecting sp / fm / fm & sp from registration sheet)
  ('Mitchell Odero',   'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs'),
  ('Leah Njoki',       'Kickers Arts Club', 'KE', 'Adult Female — Forms — Below Black Belt',   NULL),
  ('Kyne Grant',       'Kickers Arts Club', 'KE', 'Junior Boys — Forms — White Belt',          'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Reuben Abudo',     'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Peter Njuguna',    'Kickers Arts Club', 'KE', 'Adult Male — Forms — Below Black Belt',     'Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs'),
  ('Kevin Chege',      'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Kevin Macharia',   'Kickers Arts Club', 'KE', 'Adult Male — Forms — Below Black Belt',     'Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs'),
  ('Purity Mutindi',   'Kickers Arts Club', 'KE', 'Junior Girls — Forms — White Belt',         'Individual Sparring — Girls Junior — 9–10 Years'),
  ('Peter Ndungu',     'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs'),
  ('Ryan Suju',        'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('Ian Ragira',       'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('John Obara',       'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Paul Injira',      'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs'),
  ('Jackline Wamuyu',  'Kickers Arts Club', 'KE', 'Adult Female — Forms — Below Black Belt',   'Individual Sparring — Female Adult Below Black Belt — Yellow — 56–65 Kgs'),
  ('Mark Irungu',      'Kickers Arts Club', 'KE', 'Adult Male — Forms — Below Black Belt',     NULL),
  ('Paul Mtambo',      'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Natasha Saura',    'Kickers Arts Club', 'KE', 'Adult Female — Forms — Below Black Belt',   NULL),
  ('Emmanuel Vaati',   'Kickers Arts Club', 'KE', 'Adult Male — Forms — Below Black Belt',     'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('Wycliffe Okumu',   'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Henry Ebichondo',  'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs'),
  ('Alvin Kibunja',    'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('Gilbert Wanjala',  'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Youth — 17 Years'),
  ('Emmanuel Otieno',  'Kickers Arts Club', 'KE', 'Adult Male — Forms — Below Black Belt',     'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Maline Kanaiza',   'Kickers Arts Club', 'KE', 'Adult Female — Forms — Below Black Belt',   'Individual Sparring — Female Adult Below Black Belt — White — 56–65 Kgs'),
  ('Angel Mwende',     'Kickers Arts Club', 'KE', 'Youth Female — Forms — White Belt',         NULL),
  ('Esther Wanjiku',   'Kickers Arts Club', 'KE', 'Adult Female — Forms — Below Black Belt',   NULL),
  ('Pendo Grace',      'Kickers Arts Club', 'KE', 'Youth Female — Forms — White Belt',         NULL),
  ('Amina Matano',     'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs'),
  ('Francis Ndegwa',   'Kickers Arts Club', 'KE', NULL,                                        'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs');

  -- Insert without duplicating athletes across Forms or across Sparring
  FOR v_rec IN SELECT * FROM _reg_athletes LOOP
    IF v_rec.forms_event IS NOT NULL THEN
      SELECT id INTO v_eid FROM events WHERE tournament_id = v_tid AND name = v_rec.forms_event LIMIT 1;
      IF v_eid IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM athletes a JOIN events e ON e.id = a.event_id
        WHERE e.tournament_id = v_tid AND e.category = 'form_bon_kata' AND lower(a.name) = lower(v_rec.name)
      ) THEN
        INSERT INTO athletes (event_id, name, team, country_code)
        VALUES (v_eid, v_rec.name, v_rec.team, v_rec.country_code);
      END IF;
    END IF;

    IF v_rec.sparring_event IS NOT NULL THEN
      SELECT id INTO v_eid FROM events WHERE tournament_id = v_tid AND name = v_rec.sparring_event LIMIT 1;
      IF v_eid IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM athletes a JOIN events e ON e.id = a.event_id
        WHERE e.tournament_id = v_tid AND e.category = 'sparring_kumite' AND lower(a.name) = lower(v_rec.name)
      ) THEN
        INSERT INTO athletes (event_id, name, team, country_code)
        VALUES (v_eid, v_rec.name, v_rec.team, v_rec.country_code);
      END IF;
    END IF;
  END LOOP;

  -- ============================================================
  -- 3. Generate Form matches for any newly added Form athletes
  -- ============================================================
  CREATE TEMP TABLE IF NOT EXISTS _bracket_slots (
    round_idx INT,
    slot_idx INT,
    match_id UUID
  ) ON COMMIT DROP;
  TRUNCATE _bracket_slots;

  FOR v_ev IN
    SELECT e.id, e.name, e.rounds, e.round_duration_seconds, e.break_duration_seconds
    FROM events e
    WHERE e.tournament_id = v_tid
      AND (e.category::TEXT LIKE '%form_bon_kata%' OR e.category::TEXT LIKE '%special_techniques%')
      AND EXISTS (SELECT 1 FROM athletes a WHERE a.event_id = e.id)
  LOOP
    SELECT COALESCE(MAX(match_number), 0) INTO v_max_match FROM matches WHERE event_id = v_ev.id;
    v_lot := v_max_match;

    FOR v_ath IN
      SELECT a.id FROM athletes a
      WHERE a.event_id = v_ev.id
        AND NOT EXISTS (SELECT 1 FROM matches m WHERE m.event_id = v_ev.id AND m.blue_athlete_id = a.id)
      ORDER BY random()
    LOOP
      v_lot := v_lot + 1;
      UPDATE athletes SET lot_number = v_lot WHERE id = v_ath.id;
      INSERT INTO matches (
        event_id, court_number, round, match_number, current_round, total_rounds,
        blue_athlete_id, red_athlete_id, blue_score, red_score, blue_fouls, red_fouls,
        status, timer_seconds, max_time, break_timer_seconds, takedown_timer_seconds
      ) VALUES (
        v_ev.id, NULL, 'final', v_lot, 1, COALESCE(v_ev.rounds, 1),
        v_ath.id, NULL, 0, 0, 0, 0,
        'scheduled', COALESCE(v_ev.round_duration_seconds, 420), COALESCE(v_ev.round_duration_seconds, 420),
        COALESCE(v_ev.break_duration_seconds, 0), 30
      );
    END LOOP;

    IF v_lot > v_max_match THEN
      UPDATE events SET bracket_status = 'published' WHERE id = v_ev.id;
    END IF;
  END LOOP;

  -- ============================================================
  -- 4. Generate Single-Elimination Brackets for all Sparring events (2–16 athletes)
  -- ============================================================
  CREATE TEMP TABLE IF NOT EXISTS _bracket_slots (
    round_idx INT,
    slot_idx INT,
    match_id UUID
  ) ON COMMIT DROP;
  TRUNCATE _bracket_slots;

  FOR v_ev IN
    SELECT e.id, e.name, e.rounds, e.round_duration_seconds, e.break_duration_seconds
    FROM events e
    WHERE e.tournament_id = v_tid
      AND e.category = 'sparring_kumite'
      AND NOT EXISTS (SELECT 1 FROM matches m WHERE m.event_id = e.id)
      AND (SELECT COUNT(*) FROM athletes a WHERE a.event_id = e.id) >= 2
    ORDER BY e.name
  LOOP
    SELECT ARRAY_AGG(id ORDER BY random()) INTO v_ids
    FROM athletes WHERE event_id = v_ev.id;

    v_n := COALESCE(array_length(v_ids, 1), 0);
    IF v_n < 2 THEN CONTINUE; END IF;

    -- Cap at 16 if an event ever exceeds 16
    IF v_n > 16 THEN
      v_ids := v_ids[1:16];
      v_n := 16;
    END IF;

    v_size := CASE
      WHEN v_n <= 2 THEN 2
      WHEN v_n <= 4 THEN 4
      WHEN v_n <= 8 THEN 8
      ELSE 16
    END;
    v_byes := v_size - v_n;

    v_round_names := CASE v_size
      WHEN 2  THEN ARRAY['final']
      WHEN 4  THEN ARRAY['semi_final', 'final']
      WHEN 8  THEN ARRAY['quarter_final', 'semi_final', 'final']
      ELSE         ARRAY['round_of_16', 'quarter_final', 'semi_final', 'final']
    END;
    v_num_rounds := array_length(v_round_names, 1);

    -- Build first-round pairs (byes first, then paired athletes)
    v_pair_blue := ARRAY[]::UUID[];
    v_pair_red  := ARRAY[]::UUID[];
    v_i := 1;
    WHILE v_i <= v_byes LOOP
      v_pair_blue := array_append(v_pair_blue, v_ids[v_i]);
      v_pair_red  := array_append(v_pair_red, NULL::UUID);
      v_i := v_i + 1;
    END LOOP;
    WHILE v_i <= v_n LOOP
      v_pair_blue := array_append(v_pair_blue, v_ids[v_i]);
      v_pair_red  := array_append(v_pair_red, CASE WHEN v_i + 1 <= v_n THEN v_ids[v_i + 1] ELSE NULL::UUID END);
      v_i := v_i + 2;
    END LOOP;

    -- Assign lot numbers
    FOR v_i IN 1..v_n LOOP
      UPDATE athletes SET lot_number = v_i WHERE id = v_ids[v_i];
    END LOOP;

    -- Pre-allocate UUIDs for every round (insert later rounds first for FK)
    DELETE FROM _bracket_slots;
    FOR v_r IN 1..v_num_rounds LOOP
      v_match_count := v_size / (2 ^ v_r)::INT;
      FOR v_i IN 1..v_match_count LOOP
        INSERT INTO _bracket_slots (round_idx, slot_idx, match_id)
        VALUES (v_r, v_i, gen_random_uuid());
      END LOOP;
    END LOOP;

    -- Insert from final down to round 1 so next_match_id exists
    FOR v_r IN REVERSE v_num_rounds..1 LOOP
      v_match_count := v_size / (2 ^ v_r)::INT;
      -- Starting match_number for this round
      v_match_num := 1;
      FOR v_i IN 1..(v_r - 1) LOOP
        v_match_num := v_match_num + (v_size / (2 ^ v_i)::INT);
      END LOOP;

      FOR v_i IN 1..v_match_count LOOP
        IF v_r < v_num_rounds THEN
          SELECT match_id INTO v_next_id
          FROM _bracket_slots
          WHERE round_idx = v_r + 1 AND slot_idx = ((v_i - 1) / 2) + 1;
          v_next_pos := CASE WHEN (v_i - 1) % 2 = 0 THEN 'blue'::player_side ELSE 'red'::player_side END;
        ELSE
          v_next_id := NULL;
          v_next_pos := NULL;
        END IF;

        IF v_r = 1 THEN
          v_blue_id := v_pair_blue[v_i];
          v_red_id  := v_pair_red[v_i];
        ELSE
          v_blue_id := NULL;
          v_red_id  := NULL;
        END IF;

        INSERT INTO matches (
          id, event_id, court_number, round, match_number, current_round, total_rounds,
          blue_athlete_id, red_athlete_id, blue_score, red_score, blue_fouls, red_fouls,
          status, winner_id, win_method,
          timer_seconds, max_time, break_timer_seconds, takedown_timer_seconds,
          next_match_id, next_match_position
        ) VALUES (
          (SELECT match_id FROM _bracket_slots WHERE round_idx = v_r AND slot_idx = v_i),
          v_ev.id,
          CASE WHEN v_r = 1 THEN ((v_i - 1) % 2) + 1 ELSE NULL END,
          v_round_names[v_r]::match_round,
          v_match_num + v_i - 1,
          1,
          COALESCE(v_ev.rounds, 2),
          v_blue_id,
          v_red_id,
          0, 0, 0, 0,
          CASE WHEN v_r = 1 AND v_blue_id IS NOT NULL AND v_red_id IS NULL THEN 'completed'::match_status ELSE 'scheduled'::match_status END,
          CASE WHEN v_r = 1 AND v_blue_id IS NOT NULL AND v_red_id IS NULL THEN v_blue_id ELSE NULL END,
          CASE WHEN v_r = 1 AND v_blue_id IS NOT NULL AND v_red_id IS NULL THEN 'withdrawal'::win_method ELSE NULL END,
          COALESCE(v_ev.round_duration_seconds, 120),
          COALESCE(v_ev.round_duration_seconds, 120),
          COALESCE(v_ev.break_duration_seconds, 30),
          30,
          v_next_id,
          v_next_pos
        );

        -- Auto-advance bye winner into round 2
        IF v_r = 1 AND v_blue_id IS NOT NULL AND v_red_id IS NULL AND v_next_id IS NOT NULL THEN
          IF v_next_pos = 'blue' THEN
            UPDATE matches SET blue_athlete_id = v_blue_id WHERE id = v_next_id;
          ELSE
            UPDATE matches SET red_athlete_id = v_blue_id WHERE id = v_next_id;
          END IF;
        END IF;
      END LOOP;
    END LOOP;

    UPDATE events SET bracket_status = 'published' WHERE id = v_ev.id;
    RAISE NOTICE 'Generated %-% bracket (% athletes) for %', v_size, 'slot', v_n, v_ev.name;
  END LOOP;
END;
$$;
