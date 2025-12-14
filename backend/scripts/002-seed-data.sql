-- Örnek Kategoriler
INSERT INTO categories (name, slug, description, is_active, sort_order) VALUES
('Elektronik', 'elektronik', 'Elektronik ürünler ve aksesuarlar', true, 1),
('Giyim', 'giyim', 'Erkek ve kadın giyim ürünleri', true, 2),
('Ev & Yaşam', 'ev-yasam', 'Ev dekorasyonu ve yaşam ürünleri', true, 3),
('Spor & Outdoor', 'spor-outdoor', 'Spor malzemeleri ve outdoor ekipmanları', true, 4),
('Kozmetik', 'kozmetik', 'Kozmetik ve kişisel bakım ürünleri', true, 5);

-- Örnek Ürünler
INSERT INTO products (name, slug, sku, description, price, compare_price, stock_quantity, stock_status, category_id, is_active, is_featured) VALUES
('iPhone 15 Pro Max', 'iphone-15-pro-max', 'APPL-IPH15PM-256', 'Apple iPhone 15 Pro Max 256GB', 74999.00, 79999.00, 25, 'in_stock', (SELECT id FROM categories WHERE slug = 'elektronik'), true, true),
('Samsung Galaxy S24 Ultra', 'samsung-galaxy-s24-ultra', 'SAMS-S24U-256', 'Samsung Galaxy S24 Ultra 256GB', 64999.00, NULL, 18, 'in_stock', (SELECT id FROM categories WHERE slug = 'elektronik'), true, true),
('MacBook Air M3', 'macbook-air-m3', 'APPL-MBA-M3-256', 'Apple MacBook Air M3 256GB', 54999.00, 59999.00, 12, 'in_stock', (SELECT id FROM categories WHERE slug = 'elektronik'), true, false),
('Sony WH-1000XM5', 'sony-wh-1000xm5', 'SONY-WH1000XM5', 'Sony WH-1000XM5 Kablosuz Kulaklık', 12999.00, 14999.00, 45, 'in_stock', (SELECT id FROM categories WHERE slug = 'elektronik'), true, false),
('Nike Air Max 270', 'nike-air-max-270', 'NIKE-AM270-42', 'Nike Air Max 270 Spor Ayakkabı', 4299.00, 4999.00, 3, 'low_stock', (SELECT id FROM categories WHERE slug = 'spor-outdoor'), true, true),
('Adidas Ultraboost 23', 'adidas-ultraboost-23', 'ADID-UB23-43', 'Adidas Ultraboost 23 Koşu Ayakkabısı', 5499.00, NULL, 0, 'out_of_stock', (SELECT id FROM categories WHERE slug = 'spor-outdoor'), true, false),
('Polo Yaka T-Shirt', 'polo-yaka-tshirt', 'GYM-POLO-M-BLU', 'Erkek Polo Yaka T-Shirt Mavi', 599.00, 799.00, 150, 'in_stock', (SELECT id FROM categories WHERE slug = 'giyim'), true, false),
('Slim Fit Jean', 'slim-fit-jean', 'GYM-JEAN-32-BLK', 'Erkek Slim Fit Jean Siyah', 899.00, NULL, 85, 'in_stock', (SELECT id FROM categories WHERE slug = 'giyim'), true, false),
('Dekoratif Yastık Seti', 'dekoratif-yastik-seti', 'EV-YSTK-SET3', 'Dekoratif Yastık 3lü Set', 449.00, 599.00, 67, 'in_stock', (SELECT id FROM categories WHERE slug = 'ev-yasam'), true, false),
('LED Masa Lambası', 'led-masa-lambasi', 'EV-LMBA-LED01', 'Modern LED Masa Lambası', 1299.00, NULL, 4, 'low_stock', (SELECT id FROM categories WHERE slug = 'ev-yasam'), true, true);

-- Örnek Müşteriler
INSERT INTO customers (email, first_name, last_name, phone, billing_address, shipping_address, total_orders, total_spent, is_active) VALUES
('ahmet.yilmaz@email.com', 'Ahmet', 'Yılmaz', '+90 532 123 4567', 
  '{"street": "Atatürk Cad. No:123", "city": "İstanbul", "district": "Kadıköy", "postal_code": "34710", "country": "Türkiye"}',
  '{"street": "Atatürk Cad. No:123", "city": "İstanbul", "district": "Kadıköy", "postal_code": "34710", "country": "Türkiye"}',
  5, 12500.00, true),
('ayse.demir@email.com', 'Ayşe', 'Demir', '+90 533 234 5678',
  '{"street": "İstiklal Cad. No:45", "city": "Ankara", "district": "Çankaya", "postal_code": "06420", "country": "Türkiye"}',
  '{"street": "İstiklal Cad. No:45", "city": "Ankara", "district": "Çankaya", "postal_code": "06420", "country": "Türkiye"}',
  3, 8750.00, true),
('mehmet.kaya@email.com', 'Mehmet', 'Kaya', '+90 534 345 6789',
  '{"street": "Kordon Boyu No:78", "city": "İzmir", "district": "Alsancak", "postal_code": "35220", "country": "Türkiye"}',
  '{"street": "Kordon Boyu No:78", "city": "İzmir", "district": "Alsancak", "postal_code": "35220", "country": "Türkiye"}',
  8, 45000.00, true),
('zeynep.ozturk@email.com', 'Zeynep', 'Öztürk', '+90 535 456 7890',
  '{"street": "Sahil Yolu No:12", "city": "Antalya", "district": "Muratpaşa", "postal_code": "07040", "country": "Türkiye"}',
  '{"street": "Sahil Yolu No:12", "city": "Antalya", "district": "Muratpaşa", "postal_code": "07040", "country": "Türkiye"}',
  2, 3200.00, true),
('can.aksoy@email.com', 'Can', 'Aksoy', '+90 536 567 8901',
  '{"street": "Ulus Meydanı No:5", "city": "Bursa", "district": "Osmangazi", "postal_code": "16010", "country": "Türkiye"}',
  '{"street": "Ulus Meydanı No:5", "city": "Bursa", "district": "Osmangazi", "postal_code": "16010", "country": "Türkiye"}',
  1, 1500.00, true);

-- Örnek Siparişler
INSERT INTO orders (order_number, customer_id, status, payment_status, payment_method, subtotal, tax_amount, shipping_amount, total_amount) VALUES
('SIP-2024-001', (SELECT id FROM customers WHERE email = 'ahmet.yilmaz@email.com'), 'delivered', 'paid', 'Kredi Kartı', 74999.00, 13499.82, 0.00, 88498.82),
('SIP-2024-002', (SELECT id FROM customers WHERE email = 'ayse.demir@email.com'), 'shipped', 'paid', 'Havale/EFT', 4299.00, 773.82, 29.90, 5102.72),
('SIP-2024-003', (SELECT id FROM customers WHERE email = 'mehmet.kaya@email.com'), 'processing', 'paid', 'Kredi Kartı', 12999.00, 2339.82, 0.00, 15338.82),
('SIP-2024-004', (SELECT id FROM customers WHERE email = 'zeynep.ozturk@email.com'), 'pending', 'pending', 'Kapıda Ödeme', 1498.00, 269.64, 49.90, 1817.54),
('SIP-2024-005', (SELECT id FROM customers WHERE email = 'can.aksoy@email.com'), 'cancelled', 'refunded', 'Kredi Kartı', 5499.00, 989.82, 0.00, 6488.82);

-- Sipariş Kalemleri
INSERT INTO order_items (order_id, product_id, product_name, product_sku, quantity, unit_price, total_price) VALUES
((SELECT id FROM orders WHERE order_number = 'SIP-2024-001'), (SELECT id FROM products WHERE sku = 'APPL-IPH15PM-256'), 'iPhone 15 Pro Max', 'APPL-IPH15PM-256', 1, 74999.00, 74999.00),
((SELECT id FROM orders WHERE order_number = 'SIP-2024-002'), (SELECT id FROM products WHERE sku = 'NIKE-AM270-42'), 'Nike Air Max 270', 'NIKE-AM270-42', 1, 4299.00, 4299.00),
((SELECT id FROM orders WHERE order_number = 'SIP-2024-003'), (SELECT id FROM products WHERE sku = 'SONY-WH1000XM5'), 'Sony WH-1000XM5', 'SONY-WH1000XM5', 1, 12999.00, 12999.00),
((SELECT id FROM orders WHERE order_number = 'SIP-2024-004'), (SELECT id FROM products WHERE sku = 'GYM-POLO-M-BLU'), 'Polo Yaka T-Shirt', 'GYM-POLO-M-BLU', 1, 599.00, 599.00),
((SELECT id FROM orders WHERE order_number = 'SIP-2024-004'), (SELECT id FROM products WHERE sku = 'GYM-JEAN-32-BLK'), 'Slim Fit Jean', 'GYM-JEAN-32-BLK', 1, 899.00, 899.00),
((SELECT id FROM orders WHERE order_number = 'SIP-2024-005'), (SELECT id FROM products WHERE sku = 'ADID-UB23-43'), 'Adidas Ultraboost 23', 'ADID-UB23-43', 1, 5499.00, 5499.00);

-- Kargo Bilgileri
INSERT INTO shipments (order_id, carrier, tracking_number, status, shipped_at, delivered_at) VALUES
((SELECT id FROM orders WHERE order_number = 'SIP-2024-001'), 'Yurtiçi Kargo', 'YK123456789TR', 'delivered', NOW() - INTERVAL '5 days', NOW() - INTERVAL '2 days'),
((SELECT id FROM orders WHERE order_number = 'SIP-2024-002'), 'Aras Kargo', 'AK987654321TR', 'in_transit', NOW() - INTERVAL '1 day', NULL),
((SELECT id FROM orders WHERE order_number = 'SIP-2024-003'), 'MNG Kargo', 'MNG456789123TR', 'preparing', NULL, NULL);
