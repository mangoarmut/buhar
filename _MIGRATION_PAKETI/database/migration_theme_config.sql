-- Add theme_config to stores table (Correct Table)
ALTER TABLE stores 
ADD COLUMN IF NOT EXISTS theme_config JSONB DEFAULT '{}'::jsonb;

-- Also update store_settings just in case it's used elsewhere, but stores is the main one.
-- ALTER TABLE store_settings ADD COLUMN IF NOT EXISTS theme_config JSONB DEFAULT '{}'::jsonb;
