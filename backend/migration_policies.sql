-- Enable RLS on all new tables to be safe
ALTER TABLE stores ENABLE ROW LEVEL SECURITY;
ALTER TABLE warehouses ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE store_warehouses ENABLE ROW LEVEL SECURITY;
ALTER TABLE store_products ENABLE ROW LEVEL SECURITY;

-- Generic Public Read Access (Needed for Storefront to function)
-- Without these, 'anon' user (the website visitor) cannot query these tables via the View.

DO $$ BEGIN
    CREATE POLICY "Public Read Stores" ON stores FOR SELECT USING (true);
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE POLICY "Public Read Warehouses" ON warehouses FOR SELECT USING (true);
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE POLICY "Public Read Inventory" ON inventory FOR SELECT USING (true);
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE POLICY "Public Read Store Warehouses" ON store_warehouses FOR SELECT USING (true);
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
    CREATE POLICY "Public Read Store Products" ON store_products FOR SELECT USING (true);
EXCEPTION WHEN duplicate_object THEN null; END $$;

-- Re-grant View permissions to be sure
GRANT SELECT ON v_store_products TO anon, authenticated, service_role;
