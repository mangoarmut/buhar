-- ALLOW ADMINS TO DELETE ORDER ITEMS
-- Necessary for Dart-side manual cascade delete OR ensuring clean database operations.

DROP POLICY IF EXISTS "Admins can delete order items" ON order_items;

CREATE POLICY "Admins can delete order items" ON order_items
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM orders
    JOIN profiles ON profiles.id = auth.uid()
    WHERE orders.id = order_items.order_id
    AND (
        -- A. Super Admin
        profiles.role = 'super_admin'
        OR
        -- B. Store Admin (Own Store)
        (profiles.assigned_store_id IS NOT NULL AND profiles.assigned_store_id = orders.store_id)
    )
  )
);
