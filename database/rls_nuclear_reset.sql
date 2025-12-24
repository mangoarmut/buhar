-- =========================================
-- NÜKLEER RLS RESET - TÜM POLİTİKALARI SİL VE YENİDEN OLUŞTUR
-- =========================================

-- 1. PRODUCTS: Tüm mevcut politikaları sil
DO $$ 
DECLARE
    pol RECORD;
BEGIN
    FOR pol IN SELECT policyname FROM pg_policies WHERE tablename = 'products' AND schemaname = 'public'
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.products', pol.policyname);
        RAISE NOTICE 'Silindi: %', pol.policyname;
    END LOOP;
END $$;

-- 2. ORDERS: Tüm mevcut politikaları sil
DO $$ 
DECLARE
    pol RECORD;
BEGIN
    FOR pol IN SELECT policyname FROM pg_policies WHERE tablename = 'orders' AND schemaname = 'public'
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.orders', pol.policyname);
    END LOOP;
END $$;

-- 3. CATEGORIES: Tüm mevcut politikaları sil
DO $$ 
DECLARE
    pol RECORD;
BEGIN
    FOR pol IN SELECT policyname FROM pg_policies WHERE tablename = 'categories' AND schemaname = 'public'
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.categories', pol.policyname);
    END LOOP;
END $$;

-- 4. BRANDS: Tüm mevcut politikaları sil
DO $$ 
DECLARE
    pol RECORD;
BEGIN
    FOR pol IN SELECT policyname FROM pg_policies WHERE tablename = 'brands' AND schemaname = 'public'
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.brands', pol.policyname);
    END LOOP;
END $$;

-- =========================================
-- ŞİMDİ TEMİZ SLATE ÜZERİNE YENİ POLİTİKALAR
-- =========================================

-- Fonksiyon (varsa güncelle)
CREATE OR REPLACE FUNCTION public.get_my_store_id()
RETURNS uuid 
LANGUAGE plpgsql
SECURITY DEFINER 
SET search_path = public
AS $$
BEGIN
  RETURN (
    SELECT assigned_store_id 
    FROM public.profiles 
    WHERE id = auth.uid()
  );
END;
$$;

-- RLS'i ZORLA aktif et
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.brands ENABLE ROW LEVEL SECURITY;

-- RLS'i authenticated kullanıcıları da ETKİLE (önemli!)
ALTER TABLE public.products FORCE ROW LEVEL SECURITY;
ALTER TABLE public.orders FORCE ROW LEVEL SECURITY;
ALTER TABLE public.categories FORCE ROW LEVEL SECURITY;
ALTER TABLE public.brands FORCE ROW LEVEL SECURITY;

-- Yeni temiz politikalar
CREATE POLICY "tenant_isolation" ON public.products FOR ALL TO authenticated
USING (store_id = get_my_store_id()) WITH CHECK (store_id = get_my_store_id());

CREATE POLICY "tenant_isolation" ON public.orders FOR ALL TO authenticated
USING (store_id = get_my_store_id()) WITH CHECK (store_id = get_my_store_id());

CREATE POLICY "tenant_isolation" ON public.categories FOR ALL TO authenticated
USING (store_id = get_my_store_id()) WITH CHECK (store_id = get_my_store_id());

CREATE POLICY "tenant_isolation" ON public.brands FOR ALL TO authenticated
USING (store_id = get_my_store_id()) WITH CHECK (store_id = get_my_store_id());

-- =========================================
-- DOĞRULAMA
-- =========================================
SELECT tablename, policyname, permissive, roles, cmd 
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename IN ('products', 'orders', 'categories', 'brands')
ORDER BY tablename;
