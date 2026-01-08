DO $$
DECLARE
    v_hlw_store_id UUID;
    v_buhar_store_id UUID;
BEGIN
    -- 1. Find HLW Store ID (Check by name or domain)
    SELECT id INTO v_hlw_store_id FROM stores WHERE name ILIKE '%HLW%' OR domain ILIKE '%hlwlikit%' LIMIT 1;
    
    -- 2. Find Buhar Store ID
    SELECT id INTO v_buhar_store_id FROM stores WHERE name ILIKE '%Buhar%' OR domain ILIKE '%buhar%' LIMIT 1;

    -- 3. Update HLW Admin
    IF v_hlw_store_id IS NOT NULL THEN
        UPDATE profiles 
        SET role = 'store_admin', assigned_store_id = v_hlw_store_id
        WHERE email = 'admin@hlwlikit.com';
        
        RAISE NOTICE 'Updated admin@hlwlikit.com to Store Admin for Store ID: %', v_hlw_store_id;
    ELSE
        RAISE WARNING 'Could not find HLW Store!';
    END IF;

    -- 4. Update Buhar Admin
    IF v_buhar_store_id IS NOT NULL THEN
        UPDATE profiles 
        SET role = 'store_admin', assigned_store_id = v_buhar_store_id
        WHERE email = 'admin@buhar.co';
        
        RAISE NOTICE 'Updated admin@buhar.co to Store Admin for Store ID: %', v_buhar_store_id;
    ELSE
        RAISE WARNING 'Could not find Buhar Store!';
    END IF;
    
END $$;
