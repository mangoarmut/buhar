-- 1. Enable RLS
ALTER TABLE stores ENABLE ROW LEVEL SECURITY;

-- 2. Drop all existing policies to ensure clean state
DROP POLICY IF EXISTS "Public read stores" ON stores;
DROP POLICY IF EXISTS "Super Admin full access stores" ON stores;
DROP POLICY IF EXISTS "Anon public read stores" ON stores;
DROP POLICY IF EXISTS "Store Admin read own store" ON stores;
DROP POLICY IF EXISTS "Everyone can see stores" ON stores;
DROP POLICY IF EXISTS "Anon read stores" ON stores;

-- 3. Create Precise Policies

-- A. ANON (Unauthenticated): Explicitly TO 'anon' role only.
-- Authenticated users will NOT use this policy.
CREATE POLICY "Anon read only"
ON stores FOR SELECT TO anon
USING (true);

-- B. SUPER ADMIN (Authenticated): Full Access
CREATE POLICY "Super Admin full access"
ON stores TO authenticated
USING ( public.is_super_admin() );

-- C. STORE ADMIN (Authenticated): Own Store Only
CREATE POLICY "Store Admin read own store"
ON stores FOR SELECT TO authenticated
USING (
  (select role from profiles where id = auth.uid()) = 'store_admin'
  AND
  id = (select assigned_store_id from profiles where id = auth.uid())
);

-- 4. DIAGNOSTIC: Check why admin@hlwlikit.com might be seeing everything
-- Run this to see the actual role usage in table
SELECT 
    au.email, 
    p.role, 
    p.assigned_store_id,
    s.name as assigned_store_name
FROM auth.users au
JOIN public.profiles p ON au.id = p.id
LEFT JOIN public.stores s ON p.assigned_store_id = s.id
WHERE au.email = 'admin@hlwlikit.com';
