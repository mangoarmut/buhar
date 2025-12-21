-- View: v_store_products
-- Purpose: Flattens Product + Inventory + Store Price into a single queryable table for Frontend
-- Usage: supabase.from('v_store_products').select('*').eq('store_slug', 'hlw')

DROP VIEW IF EXISTS v_store_products;

CREATE OR REPLACE VIEW v_store_products AS
SELECT 
    -- Product Standard Fields
    p.id,
    p.name,
    p.slug,
    p.sku,
    p.description,
    p.short_description,
    p.image_url,
    p.category_id,
    p.brand_id,
    p.is_featured,
    p.created_at,
    
    -- Store Context
    s.slug as store_slug,
    s.id as store_id,
    
    -- Dynamic Fields ( Computed )
    COALESCE(i.quantity, 0) as stock_quantity,
    COALESCE(sp.price, p.price) as price,
    p.compare_price, -- We could also override this if needed
    
    -- Relations (Json for easy hydration)
    json_build_object('name', c.name, 'slug', c.slug) as category,
    json_build_object('name', b.name, 'slug', b.slug) as brand

FROM products p
CROSS JOIN stores s
-- Join Primary Warehouse for this Store
JOIN store_warehouses sw ON s.id = sw.store_id AND sw.is_primary = true
-- Join Inventory for that Warehouse
LEFT JOIN inventory i ON p.id = i.product_id AND i.warehouse_id = sw.warehouse_id
-- Join Store-Specific Overrides (Price, Visibility)
LEFT JOIN store_products sp ON p.id = sp.product_id AND s.id = sp.store_id
-- Join Category and Brand
LEFT JOIN categories c ON p.category_id = c.id
LEFT JOIN brands b ON p.brand_id = b.id

WHERE 
    p.is_active = true 
    AND (sp.is_active IS NULL OR sp.is_active = true);

-- Grant access to public/anon if using RLS, but Views inherit owner permissions usually.
-- Ideally we wrap this in a secure function or ensure RLS on underlying tables.
-- For standard Supabase usage, we might need to grant select:
GRANT SELECT ON v_store_products TO anon, authenticated, service_role;
