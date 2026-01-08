-- ==========================================
-- MASTER REPAIR SCRIPT: STRICT MULTI-TENANCY
-- ==========================================
-- Goal: Fix data leakage, RLS recursion, and auto-assign store_id.

BEGIN;

-- 1. CLEANUP: Drop existing triggers if they exist
DO $$ 
BEGIN
    DROP TRIGGER IF EXISTS on_product_insert ON public.products;
    DROP TRIGGER IF EXISTS on_order_insert ON public.orders;
    DROP TRIGGER IF EXISTS on_variant_insert ON public.product_variants;
    DROP TRIGGER IF EXISTS on_category_insert ON public.categories;
    DROP TRIGGER IF EXISTS on_brand_insert ON public.brands;
EXCEPTION WHEN OTHERS THEN NULL;
END $$;

-- 2. HELPER FUNCTION: get_my_store_id
-- Uses auth.uid() to find the store_id from public.profiles
CREATE OR REPLACE FUNCTION public.get_my_store_id()
RETURNS uuid 
LANGUAGE plpgsql
SECURITY DEFINER -- Runs with elevated privileges to bypass RLS on profiles
SET search_path = public
AS $$
BEGIN
  RETURN (
    SELECT assigned_store_id 
    FROM public.profiles 
    WHERE id = auth.uid()
  );
END;
$$;

-- 3. TRIGGER FUNCTION: auto_set_store_id
-- Automatically sets the store_id column on insert based on the requester's profile.
CREATE OR REPLACE FUNCTION public.set_store_id_from_profile()
RETURNS TRIGGER 
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_store_id uuid;
BEGIN
    v_store_id := get_my_store_id();
    
    -- If store_id is missing in payload, inject it
    IF NEW.store_id IS NULL THEN
        NEW.store_id := v_store_id;
    END IF;

    -- Security bypass check: Prevent one store admin from inserting into another store
    -- Even if they try to send an explicit store_id in the payload
    IF NEW.store_id IS NOT NULL AND NEW.store_id != v_store_id THEN
        RAISE EXCEPTION 'Unauthorized: Cannot create data for another tenant.';
    END IF;

    RETURN NEW;
END;
$$;

-- 4. APPLY RLS & TRIGGERS TO TABLES
DO $$ 
DECLARE
    t text;
    tables_to_fix text[] := ARRAY[
        'products', 'orders', 'categories', 'brands', 'coupons', 
        'customers', 'contact_messages', 'reviews', 'promotions', 
        'stock_change_requests', 'attributes', 'store_blog_posts',
        'store_faqs', 'store_pages'
    ];
BEGIN
    -- For each table in the list:
    FOREACH t IN ARRAY tables_to_fix
    LOOP
        -- Enable RLS
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
        
        -- Drop all existing policies
        EXECUTE format('DROP POLICY IF EXISTS "Tenant Isolation" ON public.%I', t);
        EXECUTE format('DROP POLICY IF EXISTS "Store specific access" ON public.%I', t);
        EXECUTE format('DROP POLICY IF EXISTS "Strict Tenant Isolation" ON public.%I', t);
        
        -- Create Single Robust Policy (CRUD)
        EXECUTE format('
            CREATE POLICY "Strict Tenant Isolation" ON public.%I
            FOR ALL
            TO authenticated
            USING (store_id = get_my_store_id())
            WITH CHECK (store_id = get_my_store_id())', t);

        -- Apply the auto-assign trigger
        EXECUTE format('DROP TRIGGER IF EXISTS tr_auto_set_store_id_%I ON public.%I', t, t);
        EXECUTE format('
            CREATE TRIGGER tr_auto_set_store_id_%I
            BEFORE INSERT ON public.%I
            FOR EACH ROW
            EXECUTE FUNCTION public.set_store_id_from_profile()', t, t);
    END LOOP;
END $$;

-- 5. SPECIAL CASE: user_invites (Uses assigned_store_id)
ALTER TABLE public.user_invites ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Strict Tenant Isolation" ON public.user_invites;

CREATE POLICY "Strict Tenant Isolation" ON public.user_invites
FOR ALL TO authenticated
USING (assigned_store_id = get_my_store_id())
WITH CHECK (assigned_store_id = get_my_store_id());

CREATE OR REPLACE FUNCTION public.set_assigned_store_id_from_profile()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
    IF NEW.assigned_store_id IS NULL THEN
        NEW.assigned_store_id := get_my_store_id();
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tr_auto_set_store_id_user_invites ON public.user_invites;
CREATE TRIGGER tr_auto_set_store_id_user_invites
BEFORE INSERT ON public.user_invites
FOR EACH ROW EXECUTE FUNCTION public.set_assigned_store_id_from_profile();

-- 6. LINKED TABLES (Inherit isolation from parent)
-- These tables don't have store_id but are linked to something that does.

-- Product Variants
ALTER TABLE public.product_variants ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Variant Isolation" ON public.product_variants;
CREATE POLICY "Variant Isolation" ON public.product_variants FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.products p WHERE p.id = product_variants.product_id AND p.store_id = get_my_store_id()))
WITH CHECK (EXISTS (SELECT 1 FROM public.products p WHERE p.id = product_variants.product_id AND p.store_id = get_my_store_id()));

-- Order Items
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Order Items Isolation" ON public.order_items;
CREATE POLICY "Order Items Isolation" ON public.order_items FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_items.order_id AND o.store_id = get_my_store_id()))
WITH CHECK (EXISTS (SELECT 1 FROM public.orders o WHERE o.id = order_items.order_id AND o.store_id = get_my_store_id()));

-- Inventory
ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Inventory Isolation" ON public.inventory;
CREATE POLICY "Inventory Isolation" ON public.inventory FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.products p WHERE p.id = inventory.product_id AND p.store_id = get_my_store_id()))
WITH CHECK (EXISTS (SELECT 1 FROM public.products p WHERE p.id = inventory.product_id AND p.store_id = get_my_store_id()));

-- Product Categories Pivot
ALTER TABLE public.product_categories ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Pivot Isolation" ON public.product_categories;
CREATE POLICY "Pivot Isolation" ON public.product_categories FOR ALL TO authenticated
USING (EXISTS (SELECT 1 FROM public.products p WHERE p.id = product_categories.product_id AND p.store_id = get_my_store_id()))
WITH CHECK (EXISTS (SELECT 1 FROM public.products p WHERE p.id = product_categories.product_id AND p.store_id = get_my_store_id()));

-- 6. SPECIAL CASE: profiles
-- Prevent infinite recursion by allowing users to read their own data regardless of store_id
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Profiles Isolation" ON public.profiles;

CREATE POLICY "Profiles Isolation" ON public.profiles
FOR ALL
TO authenticated
USING (
    id = auth.uid() OR -- Read/Write own profile
    assigned_store_id = get_my_store_id() -- Read other profiles in the same store (Editors/Admins context)
)
WITH CHECK (
    id = auth.uid() -- only allow writing own profile here, or admin logic if needed
);

-- 7. DEFAULT STORE SANITIZATION (Optional)
-- WARNING: Replace 'your-default-store-id' if you want to run this manually.
-- UPDATE public.products SET store_id = 'your-uuid-here' WHERE store_id IS NULL;

COMMIT;

-- 8. VERIFICATION NOTES
-- SELECT get_my_store_id(); -- Test it returns your store_id
-- INSERT INTO products (name, slug, sku, price) VALUES ('Test Isolation', 'test-iso', 'ISO-1', 10);
-- SELECT * FROM products WHERE name = 'Test Isolation'; -- Check if store_id was auto-set
