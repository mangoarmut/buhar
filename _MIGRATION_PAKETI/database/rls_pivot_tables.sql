-- =========================================
-- RLS FOR PIVOT/CHILD TABLES
-- product_variants, product_categories, inventory
-- =========================================

-- 1. PRODUCT_VARIANTS
ALTER TABLE public.product_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_variants FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "variant_isolation" ON public.product_variants;
CREATE POLICY "variant_isolation" ON public.product_variants
FOR ALL TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = product_variants.product_id
        AND p.store_id = get_my_store_id()
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = product_variants.product_id
        AND p.store_id = get_my_store_id()
    )
);

-- 2. PRODUCT_CATEGORIES (Pivot Table)
ALTER TABLE public.product_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_categories FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "category_pivot_isolation" ON public.product_categories;
CREATE POLICY "category_pivot_isolation" ON public.product_categories
FOR ALL TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = product_categories.product_id
        AND p.store_id = get_my_store_id()
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = product_categories.product_id
        AND p.store_id = get_my_store_id()
    )
);

-- 3. INVENTORY
ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "inventory_isolation" ON public.inventory;
CREATE POLICY "inventory_isolation" ON public.inventory
FOR ALL TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = inventory.product_id
        AND p.store_id = get_my_store_id()
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = inventory.product_id
        AND p.store_id = get_my_store_id()
    )
);

-- 4. VERIFICATION
SELECT tablename, policyname, roles::text, cmd
FROM pg_policies 
WHERE schemaname = 'public' 
AND tablename IN ('product_variants', 'product_categories', 'inventory');
