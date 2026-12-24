-- ============================================================
-- 042_fix_girls_12_sparring.sql
-- Fixes the mix-up in "Individual Sparring — Girls Junior — 12 Years":
-- 1. Removes Zulfa hassan / Zulpha Kadzo Hassan.
-- 2. Moves Angel Riziki, Branice Naliaka, and Ledisha Mukhwana
--    to "Individual Sparring — Female Youth — 13 Years" (13 yrs).
-- 3. Clears unstarted/stale matches on Girls Junior — 12 Years
--    so the bracket can be cleanly re-drawn.
-- ============================================================

DO $$
DECLARE
  v_tid UUID;
  v_ev12 UUID;
  v_ev13 UUID;
BEGIN
  SELECT id INTO v_tid FROM tournaments WHERE slug = 'mombasa-open-2026' LIMIT 1;
  IF v_tid IS NULL THEN
    SELECT id INTO v_tid FROM tournaments ORDER BY created_at DESC LIMIT 1;
  END IF;
  IF v_tid IS NULL THEN
    RETURN;
  END IF;

  SELECT id INTO v_ev12 FROM events
  WHERE tournament_id = v_tid AND name = 'Individual Sparring — Girls Junior — 12 Years' LIMIT 1;

  SELECT id INTO v_ev13 FROM events
  WHERE tournament_id = v_tid AND name = 'Individual Sparring — Female Youth — 13 Years' LIMIT 1;

  IF v_ev12 IS NOT NULL THEN
    -- Clear existing matches for Girls Junior — 12 Years so the draw isn't mixed up
    DELETE FROM matches WHERE event_id = v_ev12;

    -- Remove Zulfa hassan / Zulpha Kadzo Hassan
    DELETE FROM athletes
    WHERE event_id = v_ev12
      AND lower(name) IN ('zulfa hassan', 'zulpha kadzo hassan');

    -- Move 13-year-olds out of 12 Years into Female Youth — 13 Years
    IF v_ev13 IS NOT NULL THEN
      DELETE FROM athletes
      WHERE event_id = v_ev12
        AND lower(name) IN ('angel riziki', 'branice naliaka', 'ledisha mukhwana')
        AND EXISTS (
          SELECT 1 FROM athletes a2
          WHERE a2.event_id = v_ev13 AND lower(a2.name) = lower(athletes.name)
        );

      UPDATE athletes
      SET event_id = v_ev13, lot_number = NULL
      WHERE event_id = v_ev12
        AND lower(name) IN ('angel riziki', 'branice naliaka', 'ledisha mukhwana');
    END IF;
  END IF;
END;
$$;
