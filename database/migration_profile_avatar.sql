-- Migration: Add avatar_url to profiles table
-- Run this in Supabase SQL Editor

-- Add avatar_url column to profiles table
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS avatar_url TEXT;

COMMENT ON COLUMN profiles.avatar_url IS 'Custom profile photo URL uploaded by user';
