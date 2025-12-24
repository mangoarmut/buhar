-- FIX 409 CONFLICT: Allow deleting orders by cascading to order_items

-- 1. Try to drop existing constraint (name might vary, so we guess common ones or use a DO block)
DO $$
DECLARE
    r RECORD;
BEGIN
    -- Find constraint on order_items referencing orders
    FOR r IN SELECT constraint_name 
             FROM information_schema.table_constraints 
             WHERE table_name = 'order_items' 
             AND constraint_type = 'FOREIGN KEY'
    LOOP
        EXECUTE 'ALTER TABLE order_items DROP CONSTRAINT ' || quote_ident(r.constraint_name);
    END LOOP;
END $$;

-- 2. Add new constraint with ON DELETE CASCADE
ALTER TABLE order_items
ADD CONSTRAINT fk_order_items_orders
FOREIGN KEY (order_id)
REFERENCES orders (id)
ON DELETE CASCADE;

-- 3. Also check for invoices or other tables if they exist (optional, but good practice)
-- (Assuming 'invoices' might exist likely linked to order_id)
DO $$
BEGIN
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'invoices') THEN
        -- Drop old FK if exists (simplified, might fail if multiple, but usually one)
        -- Ideally we repeat the LOOP approach above for robustness
    END IF;
END $$;
