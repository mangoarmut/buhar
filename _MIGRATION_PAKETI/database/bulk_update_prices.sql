-- FUNCTION: Bulk Update Products Price
-- Args:
--   product_ids: List of IDs to update
--   update_type: 'percent' or 'fixed'
--   value: The amount (e.g., 10 for 10% or 10.00 for 10 TL)
--   rounding: 0 (none), 1 (no decimals), 10, 50, 100
CREATE OR REPLACE FUNCTION bulk_update_prices(
    p_product_ids UUID[],
    p_update_type TEXT,
    p_value DECIMAL,
    p_rounding INT
)
RETURNS VOID AS $$
DECLARE
    r_product record;
    v_new_price DECIMAL;
BEGIN
    FOR r_product IN 
        SELECT id, price FROM products WHERE id = ANY(p_product_ids)
    LOOP
        -- Calculate base new price
        IF p_update_type = 'percent' THEN
            -- p_value is percentage (e.g., 10 means price * 1.10, -10 means price * 0.90)
            v_new_price := r_product.price * (1 + (p_value / 100));
        ELSE
            -- Fixed amount
            v_new_price := r_product.price + p_value;
        END IF;

        -- Prevent negative price
        IF v_new_price < 0 THEN
            v_new_price := 0;
        END IF;

        -- Apply Rounding
        IF p_rounding > 0 THEN
            IF p_rounding = 1 THEN
                 -- Round to nearest integer (remove decimals)
                 v_new_price := ROUND(v_new_price);
            ELSE
                 -- Custom rounding (e.g. 10, 50, 100)
                 -- Formula: ROUND(price / unit) * unit
                 v_new_price := ROUND(v_new_price / p_rounding) * p_rounding;
            END IF;
        END IF;

        -- Update
        UPDATE products SET price = v_new_price WHERE id = r_product.id;
    END LOOP;
END;
$$ LANGUAGE plpgsql;

-- Grant execute to authenticated users (RLS still applies on table, but function needs exec permission)
GRANT EXECUTE ON FUNCTION bulk_update_prices TO authenticated;
