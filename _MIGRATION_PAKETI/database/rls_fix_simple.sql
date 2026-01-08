-- =========================================
-- MASTER RLS FIX v2 - Basitleştirilmiş
-- =========================================

-- 1. Önce get_my_store_id fonksiyonunu oluştur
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

-- 2. PRODUCTS tablosu için RLS
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Strict Tenant Isolation" ON public.products;
CREATE POLICY "Strict Tenant Isolation" ON public.products
FOR ALL TO authenticated
USING (store_id = get_my_store_id())
WITH CHECK (store_id = get_my_store_id());

-- 3. ORDERS tablosu için RLS
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Strict Tenant Isolation" ON public.orders;
CREATE POLICY "Strict Tenant Isolation" ON public.orders
FOR ALL TO authenticated
USING (store_id = get_my_store_id())
WITH CHECK (store_id = get_my_store_id());

-- 4. CATEGORIES tablosu için RLS
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Strict Tenant Isolation" ON public.categories;
CREATE POLICY "Strict Tenant Isolation" ON public.categories
FOR ALL TO authenticated
USING (store_id = get_my_store_id())
WITH CHECK (store_id = get_my_store_id());

-- 5. BRANDS tablosu için RLS  
ALTER TABLE public.brands ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Strict Tenant Isolation" ON public.brands;
CREATE POLICY "Strict Tenant Isolation" ON public.brands
FOR ALL TO authenticated
USING (store_id = get_my_store_id())
WITH CHECK (store_id = get_my_store_id());

-- 6. Doğrulama: RLS aktif mi kontrol et
SELECT tablename, rowsecurity as RLS_AKTIF 
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('products', 'orders', 'categories', 'brands');
