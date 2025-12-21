-- 1. Schema Repair: Ensure columns exist
-- It seems customer_id might be missing in your orders table. This adds it safely.

ALTER TABLE public.orders 
ADD COLUMN IF NOT EXISTS customer_id UUID REFERENCES public.customers(id) ON DELETE SET NULL;

ALTER TABLE public.customers 
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- 2. Link Orders to Customers (History)
-- Linking by User ID
UPDATE public.orders
SET customer_id = c.id
FROM public.customers c
WHERE public.orders.user_id = c.id
  AND public.orders.customer_id IS NULL;

-- Linking by Email
UPDATE public.orders
SET customer_id = c.id
FROM public.customers c
WHERE public.orders.customer_email = c.email
  AND public.orders.customer_id IS NULL;

-- 3. Recalculate Statistics
WITH customer_stats AS (
  SELECT
    customer_id,
    COUNT(*) as order_count,
    SUM(total) as spent_sum
  FROM public.orders
  WHERE customer_id IS NOT NULL
  GROUP BY customer_id
)
UPDATE public.customers
SET
  total_orders = COALESCE(s.order_count, 0),
  total_spent = COALESCE(s.spent_sum, 0)
FROM customer_stats s
WHERE public.customers.id = s.customer_id;
