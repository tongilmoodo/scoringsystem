-- ============================================================
-- 031_update_event_catalog.sql
-- Updated Official Event Catalog from Tournament Categories PDF
-- ============================================================

-- Expand age_group CHECK constraint to support junior, youth, adult, elite
-- while keeping legacy values valid.
ALTER TABLE events DROP CONSTRAINT IF EXISTS events_age_group_check;
ALTER TABLE events ADD CONSTRAINT events_age_group_check CHECK (age_group IN (
  'kids_9_11', 'kids_12_14', 'kids_15_17', 'kids_all',
  'adult_18_24', 'adult_25_35', 'adult_25_49', 'adult_36_49', 'adult_50_plus', 'adult_all',
  'junior', 'youth', 'adult', 'elite'
));

DO $$
DECLARE
  v_tid UUID;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;

  IF v_tid IS NULL THEN
    RAISE NOTICE 'No tournament found. Skipping event seed.';
    RETURN;
  END IF;

  -- Clear ALL previous match, athlete, and event records for this tournament
  -- (keeps the tournament itself and user PINs intact)
  DELETE FROM judge_votes WHERE match_id IN (
    SELECT m.id FROM matches m JOIN events e ON e.id = m.event_id WHERE e.tournament_id = v_tid
  );
  DELETE FROM score_events WHERE match_id IN (
    SELECT m.id FROM matches m JOIN events e ON e.id = m.event_id WHERE e.tournament_id = v_tid
  );
  DELETE FROM matches WHERE event_id IN (
    SELECT id FROM events WHERE tournament_id = v_tid
  );
  DELETE FROM athletes WHERE event_id IN (
    SELECT id FROM events WHERE tournament_id = v_tid
  );
  DELETE FROM events WHERE tournament_id = v_tid;

  -- ============================================
  -- 1. JUNIOR BOYS - FORMS (5 belts)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Junior Boys — Forms — White Belt', 'form_bon_kata', 'male', 'junior', 'White Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Junior Boys — Forms — Yellow Belt', 'form_bon_kata', 'male', 'junior', 'Yellow Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Junior Boys — Forms — Green Belt', 'form_bon_kata', 'male', 'junior', 'Green Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Junior Boys — Forms — Blue Belt', 'form_bon_kata', 'male', 'junior', 'Blue Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Junior Boys — Forms — Brown Belt', 'form_bon_kata', 'male', 'junior', 'Brown Belt', 1, 420, 0, 420, 'live');

  -- ============================================
  -- 2. JUNIOR GIRLS - FORMS (5 belts)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Junior Girls — Forms — White Belt', 'form_bon_kata', 'female', 'junior', 'White Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Junior Girls — Forms — Yellow Belt', 'form_bon_kata', 'female', 'junior', 'Yellow Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Junior Girls — Forms — Green Belt', 'form_bon_kata', 'female', 'junior', 'Green Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Junior Girls — Forms — Blue Belt', 'form_bon_kata', 'female', 'junior', 'Blue Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Junior Girls — Forms — Brown Belt', 'form_bon_kata', 'female', 'junior', 'Brown Belt', 1, 420, 0, 420, 'live');

  -- ============================================
  -- 3. YOUTH MALE - FORMS (5 belts)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Youth Male — Forms — White Belt', 'form_bon_kata', 'male', 'youth', 'White Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Youth Male — Forms — Yellow Belt', 'form_bon_kata', 'male', 'youth', 'Yellow Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Youth Male — Forms — Green Belt', 'form_bon_kata', 'male', 'youth', 'Green Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Youth Male — Forms — Blue Belt', 'form_bon_kata', 'male', 'youth', 'Blue Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Youth Male — Forms — Brown Belt', 'form_bon_kata', 'male', 'youth', 'Brown Belt', 1, 420, 0, 420, 'live');

  -- ============================================
  -- 4. YOUTH FEMALE - FORMS (5 belts)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Youth Female — Forms — White Belt', 'form_bon_kata', 'female', 'youth', 'White Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Youth Female — Forms — Yellow Belt', 'form_bon_kata', 'female', 'youth', 'Yellow Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Youth Female — Forms — Green Belt', 'form_bon_kata', 'female', 'youth', 'Green Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Youth Female — Forms — Blue Belt', 'form_bon_kata', 'female', 'youth', 'Blue Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Youth Female — Forms — Brown Belt', 'form_bon_kata', 'female', 'youth', 'Brown Belt', 1, 420, 0, 420, 'live');

  -- ============================================
  -- 5. ADULT & ELITE - FORMS
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Adult Male — Forms — Below Black Belt', 'form_bon_kata', 'male', 'adult', 'Below Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Adult Female — Forms — Below Black Belt', 'form_bon_kata', 'female', 'adult', 'Below Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Adult Male — Forms — Above Black Belt', 'form_bon_kata', 'male', 'adult', 'Above Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Adult Female — Forms — Above Black Belt', 'form_bon_kata', 'female', 'adult', 'Above Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Elite Male — Forms', 'form_bon_kata', 'male', 'elite', 'Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Elite Female — Forms', 'form_bon_kata', 'female', 'elite', 'Black Belt', 1, 420, 0, 420, 'live');

  -- ============================================
  -- 6. INDIVIDUAL SPARRING BOYS - JUNIOR (5 age groups, 1 round x 2 min)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Boys Junior — 5–6 Years', 'sparring_kumite', 'male', 'junior', '5–6 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Boys Junior — 7–8 Years', 'sparring_kumite', 'male', 'junior', '7–8 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Boys Junior — 9–10 Years', 'sparring_kumite', 'male', 'junior', '9–10 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Boys Junior — 11 Years', 'sparring_kumite', 'male', 'junior', '11 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Boys Junior — 12 Years', 'sparring_kumite', 'male', 'junior', '12 Years', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 7. INDIVIDUAL SPARRING GIRLS - JUNIOR (5 age groups, 1 round x 2 min)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Girls Junior — 5–6 Years', 'sparring_kumite', 'female', 'junior', '5–6 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Girls Junior — 7–8 Years', 'sparring_kumite', 'female', 'junior', '7–8 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Girls Junior — 9–10 Years', 'sparring_kumite', 'female', 'junior', '9–10 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Girls Junior — 11 Years', 'sparring_kumite', 'female', 'junior', '11 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Girls Junior — 12 Years', 'sparring_kumite', 'female', 'junior', '12 Years', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 8. INDIVIDUAL SPARRING MALE - YOUTH (5 age groups, 1 round x 2 min)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Male Youth — 13 Years', 'sparring_kumite', 'male', 'youth', '13 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Youth — 14 Years', 'sparring_kumite', 'male', 'youth', '14 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Youth — 15 Years', 'sparring_kumite', 'male', 'youth', '15 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Youth — 16 Years', 'sparring_kumite', 'male', 'youth', '16 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Youth — 17 Years', 'sparring_kumite', 'male', 'youth', '17 Years', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 9. INDIVIDUAL SPARRING FEMALE - YOUTH (5 age groups, 1 round x 2 min)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Female Youth — 13 Years', 'sparring_kumite', 'female', 'youth', '13 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Youth — 14 Years', 'sparring_kumite', 'female', 'youth', '14 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Youth — 15 Years', 'sparring_kumite', 'female', 'youth', '15 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Youth — 16 Years', 'sparring_kumite', 'female', 'youth', '16 Years', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Youth — 17 Years', 'sparring_kumite', 'female', 'youth', '17 Years', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 10. INDIVIDUAL SPARRING MALE - ADULT BELOW BLACK BELT (3 belts x 5 weights = 15)
  -- 2 Rounds x 2 min / 30s break
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Green — 45–55 Kgs', 'sparring_kumite', 'male', 'adult', 'Green Belt', '45–55 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Green — 56–65 Kgs', 'sparring_kumite', 'male', 'adult', 'Green Belt', '56–65 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Green — 66–75 Kgs', 'sparring_kumite', 'male', 'adult', 'Green Belt', '66–75 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Green — 76–85 Kgs', 'sparring_kumite', 'male', 'adult', 'Green Belt', '76–85 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Green — 86–95 Kgs', 'sparring_kumite', 'male', 'adult', 'Green Belt', '86–95 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Blue — 45–55 Kgs', 'sparring_kumite', 'male', 'adult', 'Blue Belt', '45–55 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Blue — 56–65 Kgs', 'sparring_kumite', 'male', 'adult', 'Blue Belt', '56–65 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Blue — 66–75 Kgs', 'sparring_kumite', 'male', 'adult', 'Blue Belt', '66–75 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Blue — 76–85 Kgs', 'sparring_kumite', 'male', 'adult', 'Blue Belt', '76–85 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Blue — 86–95 Kgs', 'sparring_kumite', 'male', 'adult', 'Blue Belt', '86–95 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Brown — 45–55 Kgs', 'sparring_kumite', 'male', 'adult', 'Brown Belt', '45–55 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Brown — 56–65 Kgs', 'sparring_kumite', 'male', 'adult', 'Brown Belt', '56–65 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Brown — 66–75 Kgs', 'sparring_kumite', 'male', 'adult', 'Brown Belt', '66–75 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Brown — 76–85 Kgs', 'sparring_kumite', 'male', 'adult', 'Brown Belt', '76–85 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Below Black Belt — Brown — 86–95 Kgs', 'sparring_kumite', 'male', 'adult', 'Brown Belt', '86–95 Kgs', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 11. INDIVIDUAL SPARRING FEMALE - ADULT BELOW BLACK BELT (3 belts x 5 weights = 15)
  -- 2 Rounds x 2 min / 30s break
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Green — 45–55 Kgs', 'sparring_kumite', 'female', 'adult', 'Green Belt', '45–55 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Green — 56–65 Kgs', 'sparring_kumite', 'female', 'adult', 'Green Belt', '56–65 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Green — 66–75 Kgs', 'sparring_kumite', 'female', 'adult', 'Green Belt', '66–75 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Green — 76–85 Kgs', 'sparring_kumite', 'female', 'adult', 'Green Belt', '76–85 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Green — 86–95 Kgs', 'sparring_kumite', 'female', 'adult', 'Green Belt', '86–95 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Blue — 45–55 Kgs', 'sparring_kumite', 'female', 'adult', 'Blue Belt', '45–55 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Blue — 56–65 Kgs', 'sparring_kumite', 'female', 'adult', 'Blue Belt', '56–65 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Blue — 66–75 Kgs', 'sparring_kumite', 'female', 'adult', 'Blue Belt', '66–75 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Blue — 76–85 Kgs', 'sparring_kumite', 'female', 'adult', 'Blue Belt', '76–85 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Blue — 86–95 Kgs', 'sparring_kumite', 'female', 'adult', 'Blue Belt', '86–95 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Brown — 45–55 Kgs', 'sparring_kumite', 'female', 'adult', 'Brown Belt', '45–55 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Brown — 56–65 Kgs', 'sparring_kumite', 'female', 'adult', 'Brown Belt', '56–65 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Brown — 66–75 Kgs', 'sparring_kumite', 'female', 'adult', 'Brown Belt', '66–75 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Brown — 76–85 Kgs', 'sparring_kumite', 'female', 'adult', 'Brown Belt', '76–85 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Below Black Belt — Brown — 86–95 Kgs', 'sparring_kumite', 'female', 'adult', 'Brown Belt', '86–95 Kgs', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 12. INDIVIDUAL SPARRING MALE - ADULT ABOVE BLACK BELT (10 weights)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 45–49 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '45–49 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 50–54 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '50–54 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 55–59 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '55–59 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 60–64 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '60–64 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 65–69 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '65–69 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 70–74 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '70–74 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 75–79 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '75–79 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 80–84 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '80–84 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 85–89 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '85–89 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Adult Above Black Belt — 90–100 Kgs', 'sparring_kumite', 'male', 'adult', 'Above Black Belt', '90–100 Kgs', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 13. INDIVIDUAL SPARRING FEMALE - ADULT ABOVE BLACK BELT (5 weights)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Female Adult Above Black Belt — 45–55 Kgs', 'sparring_kumite', 'female', 'adult', 'Above Black Belt', '45–55 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Above Black Belt — 56–65 Kgs', 'sparring_kumite', 'female', 'adult', 'Above Black Belt', '56–65 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Above Black Belt — 66–75 Kgs', 'sparring_kumite', 'female', 'adult', 'Above Black Belt', '66–75 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Above Black Belt — 76–85 Kgs', 'sparring_kumite', 'female', 'adult', 'Above Black Belt', '76–85 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Adult Above Black Belt — 86–95 Kgs', 'sparring_kumite', 'female', 'adult', 'Above Black Belt', '86–95 Kgs', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 14. INDIVIDUAL SPARRING MALE - ELITE (10 weights)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Male Elite — 45–49 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '45–49 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Elite — 50–54 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '50–54 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Elite — 55–59 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '55–59 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Elite — 60–64 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '60–64 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Elite — 65–69 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '65–69 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Elite — 70–74 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '70–74 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Elite — 75–79 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '75–79 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Elite — 80–84 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '80–84 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Elite — 85–89 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '85–89 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Male Elite — 90–100 Kgs', 'sparring_kumite', 'male', 'elite', 'Black Belt', '90–100 Kgs', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 15. INDIVIDUAL SPARRING FEMALE - ELITE (5 weights)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, division, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Sparring — Female Elite — 45–55 Kgs', 'sparring_kumite', 'female', 'elite', 'Black Belt', '45–55 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Elite — 56–65 Kgs', 'sparring_kumite', 'female', 'elite', 'Black Belt', '56–65 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Elite — 66–75 Kgs', 'sparring_kumite', 'female', 'elite', 'Black Belt', '66–75 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Elite — 76–85 Kgs', 'sparring_kumite', 'female', 'elite', 'Black Belt', '76–85 Kgs', 2, 120, 30, 120, 'live'),
  (v_tid, 'Individual Sparring — Female Elite — 86–95 Kgs', 'sparring_kumite', 'female', 'elite', 'Black Belt', '86–95 Kgs', 2, 120, 30, 120, 'live');

  -- ============================================
  -- 16. INDIVIDUAL SPECIAL TECHNIQUE (Male & Female)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Individual Special Technique — Male', 'special_techniques', 'male', 'adult', 1, 420, 0, 420, 'live'),
  (v_tid, 'Individual Special Technique — Female', 'special_techniques', 'female', 'adult', 1, 420, 0, 420, 'live');

  -- ============================================
  -- 17. TEAM FORMS (10 categories)
  -- ============================================
  INSERT INTO events (tournament_id, name, category, gender, age_group, belt_rank, rounds, round_duration_seconds, break_duration_seconds, timer_duration_seconds, status) VALUES
  (v_tid, 'Team Forms — Junior Male', 'team_form_bon_kata', 'male', 'junior', NULL, 1, 420, 0, 420, 'live'),
  (v_tid, 'Team Forms — Junior Female', 'team_form_bon_kata', 'female', 'junior', NULL, 1, 420, 0, 420, 'live'),
  (v_tid, 'Team Form — Youth Male', 'team_form_bon_kata', 'male', 'youth', NULL, 1, 420, 0, 420, 'live'),
  (v_tid, 'Team Form — Youth Female', 'team_form_bon_kata', 'female', 'youth', NULL, 1, 420, 0, 420, 'live'),
  (v_tid, 'Team Form — Below Black Belt Adult Male', 'team_form_bon_kata', 'male', 'adult', 'Below Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Team Form — Below Black Belt Adult Female', 'team_form_bon_kata', 'female', 'adult', 'Below Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Team Form — Black Belt Adult Male', 'team_form_bon_kata', 'male', 'adult', 'Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Team Form — Black Belt Adult Female', 'team_form_bon_kata', 'female', 'adult', 'Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Team Form — Elite Male', 'team_form_bon_kata', 'male', 'elite', 'Black Belt', 1, 420, 0, 420, 'live'),
  (v_tid, 'Team Form — Elite Female', 'team_form_bon_kata', 'female', 'elite', 'Black Belt', 1, 420, 0, 420, 'live');

  -- Sync descriptions and legacy weight_class
  UPDATE events SET weight_class = division  WHERE weight_class IS NULL AND division IS NOT NULL AND tournament_id = v_tid;
  UPDATE events SET weight_class = belt_rank WHERE weight_class IS NULL AND belt_rank IS NOT NULL AND division IS NULL AND tournament_id = v_tid;
  UPDATE events SET description =
    CASE
      WHEN category IN ('sparring_kumite', 'team_sparring_5_person') THEN
        rounds || ' round' || CASE WHEN rounds > 1 THEN 's' ELSE '' END ||
        ' x ' || (round_duration_seconds / 60) || ' min' ||
        CASE WHEN rounds > 1 AND break_duration_seconds > 0
             THEN ' / ' || break_duration_seconds || 's break' ELSE '' END
      ELSE 'Max ' || (round_duration_seconds / 60) || ' min'
    END
  WHERE description IS NULL AND tournament_id = v_tid;
END;
$$;
