-- Migration: Add R2 Bucket Configuration to Stores
-- Purpose: Allow each store to have its own R2 bucket and CDN URL
-- Platform API keys remain in environment variables (super admin only)

-- Add R2 configuration columns to stores table
ALTER TABLE stores 
ADD COLUMN IF NOT EXISTS r2_bucket_name TEXT,
ADD COLUMN IF NOT EXISTS r2_public_url TEXT;

-- Add helpful comments
COMMENT ON COLUMN stores.r2_bucket_name IS 'Cloudflare R2 bucket name for this store (e.g., "hlw-images")';
COMMENT ON COLUMN stores.r2_public_url IS 'Public CDN URL for R2 bucket (e.g., "https://cdn.hlwlikit.com" or "https://pub-xxx.r2.dev")';

-- Update existing stores with default values (optional - adjust as needed)
-- UPDATE stores SET 
--   r2_bucket_name = 'hlw-platform',
--   r2_public_url = 'https://pub-your-default-id.r2.dev'
-- WHERE r2_bucket_name IS NULL;

-- Note: Platform-level R2 credentials (Account ID, Access Key, Secret Key) 
-- are stored in Supabase Edge Function environment variables and NOT in the database
-- This ensures security - store admins cannot see the API keys
