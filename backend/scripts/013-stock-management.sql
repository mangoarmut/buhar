-- Stok Düşürme Fonksiyonu
-- Sipariş oluşturulurken çağrılır.
-- Eğer varyant varsa varyant stoğunu, yoksa ana ürün stoğunu düşer.
-- Stok yetersizse hata fırlatır.

CREATE OR REPLACE FUNCTION decrease_stock(
  p_product_id UUID,
  p_variant_id UUID,
  p_quantity INT
) RETURNS JSONB AS $$
DECLARE
  v_current_stock INT;
  v_product_name TEXT;
  v_new_stock INT;
BEGIN
  -- 1. Kontrol: Varyant mı Ana Ürün mü?
  IF p_variant_id IS NOT NULL THEN
    -- Varyant Stoğu Kontrolü
    SELECT stock_quantity, name INTO v_current_stock, v_product_name
    FROM product_variants
    WHERE id = p_variant_id;

    IF v_current_stock IS NULL THEN
      RAISE EXCEPTION 'Varyant bulunamadı: %', p_variant_id;
    END IF;

    IF v_current_stock < p_quantity THEN
      RAISE EXCEPTION 'Yetersiz stok (Varyant). Mevcut: %, İstenen: %', v_current_stock, p_quantity;
    END IF;

    -- Güncelleme
    v_new_stock := v_current_stock - p_quantity;
    
    UPDATE product_variants
    SET 
      stock_quantity = v_new_stock,
      stock_status = CASE WHEN v_new_stock <= 0 THEN 'out_of_stock' ELSE 'in_stock' END
    WHERE id = p_variant_id;

  ELSE
    -- Ana Ürün Stoğu Kontrolü
    SELECT stock_quantity, name INTO v_current_stock, v_product_name
    FROM products
    WHERE id = p_product_id;

    IF v_current_stock IS NULL THEN
      RAISE EXCEPTION 'Ürün bulunamadı: %', p_product_id;
    END IF;

    IF v_current_stock < p_quantity THEN
      RAISE EXCEPTION 'Yetersiz stok. Mevcut: %, İstenen: %', v_current_stock, p_quantity;
    END IF;

    -- Güncelleme
    v_new_stock := v_current_stock - p_quantity;
    
    UPDATE products
    SET 
      stock_quantity = v_new_stock,
      stock_status = CASE WHEN v_new_stock <= 0 THEN 'out_of_stock' ELSE 'in_stock' END
    WHERE id = p_product_id;
  END IF;

  RETURN jsonb_build_object(
    'success', true,
    'new_stock', v_new_stock
  );
END;
$$ LANGUAGE plpgsql;

-- Toplu Stok Düşürme (Transaction Atomic)
-- API'den tek seferde çağrılır. Bir ürün bile başarısız olursa hepsi iptal olur (rollback).
-- items: [{"product_id": "...", "variant_id": "..." or null, "quantity": 1}, ...]

CREATE OR REPLACE FUNCTION process_bulk_stock(items JSONB) RETURNS JSONB AS $$
DECLARE
  item JSONB;
BEGIN
  FOR item IN SELECT * FROM jsonb_array_elements(items)
  LOOP
    PERFORM decrease_stock(
      (item->>'product_id')::uuid,
      (item->>'variant_id')::uuid,
      (item->>'quantity')::int
    );
  END LOOP;
  
  RETURN jsonb_build_object('success', true);
END;
$$ LANGUAGE plpgsql;
