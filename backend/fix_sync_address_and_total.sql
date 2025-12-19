-- 1. Update Sync Trigger to include Address
CREATE OR REPLACE FUNCTION public.sync_order_to_customer()
RETURNS TRIGGER AS $$
BEGIN
  -- Only update if the order is linked to a user (customer_id or user_id)
  IF NEW.customer_id IS NOT NULL THEN
    UPDATE public.customers
    SET
      phone = COALESCE(NULLIF(NEW.customer_phone, ''), phone),
      first_name = COALESCE(NULLIF(split_part(NEW.customer_name, ' ', 1), ''), first_name),
      last_name = COALESCE(NULLIF(
          CASE 
            WHEN position(' ' in NEW.customer_name) > 0 
            THEN substring(NEW.customer_name from position(' ' in NEW.customer_name) + 1)
            ELSE '' 
          END, ''), last_name),
      -- Sync Shipping Address
      shipping_address = COALESCE(NEW.shipping_address, shipping_address),
      -- Attempt to sync Billing Address (if it's same as shipping or just use shipping for now as fallback)
      billing_address = COALESCE(billing_address, NEW.shipping_address)
    WHERE id = NEW.customer_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Data Repair: Fix Total Amount (NaN issue source)
-- If total_amount is 0 or NULL, but 'total' (if exists in json or column) has value, try to fix it.
-- Since we are not sure if 'total' column exists, we can try to rely on 'subtotal' + 'shipping_cost' etc if needed.
-- But the simplest fix for display is in Frontend.
-- However, let's try to ensure total_amount is populated for consistency if 'total' exists.

DO $$
BEGIN
  -- Check if 'total' column exists (it seemed to be used in frontend inserts)
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='orders' AND column_name='total') THEN
    UPDATE public.orders
    SET total_amount = total
    WHERE (total_amount IS NULL OR total_amount = 0) AND total IS NOT NULL;
  END IF;
END $$;
