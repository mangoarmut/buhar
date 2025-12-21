-- Create promotions table for advanced rules
CREATE TYPE promotion_type AS ENUM ('buy_x_get_y', 'app_download_bonus', 'spending_goal', 'custom');

CREATE TABLE IF NOT EXISTS promotions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    type promotion_type NOT NULL,
    
    -- JSONB for flexible configuration
    -- Ex for Buy X Get Y: { "buy_qty": 5, "get_qty": 1, "category_id": "...", "discount_percent": 100 }
    -- Ex for App Download: { "coupon_code": "APP5", "discount_percent": 5 }
    config JSONB NOT NULL DEFAULT '{}'::jsonb,
    
    start_date TIMESTAMPTZ,
    end_date TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT true,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS
ALTER TABLE promotions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins can manage promotions" ON promotions
    FOR ALL
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('store_admin', 'super_admin')
        )
    );

CREATE POLICY "Public can view active promotions" ON promotions
    FOR SELECT
    TO anon, authenticated
    USING (is_active = true AND (start_date IS NULL OR start_date <= NOW()) AND (end_date IS NULL OR end_date >= NOW()));
