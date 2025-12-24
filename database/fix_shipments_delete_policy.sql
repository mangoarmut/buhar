-- ALLOW ADMINS TO DELETE SHIPMENTS

-- 1. Shipments
DROP POLICY IF EXISTS "Admins can delete shipments" ON shipments;

CREATE POLICY "Admins can delete shipments" ON shipments
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM orders
    JOIN profiles ON profiles.id = auth.uid()
    WHERE orders.id = shipments.order_id
    AND (
        profiles.role = 'super_admin'
        OR
        (profiles.assigned_store_id IS NOT NULL AND profiles.assigned_store_id = orders.store_id)
    )
  )
);

-- Note: Invoices table does not exist yet, so we skip it.
