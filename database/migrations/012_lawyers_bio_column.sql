-- ============================================================
-- Migration 012: Add lawyers.bio column
-- ============================================================
-- LawyerService.get_profile() and LawyerService.list_directory()
-- both SELECT l.bio, but no earlier migration created the column,
-- causing HTTP 500 on /api/lawyer/directory and lawyer profile.
-- Additive, nullable, no default: safe on existing data.
-- ============================================================

ALTER TABLE lawyers ADD COLUMN IF NOT EXISTS bio TEXT;
