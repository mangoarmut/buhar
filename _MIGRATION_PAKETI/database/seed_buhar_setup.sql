-- 1. Create Buhar.co Store
-- Keys from previous conversation (Step 3159)
INSERT INTO stores (name, domain, slug, theme_code, onesignal_app_id, onesignal_api_key)
VALUES (
    'Buhar.co', 
    'buhar.co', 
    'buhar', 
    'buhar', -- Assuming 'buhar' theme or default
    '06ac72a3-f81b-44c7-81ac-6cb1f025a1c0',
    'os_v2_app_a2whfi7ydncmpanmnsy7ajnbycsnbsgzux2uvz4bdtu3lh76sfyqxuauhm7pp62copuwnlueiknktymeib72iy5txih4dx7ryrxzdea'
)
ON CONFLICT (slug) DO UPDATE
SET 
    domain = EXCLUDED.domain,
    onesignal_app_id = EXCLUDED.onesignal_app_id,
    onesignal_api_key = EXCLUDED.onesignal_api_key;

-- 2. Grant Store Admin Access
-- IMPORTANT: You must first create 'admin@buhar.co' in Supabase Authentication tab!
UPDATE profiles
SET 
    role = 'store_admin',
    assigned_store_id = (SELECT id FROM stores WHERE slug = 'buhar')
WHERE email = 'admin@buhar.co';

-- 3. Verification
DO $$
DECLARE
    v_updated INT;
BEGIN
    GET DIAGNOSTICS v_updated = ROW_COUNT;
    IF v_updated = 0 THEN
        RAISE NOTICE '⚠️ Kullanıcı admin@buhar.co profile tablosunda bulunamadı. Lütfen önce Authentication kısmından kullanıcıyı oluşturun, sonra bu scripti tekrar çalıştırın.';
    ELSE
        RAISE NOTICE '✅ admin@buhar.co başarıyla Buhar.co yöneticisi yapıldı.';
    END IF;
END $$;
