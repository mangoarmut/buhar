-- SECURE STORES TABLE
ALTER TABLE stores ENABLE ROW LEVEL SECURITY;

-- 1. Super Admin: Do Anything
CREATE POLICY "Super Admin full access stores" 
ON stores TO authenticated 
USING ( public.is_super_admin() );

-- 2. Public/Anon: Read Only (Necessary for Frontend to find store by domain/slug)
CREATE POLICY "Public read stores" 
ON stores FOR SELECT 
TO public 
USING (true);

-- 3. Store Admin: Read Only (Their own store - covered by Public Read for now, 
-- but if we want to hide "settings" JSONB from public, we need column-level security or separate view. 
-- For now, public read is standard for multi-tenant SaaS ident resolution).
