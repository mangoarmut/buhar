-- Add store_id to orders table
ALTER TABLE public.orders 
ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);

-- Backfill existing orders
-- Strategy: Assign to "Buhar" store by default, or "HLW" if Buhar not found, or any store.
-- This assumes legacy orders belong to the main legacy store.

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

  -- Update orders without store_id
  IF target_store_id IS NOT NULL THEN
    UPDATE public.orders 
    SET store_id = target_store_id 
    WHERE store_id IS NULL;
  END IF;
END $$;

-- Verify
SELECT count(*) as orders_count, store_id FROM public.orders GROUP BY store_id;
