-- Make Super Admin Script (Robust Version)
-- Correctly links auth.users to public.profiles

DO $$
DECLARE
    target_user_id uuid;
BEGIN
    -- 1. Ensure columns exist
    -- (Already in schema, but good practice to be safe in migrations)
    -- ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS full_name TEXT;
    -- ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS email TEXT;

    -- 2. Find HLW Admin User ID
    SELECT id INTO target_user_id FROM auth.users WHERE email = 'admin@hlwlikit.com';

    IF target_user_id IS NOT NULL THEN
        -- 3. Upsert Profile for HLW Admin
        INSERT INTO public.profiles (id, email, full_name, role)
        VALUES (
            target_user_id,
            'admin@hlwlikit.com',
            'HLW Store Admin',
            'super_admin'
        )
        ON CONFLICT (id) DO UPDATE
        SET 
            role = 'super_admin',
            email = EXCLUDED.email;
            
        RAISE NOTICE 'SUCCESS: admin@hlwlikit.com is now SUPER_ADMIN (UUID: %)', target_user_id;
    ELSE
        RAISE WARNING 'User admin@hlwlikit.com not found in auth.users! Did you sign up?';
    END IF;

    -- 4. Also fix MangoArmut if it exists
    SELECT id INTO target_user_id FROM auth.users WHERE email = 'mangoarmut@gmail.com';
    
    IF target_user_id IS NOT NULL THEN
         INSERT INTO public.profiles (id, email, full_name, role)
        VALUES (
            target_user_id,
            'mangoarmut@gmail.com',
            'Armut Mango',
            'super_admin'
        )
        ON CONFLICT (id) DO UPDATE
        SET role = 'super_admin';
    END IF;

END $$;
