-- FIX RLS FOR LEGACY SINGLE TENANT (Robust Version)

-- 1. Enable RLS and Fix Products (Core)
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read products" ON products;
DROP POLICY IF EXISTS "Enable read access for all users" ON products;
CREATE POLICY "Public read products" ON products FOR SELECT USING (true);

-- 2. Enable RLS and Fix Categories (Core)
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public read categories" ON categories;
DROP POLICY IF EXISTS "Enable read access for all users" ON categories;
CREATE POLICY "Public read categories" ON categories FOR SELECT USING (true);

-- 3. Conditional Fix for Reviews (Optional)
DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'reviews') THEN
        ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
        DROP POLICY IF EXISTS "Public read reviews" ON reviews;
        CREATE POLICY "Public read reviews" ON reviews FOR SELECT USING (true);
    END IF;
END
$$;

-- 4. Conditional Fix for Brands (Optional)
DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'brands') THEN
        ALTER TABLE brands ENABLE ROW LEVEL SECURITY;
        DROP POLICY IF EXISTS "Public read brands" ON brands;
        CREATE POLICY "Public read brands" ON brands FOR SELECT USING (true);
    END IF;
END
$$;
