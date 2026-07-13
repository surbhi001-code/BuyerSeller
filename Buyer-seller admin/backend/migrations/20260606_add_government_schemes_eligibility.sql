ALTER TABLE government_schemes
  ADD COLUMN IF NOT EXISTS eligibility TEXT NULL AFTER description;
