-- 1. Ensure role column exists (just in case)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='profiles' AND column_name='role') THEN
        ALTER TABLE public.profiles ADD COLUMN role TEXT DEFAULT 'customer';
    END IF;
END $$;

-- 2. Force Update admin@hlwlikit.com to 'super_admin'
UPDATE public.profiles
SET role = 'super_admin'
FROM auth.users
WHERE profiles.id = auth.users.id
  AND auth.users.email = 'admin@hlwlikit.com';

-- 3. Verify and Output
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN 
        SELECT u.email, p.role 
        FROM public.profiles p
        JOIN auth.users u ON p.id = u.id
        WHERE u.email = 'admin@hlwlikit.com'
    LOOP
        RAISE NOTICE 'Updated User: % - Role: %', r.email, r.role;
    END LOOP;
END $$;
