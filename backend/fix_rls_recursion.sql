-- FIX RLS INFINITE RECURSION
-- The previous policy caused a loop: Checking 'profiles' to see if you can read 'profiles'.
-- We fix this by using a SECURITY DEFINER function which bypasses RLS for the check.

-- 1. Create/Ensure Safe Role Check Function
CREATE OR REPLACE FUNCTION public.get_user_role(user_id UUID)
RETURNS TEXT AS $$
BEGIN
  -- This runs with permissions of the creator (postgres/superuser), ignoring RLS
  RETURN (SELECT role FROM public.profiles WHERE id = user_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Drop Problematic Policies
DROP POLICY IF EXISTS "Super Admins can view any profile" ON profiles;
DROP POLICY IF EXISTS "Super Admins can update any profile" ON profiles;

-- 3. Re-create Policies using the Safe Function
CREATE POLICY "Super Admins can view any profile" ON profiles
  FOR SELECT
  USING (
    public.get_user_role(auth.uid()) = 'super_admin'
  );

CREATE POLICY "Super Admins can update any profile" ON profiles
  FOR UPDATE
  USING (
    public.get_user_role(auth.uid()) = 'super_admin'
  );

-- 4. Ensure "Users 
can view own profile" still exists (idempotent)
DROP POLICY IF EXISTS "Users can view own profile" ON profiles;
CREATE POLICY "Users can view own profile" ON profiles
  FOR SELECT
  USING (auth.uid() = id);
