-- ============================================================
-- 032_seed_athletes.sql
-- Seeds 49 athletes from Sheet1 into their Forms & Sparring events
-- Run AFTER 031_update_event_catalog.sql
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
    RAISE NOTICE 'No tournament found. Skipping athlete seed.';
    RETURN;
  END IF;

  -- Helper temp table mapping each athlete to their Forms event and Sparring event
  CREATE TEMP TABLE _seed_athletes (
    name TEXT,
    team TEXT,
    country_code CHAR(2),
    forms_event TEXT,
    sparring_event TEXT
  ) ON COMMIT DROP;

  INSERT INTO _seed_athletes (name, team, country_code, forms_event, sparring_event) VALUES
  ('Blessing Sifuna',        'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 5–6 Years'),
  ('Danny Danniel',          'Kenya',   'KE', 'Junior Boys — Forms — White Belt',   'Individual Sparring — Boys Junior — 5–6 Years'),
  ('Defy Samuel',            'Kenya',   'KE', 'Junior Boys — Forms — White Belt',   'Individual Sparring — Boys Junior — 7–8 Years'),
  ('Golbibi Abdullah',       'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 7–8 Years'),
  ('Jane Juma',              'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 7–8 Years'),
  ('Juliet Mauwa',           'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 7–8 Years'),
  ('Emma Kitsao',            'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 9–10 Years'),
  ('Everline Nyela',         'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 9–10 Years'),
  ('Heiwa Kinyanjui',        'Kenya',   'KE', 'Junior Boys — Forms — Yellow Belt',  'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Kyne Grant',             'Kenya',   'KE', 'Junior Boys — Forms — White Belt',   'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Maryam Midhat',          'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 9–10 Years'),
  ('Naomi Wanjiku',          'Kenya',   'KE', 'Junior Girls — Forms — Yellow Belt', 'Individual Sparring — Girls Junior — 9–10 Years'),
  ('Oscar Wekesa',           'Kenya',   'KE', 'Junior Boys — Forms — White Belt',   'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Sarah Musa',             'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 9–10 Years'),
  ('Fridah Musalo',          'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 9–10 Years'),
  ('Lawrence Kinyanjui',     'Kenya',   'KE', 'Junior Boys — Forms — Yellow Belt',  'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Andre Baraka Mayar',     'Kenya',   'KE', 'Junior Boys — Forms — Green Belt',   'Individual Sparring — Boys Junior — 11 Years'),
  ('Calstars Waiswa',        'Kenya',   'KE', 'Junior Boys — Forms — White Belt',   'Individual Sparring — Boys Junior — 11 Years'),
  ('Darren Wenani',          'Kenya',   'KE', 'Junior Boys — Forms — Yellow Belt',  'Individual Sparring — Boys Junior — 11 Years'),
  ('Zahra Khamis',           'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 11 Years'),
  ('Angel Riziki',           'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 12 Years'),
  ('Branice Naliaka',        'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 12 Years'),
  ('Desmond Wekesa',         'Kenya',   'KE', 'Junior Boys — Forms — Yellow Belt',  'Individual Sparring — Boys Junior — 12 Years'),
  ('Esther Sifuna',          'Kenya',   'KE', 'Junior Girls — Forms — Yellow Belt', 'Individual Sparring — Girls Junior — 12 Years'),
  ('Ledisha Mukhwana',       'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 12 Years'),
  ('Meshack Juma',           'Kenya',   'KE', 'Junior Boys — Forms — White Belt',   'Individual Sparring — Boys Junior — 12 Years'),
  ('Nasuha Midhat',          'Kenya',   'KE', 'Junior Girls — Forms — White Belt',  'Individual Sparring — Girls Junior — 12 Years'),
  ('Paiavaturu Trief',       'Vanuatu', 'VU', 'Junior Boys — Forms — Yellow Belt',  'Individual Sparring — Boys Junior — 12 Years'),
  ('Ajani Kimani',           'Kenya',   'KE', 'Youth Male — Forms — Yellow Belt',   'Individual Sparring — Male Youth — 13 Years'),
  ('Giovani Sifuna',         'Kenya',   'KE', 'Youth Male — Forms — Green Belt',    'Individual Sparring — Male Youth — 13 Years'),
  ('Precious Mghoi Mayar',   'Kenya',   'KE', 'Youth Female — Forms — Blue Belt',   'Individual Sparring — Female Youth — 13 Years'),
  ('Felix Bakari',           'Kenya',   'KE', 'Youth Male — Forms — Yellow Belt',   'Individual Sparring — Male Youth — 14 Years'),
  ('Lavender Andika',        'Kenya',   'KE', 'Youth Female — Forms — Green Belt',  'Individual Sparring — Female Youth — 14 Years'),
  ('Alpha Munialo',          'Kenya',   'KE', 'Youth Male — Forms — White Belt',    'Individual Sparring — Male Youth — 15 Years'),
  ('Beryl Sande',            'Kenya',   'KE', 'Youth Female — Forms — Yellow Belt', 'Individual Sparring — Female Youth — 15 Years'),
  ('Catherine Wambugha Mayar','Kenya',  'KE', 'Youth Female — Forms — Blue Belt',   'Individual Sparring — Female Youth — 15 Years'),
  ('Aaron Jharenz Papa',     'Vanuatu', 'VU', 'Youth Male — Forms — Brown Belt',    'Individual Sparring — Male Youth — 15 Years'),
  ('Angel Mwende',           'Kenya',   'KE', 'Youth Female — Forms — White Belt',  'Individual Sparring — Female Youth — 16 Years'),
  ('Pendo Grace',            'Kenya',   'KE', 'Youth Female — Forms — White Belt',  'Individual Sparring — Female Youth — 16 Years'),
  ('Faris Luvembe',          'Kenya',   'KE', 'Youth Male — Forms — Blue Belt',     'Individual Sparring — Male Youth — 17 Years'),
  ('Yusuf Khamis',           'Kenya',   'KE', 'Youth Male — Forms — Brown Belt',    'Individual Sparring — Male Youth — 17 Years'),
  ('Leon Trevor',            'Kenya',   'KE', 'Youth Male — Forms — Blue Belt',     'Individual Sparring — Male Youth — 17 Years'),
  ('Nicole Imily',           'Kenya',   'KE', 'Youth Female — Forms — Green Belt',  'Individual Sparring — Female Youth — 17 Years'),
  ('Mwanashabani bakari',    'Kenya',   'KE', 'Junior Girls — Forms — Yellow Belt', 'Individual Sparring — Girls Junior — 11 Years'),
  ('Ismail rashid',          'Kenya',   'KE', 'Junior Boys — Forms — White Belt',   'Individual Sparring — Boys Junior — 12 Years'),
  ('Zulfa hassan',           'Kenya',   'KE', 'Junior Girls — Forms — Yellow Belt', 'Individual Sparring — Girls Junior — 12 Years'),
  ('Suleiman Hassan',        'Kenya',   'KE', 'Junior Boys — Forms — Yellow Belt',  'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Aisha Swalleh',          'Kenya',   'KE', 'Youth Female — Forms — Yellow Belt', 'Individual Sparring — Female Youth — 13 Years'),
  ('Hafswa musa',            'Kenya',   'KE', 'Youth Female — Forms — Blue Belt',   'Individual Sparring — Female Youth — 16 Years'),
  ('Samuel Misto',           'Kenya',   'KE', 'Youth Male — Forms — Green Belt',    'Individual Sparring — Male Youth — 17 Years');

  FOR v_rec IN SELECT * FROM _seed_athletes LOOP
    -- Insert into Forms event
    SELECT id INTO v_eid FROM events WHERE tournament_id = v_tid AND name = v_rec.forms_event LIMIT 1;
    IF v_eid IS NOT NULL AND NOT EXISTS (
      SELECT 1 FROM athletes WHERE event_id = v_eid AND lower(name) = lower(v_rec.name)
    ) THEN
      INSERT INTO athletes (event_id, name, team, country_code)
      VALUES (v_eid, v_rec.name, v_rec.team, v_rec.country_code);
    END IF;

    -- Insert into Sparring event
    SELECT id INTO v_eid FROM events WHERE tournament_id = v_tid AND name = v_rec.sparring_event LIMIT 1;
    IF v_eid IS NOT NULL AND NOT EXISTS (
      SELECT 1 FROM athletes WHERE event_id = v_eid AND lower(name) = lower(v_rec.name)
    ) THEN
      INSERT INTO athletes (event_id, name, team, country_code)
      VALUES (v_eid, v_rec.name, v_rec.team, v_rec.country_code);
    END IF;
  END LOOP;
END;
$$;
