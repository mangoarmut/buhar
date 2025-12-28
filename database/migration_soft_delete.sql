-- Soft Delete Migration
-- 1. Add deleted_at column to products and variants
ALTER TABLE public.products ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ DEFAULT NULL;
ALTER TABLE public.product_variants ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ DEFAULT NULL;

-- 2. Modify Product Slug Index to be PARTIAL (Excluding deleted items)
-- We need to drop the old strict unique constraint/index and add a partial one.

DO $$
BEGIN
    -- Try to drop common constraint names for slug uniqueness
    BEGIN
        ALTER TABLE public.products DROP CONSTRAINT IF EXISTS products_slug_key;
    EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Constraint products_slug_key not found or cannot be dropped'; END;
    
    BEGIN
        ALTER TABLE public.products DROP CONSTRAINT IF EXISTS products_store_id_slug_key;
    EXCEPTION WHEN OTHERS THEN RAISE NOTICE 'Constraint products_store_id_slug_key not found'; END;

    -- Also try dropping indexes directly if they exist
    DROP INDEX IF EXISTS public.products_slug_key;
    DROP INDEX IF EXISTS public.products_store_id_slug_key;
END $$;

-- Create the new PARTIAL Unique Index
-- This guarantees slug uniqueness ONLY among active products in the same store.
CREATE UNIQUE INDEX IF NOT EXISTS products_store_id_slug_active_idx 
    ON public.products (store_id, slug) 
    WHERE deleted_at IS NULL;


-- 3. Modify Variant SKU Index to be PARTIAL
DO $$
BEGIN
    BEGIN
        ALTER TABLE public.product_variants DROP CONSTRAINT IF EXISTS product_variants_sku_key;
    EXCEPTION WHEN OTHERS THEN NULL; END;
    
    DROP INDEX IF EXISTS public.product_variants_sku_key;
END $$;

CREATE UNIQUE INDEX IF NOT EXISTS product_variants_sku_active_idx 
    ON public.product_variants (sku) 
    WHERE deleted_at IS NULL;


-- 4. Update RLS Policies to hide deleted items by default?
-- Actually, it's better to filter in the query (Repository) rather than complex RLS if Admin needs to see trash.
-- But standard "Select" policy usually allows viewing everything for Admin.
-- So we will handle filtering in the application layer (ProductRepository).
