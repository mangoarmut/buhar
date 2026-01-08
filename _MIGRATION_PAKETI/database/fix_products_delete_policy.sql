-- ALLOW ADMINS TO DELETE PRODUCTS

DROP POLICY IF EXISTS "Admins can delete products" ON products;

CREATE POLICY "Admins can delete products" ON products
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
        -- B. Store Admin deletes ONLY their store's products
        -- (Only if product belongs to their store)
        (profiles.assigned_store_id IS NOT NULL AND profiles.assigned_store_id = products.store_id)
    )
  )
);
