-- Add product_variant_id to inventory table
ALTER TABLE inventory 
ADD COLUMN IF NOT EXISTS product_variant_id UUID REFERENCES product_variants(id) ON DELETE CASCADE;

-- Drop old unique constraint if it exists (it was strictly product+warehouse)
ALTER TABLE inventory DROP CONSTRAINT IF EXISTS inventory_warehouse_id_product_id_key;

-- Create new unique constraint handling both simple products (variant_id IS NULL) and variants
CREATE UNIQUE INDEX IF NOT EXISTS inventory_unique_idx 
ON inventory (warehouse_id, product_id, COALESCE(product_variant_id, '00000000-0000-0000-0000-000000000000'));

-- Function to sync inventory changes back to product_variants and products tables
CREATE OR REPLACE FUNCTION sync_inventory_to_stock()
RETURNS TRIGGER AS $$
DECLARE
    total_qty INTEGER;
BEGIN
    -- 1. If this is a variant inventory item, sync to product_variants
    IF NEW.product_variant_id IS NOT NULL THEN
        SELECT COALESCE(SUM(quantity), 0)
        INTO total_qty
        FROM inventory
        WHERE product_variant_id = NEW.product_variant_id;

        UPDATE product_variants
        SET stock_quantity = total_qty,
            updated_at = NOW(),
            stock_status = CASE 
                WHEN total_qty <= 0 THEN 'out_of_stock'
                WHEN total_qty <= 10 THEN 'low_stock'
                ELSE 'in_stock'
            END
        WHERE id = NEW.product_variant_id;
    END IF;

    -- 2. Always sync to parent products table (Sum of ALL inventory for this product, regardless of variant)
    -- We sum all inventory records for this product_id
    SELECT COALESCE(SUM(quantity), 0)
    INTO total_qty
    FROM inventory
    WHERE product_id = NEW.product_id;

    UPDATE products
    SET stock_quantity = total_qty,
        updated_at = NOW(),
        stock_status = CASE 
            WHEN total_qty <= 0 THEN 'out_of_stock'
            WHEN total_qty <= 10 THEN 'low_stock'
            ELSE 'in_stock'
        END
    WHERE id = NEW.product_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create Trigger
DROP TRIGGER IF EXISTS trigger_sync_inventory ON inventory;
CREATE TRIGGER trigger_sync_inventory
AFTER INSERT OR UPDATE OR DELETE ON inventory
FOR EACH ROW
EXECUTE FUNCTION sync_inventory_to_stock();

-- RLS Policies for Inventory
ALTER TABLE inventory ENABLE ROW LEVEL SECURITY;

-- Super Admin: Full Access
CREATE POLICY "Super Admin full access inventory" ON inventory
    FOR ALL
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid() 
            AND profiles.role = 'super_admin'
        )
    );

-- Store Admin/Editor: Read Only (or limit to their assigned store's warehouse?)
-- For now, let's allow them to see inventory to create orders.
-- Assuming 'stores' are linked to 'warehouses' -> need that link too?
-- Currently 'warehouses' table doesn't link to 'stores'. Let's assume warehouses are global or we add store_id to warehouses.
-- Checking migration_multitenant.sql -> warehouses table definition?

-- Let's just give read access to staff for now.
CREATE POLICY "Staff read access inventory" ON inventory
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid() 
            AND profiles.role IN ('store_admin', 'editor', 'support')
        )
    );

-- Notify Postgrest to reload schema
NOTIFY pgrst, 'reload schema';
