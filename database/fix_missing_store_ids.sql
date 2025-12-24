-- FIX MISSING STORE_ID COLUMNS (Orders, Products, Customers)
-- This script adds the missing 'store_id' column to all key tables and backfills data.

-- 1. ORDERS
ALTER TABLE public.orders 
ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);

-- 2. PRODUCTS
ALTER TABLE public.products 
ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);

-- 3. CUSTOMERS
ALTER TABLE public.customers 
ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);

-- 4. MESSAGES (Contact)
ALTER TABLE public.contact_messages 
ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);

-- 5. REVIEWS
ALTER TABLE public.reviews 
ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);


-- BACKFILL DATA
-- Assign everything to the 'Primary' store (Buhar or HLW) if null.
DO $$
DECLARE
  target_store_id UUID;
BEGIN
  -- Try to find Buhar store
  SELECT id INTO target_store_id FROM public.stores WHERE name ILIKE '%Buhar%' OR domain ILIKE '%buhar%' LIMIT 1;
  
  -- Fallback to HLW
  IF target_store_id IS NULL THEN
    SELECT id INTO target_store_id FROM public.stores WHERE name ILIKE '%HLW%' OR domain ILIKE '%hlw%' LIMIT 1;
  END IF;

  -- Fallback to ANY store
  IF target_store_id IS NULL THEN
    SELECT id INTO target_store_id FROM public.stores LIMIT 1;
  END IF;

  IF target_store_id IS NOT NULL THEN
    -- Update Orders
    UPDATE public.orders SET store_id = target_store_id WHERE store_id IS NULL;
    
    -- Update Products
    -- For products, we strictly imply they belong to this store for now.
    UPDATE public.products SET store_id = target_store_id WHERE store_id IS NULL;
    
    -- Update Customers
    UPDATE public.customers SET store_id = target_store_id WHERE store_id IS NULL;

    -- Update Messages
    UPDATE public.contact_messages SET store_id = target_store_id WHERE store_id IS NULL;

    -- Update Reviews
    UPDATE public.reviews SET store_id = target_store_id WHERE store_id IS NULL;
  END IF;
END $$;

-- Verify
SELECT 'orders' as table_name, count(*) as null_count FROM orders WHERE store_id IS NULL
UNION ALL
SELECT 'products', count(*) FROM products WHERE store_id IS NULL
UNION ALL
SELECT 'customers', count(*) FROM customers WHERE store_id IS NULL;
