-- Optimizing Database Performance with Indexes

-- 1. Inventory Table
-- Used heavily for stock lookups and filtering by warehouse
CREATE INDEX IF NOT EXISTS idx_inventory_warehouse_product 
ON inventory (warehouse_id, product_id);

CREATE INDEX IF NOT EXISTS idx_inventory_variant 
ON inventory (product_variant_id);

-- 2. Products Table
-- Used for catalog browsing and filtering
CREATE INDEX IF NOT EXISTS idx_products_category 
ON products (category_id);

CREATE INDEX IF NOT EXISTS idx_products_brand 
ON products (brand_id);

CREATE INDEX IF NOT EXISTS idx_products_usage 
ON products (is_active) 
WHERE is_active = true; -- Partial index for active products

-- 3. Orders Table
-- Used for "My Orders" and Admin Dashboard filtering
CREATE INDEX IF NOT EXISTS idx_orders_user 
ON orders (user_id);

CREATE INDEX IF NOT EXISTS idx_orders_status 
ON orders (status);

CREATE INDEX IF NOT EXISTS idx_orders_created_at 
ON orders (created_at DESC); -- Sorted for latest orders

-- 4. Order Items Table
-- Used for joining order details
CREATE INDEX IF NOT EXISTS idx_order_items_order 
ON order_items (order_id);

-- 5. Product Variants
-- Used for finding variants of a product
CREATE INDEX IF NOT EXISTS idx_product_variants_product 
ON product_variants (product_id);

-- Notify schema cache reload
NOTIFY pgrst, 'reload schema';
