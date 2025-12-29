-- ==============================================================================
-- HLW Likit Multi-Tenant Migration Script (v1 - Idempotent Fix)
-- Consolidates: Stores, Brands, Warehouses, Inventory, RLS, and Schema Fixes
-- ==============================================================================

-- 1. STORES TABLE
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.stores (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    domain TEXT UNIQUE, -- e.g., hlwlikit.com
    slug TEXT UNIQUE,
    logo_url TEXT,
    settings JSONB DEFAULT '{}'::jsonb,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.stores ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
    DROP POLICY IF EXISTS "Public read stores" ON public.stores;
    CREATE POLICY "Public read stores" ON public.stores FOR SELECT USING (true);
    
    DROP POLICY IF EXISTS "Admin full access stores" ON public.stores;
    CREATE POLICY "Admin full access stores" ON public.stores FOR ALL USING (
        EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role IN ('super_admin', 'store_admin'))
    );
END $$;

-- Insert Default Store if not exists
INSERT INTO public.stores (name, domain, slug)
VALUES ('HLW Likit', 'hlwlikit.com', 'hlw-likit')
ON CONFLICT DO NOTHING;


-- 2. BRANDS TABLE
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.brands (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    description TEXT,
    logo_url TEXT,
    website TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.brands ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
    DROP POLICY IF EXISTS "Public read brands" ON public.brands;
    CREATE POLICY "Public read brands" ON public.brands FOR SELECT USING (is_active = true);
    
    DROP POLICY IF EXISTS "Admin full access brands" ON public.brands;
    CREATE POLICY "Admin full access brands" ON public.brands FOR ALL USING (
        EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role IN ('super_admin', 'store_admin'))
    );
END $$;


-- 3. WAREHOUSES TABLE
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.warehouses (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    address TEXT,
    store_id UUID REFERENCES public.stores(id),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Fix: Ensure store_id exists if table already existed without it
DO $$ BEGIN
    ALTER TABLE public.warehouses ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);
EXCEPTION
    WHEN duplicate_column THEN null;
END $$;

ALTER TABLE public.warehouses ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
    DROP POLICY IF EXISTS "Admin full access warehouses" ON public.warehouses;
    CREATE POLICY "Admin full access warehouses" ON public.warehouses FOR ALL USING (
        EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role IN ('super_admin', 'store_admin'))
    );
END $$;

-- Insert Default Warehouse
DO $$
DECLARE
    v_store_id UUID;
BEGIN
    SELECT id INTO v_store_id FROM public.stores LIMIT 1;
    INSERT INTO public.warehouses (name, store_id) VALUES ('Merkez Depo', v_store_id)
    ON CONFLICT DO NOTHING;
END $$;


-- 4. MODIFY PRODUCTS TABLE
-- ==============================================================================
DO $$ BEGIN
    ALTER TABLE public.products ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);
    ALTER TABLE public.products ADD COLUMN IF NOT EXISTS brand_id UUID REFERENCES public.brands(id);
    ALTER TABLE public.products ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;
    ALTER TABLE public.products ADD COLUMN IF NOT EXISTS deleted_by UUID;
EXCEPTION
    WHEN duplicate_column THEN null;
END $$;


-- 5. MODIFY OTHER TABLES (Store ID)
-- ==============================================================================
DO $$ BEGIN
    ALTER TABLE public.orders ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);
    ALTER TABLE public.customers ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);
    ALTER TABLE public.contact_messages ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);
    ALTER TABLE public.product_reviews ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES public.stores(id);
EXCEPTION
    WHEN duplicate_column THEN null;
END $$;


-- 6. INVENTORY TABLE
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.inventory (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    product_id UUID REFERENCES public.products(id) ON DELETE CASCADE,
    product_variant_id UUID REFERENCES public.product_variants(id) ON DELETE CASCADE,
    warehouse_id UUID REFERENCES public.warehouses(id) ON DELETE CASCADE,
    quantity INTEGER DEFAULT 0,
    shelf_location TEXT,
    last_counted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(product_id, warehouse_id), -- Simple usage
    UNIQUE(product_variant_id, warehouse_id) -- Variant usage
);

ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
    DROP POLICY IF EXISTS "Admin full access inventory" ON public.inventory;
    CREATE POLICY "Admin full access inventory" ON public.inventory FOR ALL USING (
        EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role IN ('super_admin', 'store_admin'))
    );
END $$;


-- 7. STOCK CHANGE REQUESTS
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.stock_change_requests (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    product_id UUID REFERENCES public.products(id),
    variant_id UUID REFERENCES public.product_variants(id),
    warehouse_id UUID REFERENCES public.warehouses(id),
    requested_quantity INTEGER NOT NULL,
    current_quantity INTEGER,
    reason TEXT,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    requested_by UUID REFERENCES auth.users(id),
    approved_by UUID REFERENCES auth.users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.stock_change_requests ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
    DROP POLICY IF EXISTS "Admin full access stock requests" ON public.stock_change_requests;
    CREATE POLICY "Admin full access stock requests" ON public.stock_change_requests FOR ALL USING (
        EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role IN ('super_admin', 'store_admin'))
    );
END $$;


-- 8. STORE SETTINGS (Singleton)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.store_settings (
    id INT PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    min_order_amount DECIMAL(10, 2) DEFAULT 0.00,
    max_items_per_order INT DEFAULT 100,
    maintenance_mode BOOLEAN DEFAULT FALSE,
    reviews_require_purchase BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.store_settings ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
    DROP POLICY IF EXISTS "Public Read Settings" ON public.store_settings;
    CREATE POLICY "Public Read Settings" ON public.store_settings FOR SELECT USING (true);
    
    DROP POLICY IF EXISTS "Admins Update Settings" ON public.store_settings;
    CREATE POLICY "Admins Update Settings" ON public.store_settings FOR UPDATE USING (
        EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role IN ('super_admin', 'store_admin'))
    );
END $$;

INSERT INTO public.store_settings (id) VALUES (1) ON CONFLICT (id) DO NOTHING;


-- 9. PROMOTIONS TABLE
-- ==============================================================================
DO $$ BEGIN
    CREATE TYPE promotion_type AS ENUM ('buy_x_get_y', 'app_download_bonus', 'spending_goal', 'custom');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

CREATE TABLE IF NOT EXISTS public.promotions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    type promotion_type NOT NULL,
    config JSONB NOT NULL DEFAULT '{}'::jsonb,
    start_date TIMESTAMPTZ,
    end_date TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT true,
    store_id UUID REFERENCES public.stores(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.promotions ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
    DROP POLICY IF EXISTS "Public view active promotions" ON public.promotions;
    CREATE POLICY "Public view active promotions" ON public.promotions FOR SELECT USING (is_active = true);
    
    DROP POLICY IF EXISTS "Admins manage promotions" ON public.promotions;
    CREATE POLICY "Admins manage promotions" ON public.promotions FOR ALL USING (
        EXISTS (SELECT 1 FROM profiles WHERE profiles.id = auth.uid() AND profiles.role IN ('super_admin', 'store_admin'))
    );
END $$;


-- 10. BACKFILL DATA
-- ==============================================================================
DO $$
DECLARE
    v_store_id UUID;
BEGIN
    SELECT id INTO v_store_id FROM public.stores LIMIT 1;
    
    IF v_store_id IS NOT NULL THEN
        UPDATE public.products SET store_id = v_store_id WHERE store_id IS NULL;
        UPDATE public.orders SET store_id = v_store_id WHERE store_id IS NULL;
        UPDATE public.customers SET store_id = v_store_id WHERE store_id IS NULL;
        UPDATE public.contact_messages SET store_id = v_store_id WHERE store_id IS NULL;
        UPDATE public.product_reviews SET store_id = v_store_id WHERE store_id IS NULL;
    END IF;
END $$;


-- 11. FIX USER ROLE (Admin)
-- ==============================================================================
DO $$ BEGIN
    -- Add role column if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='profiles' AND column_name='role') THEN
        ALTER TABLE public.profiles ADD COLUMN role TEXT DEFAULT 'customer';
    END IF;

    -- Update admin user
    UPDATE public.profiles
    SET role = 'super_admin'
    FROM auth.users
    WHERE profiles.id = auth.users.id
    AND auth.users.email = 'admin@hlwlikit.com';
END $$;


-- 12. NOTIFY RELOAD
-- ==============================================================================
NOTIFY pgrst, 'reload config';
