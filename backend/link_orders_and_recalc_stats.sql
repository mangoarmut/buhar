-- 1. Link Orders to Customers (History)
-- First, link by User ID (Strongest link)
UPDATE public.orders o
SET customer_id = c.id
FROM public.customers c
WHERE o.user_id = c.id
  AND o.customer_id IS NULL;

-- Second, link by Email (Fallback for guest checkouts that match a registered email)
UPDATE public.orders o
SET customer_id = c.id
FROM public.customers c
WHERE o.customer_email = c.email
  AND o.customer_id IS NULL;

-- 2. Recalculate Statistics
-- Update total_orders and total_spent for all customers based on the orders table
WITH customer_stats AS (
  SELECT
    customer_id,
    COUNT(*) as order_count,
    SUM(total) as spent_sum
  FROM public.orders
  WHERE customer_id IS NOT NULL
  GROUP BY customer_id
)
UPDATE public.customers c
SET
  total_orders = COALESCE(s.order_count, 0),
  total_spent = COALESCE(s.spent_sum, 0)
FROM customer_stats s
WHERE c.id = s.customer_id;
