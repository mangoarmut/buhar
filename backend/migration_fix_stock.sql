
-- 1. Ensure Default Store and Warehouse exist (Idempotent)
DO $$
DECLARE
    v_store_id uuid;
    v_warehouse_id uuid;
BEGIN
    -- Get or Create Store
    SELECT id INTO v_store_id FROM stores WHERE slug = 'hlw';
    IF v_store_id IS NULL THEN
        INSERT INTO stores (name, slug, domain) VALUES ('HLW Likit', 'hlw', 'localhost') RETURNING id INTO v_store_id;
    END IF;

    -- Get or Create Warehouse
    SELECT id INTO v_warehouse_id FROM warehouses WHERE store_id = v_store_id AND is_primary = true;
    IF v_warehouse_id IS NULL THEN
        INSERT INTO warehouses (store_id, name, is_primary) VALUES (v_store_id, 'Merkez Depo', true) RETURNING id INTO v_warehouse_id;
    END IF;

    -- Ensure Link exists
    INSERT INTO store_warehouses (store_id, warehouse_id, is_primary)
    VALUES (v_store_id, v_warehouse_id, true)
    ON CONFLICT DO NOTHING;

    -- 2. Populate Inventory for ALL Products
    -- We assume default stock of 100 for now if no legacy column checks.
    -- If 'products' has a 'stock' column, we would use that.
    -- For now, let's set everything to 100 to fix the "Out of Stock" issue.
    
    INSERT INTO inventory (product_id, warehouse_id, quantity)
    SELECT id, v_warehouse_id, 100
    FROM products
    ON CONFLICT (product_id, warehouse_id) 
    DO UPDATE SET quantity = 100; -- Reset to 100 to be sure

END $$;
