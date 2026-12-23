-- ============================================================
-- 037_seed_sparring_brackets_pdf.sql
-- Adds all Individual Sparring athletes from the 4-page
-- "Individual Sparring Brackets" PDF without duplicating
-- categories or athlete names across Sparring.
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_rec RECORD;
  v_eid UUID;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RAISE NOTICE 'No tournament found. Skipping Sparring PDF seed.';
    RETURN;
  END IF;

  -- Ensure White & Yellow Below Black Belt Adult Sparring events exist if needed
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status)
  SELECT v_tid, v.name, 'sparring_kumite', v.gender, 'adult', v.belt_rank, v.division, 2, 120, 30, 120, 'live'
  FROM (VALUES
    ('Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs',   'male'::gender_type,   'White Belt',  '45–55 Kgs'),
    ('Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs',   'male'::gender_type,   'White Belt',  '56–65 Kgs'),
    ('Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs',   'male'::gender_type,   'White Belt',  '66–75 Kgs'),
    ('Individual Sparring — Male Adult Below Black Belt — Yellow — 45–55 Kgs',  'male'::gender_type,   'Yellow Belt', '45–55 Kgs'),
    ('Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs',  'male'::gender_type,   'Yellow Belt', '56–65 Kgs'),
    ('Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs', 'female'::gender_type, 'White Belt',  '45–55 Kgs'),
    ('Individual Sparring — Female Adult Below Black Belt — Yellow — 45–55 Kgs','female'::gender_type, 'Yellow Belt', '45–55 Kgs')
  ) AS v(name, gender, belt_rank, division)
  WHERE NOT EXISTS (
    SELECT 1 FROM events e WHERE e.tournament_id = v_tid AND e.name = v.name
  );

  CREATE TEMP TABLE _seed_sparring_pdf (
    name TEXT,
    team TEXT,
    country_code CHAR(2),
    event_name TEXT
  ) ON COMMIT DROP;

  INSERT INTO _seed_sparring_pdf (name, team, country_code, event_name) VALUES
  -- BOYS JUNIOR
  ('Harvey Christopher Wanjala', 'Kenya', 'KE', 'Individual Sparring — Boys Junior — 5–6 Years'),
  ('Carbriel Mukatia',           'Kenya', 'KE', 'Individual Sparring — Boys Junior — 7–8 Years'),
  ('Elvis Wekesa',               'Kenya', 'KE', 'Individual Sparring — Boys Junior — 7–8 Years'),
  ('Suleiman Mazera Hassan',     'Kenya', 'KE', 'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Oscar Wekesa',               'Kenya', 'KE', 'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Fidelius Wanjala',           'Kenya', 'KE', 'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Ian Mwita',                  'Kenya', 'KE', 'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Reagan Wekesa Karani',       'Kenya', 'KE', 'Individual Sparring — Boys Junior — 11 Years'),
  ('Darren Wenani',              'Kenya', 'KE', 'Individual Sparring — Boys Junior — 11 Years'),
  ('Calstars Waiswa',            'Kenya', 'KE', 'Individual Sparring — Boys Junior — 11 Years'),
  ('Hosea Misiko',               'Kenya', 'KE', 'Individual Sparring — Boys Junior — 11 Years'),
  ('Griffin Nyongesa',           'Kenya', 'KE', 'Individual Sparring — Boys Junior — 12 Years'),

  -- GIRLS JUNIOR
  ('Zulpha Kadzo Hassan',        'Kenya', 'KE', 'Individual Sparring — Girls Junior — 12 Years'),
  ('Esther Sifuna',              'Kenya', 'KE', 'Individual Sparring — Girls Junior — 12 Years'),

  -- MALE YOUTH
  ('Liam Mwangecho',             'Kenya', 'KE', 'Individual Sparring — Male Youth — 13 Years'),
  ('Felix Bakari',               'Kenya', 'KE', 'Individual Sparring — Male Youth — 14 Years'),
  ('Eliud Wangila',              'Kenya', 'KE', 'Individual Sparring — Male Youth — 15 Years'),
  ('Levy Mukhwana',              'Kenya', 'KE', 'Individual Sparring — Male Youth — 15 Years'),
  ('Nicodemus Wafula',           'Kenya', 'KE', 'Individual Sparring — Male Youth — 15 Years'),
  ('Erick Wekesa',               'Kenya', 'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Clinton Wafula',             'Kenya', 'KE', 'Individual Sparring — Male Youth — 17 Years'),

  -- FEMALE YOUTH
  ('Aisha Swalleh Mwakauzwa',    'Kenya', 'KE', 'Individual Sparring — Female Youth — 13 Years'),
  ('Angel Riziki',               'Kenya', 'KE', 'Individual Sparring — Female Youth — 13 Years'),
  ('Belinda Nelima',             'Kenya', 'KE', 'Individual Sparring — Female Youth — 13 Years'),
  ('Branice Naliaka',            'Kenya', 'KE', 'Individual Sparring — Female Youth — 13 Years'),
  ('Ledisha Mukhwana',           'Kenya', 'KE', 'Individual Sparring — Female Youth — 13 Years'),
  ('Lavender Andika',            'Kenya', 'KE', 'Individual Sparring — Female Youth — 14 Years'),
  ('Purity Wanjala',             'Kenya', 'KE', 'Individual Sparring — Female Youth — 15 Years'),
  ('Hafswa Musa',                'Kenya', 'KE', 'Individual Sparring — Female Youth — 16 Years'),
  ('Abigael Nangila',            'Kenya', 'KE', 'Individual Sparring — Female Youth — 17 Years'),
  ('Nina Inan',                  'Kenya', 'KE', 'Individual Sparring — Female Youth — 17 Years'),
  ('Nicole Imily',               'Kenya', 'KE', 'Individual Sparring — Female Youth — 17 Years'),

  -- MALE ADULT BELOW BLACK BELT
  ('Hamad Swaleh Mwakauzwa',     'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Blue — 45–55 Kgs'),
  ('Joseph Mumba',               'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Blue — 45–55 Kgs'),
  ('John Mbaya',                 'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Green — 45–55 Kgs'),
  ('Andrew Barasa',              'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Green — 56–65 Kgs'),
  ('Tonex Masika',               'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Green — 56–65 Kgs'),
  ('Aluanos Muloma',             'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Green — 56–65 Kgs'),
  ('Bumsan Ntahonkuriye',        'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Green — 56–65 Kgs'),
  ('Preston Mwakio',             'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs'),
  ('Samuel Odhiambo',            'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs'),
  ('Tony Simiyu',                'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs'),
  ('Wafula Mark',                'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Green — 76–85 Kgs'),
  ('Suleiman Kuvyoda',           'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('Mohammad Charo',             'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('Hussein Ali Bedzame',        'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — White — 45–55 Kgs'),
  ('Aggrey Okeyo',               'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Daniel Chege',               'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Salim Mwakauzwa',            'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Ezekiel Simiyu',             'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — White — 56–65 Kgs'),
  ('Emmanuel Mwadime',           'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs'),
  ('Mark Salim',                 'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — White — 66–75 Kgs'),
  ('Joseph Mutua',               'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Yellow — 45–55 Kgs'),
  ('Isaac Odiere',               'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs'),
  ('Dennis Wekesa',              'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs'),
  ('Daniel Simiyu',              'Kenya', 'KE', 'Individual Sparring — Male Adult Below Black Belt — Yellow — 56–65 Kgs'),

  -- FEMALE ADULT BELOW BLACK BELT
  ('Deborah Machuma',            'Kenya', 'KE', 'Individual Sparring — Female Adult Below Black Belt — White — 45–55 Kgs'),
  ('Metrine Gimogi',             'Kenya', 'KE', 'Individual Sparring — Female Adult Below Black Belt — Yellow — 45–55 Kgs');

  FOR v_rec IN SELECT * FROM _seed_sparring_pdf LOOP
    SELECT id INTO v_eid FROM events
    WHERE tournament_id = v_tid AND name = v_rec.event_name LIMIT 1;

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
