-- Add specifications column to products table
ALTER TABLE public.products 
ADD COLUMN IF NOT EXISTS specifications JSONB DEFAULT '{}'::jsonb;

-- Comment to document what this column is for
COMMENT ON COLUMN public.products.specifications IS 'Key-value pairs for technical specs (e.g. {"Nicotine": "3mg", "VG/PG": "70/30"})';

-- Verify the column was added
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'products' AND column_name = 'specifications';
