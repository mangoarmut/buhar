-- ROBUST ADMIN FIX
-- This script ensures the user exists in profiles and has the correct role.

DO $$
DECLARE
    v_user_id UUID;
    v_email TEXT := 'admin@hlwlikit.com'; -- TARGET EMAIL
BEGIN
    -- 1. Find User ID from Auth
    SELECT id INTO v_user_id FROM auth.users WHERE email = v_email;

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'User with email % not found in auth.users! Please sign up first.', v_email;
    END IF;

    RAISE NOTICE 'Found User ID: %', v_user_id;

    -- 2. Upsert into Profiles (Insert if missing, Update if exists)
    INSERT INTO public.profiles (id, email, first_name, last_name, role)
    VALUES (
        v_user_id,
        v_email,
        'Admin',
        'User',
        'super_admin'
    )
    ON CONFLICT (id) DO UPDATE
    SET 
        role = 'super_admin',
        -- Update email just in case
        email = EXCLUDED.email;

    RAISE NOTICE 'SUCCESS: User % is now confirmed as SUPER_ADMIN.', v_email;
END $$;
