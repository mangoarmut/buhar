-- STRICT MULTI-TENANT ISOLATION
-- 1. Admins (Store Specific)
DROP POLICY IF EXISTS "Admins can view all orders" ON orders;

CREATE POLICY "Admins can view all orders" ON orders
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND (
        -- A. Super Admin sees everything
        profiles.role = 'super_admin'
        OR
        -- B. HQ Staff (Null Store) sees everything
        profiles.assigned_store_id IS NULL 
        OR
        -- C. Store Staff sees ONLY their store's orders
        (profiles.assigned_store_id IS NOT NULL AND profiles.assigned_store_id = orders.store_id)
    )
  )
);
