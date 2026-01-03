-- FORCE ROW LEVEL SECURITY
ALTER TABLE stores ENABLE ROW LEVEL SECURITY;

-- CLEAN SLATE: Drop all suspected policies to avoid conflicts
DROP POLICY IF EXISTS "Public read stores" ON stores;
DROP POLICY IF EXISTS "Super Admin full access stores" ON stores;
DROP POLICY IF EXISTS "Anon public read stores" ON stores;
DROP POLICY IF EXISTS "Store Admin read own store" ON stores;
DROP POLICY IF EXISTS "Everyone can see stores" ON stores; -- Just in case

-- 1. ANON (Unauthenticated): Read Only, explicit check
CREATE POLICY "Anon read stores"
ON stores FOR SELECT TO public
USING (auth.role() = 'anon');

-- 2. SUPER ADMIN: Full Access
CREATE POLICY "Super Admin full access stores"
ON stores TO authenticated
USING ( public.is_super_admin() );

-- 3. STORE ADMIN: Read ONLY their assigned store
CREATE POLICY "Store Admin read own store"
ON stores FOR SELECT TO authenticated
USING (
  (select role from profiles where id = auth.uid()) = 'store_admin'
  AND
  id = (select assigned_store_id from profiles where id = auth.uid())
);

-- VERIFICATION QUERY (Optional - runs but doesn't affect data)
-- Shows current policies on stores table
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual 
FROM pg_policies 
WHERE tablename = 'stores';
