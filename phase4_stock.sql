-- Phase 4: Stock Management & Optimization
-- Description: Adds automatic stock decrement logic via Database Triggers.

-- 1. Add `variant_id` column to `order_items` table if it doesn't exist.
-- This allows us to track WHICH exact variant (e.g., Red/L) was sold.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'order_items' AND column_name = 'variant_id') THEN
        ALTER TABLE public.order_items ADD COLUMN variant_id uuid REFERENCES public.product_variants(id);
    END IF;
END $$;

-- 2. Create the Trigger Function
-- This function runs automatically whenever a new row is inserted into `order_items`.
-- It decreases the stock count from the appropriate table.
CREATE OR REPLACE FUNCTION public.decrement_stock_on_order()
RETURNS TRIGGER AS $$
BEGIN
  -- Case 1: Client provided a Variant ID (e.g. T-Shirt Size L)
  IF NEW.variant_id IS NOT NULL THEN
    UPDATE public.product_variants
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE id = NEW.variant_id;
  
  -- Case 2: No Variant ID, fallback to Main Product (e.g. Simple Product)
  -- Or if the client logic only provided product_id
  ELSE
    UPDATE public.products
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE id = NEW.product_id;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 3. Attach the Trigger to the Table
DROP TRIGGER IF EXISTS tr_decrement_stock ON public.order_items;

CREATE TRIGGER tr_decrement_stock
AFTER INSERT ON public.order_items
FOR EACH ROW
EXECUTE FUNCTION public.decrement_stock_on_order();

-- 4. Clean up (Optional)
-- Drop the old RPC function if it was created manually (to avoid confusion)
DROP FUNCTION IF EXISTS public.decrement_stock;
