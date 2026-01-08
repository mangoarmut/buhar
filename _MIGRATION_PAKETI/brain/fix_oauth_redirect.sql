-- =========================================================================
-- FIX OAUTH REDIRECT URLs (Production Supabase)
-- Run this in Supabase Studio SQL Editor (api.buhar.co)
-- =========================================================================

-- Update auth.config to add redirect URLs
-- This directly modifies the auth configuration in the database

-- First, check current config
SELECT * FROM auth.config;

-- Update additional_redirect_urls
-- Note: This might not work if config table doesn't exist in self-hosted
-- Alternative: Set via environment variables on the server

-- For self-hosted Supabase, you need to set these environment variables:
-- GOTRUE_SITE_URL=https://buhar.co
-- GOTRUE_URI_ALLOW_LIST=https://buhar.co/auth/callback,https://hlwlikit.com/auth/callback

-- If you have access to the auth.config table:
UPDATE auth.config 
SET value = '["https://buhar.co/auth/callback", "https://hlwlikit.com/auth/callback", "http://localhost:3001/auth/callback"]'
WHERE parameter = 'additional_redirect_urls';

-- Verify the change
SELECT * FROM auth.config WHERE parameter = 'additional_redirect_urls';
