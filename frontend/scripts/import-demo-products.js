#!/usr/bin/env node

/**
 * WooCommerce Demo Product Import Script
 * 
 * Bu script, mevcut demo ürünleri WooCommerce'e aktarır.
 * Kullanım: node scripts/import-demo-products.js
 * 
 * Önce kategorileri oluşturur, sonra ürünleri ekler.
 */

const WP_URL = 'https://www.hlwlikit.com';
const WC_KEY = 'ck_bab2a1bef85eee99cea9c4ee40f5bd22d65df76d';
const WC_SECRET = 'cs_411bc16ce25172f55adcf95af410bf3e74c206f6';

// Base64 encode credentials
const credentials = Buffer.from(`${WC_KEY}:${WC_SECRET}`).toString('base64');

const headers = {
    'Authorization': `Basic ${credentials}`,
    'Content-Type': 'application/json',
};

// Demo Kategoriler
const demoCategories = [
    {
        name: 'Pod Sistemler',
        slug: 'pod-sistemler',
        description: 'Kompakt ve kullanışlı pod cihazları',
    },
    {
        name: 'Mod Kitler',
        slug: 'mod-kitler',
        description: 'Profesyonel mod ve kit setleri',
    },
    {
        name: 'Likitler',
        slug: 'likitler',
        description: 'Premium kalite e-likitler',
    },
    {
        name: 'Coil & Atomizer',
        slug: 'coil-atomizer',
        description: 'Yedek coil ve atomizer ürünleri',
    },
    {
        name: 'Aksesuarlar',
        slug: 'aksesuarlar',
        description: 'Vape aksesuarları ve yedek parçalar',
    },
];

// Demo Ürünler
const demoProducts = [
    {
        name: 'VOOPOO Drag X Plus',
        type: 'simple',
        regular_price: '1599',
        sale_price: '1299',
        description: `Güçlü performans ve şık tasarım ile premium vaping deneyimi. VOOPOO Drag X Plus, 100W'a kadar güç çıkışı ve ayarlanabilir hava akışı ile mükemmel bir buhar deneyimi sunar.`,
        short_description: 'Güçlü performans ve şık tasarım ile premium vaping deneyimi',
        categories: [{ slug: 'mod-kitler' }],
        featured: true,
        stock_status: 'instock',
        attributes: [
            { name: 'Marka', options: ['VOOPOO'], visible: true },
        ],
    },
    {
        name: 'SMOK Nord 5',
        type: 'simple',
        regular_price: '649',
        description: 'Kompakt tasarım, güçlü pil ömrü. SMOK Nord 5, 2000mAh pil kapasitesi ile uzun süreli kullanım imkanı sunar.',
        short_description: 'Kompakt tasarım, güçlü pil ömrü',
        categories: [{ slug: 'pod-sistemler' }],
        featured: true,
        stock_status: 'instock',
        attributes: [
            { name: 'Marka', options: ['SMOK'], visible: true },
        ],
    },
    {
        name: 'Nasty Juice - Mango',
        type: 'simple',
        regular_price: '189',
        description: 'Tropikal mango aroması, 60ml. Yoğun ve taze mango tadı ile unutulmaz bir deneyim.',
        short_description: 'Tropikal mango aroması, 60ml',
        categories: [{ slug: 'likitler' }],
        featured: true,
        stock_status: 'instock',
        attributes: [
            { name: 'Marka', options: ['Nasty Juice'], visible: true },
            { name: 'Nikotin', options: ['3mg'], visible: true },
            { name: 'Aroma', options: ['Mango'], visible: true },
        ],
    },
    {
        name: 'GeekVape Aegis Legend 2',
        type: 'simple',
        regular_price: '2199',
        sale_price: '1899',
        description: 'Su ve darbelere dayanıklı premium mod. IP68 su ve toz geçirmezlik sertifikası ile her koşulda kullanım.',
        short_description: 'Su ve darbelere dayanıklı premium mod',
        categories: [{ slug: 'mod-kitler' }],
        stock_status: 'instock',
        attributes: [
            { name: 'Marka', options: ['GeekVape'], visible: true },
        ],
    },
    {
        name: 'Vaporesso XROS 3',
        type: 'simple',
        regular_price: '549',
        description: 'MTL deneyimi için ideal pod sistem. Ayarlanabilir hava akışı ve 1000mAh pil kapasitesi.',
        short_description: 'MTL deneyimi için ideal pod sistem',
        categories: [{ slug: 'pod-sistemler' }],
        featured: true,
        stock_status: 'instock',
        attributes: [
            { name: 'Marka', options: ['Vaporesso'], visible: true },
        ],
    },
    {
        name: 'Dinner Lady - Lemon Tart',
        type: 'simple',
        regular_price: '199',
        description: 'İngiliz usulü limonlu tart aroması, 60ml. Kremamsı ve ekşi limon aroması.',
        short_description: 'İngiliz usulü limonlu tart aroması, 60ml',
        categories: [{ slug: 'likitler' }],
        stock_status: 'instock',
        attributes: [
            { name: 'Marka', options: ['Dinner Lady'], visible: true },
            { name: 'Nikotin', options: ['6mg'], visible: true },
            { name: 'Aroma', options: ['Limonlu Tart'], visible: true },
        ],
    },
    {
        name: 'SMOK RPM 5 Pro',
        type: 'simple',
        regular_price: '899',
        description: 'Akıllı chip teknolojisi ile güvenli kullanım. 80W güç çıkışı ve renkli ekran.',
        short_description: 'Akıllı chip teknolojisi ile güvenli kullanım',
        categories: [{ slug: 'pod-sistemler' }],
        stock_status: 'outofstock',
        attributes: [
            { name: 'Marka', options: ['SMOK'], visible: true },
        ],
    },
    {
        name: 'GT Coil 0.4Ω (5\'li)',
        type: 'simple',
        regular_price: '149',
        description: 'Vaporesso GT serisi için yedek coil. 5 adet coil içerir.',
        short_description: 'Vaporesso GT serisi için yedek coil',
        categories: [{ slug: 'coil-atomizer' }],
        stock_status: 'instock',
        attributes: [
            { name: 'Marka', options: ['Vaporesso'], visible: true },
        ],
    },
];

// API Helper
async function wcFetch(endpoint, method = 'GET', body = null) {
    const url = `${WP_URL}/wp-json/wc/v3${endpoint}`;

    const options = {
        method,
        headers,
    };

    if (body) {
        options.body = JSON.stringify(body);
    }

    const response = await fetch(url, options);

    if (!response.ok) {
        const error = await response.text();
        throw new Error(`API Error: ${response.status} - ${error}`);
    }

    return response.json();
}

// Get or create category
async function getOrCreateCategory(categoryData) {
    try {
        // Check if exists
        const existing = await wcFetch(`/products/categories?slug=${categoryData.slug}`);
        if (existing.length > 0) {
            console.log(`✓ Kategori mevcut: ${categoryData.name}`);
            return existing[0];
        }

        // Create new
        const created = await wcFetch('/products/categories', 'POST', categoryData);
        console.log(`+ Kategori oluşturuldu: ${categoryData.name}`);
        return created;
    } catch (error) {
        console.error(`✗ Kategori hatası (${categoryData.name}):`, error.message);
        return null;
    }
}

// Create product
async function createProduct(productData, categoryMap) {
    try {
        // Replace category slugs with IDs
        if (productData.categories && productData.categories.length > 0) {
            productData.categories = productData.categories.map(cat => {
                const categoryId = categoryMap[cat.slug];
                return categoryId ? { id: categoryId } : null;
            }).filter(Boolean);
        }

        const created = await wcFetch('/products', 'POST', productData);
        console.log(`+ Ürün oluşturuldu: ${productData.name} (ID: ${created.id})`);
        return created;
    } catch (error) {
        console.error(`✗ Ürün hatası (${productData.name}):`, error.message);
        return null;
    }
}

// Main
async function main() {
    console.log('='.repeat(50));
    console.log('WooCommerce Demo Ürün Import Script');
    console.log('='.repeat(50));
    console.log(`Hedef: ${WP_URL}\n`);

    // 1. Create categories
    console.log('📁 Kategoriler oluşturuluyor...\n');
    const categoryMap = {};

    for (const cat of demoCategories) {
        const result = await getOrCreateCategory(cat);
        if (result) {
            categoryMap[cat.slug] = result.id;
        }
    }

    console.log('\n📦 Ürünler oluşturuluyor...\n');

    // 2. Create products
    for (const product of demoProducts) {
        await createProduct(product, categoryMap);
    }

    console.log('\n' + '='.repeat(50));
    console.log('✅ Import tamamlandı!');
    console.log('='.repeat(50));
}

main().catch(console.error);
