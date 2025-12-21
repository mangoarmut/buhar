-- 1. Policies for WAREHOUSES
ALTER TABLE warehouses ENABLE ROW LEVEL SECURITY;

-- Super Admin: Full Access to Warehouses
DROP POLICY IF EXISTS "Super Admin full access warehouses" ON warehouses;
CREATE POLICY "Super Admin full access warehouses" ON warehouses
    FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid() 
            AND profiles.role = 'super_admin'
        )
    );

-- Store Admin/Editor: Read Access ONLY to their assigned store's warehouses
DROP POLICY IF EXISTS "Staff read assigned warehouses" ON warehouses;
CREATE POLICY "Staff read assigned warehouses" ON warehouses
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM profiles p
            JOIN store_warehouses sw ON sw.store_id = p.assigned_store_id
            WHERE p.id = auth.uid()
            AND sw.warehouse_id = warehouses.id
        )
    );

-- 2. Policies for INVENTORY
-- Note: usage of !inner in Flutter repo usually requires the joined table to be accessible too.

-- Super Admin: Full Access (Already created, but good to ensure)
-- (Assuming "Super Admin full access inventory" exists from previous migration, but we can recreate to be safe)

-- Store Admin: Read/Write Access ONLY to their assigned store's inventory
-- We replace the broad "Staff read access inventory" policy
DROP POLICY IF EXISTS "Staff read access inventory" ON inventory;
DROP POLICY IF EXISTS "Staff access assigned inventory" ON inventory;

CREATE POLICY "Staff access assigned inventory" ON inventory
    FOR ALL -- Allow SELECT, INSERT, UPDATE. (Delete might be restricted? Let's allow ALL for now for managers)
    USING (
        EXISTS (
            SELECT 1 FROM profiles p
            JOIN store_warehouses sw ON sw.store_id = p.assigned_store_id
            WHERE p.id = auth.uid()
            AND sw.warehouse_id = inventory.warehouse_id
        )
    );

-- Note: HQ Staff (assigned_store_id IS NULL) might need special handling.
-- If we want HQ staff to see ALL, we need to adjust the policy.
-- "HQ Staff" rule: If role is store_admin/editor AND assigned_store_id IS NULL -> See ALL.

DROP POLICY IF EXISTS "HQ Staff full access inventory" ON inventory;
CREATE POLICY "HQ Staff full access inventory" ON inventory
    FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM profiles p
            WHERE p.id = auth.uid()
            AND p.role IN ('store_admin', 'editor')
            AND p.assigned_store_id IS NULL
        )
    );

DROP POLICY IF EXISTS "HQ Staff full access warehouses" ON warehouses;
CREATE POLICY "HQ Staff full access warehouses" ON warehouses
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM profiles p
            WHERE p.id = auth.uid()
            AND p.role IN ('store_admin', 'editor')
            AND p.assigned_store_id IS NULL
        )
    );

-- Reload schema
NOTIFY pgrst, 'reload schema';
