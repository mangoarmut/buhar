# Project Rules

Bu doküman, projede **değişmesi zor** temel kuralları tanımlar.

## Genel Prensipler

- Her mağaza:
  - Ayrı Supabase projesi
  - Ayrı Vercel uygulaması
  - Ayrı ENV setine sahiptir

- Ortak kod:
  - Tek GitHub repository
  - Monorepo yapı

- Admin arayüzü:
  - Flutter ile geliştirilir
  - Tüm mağazalar için tek uygulamadır

## Backend ve Veri Kuralları

- Supabase, sistemin **tek doğruluk kaynağıdır**
- Realtime yalnızca admin tarafında kullanılır
- Müşteri tarafında sürekli polling yapılmaz
- Bildirimler DB üzerinden okunur

## Performans Kuralları

- Vercel Image Optimization kapalıdır
- Tüm medya Cloudflare R2 üzerinden servis edilir
- Edge Functions yalnızca zorunlu durumlarda kullanılır

## Güvenlik

- RLS kuralları:
  - Store bazlı izolasyon
  - Kullanıcı yalnızca kendi verisini görür
- Service role key yalnızca backend tarafında kullanılır

## Mail & Bildirim

- Mail servisleri (Resend vb.) opsiyoneldir
- Sipariş ve mesaj bildirimleri öncelikle DB’ye yazılır
- Push (FCM) yalnızca UX iyileştirme amaçlıdır

