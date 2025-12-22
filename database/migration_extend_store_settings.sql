-- Add specialized settings columns to the stores table
ALTER TABLE public.stores
ADD COLUMN IF NOT EXISTS social_media JSONB DEFAULT '{}',
ADD COLUMN IF NOT EXISTS contact_info JSONB DEFAULT '{}',
ADD COLUMN IF NOT EXISTS seo_settings JSONB DEFAULT '{}',
ADD COLUMN IF NOT EXISTS working_hours JSONB DEFAULT '{}',
ADD COLUMN IF NOT EXISTS logo_url TEXT,
ADD COLUMN IF NOT EXISTS maintenance_mode BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS min_order_amount NUMERIC DEFAULT 0.0,
ADD COLUMN IF NOT EXISTS max_items_per_order INTEGER DEFAULT 100,
ADD COLUMN IF NOT EXISTS integrations jsonb DEFAULT '{}'::jsonb;

-- Optional: Copy legacy settings to 'hlw' store if needed
-- UPDATE public.stores SET 
--     maintenance_mode = (SELECT maintenance_mode FROM public.store_settings WHERE id = 1),
--     min_order_amount = (SELECT min_order_amount FROM public.store_settings WHERE id = 1),
--     max_items_per_order = (SELECT max_items_per_order FROM public.store_settings WHERE id = 1)
-- WHERE slug = 'hlw';

-- Note: We are effectively deprecating 'store_settings' table in favor of 'stores' table columns.
