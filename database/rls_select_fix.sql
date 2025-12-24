-- =========================================
-- FİX: Pivot tablolar için SELECT izni
-- Supabase join sorguları için gerekli
-- =========================================

-- product_categories için SELECT policy (okuma için)
DROP POLICY IF EXISTS "category_pivot_read" ON public.product_categories;
CREATE POLICY "category_pivot_read" ON public.product_categories
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = product_categories.product_id
        AND p.store_id = get_my_store_id()
    )
);

-- product_variants için SELECT policy
DROP POLICY IF EXISTS "variant_read" ON public.product_variants;
CREATE POLICY "variant_read" ON public.product_variants
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = product_variants.product_id
        AND p.store_id = get_my_store_id()
    )
);

-- Mevcut ALL policies'i sadece INSERT/UPDATE/DELETE için değiştir
-- (Eğer SELECT ayrı tanımlandıysa, ALL yerine özel izinler gerekir)

-- DOĞRULAMA
SELECT tablename, policyname, cmd
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename IN ('product_variants', 'product_categories');
