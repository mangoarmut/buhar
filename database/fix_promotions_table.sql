-- Drop policies if they exist to allow clean recreation
DROP POLICY IF EXISTS "Admins can manage promotions" ON promotions;
DROP POLICY IF EXISTS "Public can view active promotions" ON promotions;

-- Create ENUM if not exists (Safe block)
DO $$ BEGIN
    CREATE TYPE promotion_type AS ENUM ('buy_x_get_y', 'app_download_bonus', 'spending_goal', 'custom');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Create Table If Not Exists
CREATE TABLE IF NOT EXISTS promotions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    type promotion_type NOT NULL, -- Ensure this matches the strings sent from Flutter
    config JSONB NOT NULL DEFAULT '{}'::jsonb,
    start_date TIMESTAMPTZ,
    end_date TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS
ALTER TABLE promotions ENABLE ROW LEVEL SECURITY;

-- Re-create Policies (Updated with correct roles 'store_admin', 'super_admin')
CREATE POLICY "Admins can manage promotions" ON promotions
    FOR ALL
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role::text IN ('store_admin', 'super_admin') 
            -- cast to text just in case role is huge or mixed types, though enum comparison is usually fine
        )
    );

CREATE POLICY "Public can view active promotions" ON promotions
    FOR SELECT
    TO anon, authenticated
    USING (is_active = true);
