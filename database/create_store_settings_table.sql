-- Create store_settings table
CREATE TABLE IF NOT EXISTS store_settings (
    id INT PRIMARY KEY DEFAULT 1 CHECK (id = 1), -- Singleton pattern
    min_order_amount DECIMAL(10, 2) DEFAULT 0.00,
    max_items_per_order INT DEFAULT 100,
    maintenance_mode BOOLEAN DEFAULT FALSE,
    reviews_require_purchase BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS for store_settings
ALTER TABLE store_settings ENABLE ROW LEVEL SECURITY;

-- Allow everyone (auth & anon) to read store settings (needed for maintenance mode check on public site)
CREATE POLICY "Public Read Settings" ON store_settings
    FOR SELECT
    USING (true);

-- Allow only Admins to update settings
CREATE POLICY "Admins Update Settings" ON store_settings
    FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('super_admin', 'store_admin')
        )
    );

-- Insert default row if not exists
INSERT INTO store_settings (id) VALUES (1) ON CONFLICT (id) DO NOTHING;


-- FUNCTION: Check if user can review a product
-- Returns TRUE if:
-- 1. reviews_require_purchase is FALSE
-- 2. OR user has purchased the product and order is completed
CREATE OR REPLACE FUNCTION check_user_can_review(p_product_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
    v_require_purchase BOOLEAN;
    v_has_purchased BOOLEAN;
BEGIN
    -- Get setting
    SELECT reviews_require_purchase INTO v_require_purchase FROM store_settings WHERE id = 1;
    
    -- If not required, return true
    IF v_require_purchase IS FALSE THEN
        RETURN TRUE;
    END IF;

    -- Check purchase
    SELECT EXISTS (
        SELECT 1 
        FROM orders o
        JOIN order_items oi ON o.id = oi.order_id
        WHERE o.user_id = auth.uid()
        AND oi.product_id = p_product_id
        AND o.status IN ('delivered', 'completed') -- Only delivered/completed orders count
    ) INTO v_has_purchased;
    
    RETURN v_has_purchased;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- UPDATE REVIEWS RLS
-- Drop existing insert policy if any
DROP POLICY IF EXISTS "Users can create reviews" ON reviews;

-- Create new policy using the check function
CREATE POLICY "Users can create verified reviews" ON reviews
    FOR INSERT
    WITH CHECK (
        auth.uid() = user_id -- Must match their own ID
        AND
        check_user_can_review(product_id) -- Must pass purchase check
    );
