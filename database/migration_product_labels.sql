-- Add label columns to products table
ALTER TABLE products 
ADD COLUMN IF NOT EXISTS is_new BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS is_bestseller BOOLEAN DEFAULT false;

-- Add indexes for performance filtering
CREATE INDEX IF NOT EXISTS idx_products_is_new ON products(is_new);
CREATE INDEX IF NOT EXISTS idx_products_is_bestseller ON products(is_bestseller);

-- Update RLS to allow reading these columns (already covered by select *, but good to be safe if specific policies exist)
-- Existing policies usually cover 'select' on public/authenticated rows.
