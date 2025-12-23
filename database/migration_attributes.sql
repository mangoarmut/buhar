-- FIX: Drop tables if they exist to ensure clean creation
DROP TABLE IF EXISTS public.product_attributes CASCADE;
DROP TABLE IF EXISTS public.attribute_values CASCADE;
DROP TABLE IF EXISTS public.attributes CASCADE;

-- 1. Attributes Table (Definitions like "VG/PG", "Bottle Size")
CREATE TABLE public.attributes (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    code TEXT NOT NULL, -- Logical slug, e.g. "vg_pg"
    name TEXT NOT NULL, -- Display Name, e.g. "VG/PG Oranı"
    is_filterable BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(code)
);

-- 2. Attribute Values Table (Options like "70/30", "30ml")
CREATE TABLE public.attribute_values (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    attribute_id UUID REFERENCES public.attributes(id) ON DELETE CASCADE,
    value TEXT NOT NULL, -- Display Value, e.g. "70/30"
    color_hex TEXT, -- Optional color for visual chips
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(attribute_id, value)
);

-- 3. Product Attributes Pivot (Linking Product -> Value)
CREATE TABLE public.product_attributes (
    product_id UUID REFERENCES public.products(id) ON DELETE CASCADE,
    attribute_value_id UUID REFERENCES public.attribute_values(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (product_id, attribute_value_id)
);

-- 4. Enable RLS
ALTER TABLE public.attributes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attribute_values ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_attributes ENABLE ROW LEVEL SECURITY;

-- 5. Policies (Public Read, Admin Write)

-- Attributes
CREATE POLICY "Public read attributes" ON public.attributes FOR SELECT USING (true);
CREATE POLICY "Admin write attributes" ON public.attributes FOR ALL USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE profiles.id = auth.uid() AND (profiles.role = 'super_admin'::user_role OR profiles.role = 'store_admin'::user_role))
);

-- Attribute Values
CREATE POLICY "Public read attribute_values" ON public.attribute_values FOR SELECT USING (true);
CREATE POLICY "Admin write attribute_values" ON public.attribute_values FOR ALL USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE profiles.id = auth.uid() AND (profiles.role = 'super_admin'::user_role OR profiles.role = 'store_admin'::user_role))
);

-- Product Attributes
CREATE POLICY "Public read product_attributes" ON public.product_attributes FOR SELECT USING (true);
CREATE POLICY "Admin write product_attributes" ON public.product_attributes FOR ALL USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE profiles.id = auth.uid() AND (profiles.role = 'super_admin'::user_role OR profiles.role = 'store_admin'::user_role))
);

-- 6. Indexes
CREATE INDEX IF NOT EXISTS idx_attribute_values_attr_id ON public.attribute_values(attribute_id);
CREATE INDEX IF NOT EXISTS idx_prod_attr_prod_id ON public.product_attributes(product_id);
CREATE INDEX IF NOT EXISTS idx_prod_attr_val_id ON public.product_attributes(attribute_value_id);

-- Optional: Seed common attributes
INSERT INTO public.attributes (code, name) VALUES 
('vg_pg', 'VG/PG Oranı'),
('aroma_type', 'Aroma Tipi'),
('brand_origin', 'Menşei'),
('bottle_type', 'Şişe Tipi')
ON CONFLICT (code) DO NOTHING;
