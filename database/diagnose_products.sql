-- Check existing products
SELECT id, name, store_id, is_active, stock_quantity 
FROM products 
WHERE store_id = '65f6415b-d952-4a54-9141-382197739038'
LIMIT 20;

-- Check store domain
SELECT id, name, domain FROM stores;

-- Check if RLS is enabled on products
SELECT relname, relrowsecurity
FROM pg_class
WHERE relname = 'products';

-- Check RLS policies for products table
SELECT policyname, cmd, qual, with_check
FROM pg_policies
WHERE tablename = 'products';
