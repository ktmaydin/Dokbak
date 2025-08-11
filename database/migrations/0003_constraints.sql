-- Keine Slot-Überlappung für gehaltene/gebuchte/blockierte Slots pro Arzt
ALTER TABLE slots
  ADD CONSTRAINT ex_slots_no_overlap
  EXCLUDE USING gist (
    doctor_id WITH =,
    tstzrange(start_at, end_at) WITH &&
  ) WHERE (status IN ('held','booked','blocked'));

-- Blocker dürfen sich nicht überschneiden (optional)
ALTER TABLE blocks
  ADD CONSTRAINT ex_blocks_no_overlap
  EXCLUDE USING gist (
    doctor_id WITH =,
    tstzrange(starts_at, ends_at) WITH &&
  );

-- Trigger: abgelaufene Holds automatisch freigeben (für Cleanup-Jobs)
CREATE OR REPLACE FUNCTION release_expired_holds()
RETURNS INTEGER LANGUAGE plpgsql AS $$
DECLARE cnt INTEGER; BEGIN
  UPDATE slots SET status = 'free', held_until = NULL
  WHERE status = 'held' AND held_until IS NOT NULL AND held_until < now();
  GET DIAGNOSTICS cnt = ROW_COUNT;
  RETURN cnt;
END $$;