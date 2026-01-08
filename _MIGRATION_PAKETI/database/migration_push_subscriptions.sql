-- Push Subscriptions Table for Native Web Push
-- Run this in Supabase SQL Editor

-- Drop if exists (for re-running)
DROP TABLE IF EXISTS push_subscriptions;

-- Create push_subscriptions table
CREATE TABLE push_subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    store_id UUID, -- Optional: link to store for multi-tenant
    endpoint TEXT NOT NULL,
    p256dh TEXT NOT NULL,
    auth TEXT NOT NULL,
    user_agent TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    last_used_at TIMESTAMPTZ,
    
    -- Unique constraint on endpoint to prevent duplicates
    CONSTRAINT unique_endpoint UNIQUE (endpoint)
);

-- Add foreign key to stores only if stores table exists
DO $$ 
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'stores') THEN
        ALTER TABLE push_subscriptions 
        ADD CONSTRAINT fk_push_store 
        FOREIGN KEY (store_id) REFERENCES stores(id) ON DELETE CASCADE;
    END IF;
END $$;

-- Indexes for faster lookups
CREATE INDEX IF NOT EXISTS idx_push_subs_user ON push_subscriptions(user_id);
CREATE INDEX IF NOT EXISTS idx_push_subs_store ON push_subscriptions(store_id);

-- Row Level Security
ALTER TABLE push_subscriptions ENABLE ROW LEVEL SECURITY;

-- Users can manage their own subscriptions
CREATE POLICY "Users can manage own subscriptions" ON push_subscriptions
    FOR ALL
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- Allow anonymous users to insert (for non-logged-in visitors)
CREATE POLICY "Anyone can subscribe" ON push_subscriptions
    FOR INSERT
    WITH CHECK (true);

-- Allow service role to read all
CREATE POLICY "Service role full access" ON push_subscriptions
    FOR ALL
    USING (true)
    WITH CHECK (true);

COMMENT ON TABLE push_subscriptions IS 'Web Push notification subscriptions for Native Push API';
