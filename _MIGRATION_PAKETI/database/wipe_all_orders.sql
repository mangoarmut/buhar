-- WIPE ALL ORDER DATA (NUCLEAR OPTION)
-- Use this to clean up all test data.

-- 1. Delete dependents first to avoid FK constraints
DELETE FROM order_items;
DELETE FROM shipments;

-- If payments/invoices exist, delete them too (checking existence to avoid error)
DO $$
BEGIN
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'invoices') THEN
        EXECUTE 'DELETE FROM invoices';
    END IF;
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'payments') THEN
        EXECUTE 'DELETE FROM payments';
    END IF;
END $$;

-- 2. Finally delete all orders
DELETE FROM orders;

-- 3. Reset Badge Counts (Optional but recommended)
-- (No table to truncate, badges are calculated live)
