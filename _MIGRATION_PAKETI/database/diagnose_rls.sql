-- =========================================
-- RLS TEŞHİS SCRIPTİ
-- Bu scripti Supabase SQL Editor'da çalıştır
-- =========================================

-- 1. RLS Durumu: Tablolarda RLS aktif mi?
SELECT 
    schemaname,
    tablename,
    rowsecurity as RLS_AKTIF_MI
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('products', 'orders', 'categories', 'brands', 'profiles')
ORDER BY tablename;

-- 2. Mevcut Policies: Hangi politikalar tanımlı?
SELECT 
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual::text as USING_KURALI,
    with_check::text as WITH_CHECK_KURALI
FROM pg_policies 
WHERE schemaname = 'public'
AND tablename IN ('products', 'orders', 'categories', 'brands', 'profiles')
ORDER BY tablename, policyname;

-- 3. get_my_store_id() Fonksiyonu var mı ve ne döndürüyor?
SELECT 
    routine_name,
    routine_type
FROM information_schema.routines 
WHERE routine_schema = 'public' 
AND routine_name = 'get_my_store_id';

-- 4. Test: Şu anki kullanıcının store_id'si ne?
-- (Bu sadece giriş yapmış kullanıcıyla çalışır)
SELECT public.get_my_store_id() as BENIM_MAGAZA_ID;
