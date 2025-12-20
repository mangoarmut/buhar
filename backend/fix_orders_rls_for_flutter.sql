-- Fix RLS policy for orders table to allow admin users to update
-- Run this in Supabase SQL Editor

-- First, check if policy exists and drop it if needed
DROP POLICY IF EXISTS "Admins can update orders" ON orders;

-- Create policy that allows authenticated users with admin roles to update orders
CREATE POLICY "Admins can update orders" ON orders
FOR UPDATE
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role IN ('super_admin', 'store_admin', 'editor')
  )
)
WITH CHECK (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role IN ('super_admin', 'store_admin', 'editor')
  )
);

-- Also ensure admins can SELECT all orders (not just active)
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
