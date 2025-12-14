# On-Demand Revalidation Kurulum Rehberi

Next.js sitesi artık `/api/revalidate` endpoint'i ile on-demand revalidation destekliyor.

## 🔧 Next.js Tarafı (Hazır ✅)

Endpoint: `/api/revalidate`

```bash
# Test etmek için:
curl -X POST https://YOUR-SITE.vercel.app/api/revalidate \
  -H "Content-Type: application/json" \
  -H "x-revalidate-token: hlwlikit-revalidate-2024-secret" \
  -d '{"type": "product", "slug": "voopoo-drag-x-plus"}'
```

## 🔌 WordPress Tarafı Kurulumu

### Seçenek 1: WPGraphQL Smart Cache Webhook (Önerilen)

1. WordPress admin → **WPGraphQL → Settings → Smart Cache**
2. **Purge All URL** kısmına ekle:
   ```
   https://YOUR-SITE.vercel.app/api/revalidate
   ```
3. **HTTP Headers** kısmına ekle:
   ```
   x-revalidate-token: hlwlikit-revalidate-2024-secret
   ```
4. Kaydet

### Seçenek 2: WooCommerce Webhook

1. WordPress admin → **WooCommerce → Ayarlar → Gelişmiş → Webhooks**
2. **Webhook Ekle** butonuna tıkla
3. Ayarlar:
   - **Ad:** Next.js Revalidation
   - **Durum:** Aktif
   - **Konu:** Ürün güncellendi
   - **Teslim URL'si:** `https://YOUR-SITE.vercel.app/api/revalidate`
   - **Gizli Anahtar:** `hlwlikit-revalidate-2024-secret`
4. Kaydet
5. Aynı işlemi şunlar için tekrarla:
   - Ürün oluşturuldu
   - Ürün silindi

### Seçenek 3: functions.php ile Custom Hook

WordPress temanın `functions.php` dosyasına ekle:

```php
<?php
// Next.js On-Demand Revalidation
function trigger_nextjs_revalidation($post_id, $post = null) {
    // Sadece ürünler için
    if (get_post_type($post_id) !== 'product') {
        return;
    }

    $product = wc_get_product($post_id);
    if (!$product) return;

    $endpoint = 'https://YOUR-SITE.vercel.app/api/revalidate';
    $secret = 'hlwlikit-revalidate-2024-secret';

    wp_remote_post($endpoint, array(
        'headers' => array(
            'Content-Type' => 'application/json',
            'x-revalidate-token' => $secret,
        ),
        'body' => json_encode(array(
            'type' => 'product',
            'slug' => $product->get_slug(),
        )),
        'timeout' => 5,
    ));
}

// Hook'ları bağla
add_action('save_post_product', 'trigger_nextjs_revalidation', 10, 2);
add_action('woocommerce_update_product', 'trigger_nextjs_revalidation', 10, 1);
add_action('woocommerce_new_product', 'trigger_nextjs_revalidation', 10, 1);
?>
```

## ✅ Test Etme

1. WordPress'te bir ürün düzenle ve kaydet
2. Next.js konsolunda şunu görmelisin:
   ```
   [Revalidation] Type: product, Revalidated: ['/', '/urunler', '/urun/urun-slug']
   ```
3. Sayfayı yenile - değişiklik anında görünmeli

## 🔐 Güvenlik Notları

- `REVALIDATE_SECRET` değerini production'da değiştir
- Vercel'de: **Settings → Environment Variables** kısmına ekle
- Secret'ı kimseyle paylaşma
