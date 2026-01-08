-- ============================================
-- Variant Stock Synchronization Trigger
-- ============================================
-- When variant stock changes, update parent product's stock_quantity
-- to be the SUM of all active variant stocks

-- 1. Function to sync product stock
CREATE OR REPLACE FUNCTION sync_product_stock_from_variants()
RETURNS TRIGGER AS $$
DECLARE
  variant_count INT;
  total_stock INT;
BEGIN
  -- Check if product has active variants
  SELECT COUNT(*), COALESCE(SUM(stock_quantity), 0)
  INTO variant_count, total_stock
  FROM product_variants
  WHERE product_id = COALESCE(NEW.product_id, OLD.product_id)
    AND is_active = true
    AND deleted_at IS NULL;
  
  -- Only sync if product has variants
  IF variant_count > 0 THEN
    UPDATE products 
    SET 
      stock_quantity = total_stock,
      stock_status = CASE
        WHEN total_stock = 0 THEN 'out_of_stock'
        WHEN total_stock <= low_stock_threshold THEN 'low_stock'
        ELSE 'in_stock'
      END,
      updated_at = NOW()
    WHERE id = COALESCE(NEW.product_id, OLD.product_id);
  END IF;
  
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- 2. Trigger on variant INSERT
DROP TRIGGER IF EXISTS trigger_sync_stock_on_variant_insert ON product_variants;
CREATE TRIGGER trigger_sync_stock_on_variant_insert
  AFTER INSERT ON product_variants
  FOR EACH ROW
  EXECUTE FUNCTION sync_product_stock_from_variants();

-- 3. Trigger on variant UPDATE
DROP TRIGGER IF EXISTS trigger_sync_stock_on_variant_update ON product_variants;
CREATE TRIGGER trigger_sync_stock_on_variant_update
  AFTER UPDATE OF stock_quantity, is_active ON product_variants
  FOR EACH ROW
  EXECUTE FUNCTION sync_product_stock_from_variants();

-- 4. Trigger on variant DELETE
DROP TRIGGER IF EXISTS trigger_sync_stock_on_variant_delete ON product_variants;
CREATE TRIGGER trigger_sync_stock_on_variant_delete
  AFTER DELETE ON product_variants
  FOR EACH ROW
  EXECUTE FUNCTION sync_product_stock_from_variants();

-- ============================================
-- Initial Sync: Update all existing products
-- ============================================
-- Run this once to fix current data
UPDATE products p
SET 
  stock_quantity = COALESCE((
    SELECT SUM(pv.stock_quantity) 
    FROM product_variants pv 
    WHERE pv.product_id = p.id AND pv.is_active = true AND pv.deleted_at IS NULL
  ), p.stock_quantity),
  stock_status = CASE
    WHEN COALESCE((
      SELECT SUM(pv.stock_quantity) 
      FROM product_variants pv 
      WHERE pv.product_id = p.id AND pv.is_active = true AND pv.deleted_at IS NULL
    ), p.stock_quantity) = 0 THEN 'out_of_stock'
    WHEN COALESCE((
      SELECT SUM(pv.stock_quantity) 
      FROM product_variants pv 
      WHERE pv.product_id = p.id AND pv.is_active = true AND pv.deleted_at IS NULL
    ), p.stock_quantity) <= p.low_stock_threshold THEN 'low_stock'
    ELSE 'in_stock'
  END
WHERE EXISTS (SELECT 1 FROM product_variants pv WHERE pv.product_id = p.id AND pv.is_active = true);

-- Verify
SELECT 
  p.name, 
  p.stock_quantity as product_stock,
  (SELECT COUNT(*) FROM product_variants pv WHERE pv.product_id = p.id AND pv.is_active = true) as variant_count,
  (SELECT SUM(pv.stock_quantity) FROM product_variants pv WHERE pv.product_id = p.id AND pv.is_active = true) as variant_total
FROM products p
WHERE EXISTS (SELECT 1 FROM product_variants pv WHERE pv.product_id = p.id AND pv.is_active = true)
LIMIT 10;
