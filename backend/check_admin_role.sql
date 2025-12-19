DO $$
DECLARE
    v_user_id UUID;
    v_role TEXT;
BEGIN
    SELECT id INTO v_user_id FROM auth.users WHERE email = 'admin@hlwlikit.com';
    
    IF v_user_id IS NOT NULL THEN
        SELECT role INTO v_role FROM public.profiles WHERE id = v_user_id;
        RAISE NOTICE 'User found. ID: %, Role: %', v_user_id, v_role;
        
        -- Fix if needed (optional, but let's just inspect first)
        -- IF v_role IS NULL OR v_role != 'super_admin' THEN
        --    UPDATE public.profiles SET role = 'super_admin' WHERE id = v_user_id;
        -- END IF;
    ELSE
        RAISE NOTICE 'User admin@hlwlikit.com not found in auth.users';
    END IF;
END $$;
