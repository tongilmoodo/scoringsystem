-- ============================================================
-- 035_seed_sparring_male_youth.sql
-- Adds the Male Youth Individual Sparring athletes (13–17 Years)
-- without duplicating categories or athlete names across Sparring.
-- Run AFTER 031–034.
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
    RAISE NOTICE 'No tournament found. Skipping Male Youth sparring seed.';
    RETURN;
  END IF;

  CREATE TEMP TABLE _seed_male_youth (
    name TEXT,
    team TEXT,
    country_code CHAR(2),
    sparring_event TEXT
  ) ON COMMIT DROP;

  INSERT INTO _seed_male_youth (name, team, country_code, sparring_event) VALUES
  -- 13 Years
  ('Gabriel Walaka',     'Kenya',   'KE', 'Individual Sparring — Male Youth — 13 Years'),
  ('Giovani Sifuna',     'Kenya',   'KE', 'Individual Sparring — Male Youth — 13 Years'),
  ('Ajani Kimani',       'Kenya',   'KE', 'Individual Sparring — Male Youth — 13 Years'),
  -- 14 Years
  ('Felix Bakari',       'Kenya',   'KE', 'Individual Sparring — Male Youth — 14 Years'),
  -- 15 Years
  ('Emmanuel Wafula',    'Kenya',   'KE', 'Individual Sparring — Male Youth — 15 Years'),
  ('Levy Mukhwana',      'Kenya',   'KE', 'Individual Sparring — Male Youth — 15 Years'),
  ('Nicodemus Wafula',   'Kenya',   'KE', 'Individual Sparring — Male Youth — 15 Years'),
  ('Alpha Munialo',      'Kenya',   'KE', 'Individual Sparring — Male Youth — 15 Years'),
  ('Aaron Jharenz Papa', 'Vanuatu', 'VU', 'Individual Sparring — Male Youth — 15 Years'),
  -- 16 Years
  ('Silas Wanjala',      'Kenya',   'KE', 'Individual Sparring — Male Youth — 16 Years'),
  -- 17 Years
  ('Yusuf Khamis',       'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Joshua Mutua',       'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Alan Buluma',        'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Erick Wekesa',       'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Maxwell Wamalwa',    'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Mohammed Abdalla',   'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Faris Luvembe',      'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Leon Trevor',        'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Gilbert Mandala',    'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years'),
  ('Samuel Omega',       'Kenya',   'KE', 'Individual Sparring — Male Youth — 17 Years');

  FOR v_rec IN SELECT * FROM _seed_male_youth LOOP
    SELECT id INTO v_eid FROM events
    WHERE tournament_id = v_tid AND name = v_rec.sparring_event LIMIT 1;

    -- Only insert if the event exists and the athlete is not already in ANY sparring event for this tournament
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
