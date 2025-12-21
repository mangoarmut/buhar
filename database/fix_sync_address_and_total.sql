-- 1. Update Sync Trigger to include Address (Future Orders)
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
      -- Attempt to sync Billing Address
      billing_address = COALESCE(billing_address, NEW.shipping_address)
    WHERE id = NEW.customer_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Backfill Addresses for Existing Customers (Past Orders)
-- This takes the address from the customer's LATEST order and saves it to their profile if they have none.
UPDATE public.customers c
SET
  shipping_address = COALESCE(c.shipping_address, o.shipping_address),
  billing_address = COALESCE(c.billing_address, o.shipping_address)
FROM (
  SELECT DISTINCT ON (customer_id) customer_id, shipping_address
  FROM public.orders
  WHERE customer_id IS NOT NULL 
    AND shipping_address IS NOT NULL
  ORDER BY customer_id, created_at DESC
) o
WHERE c.id = o.customer_id
  AND (c.shipping_address IS NULL OR c.billing_address IS NULL);

-- 3. Trigger Refresh
DROP TRIGGER IF EXISTS trigger_sync_order_to_customer ON public.orders;
CREATE TRIGGER trigger_sync_order_to_customer
  AFTER INSERT ON public.orders
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_order_to_customer();
