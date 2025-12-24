-- =========================================
-- NÜKLEER RESET FOR PIVOT TABLES
-- Tüm eski politikaları sil, sadece tenant_isolation bırak
-- =========================================

-- 1. PRODUCT_VARIANTS: Tüm eski politikaları sil
DROP POLICY IF EXISTS "Service full access" ON public.product_variants;
DROP POLICY IF EXISTS "Public read" ON public.product_variants;
DROP POLICY IF EXISTS "Variant Isolation" ON public.product_variants;
DROP POLICY IF EXISTS "store_isolation_variants" ON public.product_variants;
-- Yeni olanı da sil (yeniden oluşturacağız)
DROP POLICY IF EXISTS "variant_isolation" ON public.product_variants;

-- 2. PRODUCT_CATEGORIES: Tüm eski politikaları sil
DROP POLICY IF EXISTS "Admin write access" ON public.product_categories;
DROP POLICY IF EXISTS "Pivot Isolation" ON public.product_categories;
DROP POLICY IF EXISTS "Public read access" ON public.product_categories;
DROP POLICY IF EXISTS "category_pivot_isolation" ON public.product_categories;

-- 3. INVENTORY: Tüm eski politikaları sil
DROP POLICY IF EXISTS "HQ Staff full access inventory" ON public.inventory;
DROP POLICY IF EXISTS "Inventory Isolation" ON public.inventory;
DROP POLICY IF EXISTS "Staff access assigned inventory" ON public.inventory;
DROP POLICY IF EXISTS "Super Admin full access inventory" ON public.inventory;
DROP POLICY IF EXISTS "inventory_isolation" ON public.inventory;

-- =========================================
-- YENİ TEMİZ POLİTİKALAR
-- =========================================

-- PRODUCT_VARIANTS
ALTER TABLE public.product_variants FORCE ROW LEVEL SECURITY;
CREATE POLICY "variant_isolation" ON public.product_variants
FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM products p WHERE p.id = product_variants.product_id AND p.store_id = get_my_store_id()))
WITH CHECK (EXISTS (SELECT 1 FROM products p WHERE p.id = product_variants.product_id AND p.store_id = get_my_store_id()));

-- PRODUCT_CATEGORIES
ALTER TABLE public.product_categories FORCE ROW LEVEL SECURITY;
CREATE POLICY "category_pivot_isolation" ON public.product_categories
FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM products p WHERE p.id = product_categories.product_id AND p.store_id = get_my_store_id()))
WITH CHECK (EXISTS (SELECT 1 FROM products p WHERE p.id = product_categories.product_id AND p.store_id = get_my_store_id()));

-- INVENTORY
ALTER TABLE public.inventory FORCE ROW LEVEL SECURITY;
CREATE POLICY "inventory_isolation" ON public.inventory
FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM products p WHERE p.id = inventory.product_id AND p.store_id = get_my_store_id()))
WITH CHECK (EXISTS (SELECT 1 FROM products p WHERE p.id = inventory.product_id AND p.store_id = get_my_store_id()));

-- DOĞRULAMA
SELECT tablename, policyname, roles::text, cmd
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename IN ('product_variants', 'product_categories', 'inventory');
