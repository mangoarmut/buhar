-- 1. Create Enum only if it doesn't exist (Safe Wrap)
DO $$ BEGIN
    CREATE TYPE product_type_enum AS ENUM ('standard', 'salt', 'disposable');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. Add Column to Products (Safe Wrap)
DO $$ BEGIN
    ALTER TABLE products 
    ADD COLUMN product_type product_type_enum DEFAULT 'standard';
EXCEPTION
    WHEN duplicate_column THEN null;
END $$;

-- 3. Update existing products based on Category Name (Heuristic Migration)
UPDATE products 
SET product_type = 'salt'
WHERE category_id IN (SELECT id FROM categories WHERE slug LIKE '%salt%' OR name ILIKE '%salt%');

-- 4. Index (Safe creation is tricky in raw SQL, but usually IF NOT EXISTS works or we ignore error)
CREATE INDEX IF NOT EXISTS idx_products_type ON products(product_type);
