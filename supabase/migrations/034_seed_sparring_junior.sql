-- ============================================================
-- 034_seed_sparring_junior.sql
-- Adds the additional Junior Sparring athletes (Boys & Girls)
-- without duplicating categories or athlete names across Sparring.
-- Run AFTER 031_update_event_catalog.sql and 032_seed_athletes.sql.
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
    RAISE NOTICE 'No tournament found. Skipping sparring seed.';
    RETURN;
  END IF;

  -- Ensure Suleiman Hassan is only in 7–8 Years (move from 9–10 Years if present)
  SELECT id INTO v_eid FROM events
  WHERE tournament_id = v_tid AND name = 'Individual Sparring — Boys Junior — 7–8 Years' LIMIT 1;
  IF v_eid IS NOT NULL THEN
    DELETE FROM athletes a
    USING events e
    WHERE a.event_id = e.id
      AND e.tournament_id = v_tid
      AND e.category = 'sparring_kumite'
      AND e.id <> v_eid
      AND lower(a.name) = 'suleiman hassan';

    IF NOT EXISTS (
      SELECT 1 FROM athletes WHERE event_id = v_eid AND lower(name) = 'suleiman hassan'
    ) THEN
      INSERT INTO athletes (event_id, name, team, country_code)
      VALUES (v_eid, 'Suleiman Hassan', 'Kenya', 'KE');
    END IF;
  END IF;

  CREATE TEMP TABLE _seed_sparring (
    name TEXT,
    team TEXT,
    country_code CHAR(2),
    sparring_event TEXT
  ) ON COMMIT DROP;

  INSERT INTO _seed_sparring (name, team, country_code, sparring_event) VALUES
  -- Boys Junior 5–6 Years
  ('Samuel Nyamwaro',       'Kenya', 'KE', 'Individual Sparring — Boys Junior — 5–6 Years'),
  ('Mali Ndeto',            'Kenya', 'KE', 'Individual Sparring — Boys Junior — 5–6 Years'),
  -- Boys Junior 7–8 Years
  ('Carbriel Mukatia',      'Kenya', 'KE', 'Individual Sparring — Boys Junior — 7–8 Years'),
  ('Elvis Wekesa',          'Kenya', 'KE', 'Individual Sparring — Boys Junior — 7–8 Years'),
  ('Phineas Omondi',        'Kenya', 'KE', 'Individual Sparring — Boys Junior — 7–8 Years'),
  ('David Kariuki',         'Kenya', 'KE', 'Individual Sparring — Boys Junior — 7–8 Years'),
  -- Boys Junior 9–10 Years
  ('Brandon Mwangi',        'Kenya', 'KE', 'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Ian Mwita',             'Kenya', 'KE', 'Individual Sparring — Boys Junior — 9–10 Years'),
  ('Collins Nyongesa',      'Kenya', 'KE', 'Individual Sparring — Boys Junior — 9–10 Years'),
  -- Boys Junior 11 Years
  ('Isaac Omolo',           'Kenya', 'KE', 'Individual Sparring — Boys Junior — 11 Years'),
  -- Boys Junior 12 Years
  ('Frank Moen',            'Kenya', 'KE', 'Individual Sparring — Boys Junior — 12 Years'),
  -- Male Youth 14 Years (Nevile Wafula, 14 yrs)
  ('Nevile Wafula',         'Kenya', 'KE', 'Individual Sparring — Male Youth — 14 Years'),
  -- Girls Junior 5–6 Years
  ('Sharnice Wanjala',      'Kenya', 'KE', 'Individual Sparring — Girls Junior — 5–6 Years'),
  -- Girls Junior 7–8 Years
  ('Ruby Mutanu',           'Kenya', 'KE', 'Individual Sparring — Girls Junior — 7–8 Years'),
  ('Faith NaonaRaha',       'Kenya', 'KE', 'Individual Sparring — Girls Junior — 7–8 Years'),
  -- Girls Junior 11 Years
  ('Brilliant Onyango',     'Kenya', 'KE', 'Individual Sparring — Girls Junior — 11 Years'),
  ('Ivon Nambuya',          'Kenya', 'KE', 'Individual Sparring — Girls Junior — 11 Years'),
  -- Girls Junior 12 Years
  ('Geum Bora Saru Mwadime','Kenya', 'KE', 'Individual Sparring — Girls Junior — 12 Years'),
  ('Nelly Zawadi',          'Kenya', 'KE', 'Individual Sparring — Girls Junior — 12 Years'),
  ('Triza Wanjala',         'Kenya', 'KE', 'Individual Sparring — Girls Junior — 12 Years');

  FOR v_rec IN SELECT * FROM _seed_sparring LOOP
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
