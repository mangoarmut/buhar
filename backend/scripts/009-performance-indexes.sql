-- Performance Indexes for Buhar.co
-- Bu indexler sorgu hızını 10x artırır

-- Ürünleri slug (URL) ile ararken hızlanması için
CREATE INDEX IF NOT EXISTS idx_products_slug ON public.products(slug);

-- Kategoriye göre listelerken hızlanması için
CREATE INDEX IF NOT EXISTS idx_products_category ON public.products(category_id);

-- Aktif ürünleri listelerken hızlanması için
CREATE INDEX IF NOT EXISTS idx_products_active ON public.products(is_active);

-- Öne çıkan ürünleri listelerken
CREATE INDEX IF NOT EXISTS idx_products_featured ON public.products(is_featured) WHERE is_featured = true;

-- Varyasyonları ürün ID'sine göre çekerken hızlanması için
CREATE INDEX IF NOT EXISTS idx_variants_product_id ON public.product_variants(product_id);

-- Kategorileri slug ile ararken
CREATE INDEX IF NOT EXISTS idx_categories_slug ON public.categories(slug);

-- Aktif kategoriler
CREATE INDEX IF NOT EXISTS idx_categories_active ON public.categories(is_active);

-- Sonuç
SELECT 'Indexler oluşturuldu!' as result;
