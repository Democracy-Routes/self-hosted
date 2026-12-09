-- Existing Democracy Routes Polis migration, reused unchanged in purpose.
-- Fresh databases also need this fork-specific column after upstream initialization.
ALTER TABLE conversations ADD COLUMN IF NOT EXISTS is_listed BOOLEAN NOT NULL DEFAULT FALSE;
