# Cache & Performance Kılavuzu

## Mevcut Durum ✅

### 1. Revalidation API
```
POST /api/revalidate?secret=xxx&tag=settings
POST /api/revalidate?secret=xxx&tag=products
POST /api/revalidate?secret=xxx&tag=all
```

**Tags:** `settings`, `products`, `categories`, `blog`, `all`

---

### 2. Site Settings
- Default değerler kullanılıyor (DB sorgusu yok ✅)
- `lib/site-config-context.tsx` içinde hardcoded

---

### 3. Vercel Cache
- **Edge Caching:** Statik sayfalar CDN'de cache'lenir
- **ISR:** Sayfa revalidate edilene kadar cache'te kalır

---

## Maliyet Optimizasyonu

| Kaynak | Free Limit | Mevcut Kullanım |
|--------|-----------|-----------------|
| Vercel Bandwidth | 100GB/ay | Edge cache ile düşük |
| Vercel Serverless | 100 saat/ay | ISR ile azaltılmış |
| Supabase API | Unlimited* | RLS ile kontrollü |
| R2 Storage | 10GB | Görsel upload |

---

## Admin Değişiklik Yaptığında

Backend'den frontend cache temizlemek için:

```typescript
// Backend: settings değiştiğinde
await fetch(`${FRONTEND_URL}/api/revalidate?secret=${SECRET}&tag=settings`, {
  method: 'POST'
})

// Backend: ürün değiştiğinde
await fetch(`${FRONTEND_URL}/api/revalidate?secret=${SECRET}&tag=products`, {
  method: 'POST'
})
```

---

## Env Vars (Vercel'e ekle)

```
REVALIDATE_SECRET=hlw-revalidate-2024
```

---

## İleride Yapılabilecek

1. **unstable_cache:** Supabase sorgularını cache'le
2. **Edge Runtime:** API route'larını edge'e taşı
3. **CDN Headers:** Static assets için uzun cache
