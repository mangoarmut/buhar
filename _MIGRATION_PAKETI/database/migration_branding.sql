-- Migration: Add branding fields to stores table
-- Run this in Supabase SQL Editor

-- Add branding columns to stores table
ALTER TABLE stores ADD COLUMN IF NOT EXISTS branding JSONB DEFAULT '{}';

-- The branding JSONB will store:
-- {
--   "logo_url": "https://...",           -- Main logo
--   "pwa_icon_512": "https://...",       -- 512x512 PWA icon
--   "pwa_icon_192": "https://...",       -- 192x192 PWA icon  
--   "pwa_icon_144": "https://...",       -- 144x144 PWA icon
--   "pwa_icon_72": "https://...",        -- 72x72 PWA icon
--   "favicon_32": "https://...",         -- 32x32 favicon
--   "favicon_16": "https://...",         -- 16x16 favicon
--   "apple_touch_icon": "https://...",   -- 180x180 Apple touch icon
--   "primary_color": "#3B82F6",          -- Theme color
--   "background_color": "#FFFFFF",       -- PWA background
--   "pwa_name": "My Store",              -- PWA display name
--   "pwa_short_name": "Store"            -- PWA short name
-- }

COMMENT ON COLUMN stores.branding IS 'Store branding settings including PWA icons, favicons, and theme colors';

-- ============================================
-- STORAGE BUCKET SETUP
-- Run this in Supabase Dashboard > Storage
-- ============================================

-- 1. Create 'branding' bucket (public)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'branding', 
  'branding', 
  true, 
  5242880, -- 5MB limit
  ARRAY['image/png', 'image/jpeg', 'image/webp', 'image/svg+xml']
)
ON CONFLICT (id) DO NOTHING;

-- 2. Allow public read access
CREATE POLICY "Public read branding" ON storage.objects
  FOR SELECT USING (bucket_id = 'branding');

-- 3. Allow authenticated users to upload to their store folder
CREATE POLICY "Users can upload branding" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'branding' 
    AND auth.role() = 'authenticated'
  );

-- 4. Allow authenticated users to update their uploads
CREATE POLICY "Users can update branding" ON storage.objects
  FOR UPDATE USING (
    bucket_id = 'branding' 
    AND auth.role() = 'authenticated'
  );

-- 5. Allow authenticated users to delete their uploads
CREATE POLICY "Users can delete branding" ON storage.objects
  FOR DELETE USING (
    bucket_id = 'branding' 
    AND auth.role() = 'authenticated'
  );
