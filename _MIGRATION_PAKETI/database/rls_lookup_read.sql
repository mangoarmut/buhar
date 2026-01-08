-- =========================================
-- FIX: Categories ve Brands için READ erişimi
-- Bu tablolar lookup için kullanılıyor, 
-- herhangi bir authenticated user okuyabilmeli
-- =========================================

-- CATEGORIES: Herkes okuyabilir (lookup için)
CREATE POLICY "categories_read_for_lookup" ON public.categories
FOR SELECT TO authenticated
USING (true);  -- Tüm kategoriler okunabilir (public data)

-- BRANDS: Herkes okuyabilir (lookup için)
CREATE POLICY "brands_read_for_lookup" ON public.brands
FOR SELECT TO authenticated
USING (true);  -- Tüm markalar okunabilir (public data)

-- DOĞRULAMA
SELECT tablename, policyname, roles::text, cmd
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename IN ('categories', 'brands');
