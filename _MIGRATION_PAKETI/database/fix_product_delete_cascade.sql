-- Add CASCADE DELETE to product_variants
ALTER TABLE product_variants
DROP CONSTRAINT IF EXISTS product_variants_product_id_fkey,
ADD CONSTRAINT product_variants_product_id_fkey
FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;

-- Add CASCADE DELETE to product_categories
ALTER TABLE product_categories
DROP CONSTRAINT IF EXISTS product_categories_product_id_fkey,
ADD CONSTRAINT product_categories_product_id_fkey
FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;

-- Add CASCADE DELETE to product_images (if exists as separate table, likely generic logic handled by array in products, but checking just in case)
-- If product_images table exists:
DO $$
BEGIN
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'product_images') THEN
        ALTER TABLE product_images
        DROP CONSTRAINT IF EXISTS product_images_product_id_fkey,
        ADD CONSTRAINT product_images_product_id_fkey
        FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;
    END IF;
END $$;

-- Handle Order Items: We generally DO NOT want to cascade delete orders, but we might want to set product_id to NULL to preserve history.
-- Or, if the user really wants to force delete, we can check constraints.
-- For now, let's assume if an order exists, we blocked it. But checking if the FOREIGN KEY is the issue.
-- If the error persists, it means an Order Item exists.
-- Changing Order Items to ON DELETE SET NULL
ALTER TABLE order_items
DROP CONSTRAINT IF EXISTS order_items_product_id_fkey,
ADD CONSTRAINT order_items_product_id_fkey
FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL;
