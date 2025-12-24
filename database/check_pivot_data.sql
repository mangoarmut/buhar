-- TEST: product_categories tablosunda veri var mı?
SELECT 
    pc.product_id,
    p.name as product_name,
    pc.category_id,
    c.name as category_name
FROM product_categories pc
JOIN products p ON p.id = pc.product_id
JOIN categories c ON c.id = pc.category_id
LIMIT 20;

-- TEST: product_variants tablosunda veri var mı?
SELECT 
    pv.id,
    pv.product_id,
    p.name as product_name,
    pv.name as variant_name,
    pv.sku,
    pv.price
FROM product_variants pv
JOIN products p ON p.id = pv.product_id
LIMIT 20;

-- TEST: Belirli bir ürünün kategorileri (ID'yi değiştir)
-- SELECT * FROM product_categories WHERE product_id = 'YOUR_PRODUCT_ID';
