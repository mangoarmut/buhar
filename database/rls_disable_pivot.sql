-- =========================================
-- WORKAROUND: Pivot tablolarda RLS kapat
-- Güvenlik: products tablosu RLS ile korunuyor,
-- product_id olmadan bu tablolara zaten erişim yok
-- =========================================

-- product_variants: RLS kapat
ALTER TABLE public.product_variants DISABLE ROW LEVEL SECURITY;

-- product_categories: RLS kapat  
ALTER TABLE public.product_categories DISABLE ROW LEVEL SECURITY;

-- inventory: RLS kapat (ürün bazlı)
ALTER TABLE public.inventory DISABLE ROW LEVEL SECURITY;

-- DOĞRULAMA
SELECT relname, relrowsecurity, relforcerowsecurity
FROM pg_class
WHERE relname IN ('product_variants', 'product_categories', 'inventory');
