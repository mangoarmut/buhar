# 🚀 Project Exodus: Supabase to Serverpod Migration Plan

**Hedef:** Mevcut Supabase altyapısından (PostgreSQL, Auth, Storage, Edge Functions) kurtulup, tamamen **Serverpod (Dart)** altyapısına geçiş yaparak projenin kontrolünü ele almak ve stabiliteyi sağlamak.

## 1. Neden Bu Değişim? (The "Why")
- **Stabilite Sorunları:** Supabase'in "provider not enabled" gibi anlamsız hataları ve config karmaşası.
- **Provider Bağımlılığı:** Supabase'in kapalı kutu (black box) yapısı.
- **Dil Birliği (Dart):** Frontend (Flutter) ile Backend'in (Serverpod) aynı dili konuşması, kod paylaşımı (Model paylaşımı) ve Tip Güvenliği.
- **Performans:** Serverpod'un cache ve performans optimizasyonları.

## 2. Mevcut Yapı Özeti (Current State)

### Veritabanı (PostgreSQL)
Proje şu an oldukça karmaşık ve yamalı (80+ SQL dosyası) bir yapıya sahip.
- **Temel Tablolar:** `stores`, `products`, `orders`, `users`, `profiles`.
- **Özellikler:** Multi-tenancy (Mağaza bazlı ayrım), Stok Yönetimi, Varyantlar.
- **RLS (Row Level Security):** Supabase'e özgü karmaşık güvenlik politikaları. Serverpod'da bu mantık Backend koduna (Dart) taşınacak, bu da yönetimi kolaylaştıracak.

### Authentication
- **Mevcut:** Supabase Auth (Email, Google, Facebook, Phone - iptal edildi).
- **Hedef:** Serverpod Auth.
    - Google & Facebook: Serverpod'un hazır modülleri var.
    - Email/Password: Dahili destekli.
    - Session Yönetimi: Serverpod Redis/Database tabanlı session yönetimi (daha stabil).

### Backend Logic
- **Mevcut:** Supabase Edge Functions (Deno/TS) ve PostgreSQL Triggers (PL/pgSQL).
- **Hedef:** Serverpod Endpoints (Dart).
    - Email Gönderimi (Resend/SMTP): Dart kodu olarak yazılacak.
    - Stok Düşme / Sipariş Oluşturma: Dart transaction'ları içinde güvenle yapılacak.

### Storage
- **Mevcut:** Supabase Storage (S3 Wrapper).
- **Hedef:** Serverpod Storage (S3 / MinIO).
    - Dosyalar Google Cloud Storage veya AWS S3'e direkt bağlanabilir.

## 3. Tahmini Geçiş Süresi (Timeline)

Eğer tam odaklanılırsa (Full Focus), yaklaşık **2 Hafta** sürecek bir operasyondur.

| Aşama | Görev | Tahmini Süre | Zorluk |
| :--- | :--- | :--- | :--- |
| **1. Hazırlık** | Serverpod Projesi Kurulumu & Model Tasarımı (YAML) | 2 Gün | Orta |
| **2. Veritabanı** | PostgreSQL Verilerinin Taşınması & Clean Schema | 1-2 Gün | Kolay |
| **3. Backend** | Auth & İş Mantığının (Order, Stock) Dart'a Port Edilmesi | 3-4 Gün | Zor |
| **4. Admin** | Flutter Admin Panelinin Serverpod Client'a Geçişi | 2-3 Gün | Kolay (Client Generate) |
| **5. Frontend** | Next.js Frontend'in Serverpod Client'a (veya REST API) Bağlanması | 3-4 Gün | Orta |
| **6. Test** | E2E Testleri ve Canlıya Geçiş (Deploy) | 2 Gün | Orta |

**Toplam Tahmin:** 10-14 Gün

## 4. Serverpod Bize Ne Katacak?
1.  **Tek Dil (Dart):** Backend tarafında TypeScript/SQL/Deno karmaşası bitecek. Sadece Dart.
2.  **Generate Client:** API dokümantasyonu yazmak yok. Backend'e `class Order` yazacaksın, Frontend'de `client.order.create(...)` diyeceksin. Büyü gibi. ✨
3.  **Özgürlük:** Kendi Docker container'ın. İstediğin yere (Coolify, AWS, DigitalOcean) koy. "Supabase kapattı", "Limit aşıldı" derdi yok.

## 5. İlk Adım (Action)
Uyanır uyanmaz bu migration'ı başlatmak isterseniz, ilk işimiz **Serverpod projesini initialize etmek** ve veritabanı şemasını `yaml` dosyalarına (Serverpod'un dili) çevirmek olacak.
