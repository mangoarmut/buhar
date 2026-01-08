-- =========================================
-- DERİN TEŞHİS: RLS NEDEN ÇALIŞMIYOR?
-- =========================================

-- 1. Mevcut TÜM politikaları listele
SELECT schemaname, tablename, policyname, permissive, roles::text, cmd, qual::text
FROM pg_policies 
WHERE schemaname = 'public' AND tablename = 'products';

-- 2. RLS gerçekten aktif mi?
SELECT relname, relrowsecurity, relforcerowsecurity
FROM pg_class
WHERE relname = 'products';

-- 3. get_my_store_id() fonksiyonu var mı?
SELECT proname, prosrc 
FROM pg_proc 
WHERE proname = 'get_my_store_id';

-- 4. auth.uid() fonksiyonu çalışıyor mu? (SQL Editor'da NULL döner, normal)
SELECT auth.uid() as current_user_id;

-- 5. Profillerdeki store atamaları
SELECT 
    p.id,
    au.email,
    p.assigned_store_id,
    s.name as store_name
FROM profiles p
JOIN auth.users au ON au.id = p.id
LEFT JOIN stores s ON s.id = p.assigned_store_id;

-- 6. Kaç farklı store_id var products tablosunda?
SELECT store_id, COUNT(*) as urun_sayisi, 
       (SELECT name FROM stores WHERE id = products.store_id) as magaza
FROM products
GROUP BY store_id;
