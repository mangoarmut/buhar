-- Create Enum for Product Type
CREATE TYPE product_type_enum AS ENUM ('standard', 'salt', 'disposable');

-- Add Column to Products
ALTER TABLE products 
ADD COLUMN product_type product_type_enum DEFAULT 'standard';

-- Update existing products based on Category Name (Heuristic Migration)
UPDATE products 
SET product_type = 'salt'
WHERE category_id IN (SELECT id FROM categories WHERE slug LIKE '%salt%' OR name ILIKE '%salt%');

-- Index for faster filtering
CREATE INDEX idx_products_type ON products(product_type);
