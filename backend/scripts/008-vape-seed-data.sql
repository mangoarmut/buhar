-- Vape Shop Seed Data for Buhar.co
-- Frontend mock data'sını Supabase'e yükler (varyasyonlar ve özellikler dahil)

-- Önce mevcut verileri temizle
TRUNCATE categories, products, product_variants CASCADE;

-- Kategoriler
INSERT INTO categories (id, name, slug, description, image_url, is_active, sort_order) VALUES
  (gen_random_uuid(), 'Pod Sistemler', 'pod-sistemler', 'Kompakt ve kullanımı kolay pod sistemleri', '/modern-pod-vape-system-device.jpg', true, 1),
  (gen_random_uuid(), 'Mod Kitler', 'mod-kitler', 'Güçlü ve özelleştirilebilir mod kitler', '/box-mod-vape-kit-device.jpg', true, 2),
  (gen_random_uuid(), 'Likitler', 'likitler', 'Premium kalite e-likitler', '/colorful-vape-juice-bottles.jpg', true, 3),
  (gen_random_uuid(), 'Coil & Atomizer', 'coil-atomizer', 'Coil ve atomizer yedek parçaları', '/vape-coils-and-atomizer-parts.jpg', true, 4),
  (gen_random_uuid(), 'Aksesuarlar', 'aksesuarlar', 'Batarya, şarj cihazı ve aksesuarlar', '/vape-accessories-batteries-chargers.jpg', true, 5);

-- =====================
-- ÜRÜNLER
-- =====================

-- 1. VOOPOO Drag X Plus (Mod Kit - Renk varyasyonları)
INSERT INTO products (id, name, slug, sku, description, short_description, price, compare_price, stock_quantity, stock_status, category_id, image_url, gallery_urls, is_active, is_featured)
VALUES (
  gen_random_uuid(),
  'VOOPOO Drag X Plus',
  'voopoo-drag-x-plus',
  'VPO-DRX',
  'VOOPOO Drag X Plus, GENE.FAN 2.0 çipiyle donatılmış, 100W''a kadar güç çıkışı sunan premium bir mod kit. TPP Pod Tank ile birlikte gelir ve mükemmel buhar deneyimi sağlar.',
  '100W güç çıkışlı profesyonel mod kit',
  2499.00, 2999.00, 25, 'in_stock',
  (SELECT id FROM categories WHERE slug = 'mod-kitler'),
  '/voopoo-drag-x-plus-black-mod-kit.jpg',
  ARRAY['/voopoo-drag-side-view.jpg', '/voopoo-drag-top-view.jpg'],
  true, true
);

-- VOOPOO Renk Varyasyonları
INSERT INTO product_variants (id, product_id, name, sku, price, stock_quantity, stock_status, options, sort_order, is_active)
SELECT gen_random_uuid(), p.id, 'Siyah', 'VPO-DRX-BLK', 2499.00, 10, 'in_stock', '{"Renk": "Siyah"}'::jsonb, 1, true FROM products p WHERE p.slug = 'voopoo-drag-x-plus'
UNION ALL
SELECT gen_random_uuid(), p.id, 'Gümüş', 'VPO-DRX-SLV', 2499.00, 8, 'in_stock', '{"Renk": "Gümüş"}'::jsonb, 2, true FROM products p WHERE p.slug = 'voopoo-drag-x-plus'
UNION ALL
SELECT gen_random_uuid(), p.id, 'Mavi', 'VPO-DRX-BLU', 2599.00, 5, 'in_stock', '{"Renk": "Mavi"}'::jsonb, 3, true FROM products p WHERE p.slug = 'voopoo-drag-x-plus'
UNION ALL
SELECT gen_random_uuid(), p.id, 'Kırmızı', 'VPO-DRX-RED', 2599.00, 0, 'out_of_stock', '{"Renk": "Kırmızı"}'::jsonb, 4, true FROM products p WHERE p.slug = 'voopoo-drag-x-plus';

-- 2. SMOK Nord 5 (Pod - Renk varyasyonları)
INSERT INTO products (id, name, slug, sku, description, short_description, price, compare_price, stock_quantity, stock_status, category_id, image_url, is_active, is_featured)
VALUES (
  gen_random_uuid(),
  'SMOK Nord 5',
  'smok-nord-5',
  'SMK-NRD5',
  'SMOK Nord 5, 2000mAh dahili bataryası ve 5ml pod kapasitesiyle uzun süreli kullanım sunar. Ayarlanabilir hava akışı ve OLED ekran ile tam kontrol.',
  '2000mAh bataryalı akıllı pod sistemi',
  1299.00, NULL, 40, 'in_stock',
  (SELECT id FROM categories WHERE slug = 'pod-sistemler'),
  '/smok-nord-5-black-pod-system.jpg',
  true, true
);

INSERT INTO product_variants (id, product_id, name, sku, price, stock_quantity, stock_status, options, sort_order, is_active)
SELECT gen_random_uuid(), p.id, 'Siyah', 'SMK-NRD5-BLK', 1299.00, 15, 'in_stock', '{"Renk": "Siyah"}'::jsonb, 1, true FROM products p WHERE p.slug = 'smok-nord-5'
UNION ALL
SELECT gen_random_uuid(), p.id, 'Gümüş', 'SMK-NRD5-SLV', 1299.00, 12, 'in_stock', '{"Renk": "Gümüş"}'::jsonb, 2, true FROM products p WHERE p.slug = 'smok-nord-5'
UNION ALL
SELECT gen_random_uuid(), p.id, 'Mavi', 'SMK-NRD5-BLU', 1299.00, 8, 'in_stock', '{"Renk": "Mavi"}'::jsonb, 3, true FROM products p WHERE p.slug = 'smok-nord-5';

-- 3. Nasty Juice Mango (Likit - Nikotin & Boyut varyasyonları)
INSERT INTO products (id, name, slug, sku, description, short_description, price, compare_price, stock_quantity, stock_status, category_id, image_url, is_active, is_featured)
VALUES (
  gen_random_uuid(),
  'Nasty Juice - Mango',
  'nasty-juice-mango',
  'NST-MNG',
  'Nasty Juice Cushman serisi, olgun mango aromasıyla tanınır. %70 VG / %30 PG oranıyla yoğun buhar ve zengin tat.',
  'Tropikal mango aromalı premium likit',
  449.00, NULL, 100, 'in_stock',
  (SELECT id FROM categories WHERE slug = 'likitler'),
  '/nasty-juice-mango-orange-bottle.jpg',
  true, true
);

-- Nasty Juice Nikotin & Boyut Kombinasyonları
INSERT INTO product_variants (id, product_id, name, sku, price, stock_quantity, stock_status, options, sort_order, is_active)
SELECT gen_random_uuid(), p.id, '30ml - 0mg', 'NST-MNG-30-0', 449.00, 20, 'in_stock', '{"Boyut": "30ml", "Nikotin": "0mg"}'::jsonb, 1, true FROM products p WHERE p.slug = 'nasty-juice-mango'
UNION ALL
SELECT gen_random_uuid(), p.id, '30ml - 3mg', 'NST-MNG-30-3', 449.00, 25, 'in_stock', '{"Boyut": "30ml", "Nikotin": "3mg"}'::jsonb, 2, true FROM products p WHERE p.slug = 'nasty-juice-mango'
UNION ALL
SELECT gen_random_uuid(), p.id, '30ml - 6mg', 'NST-MNG-30-6', 449.00, 15, 'in_stock', '{"Boyut": "30ml", "Nikotin": "6mg"}'::jsonb, 3, true FROM products p WHERE p.slug = 'nasty-juice-mango'
UNION ALL
SELECT gen_random_uuid(), p.id, '60ml - 0mg', 'NST-MNG-60-0', 549.00, 18, 'in_stock', '{"Boyut": "60ml", "Nikotin": "0mg"}'::jsonb, 4, true FROM products p WHERE p.slug = 'nasty-juice-mango'
UNION ALL
SELECT gen_random_uuid(), p.id, '60ml - 3mg', 'NST-MNG-60-3', 549.00, 30, 'in_stock', '{"Boyut": "60ml", "Nikotin": "3mg"}'::jsonb, 5, true FROM products p WHERE p.slug = 'nasty-juice-mango'
UNION ALL
SELECT gen_random_uuid(), p.id, '60ml - 6mg', 'NST-MNG-60-6', 549.00, 22, 'in_stock', '{"Boyut": "60ml", "Nikotin": "6mg"}'::jsonb, 6, true FROM products p WHERE p.slug = 'nasty-juice-mango'
UNION ALL
SELECT gen_random_uuid(), p.id, '120ml - 3mg', 'NST-MNG-120-3', 649.00, 10, 'in_stock', '{"Boyut": "120ml", "Nikotin": "3mg"}'::jsonb, 7, true FROM products p WHERE p.slug = 'nasty-juice-mango';

-- 4. Vaporesso XROS 3 (Pod - Basit ürün, varyasyonsuz)
INSERT INTO products (id, name, slug, sku, description, short_description, price, compare_price, stock_quantity, stock_status, category_id, image_url, is_active, is_featured)
VALUES (
  gen_random_uuid(),
  'Vaporesso XROS 3',
  'vaporesso-xros-3',
  'VPR-XRS3-SLV',
  'Vaporesso XROS 3, yenilikçi Pulse modu ile her çekişte tutarlı buhar sunar. 1000mAh batarya ve Type-C hızlı şarj.',
  'Pulse modlu kompakt pod sistemi',
  899.00, NULL, 35, 'in_stock',
  (SELECT id FROM categories WHERE slug = 'pod-sistemler'),
  '/vaporesso-xros-3-silver-compact-pod.jpg',
  true, false
);

-- 5. GeekVape Aegis Legend 2 (Mod Kit - Renk varyasyonları)
INSERT INTO products (id, name, slug, sku, description, short_description, price, compare_price, stock_quantity, stock_status, category_id, image_url, is_active, is_featured)
VALUES (
  gen_random_uuid(),
  'GeekVape Aegis Legend 2',
  'geekvape-aegis-legend-2',
  'GKV-AGL2',
  'GeekVape Aegis Legend 2, IP68 koruma sınıfıyla en zorlu koşullara dayanır. 200W güç çıkışı ve çift 18650 pil desteği.',
  'IP68 su ve toz geçirmez mod',
  3299.00, NULL, 15, 'in_stock',
  (SELECT id FROM categories WHERE slug = 'mod-kitler'),
  '/geekvape-aegis-legend-2-rugged-mod.jpg',
  true, false
);

INSERT INTO product_variants (id, product_id, name, sku, price, stock_quantity, stock_status, options, sort_order, is_active)
SELECT gen_random_uuid(), p.id, 'Siyah', 'GKV-AGL2-BLK', 3299.00, 8, 'in_stock', '{"Renk": "Siyah"}'::jsonb, 1, true FROM products p WHERE p.slug = 'geekvape-aegis-legend-2'
UNION ALL
SELECT gen_random_uuid(), p.id, 'Yeşil Kamuflaj', 'GKV-AGL2-GRN', 3299.00, 5, 'in_stock', '{"Renk": "Yeşil Kamuflaj"}'::jsonb, 2, true FROM products p WHERE p.slug = 'geekvape-aegis-legend-2';

-- 6. Dinner Lady Lemon Tart (Likit - Nikotin & Boyut)
INSERT INTO products (id, name, slug, sku, description, short_description, price, compare_price, stock_quantity, stock_status, category_id, image_url, is_active, is_featured)
VALUES (
  gen_random_uuid(),
  'Dinner Lady - Lemon Tart',
  'dinner-lady-lemon-tart',
  'DNL-LMT',
  'Dinner Lady''nin dünya çapında ödüller kazanan Lemon Tart likiti. Kremalı limon dolgulu tart lezzeti.',
  'Ödüllü limonlu tart aroması',
  549.00, NULL, 80, 'in_stock',
  (SELECT id FROM categories WHERE slug = 'likitler'),
  '/dinner-lady-lemon-tart-yellow-bottle.jpg',
  true, true
);

INSERT INTO product_variants (id, product_id, name, sku, price, stock_quantity, stock_status, options, sort_order, is_active)
SELECT gen_random_uuid(), p.id, '30ml - 3mg', 'DNL-LMT-30-3', 549.00, 25, 'in_stock', '{"Boyut": "30ml", "Nikotin": "3mg"}'::jsonb, 1, true FROM products p WHERE p.slug = 'dinner-lady-lemon-tart'
UNION ALL
SELECT gen_random_uuid(), p.id, '30ml - 6mg', 'DNL-LMT-30-6', 549.00, 20, 'in_stock', '{"Boyut": "30ml", "Nikotin": "6mg"}'::jsonb, 2, true FROM products p WHERE p.slug = 'dinner-lady-lemon-tart'
UNION ALL
SELECT gen_random_uuid(), p.id, '60ml - 3mg', 'DNL-LMT-60-3', 699.00, 15, 'in_stock', '{"Boyut": "60ml", "Nikotin": "3mg"}'::jsonb, 3, true FROM products p WHERE p.slug = 'dinner-lady-lemon-tart'
UNION ALL
SELECT gen_random_uuid(), p.id, '60ml - 6mg', 'DNL-LMT-60-6', 699.00, 12, 'in_stock', '{"Boyut": "60ml", "Nikotin": "6mg"}'::jsonb, 4, true FROM products p WHERE p.slug = 'dinner-lady-lemon-tart';

-- 7. Uwell Caliburn G2 (Pod - Renk)
INSERT INTO products (id, name, slug, sku, description, short_description, price, compare_price, stock_quantity, stock_status, category_id, image_url, is_active, is_featured)
VALUES (
  gen_random_uuid(),
  'Uwell Caliburn G2',
  'uwell-caliburn-g2',
  'UWL-CLG2',
  'Uwell Caliburn G2, Pro-FOCS teknolojisiyle lezzet odaklı vape deneyimi sunar. 725mAh batarya ve 2ml pod kapasitesi.',
  'Pro-FOCS lezzet teknolojili pod',
  749.00, NULL, 50, 'in_stock',
  (SELECT id FROM categories WHERE slug = 'pod-sistemler'),
  '/uwell-caliburn-g2-sleek-pod.jpg',
  true, false
);

INSERT INTO product_variants (id, product_id, name, sku, price, stock_quantity, stock_status, options, sort_order, is_active)
SELECT gen_random_uuid(), p.id, 'Gri', 'UWL-CLG2-GRY', 749.00, 15, 'in_stock', '{"Renk": "Gri"}'::jsonb, 1, true FROM products p WHERE p.slug = 'uwell-caliburn-g2'
UNION ALL
SELECT gen_random_uuid(), p.id, 'Mavi', 'UWL-CLG2-BLU', 749.00, 12, 'in_stock', '{"Renk": "Mavi"}'::jsonb, 2, true FROM products p WHERE p.slug = 'uwell-caliburn-g2'
UNION ALL
SELECT gen_random_uuid(), p.id, 'Pembe', 'UWL-CLG2-PNK', 749.00, 10, 'in_stock', '{"Renk": "Pembe"}'::jsonb, 3, true FROM products p WHERE p.slug = 'uwell-caliburn-g2';

-- 8. SMOK RPM 5 Pro (Pod Mod - Renk)
INSERT INTO products (id, name, slug, sku, description, short_description, price, compare_price, stock_quantity, stock_status, category_id, image_url, is_active, is_featured)
VALUES (
  gen_random_uuid(),
  'SMOK RPM 5 Pro',
  'smok-rpm-5-pro',
  'SMK-RPM5P',
  'SMOK RPM 5 Pro, renkli ekran ve 2000mAh batarya ile güçlü pod mod deneyimi. RPM 3 coil serisiyle uyumlu.',
  'Renkli ekranlı güçlü pod mod',
  1599.00, 1899.00, 30, 'in_stock',
  (SELECT id FROM categories WHERE slug = 'pod-sistemler'),
  '/smok-rpm-5-pro-colorful-screen-pod-mod.jpg',
  true, true
);

INSERT INTO product_variants (id, product_id, name, sku, price, stock_quantity, stock_status, options, sort_order, is_active)
SELECT gen_random_uuid(), p.id, 'Siyah', 'SMK-RPM5P-BLK', 1599.00, 12, 'in_stock', '{"Renk": "Siyah"}'::jsonb, 1, true FROM products p WHERE p.slug = 'smok-rpm-5-pro'
UNION ALL
SELECT gen_random_uuid(), p.id, 'Gökkuşağı', 'SMK-RPM5P-RGB', 1649.00, 8, 'in_stock', '{"Renk": "Gökkuşağı"}'::jsonb, 2, true FROM products p WHERE p.slug = 'smok-rpm-5-pro';

-- 9. SMOK RPM Coil Pack (Aksesuar - Direnç varyasyonu)
INSERT INTO products (id, name, slug, sku, description, short_description, price, compare_price, stock_quantity, stock_status, category_id, image_url, is_active, is_featured)
VALUES (
  gen_random_uuid(),
  'SMOK RPM Coil 5''li Paket',
  'smok-rpm-coil-pack',
  'SMK-RPM-COIL',
  'SMOK RPM serisi cihazlar için uyumlu mesh coil paketi. Farklı direnç seçenekleri mevcut.',
  'RPM serisi için mesh coil paketi',
  299.00, NULL, 200, 'in_stock',
  (SELECT id FROM categories WHERE slug = 'coil-atomizer'),
  '/vape-coils-pack-metal-minimal.jpg',
  true, false
);

INSERT INTO product_variants (id, product_id, name, sku, price, stock_quantity, stock_status, options, sort_order, is_active)
SELECT gen_random_uuid(), p.id, '0.4ohm Mesh', 'SMK-RPM-04', 299.00, 50, 'in_stock', '{"Direnç": "0.4ohm", "Tip": "Mesh"}'::jsonb, 1, true FROM products p WHERE p.slug = 'smok-rpm-coil-pack'
UNION ALL
SELECT gen_random_uuid(), p.id, '0.6ohm Mesh', 'SMK-RPM-06', 299.00, 45, 'in_stock', '{"Direnç": "0.6ohm", "Tip": "Mesh"}'::jsonb, 2, true FROM products p WHERE p.slug = 'smok-rpm-coil-pack'
UNION ALL
SELECT gen_random_uuid(), p.id, '0.8ohm DC MTL', 'SMK-RPM-08', 279.00, 30, 'in_stock', '{"Direnç": "0.8ohm", "Tip": "DC MTL"}'::jsonb, 3, true FROM products p WHERE p.slug = 'smok-rpm-coil-pack'
UNION ALL
SELECT gen_random_uuid(), p.id, '1.0ohm MTL', 'SMK-RPM-10', 279.00, 25, 'in_stock', '{"Direnç": "1.0ohm", "Tip": "MTL"}'::jsonb, 4, true FROM products p WHERE p.slug = 'smok-rpm-coil-pack';

-- =====================
-- SONUÇ KONTROLÜ
-- =====================
SELECT 'Kategoriler: ' || COUNT(*)::text as result FROM categories WHERE is_active = true
UNION ALL
SELECT 'Ürünler: ' || COUNT(*)::text FROM products WHERE is_active = true
UNION ALL
SELECT 'Varyasyonlar: ' || COUNT(*)::text FROM product_variants WHERE is_active = true;
