-- 1. Add Hierarchical Support to Categories
ALTER TABLE public.categories 
ADD COLUMN IF NOT EXISTS parent_id UUID REFERENCES public.categories(id) ON DELETE SET NULL;

-- 2. Create Pivot Table for Multi-Category Support
CREATE TABLE IF NOT EXISTS public.product_categories (
    product_id UUID REFERENCES public.products(id) ON DELETE CASCADE,
    category_id UUID REFERENCES public.categories(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (product_id, category_id)
);

-- 3. Enable RLS
ALTER TABLE public.product_categories ENABLE ROW LEVEL SECURITY;

-- 4. Policies for Pivot Table (Public Read, Admin Write)
CREATE POLICY "Public read access" ON public.product_categories
    FOR SELECT USING (true);

-- Drop existing if conflict or error from previous partial run
DROP POLICY IF EXISTS "Admin write access" ON public.product_categories;

CREATE POLICY "Admin write access" ON public.product_categories
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE profiles.id = auth.uid() 
            AND (profiles.role = 'super_admin'::user_role OR profiles.role = 'store_admin'::user_role)
        )
    );

-- 5. Data Migration: Copy existing Single Category (category_id) to new Pivot Table
-- This ensures no data loss. 
INSERT INTO public.product_categories (product_id, category_id)
SELECT id, category_id 
FROM public.products 
WHERE category_id IS NOT NULL
ON CONFLICT DO NOTHING;

-- 6. Add Indexes for Performance
CREATE INDEX IF NOT EXISTS idx_product_categories_product_id ON public.product_categories(product_id);
CREATE INDEX IF NOT EXISTS idx_product_categories_category_id ON public.product_categories(category_id);
