-- Phase 7: Fix Stock Trigger to update stock_status
-- Previous trigger only updated quantity, leading to stale status used by filters.

CREATE OR REPLACE FUNCTION public.decrement_stock_on_order()
RETURNS TRIGGER AS $$
BEGIN
  -- Case 1: Client provided a Variant ID
  IF NEW.variant_id IS NOT NULL THEN
    UPDATE public.product_variants
    SET 
        stock_quantity = stock_quantity - NEW.quantity,
        stock_status = CASE 
            WHEN (stock_quantity - NEW.quantity) <= 0 THEN 'out_of_stock'
            WHEN (stock_quantity - NEW.quantity) <= 10 THEN 'low_stock'
            ELSE 'in_stock'
        END,
        updated_at = NOW()
    WHERE id = NEW.variant_id;
  
  -- Case 2: No Variant ID, Main Product
  ELSE
    UPDATE public.products
    SET 
        stock_quantity = stock_quantity - NEW.quantity,
        stock_status = CASE 
            WHEN (stock_quantity - NEW.quantity) <= 0 THEN 'out_of_stock'
            WHEN (stock_quantity - NEW.quantity) <= 10 THEN 'low_stock'
            ELSE 'in_stock'
        END,
        updated_at = NOW()
    WHERE id = NEW.product_id;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Optional: Run a one-time update to sync existing data
-- This is heavy for large tables but necessary to fix current state
DO $$
BEGIN
    -- Fix Products
    UPDATE public.products
    SET stock_status = CASE 
        WHEN stock_quantity <= 0 THEN 'out_of_stock'
        WHEN stock_quantity <= 10 THEN 'low_stock'
        ELSE 'in_stock'
    END;

    -- Fix Variants
    UPDATE public.product_variants
    SET stock_status = CASE 
        WHEN stock_quantity <= 0 THEN 'out_of_stock'
        WHEN stock_quantity <= 10 THEN 'low_stock'
        ELSE 'in_stock'
    END;
END $$;
