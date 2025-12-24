-- TEST: getById sorgusunu simüle et
-- Bu sorgu Flutter'ın kullandığı sorguya benzer

SELECT 
    p.*,
    (
        SELECT jsonb_agg(jsonb_build_object('category_id', pc.category_id))
        FROM product_categories pc
        WHERE pc.product_id = p.id
    ) as product_categories,
    (
        SELECT jsonb_agg(to_jsonb(pv.*))
        FROM product_variants pv
        WHERE pv.product_id = p.id
    ) as variants
FROM products p
WHERE p.name LIKE '%Mango%'
LIMIT 1;
