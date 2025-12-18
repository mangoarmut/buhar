-- FIX STOCK SCRIPT FOR LEGACY MODE
-- Since we deleted the 'inventory' table, we must ensure the 'products' table 
-- has valid stock data for the frontend to show "In Stock".

BEGIN;

-- 1. Set a default stock for all products (e.g. 100 units)
UPDATE public.products 
SET stock_quantity = 100 
WHERE stock_quantity IS NULL OR stock_quantity = 0;

-- 2. Ensure stock_status is 'in_stock'
UPDATE public.products 
SET stock_status = 'in_stock' 
WHERE stock_quantity > 0;

-- 3. (Optional) Fix specific products if known
-- UPDATE public.products SET stock_quantity = 500 WHERE slug = 'lemon-tart';

COMMIT;
