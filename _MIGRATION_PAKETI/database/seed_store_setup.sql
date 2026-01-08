-- 1. Ensure 'HLW Likit' store exists
INSERT INTO stores (name, domain, slug, theme_code)
VALUES ('HLW Likit', 'hlwlikit.com', 'hlw', 'hlw')
ON CONFLICT (slug) DO UPDATE 
SET name = EXCLUDED.name, 
    domain = EXCLUDED.domain;

-- 2. Update Admin User to be 'store_admin' of this store
-- Note: We identify user by email.
UPDATE profiles
SET 
    role = 'store_admin',
    assigned_store_id = (SELECT id FROM stores WHERE slug = 'hlw' LIMIT 1)
WHERE email = 'admin@hlwlikit.com';

-- 3. Verify
DO $$
DECLARE
    v_count INT;
BEGIN
    SELECT count(*) INTO v_count FROM profiles 
    WHERE email = 'admin@hlwlikit.com' AND role = 'store_admin' AND assigned_store_id IS NOT NULL;
    
    IF v_count = 0 THEN
        RAISE NOTICE 'Warning: User admin@hlwlikit.com not found or not updated. Ensure user exists in Auth/Profiles.';
    ELSE
        RAISE NOTICE 'Success: admin@hlwlikit.com is now Store Admin of HLW Likit.';
    END IF;
END $$;
