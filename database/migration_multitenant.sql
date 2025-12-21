-- Enable UUID extension if not exists
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Stores Table
CREATE TABLE IF NOT EXISTS stores (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    domain TEXT UNIQUE, -- Main domain e.g. hlwlikit.com
    slug TEXT UNIQUE NOT NULL, -- e.g. hlw
    theme_code TEXT DEFAULT 'hlw',
    settings JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Warehouses Table
CREATE TABLE IF NOT EXISTS warehouses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    address TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Store <> Warehouse Link (Many-to-Many)
CREATE TABLE IF NOT EXISTS store_warehouses (
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    warehouse_id UUID REFERENCES warehouses(id) ON DELETE CASCADE,
    is_primary BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (store_id, warehouse_id)
);

-- 4. Inventory Table (Replaces product.stock_quantity)
CREATE TABLE IF NOT EXISTS inventory (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    warehouse_id UUID REFERENCES warehouses(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    quantity INTEGER DEFAULT 0 CHECK (quantity >= 0),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(warehouse_id, product_id)
);

-- 5. Store <> Product Link (For price overrides, visibility)
CREATE TABLE IF NOT EXISTS store_products (
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    price DECIMAL(10,2), -- Override price
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (store_id, product_id)
);

-- INITIAL SEED & MIGRATION

-- A. Create Default Store (HLW Likit)
INSERT INTO stores (name, domain, slug, theme_code)
VALUES ('HLW Likit', 'localhost', 'hlw', 'hlw')
ON CONFLICT (slug) DO NOTHING;

-- B. Create Default Warehouse (Merkez Depo)
INSERT INTO warehouses (name)
VALUES ('Merkez Depo')
ON CONFLICT DO NOTHING;

-- C. Link Store to Warehouse
INSERT INTO store_warehouses (store_id, warehouse_id, is_primary)
SELECT s.id, w.id, true
FROM stores s, warehouses w
WHERE s.slug = 'hlw' AND w.name = 'Merkez Depo'
ON CONFLICT DO NOTHING;

-- D. Migrate Stock from Products to Inventory (Default Warehouse)
INSERT INTO inventory (warehouse_id, product_id, quantity)
SELECT 
    (SELECT id FROM warehouses WHERE name = 'Merkez Depo' LIMIT 1),
    p.id,
    COALESCE(p.stock_quantity, 0)
FROM products p
ON CONFLICT (warehouse_id, product_id) DO UPDATE
SET quantity = EXCLUDED.quantity; -- Update if exists

-- E. Link All Existing Products to Default Store
INSERT INTO store_products (store_id, product_id, is_active)
SELECT 
    (SELECT id FROM stores WHERE slug = 'hlw' LIMIT 1),
    p.id,
    p.is_active
FROM products p
ON CONFLICT DO NOTHING;
