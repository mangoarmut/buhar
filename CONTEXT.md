
## 🎨 Tema

- **Primary Color:** Orange (`#ea580c`)
- **Background:** Pure Black (`#000000`)
- **Mode:** Dark mode default, light mode destekli

---

## ✅ Tamamlanan Özellikler

### Frontend (Müşteri Sitesi)
- [x] Ana sayfa - öne çıkan ürünler, kategoriler, hero
- [x] Ürünler sayfası - URL tabanlı server-side filtreleme
- [x] Ürün detay sayfası - varyantlar, galeri
- [x] Sepet sistemi (localStorage)
- [x] Favoriler ve karşılaştırma
- [x] Checkout - Havale/EFT ve Kapıda Ödeme
- [x] Google OAuth login
- [x] Hesabım sayfaları (siparişler, adresler, bildirimler)
- [x] İletişim formu
- [x] PWA desteği

### Backend (Admin Paneli)
- [x] Dashboard - özet istatistikler
- [x] Ürün yönetimi (CRUD, varyantlar, görseller)
- [x] Kategori yönetimi (görsel upload)
- [x] Sipariş yönetimi (durum güncelleme)
- [x] Müşteri yönetimi
- [x] Stok yönetimi
- [x] Kupon/indirim yönetimi
- [x] Kargo takibi
- [x] Bildirim sistemi (polling 60sn)
- [x] Ayarlar (site bilgileri, iletişim)
- [x] Mobil kart görünümleri (tüm tablolar)

---

## 🔧 Önemli Dosyalar

| Dosya | Açıklama |
|-------|----------|
| `frontend/lib/supabase/client.ts` | Supabase client |
| `frontend/lib/cart-context.tsx` | Sepet state yönetimi |
| `frontend/lib/site-config-context.tsx` | Site ayarları context |
| `backend/components/admin/sidebar.tsx` | Admin sidebar |
| `backend/app/api/upload/route.ts` | R2 görsel upload |

---

## 🌐 Environment Variables

### Frontend (.env.local)
```
NEXT_PUBLIC_SUPABASE_URL=
NEXT_PUBLIC_SUPABASE_ANON_KEY=
NEXT_PUBLIC_SITE_URL=https://buhar.co
```

### Backend (.env.local)
```
NEXT_PUBLIC_SUPABASE_URL=
NEXT_PUBLIC_SUPABASE_ANON_KEY=
SUPABASE_SERVICE_ROLE_KEY=
R2_ENDPOINT=
R2_ACCESS_KEY_ID=
R2_SECRET_ACCESS_KEY=
R2_BUCKET_NAME=
R2_PUBLIC_URL=
```

---

## 📌 Kalan/Planlanış İşler

- [ ] Email bildirimleri (sipariş onay, durum değişikliği) - Askıda
- [x] Ürün yorumları/puanlama ✅
- [x] Blog sistemi ✅
- [x] SEO optimizasyonları ✅
- [x] Performance optimizasyonları ✅
- [x] Analytics entegrasyonu (Vercel Analytics) ✅

---



---

## 💬 Son Yapılan Değişiklikler

1. Login sayfası light/dark mode düzeltildi
2. Header/Footer logoları PNG ile güncellendi
3. PWA manifest ve ikonlar eklendi
4. URL tabanlı ürün filtreleme (server-side)
5. Admin mobil kart görünümleri
6. Kategori görsel upload
7. **Ürün yorumları/puanlama sistemi eklendi**
8. **SEO: Canonical URL, Review Schema, sayfa metadata**
9. **Performance: Image sizes prop düzeltmeleri**
10. **Blog sistemi (yazılar, yorumlar, R2 görsel upload)**

---

*Son güncelleme: 2024-12-17*
