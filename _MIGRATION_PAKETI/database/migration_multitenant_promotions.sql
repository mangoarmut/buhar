-- Add store_id to promotions
ALTER TABLE promotions ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES stores(id);

-- Add store_id to coupons
ALTER TABLE coupons ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES stores(id);

-- Enable RLS (already enabled, but ensure)
ALTER TABLE promotions ENABLE ROW LEVEL SECURITY;
ALTER TABLE coupons ENABLE ROW LEVEL SECURITY;

-- Drop existing policies to replace them
DROP POLICY IF EXISTS "Admins can manage promotions" ON promotions;
DROP POLICY IF EXISTS "Public can view active promotions" ON promotions;
DROP POLICY IF EXISTS "Public read access for active coupons" ON coupons;
DROP POLICY IF EXISTS "Admins can do everything with coupons" ON coupons;

-- ==========================================
-- PROMOTIONS POLICIES
-- ==========================================

-- 1. View Policy (Authenticated Admins)
-- Super Admins: See ALL.
-- Store Admins/Editors: See Global (store_id IS NULL) OR Their Store.
CREATE POLICY "Admins view promotions" ON promotions FOR SELECT TO authenticated USING (
    -- Super Admin
    (SELECT role FROM profiles WHERE id = auth.uid()) = 'super_admin'
    OR
    -- Store Role (Own Store or Global)
    (
        (store_id IS NULL) OR 
        (store_id = (SELECT assigned_store_id FROM profiles WHERE id = auth.uid()))
    )
);

-- 2. Modify Policy (Insert/Update/Delete)
-- Super Admin: Can manage ALL.
-- Store Admin: Can manage ONLY their assignments. CANNOT TOUCH GLOBAL.
CREATE POLICY "Admins manage promotions" ON promotions FOR ALL TO authenticated USING (
    -- Super Admin
    (SELECT role FROM profiles WHERE id = auth.uid()) = 'super_admin'
    OR
    -- Store Admin (Own Store Only)
    (
        store_id IS NOT NULL AND
        store_id = (SELECT assigned_store_id FROM profiles WHERE id = auth.uid()) AND
        (SELECT role FROM profiles WHERE id = auth.uid()) IN ('store_admin', 'editor')
    )
);

-- 3. Public View Policy
-- Public sees Global (store_id IS NULL) OR... wait, public doesn't know their store context usually unless passed.
-- For now, let's allow public to see all active promos (frontend filters by store context if needed).
-- Or better: Public sees Global + Any Store Specific ones (since they might be browsing that store).
CREATE POLICY "Public view active promotions" ON promotions FOR SELECT TO anon, authenticated USING (
    is_active = true 
    AND (start_date IS NULL OR start_date <= NOW()) 
    AND (end_date IS NULL OR end_date >= NOW())
);


-- ==========================================
-- COUPONS POLICIES
-- ==========================================

-- 1. View Policy (Admins)
CREATE POLICY "Admins view coupons" ON coupons FOR SELECT TO authenticated USING (
    (SELECT role FROM profiles WHERE id = auth.uid()) = 'super_admin'
    OR
    (
        (store_id IS NULL) OR 
        (store_id = (SELECT assigned_store_id FROM profiles WHERE id = auth.uid()))
    )
);

-- 2. Modify Policy (Admins)
CREATE POLICY "Admins manage coupons" ON coupons FOR ALL TO authenticated USING (
    (SELECT role FROM profiles WHERE id = auth.uid()) = 'super_admin'
    OR
    (
        store_id IS NOT NULL AND
        store_id = (SELECT assigned_store_id FROM profiles WHERE id = auth.uid()) AND
        (SELECT role FROM profiles WHERE id = auth.uid()) IN ('store_admin', 'editor')
    )
);

-- 3. Public View Policy (Validation)
-- Public needs to read coupon to validate code.
CREATE POLICY "Public view active coupons" ON coupons FOR SELECT TO anon, authenticated USING (
    is_active = true 
    AND (end_date IS NULL OR end_date > NOW())
);
