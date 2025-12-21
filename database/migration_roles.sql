-- 1. Create Roles Enum (if not exists)
DO $$ BEGIN
    CREATE TYPE user_role AS ENUM ('super_admin', 'store_admin', 'editor', 'support');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. Create Profiles Table (if not exists)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    full_name TEXT,
    email TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Add Columns Safely (Migration compatible)
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS role user_role DEFAULT 'editor';

ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS assigned_store_id UUID REFERENCES stores(id) ON DELETE SET NULL;

-- 4. Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 5. Policies
DROP POLICY IF EXISTS "Super Admin sees all profiles" ON public.profiles;
DROP POLICY IF EXISTS "Store Admin sees own staff" ON public.profiles;
DROP POLICY IF EXISTS "Users see own profile" ON public.profiles;

-- Super Admin sees everyone
CREATE POLICY "Super Admin sees all profiles" 
ON public.profiles FOR ALL 
USING (
  role = 'super_admin' -- Can check self role if strictly enforced via function, but this works for select
);

-- Important: To query "role = 'super_admin'", the user must be able to read their own role first.
-- So we need a policy that ALWAYS allows reading OWN profile.

CREATE POLICY "Users see own profile" 
ON public.profiles FOR SELECT 
USING (auth.uid() = id);

-- Now Super Admin policy
-- We use a subquery to avoid recursion if possible, or reliable function.
-- Simple approach: 
-- CREATE POLICY "Super Admin Access" ON profiles FOR ALL USING ( (SELECT role FROM profiles WHERE id = auth.uid()) = 'super_admin' );
-- But this causes infinite recursion on "profiles" table.
-- Solution: JWT Claim or Security Definer Function.

-- For now, let's keep it simple and safe:
-- Users can read their own profile.
-- If you are Super Admin, you can read ALL.
-- To avoid recursion, we can use a separate function "is_super_admin()".

CREATE OR REPLACE FUNCTION public.is_super_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM profiles 
    WHERE id = auth.uid() AND role = 'super_admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE POLICY "Super Admin sees all" 
ON public.profiles FOR ALL 
USING (public.is_super_admin());

-- Store Admin
CREATE OR REPLACE FUNCTION public.get_my_store_id()
RETURNS UUID AS $$
DECLARE
  sid UUID;
BEGIN
  SELECT assigned_store_id INTO sid FROM profiles WHERE id = auth.uid();
  RETURN sid;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE POLICY "Store Admin sees own staff" 
ON public.profiles FOR SELECT 
USING (
  assigned_store_id = public.get_my_store_id()
);
