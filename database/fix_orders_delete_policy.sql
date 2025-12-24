-- ALLOW ADMINS TO DELETE ORDERS

-- 1. Create Policy for Deletion
-- Only Super Admins or Store Admins (for their own store) can delete.

DROP POLICY IF EXISTS "Admins can delete orders" ON orders;

CREATE POLICY "Admins can delete orders" ON orders
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND (
        -- A. Super Admin deletes anything
        profiles.role = 'super_admin'
        OR
        -- B. Store Admin deletes ONLY their store's orders
        (profiles.assigned_store_id IS NOT NULL AND profiles.assigned_store_id = orders.store_id)
    )
  )
);
