-- 1. Add role column if it doesn't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='profiles' AND column_name='role') THEN
        ALTER TABLE public.profiles ADD COLUMN role TEXT DEFAULT 'customer';
    END IF;
END $$;

-- 2. Create a function to check user role (useful for future RLS/Policies)
CREATE OR REPLACE FUNCTION public.get_user_role(user_id UUID)
RETURNS TEXT AS $$
BEGIN
  RETURN (SELECT role FROM public.profiles WHERE id = user_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. Policy: Allow Super Admins to update everything in profiles
-- (This might be needed if RLS is strict)
-- Note: 'actions.ts' uses 'service_role' (implicitly via createClient in server actions usually has access, but let's be safe if using RLS)
-- Actually, createClient in nextjs usually respects RLS unless using service key. 
-- Let's enable RLS policy for super_admin.

CREATE POLICY "Super Admins can update any profile" ON profiles
  FOR UPDATE
  USING (
    (SELECT role FROM profiles WHERE id = auth.uid()) = 'super_admin'
  );

CREATE POLICY "Super Admins can view any profile" ON profiles
  FOR SELECT
  USING (
    (SELECT role FROM profiles WHERE id = auth.uid()) = 'super_admin'
  );
