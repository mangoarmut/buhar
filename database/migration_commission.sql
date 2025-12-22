-- Add commission settings and suspension status to stores table
ALTER TABLE public.stores
ADD COLUMN IF NOT EXISTS commission_rate NUMERIC DEFAULT 0.0,
ADD COLUMN IF NOT EXISTS commission_type TEXT DEFAULT 'percentage', -- 'percentage' or 'fixed'
ADD COLUMN IF NOT EXISTS is_suspended BOOLEAN DEFAULT false;
