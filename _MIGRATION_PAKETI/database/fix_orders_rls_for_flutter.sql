-- Fix RLS policy for orders table to allow admin users to update
-- Run this in Supabase SQL Editor

ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- 1. Policies for Admins (Full Access)
DROP POLICY IF EXISTS "Admins can update orders" ON orders;
CREATE POLICY "Admins can update orders" ON orders
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role IN ('super_admin', 'store_admin', 'editor')
  )
);

DROP POLICY IF EXISTS "Admins can view all orders" ON orders;
CREATE POLICY "Admins can view all orders" ON orders
FOR SELECT
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role IN ('super_admin', 'store_admin', 'editor')
  )
);

DROP POLICY IF EXISTS "Admins can insert orders" ON orders;
CREATE POLICY "Admins can insert orders" ON orders
FOR INSERT
TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role IN ('super_admin', 'store_admin', 'editor')
  )
);

DROP POLICY IF EXISTS "Admins can delete orders" ON orders;
CREATE POLICY "Admins can delete orders" ON orders
FOR DELETE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role IN ('super_admin', 'store_admin', 'editor')
  )
);

-- 2. Policies for Customers (View Own)
DROP POLICY IF EXISTS "Users can view own orders" ON orders;
CREATE POLICY "Users can view own orders" ON orders
FOR SELECT
TO authenticated
USING (
  auth.uid() = user_id
);

-- 3. Policies for Everyone (Create Order - Checkout)
-- Critical for Frontend Guest Checkout
DROP POLICY IF EXISTS "Anyone can create orders" ON orders;
CREATE POLICY "Anyone can create orders" ON orders
FOR INSERT
TO public
WITH CHECK (true);

-- 4. Policies for Everyone (Read Order Success Page)
-- Usually based on order_id or some token, but for now strict RLS might block "Thank You" page fetch if using fetching by ID without auth.
-- But Frontend createOrder returns data directly, so subsequent fetch might fail for anon.
-- Let's allow public to SELECT if they know the UUID (Security by obscurity for anon orders? Or use order_number)
-- Safer: Don't allow public SELECT list. Allow SELECT single? 
-- For now, let's keep it restricted. "Anyone can create" is enough for checkout submission.

NOTIFY pgrst, 'reload config';

