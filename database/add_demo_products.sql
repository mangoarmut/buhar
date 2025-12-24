-- Add localhost domain for development
UPDATE stores 
SET domain = 'localhost' 
WHERE id = '65f6415b-d952-4a54-9141-382197739038';

-- Verify update
SELECT id, name, domain FROM stores;

-- Add Demo Products
INSERT INTO products (
    id, store_id, name, slug, sku, description, price, stock_quantity, stock_status, 
    image_url, is_active, is_featured, product_type, created_at, updated_at
) VALUES 
(
    gen_random_uuid(), 
    '65f6415b-d952-4a54-9141-382197739038',
    'Vampire Vape - Heisenberg', 
    'vampire-vape-heisenberg', 
    'VV-HEIS-30ML',
    'Ödüllü Heisenberg aroması. Taze nane, anis ve meyve karışımı.',
    450,
    100,
    'in_stock',
    'https://cdn.hlwlikit.com/products/demo-heisenberg.webp',
    true,
    true,
    'standard',
    NOW(),
    NOW()
),
(
    gen_random_uuid(), 
    '65f6415b-d952-4a54-9141-382197739038',
    'Dinner Lady - Lemon Tart', 
    'dinner-lady-lemon-tart', 
    'DL-LEMON-30ML',
    'Limonlu turta aroması. Kremalı dolgu ve hafif hamur tadı.',
    420,
    75,
    'in_stock',
    'https://cdn.hlwlikit.com/products/demo-lemontart.webp',
    true,
    true,
    'standard',
    NOW(),
    NOW()
),
(
    gen_random_uuid(), 
    '65f6415b-d952-4a54-9141-382197739038',
    'Nasty Juice - Bad Blood', 
    'nasty-juice-bad-blood', 
    'NJ-BADBLOOD-60ML',
    'Üzüm ve böğürtlen karışımı. Serinletici menthol dokunuşu.',
    550,
    50,
    'in_stock',
    'https://cdn.hlwlikit.com/products/demo-badblood.webp',
    true,
    false,
    'standard',
    NOW(),
    NOW()
),
(
    gen_random_uuid(), 
    '65f6415b-d952-4a54-9141-382197739038',
    'IVG - Blue Raspberry', 
    'ivg-blue-raspberry', 
    'IVG-BLUERSP-50ML',
    'Yoğun mavi ahududu tadı. Tatlı ve ekşi dengesi mükemmel.',
    480,
    120,
    'in_stock',
    'https://cdn.hlwlikit.com/products/demo-bluerasp.webp',
    true,
    true,
    'standard',
    NOW(),
    NOW()
),
(
    gen_random_uuid(), 
    '65f6415b-d952-4a54-9141-382197739038',
    'Aspire Minican 3 Pro Kit', 
    'aspire-minican-3-pro', 
    'ASP-MINI3PRO',
    'Kompakt pod kit. 900mAh batarya, 3ml pod kapasitesi.',
    1200,
    25,
    'in_stock',
    'https://cdn.hlwlikit.com/products/demo-minican.webp',
    true,
    true,
    'standard',
    NOW(),
    NOW()
),
(
    gen_random_uuid(), 
    '65f6415b-d952-4a54-9141-382197739038',
    'SMOK Nord 5 Kit', 
    'smok-nord-5-kit', 
    'SMOK-NORD5',
    'Güçlü pod mod. 2000mAh batarya, ayarlanabilir watt.',
    1500,
    15,
    'in_stock',
    'https://cdn.hlwlikit.com/products/demo-nord5.webp',
    true,
    false,
    'standard',
    NOW(),
    NOW()
)
ON CONFLICT (id) DO NOTHING;

-- Verify products
SELECT id, name, price, stock_quantity FROM products WHERE store_id = '65f6415b-d952-4a54-9141-382197739038';
