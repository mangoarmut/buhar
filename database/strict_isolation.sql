-- === STEP 1: Add store_id to Global Tables ===

-- Markalar artık mağazaya özel
ALTER TABLE public.brands 
ADD COLUMN IF NOT EXISTS store_id uuid REFERENCES public.stores(id);

-- Kategoriler artık mağazaya özel
ALTER TABLE public.categories 
ADD COLUMN IF NOT EXISTS store_id uuid REFERENCES public.stores(id);

-- Özellikler (Attributes) artık mağazaya özel
ALTER TABLE public.attributes 
ADD COLUMN IF NOT EXISTS store_id uuid REFERENCES public.stores(id);


-- === STEP 2: Store Isolation Helper Helper ===

CREATE OR REPLACE FUNCTION get_my_store_id()
RETURNS uuid
LANGUAGE sql
SECURITY DEFINER
AS $$
  SELECT assigned_store_id
  FROM public.profiles
  WHERE id = auth.uid();
$$;


-- === STEP 3: RLS Policies (The Iron Dome) ===

-- === PRODUCTS TABLOSU ===
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

-- Drop existing if any (to be safe)
DROP POLICY IF EXISTS "store_isolation_products" ON public.products;

-- Okuma/Yazma/Silme: Sadece kendi mağazamın ürünleri
CREATE POLICY "store_isolation_products"
ON public.products
FOR ALL
USING ( store_id = get_my_store_id() )
WITH CHECK ( store_id = get_my_store_id() );

-- === ORDERS TABLOSU (Kritik!) ===
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "store_isolation_orders" ON public.orders;

CREATE POLICY "store_isolation_orders"
ON public.orders
FOR ALL
USING ( store_id = get_my_store_id() );

-- === BRANDS (Markalar) ===
ALTER TABLE public.brands ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "store_isolation_brands" ON public.brands;

CREATE POLICY "store_isolation_brands"
ON public.brands
FOR ALL
USING ( store_id = get_my_store_id() );

-- === CATEGORIES (Kategoriler) ===
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "store_isolation_categories" ON public.categories;

CREATE POLICY "store_isolation_categories"
ON public.categories
FOR ALL
USING ( store_id = get_my_store_id() );

-- === PRODUCT VARIANTS (Varyasyonlar) ===
-- Varyasyonun store_id'si yok ama parent product'ı var.
-- Buradan yakalıyoruz.
ALTER TABLE public.product_variants ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "store_isolation_variants" ON public.product_variants;

CREATE POLICY "store_isolation_variants"
ON public.product_variants
FOR ALL
USING (
  EXISTS (
    SELECT 1 FROM public.products
    WHERE products.id = product_variants.product_id
    AND products.store_id = get_my_store_id()
  )
);
