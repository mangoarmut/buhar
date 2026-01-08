-- =========================================
-- GERÇEK FİX: Eski İzin Veren Politikaları Sil
-- =========================================

-- 1. TÜM eski politikaları sil (products)
DROP POLICY IF EXISTS "Admins can delete products" ON public.products;
DROP POLICY IF EXISTS "Public read" ON public.products;
DROP POLICY IF EXISTS "Public read products" ON public.products;
DROP POLICY IF EXISTS "Service full access" ON public.products;
DROP POLICY IF EXISTS "store_isolation_products" ON public.products;
DROP POLICY IF EXISTS "Strict Tenant Isolation" ON public.products;
DROP POLICY IF EXISTS "tenant_isolation" ON public.products;

-- 2. RLS'i FORCE et (table owner dahil herkes etkilenir)
ALTER TABLE public.products FORCE ROW LEVEL SECURITY;

-- 3. TEK bir izolasyon politikası oluştur
CREATE POLICY "tenant_isolation" ON public.products
FOR ALL TO authenticated
USING (store_id = get_my_store_id())
WITH CHECK (store_id = get_my_store_id());

-- 4. Aynısını orders için yap
DROP POLICY IF EXISTS "Service full access" ON public.orders;
DROP POLICY IF EXISTS "Public read" ON public.orders;
DROP POLICY IF EXISTS "store_isolation_orders" ON public.orders;
DROP POLICY IF EXISTS "tenant_isolation" ON public.orders;
ALTER TABLE public.orders FORCE ROW LEVEL SECURITY;
CREATE POLICY "tenant_isolation" ON public.orders
FOR ALL TO authenticated
USING (store_id = get_my_store_id())
WITH CHECK (store_id = get_my_store_id());

-- 5. Aynısını categories için yap
DROP POLICY IF EXISTS "Service full access" ON public.categories;
DROP POLICY IF EXISTS "Public read" ON public.categories;
DROP POLICY IF EXISTS "tenant_isolation" ON public.categories;
ALTER TABLE public.categories FORCE ROW LEVEL SECURITY;
CREATE POLICY "tenant_isolation" ON public.categories
FOR ALL TO authenticated
USING (store_id = get_my_store_id())
WITH CHECK (store_id = get_my_store_id());

-- 6. Aynısını brands için yap
DROP POLICY IF EXISTS "Service full access" ON public.brands;
DROP POLICY IF EXISTS "Public read" ON public.brands;
DROP POLICY IF EXISTS "tenant_isolation" ON public.brands;
ALTER TABLE public.brands FORCE ROW LEVEL SECURITY;
CREATE POLICY "tenant_isolation" ON public.brands
FOR ALL TO authenticated
USING (store_id = get_my_store_id())
WITH CHECK (store_id = get_my_store_id());

-- 7. DOĞRULAMA
SELECT tablename, policyname, roles::text, cmd, qual::text as condition
FROM pg_policies 
WHERE schemaname = 'public' AND tablename IN ('products', 'orders', 'categories', 'brands');

SELECT relname, relrowsecurity, relforcerowsecurity
FROM pg_class
WHERE relname IN ('products', 'orders', 'categories', 'brands');
