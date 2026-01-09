# Mağaza Operasyon & Acil Durum Rehberi

Bu belge, yeni bir mağaza (Multi-tenant) eklerken veya acil durumlarda (Domain/IP değişimi) yapılması gerekenleri adım adım açıklar.

---

## A. Yeni Mağaza Ekleme (Adım Adım)

Yeni bir domain (örneğin: `yeni-magaza.com`) eklemek için sırasıyla şu adımları takip et:

### 1. Cloudflare (DNS Ayarları)
*Domain'i satın aldığın yerden değil, Cloudflare panelinden yönetmelisin.*

1.  **Cloudflare** hesabına gir ve `yeni-magaza.com` domainini ekle.
2.  **DNS** sekmesine gel.
3.  **A Record** ekle:
    *   **Name:** `@` (veya `yeni-magaza.com`)
    *   **Content:** `72.61.162.60` (Senin Sunucu IP Adresin)
    *   **Proxy Status:** ✅ **Proxied (Turuncu Bulut)** (SSL ve Hız için şart).
4.  **CNAME Record** (Opsiyonel, `www` için):
    *   **Name:** `www`
    *   **Content:** `yeni-magaza.com`
    *   **Proxy Status:** ✅ **Proxied**.

### 2. Coolify (Sunucu & Domain Tanımlama)
*Sunucunun bu yeni gelen isteği karşılaması lazım.*

1.  **Coolify Paneline** gir (`http://72.61.162.60:8000` veya tanımlıysa `panel.buhar.co`).
2.  **Frontend (Next.js)** projesini bul (örneğin `hlw-frontend`).
3.  **Settings** (veya Domains) kısmına gel.
4.  **Domains** listesine yeni domaini ekle:
    *   `https://yeni-magaza.com,https://www.yeni-magaza.com`
    *   *(Virgülle ayırarak çoklu ekleyebilirsin).*
5.  **Save** ve ardından **Redeploy** butonuna bas.

### 3. Google Cloud Console (Giriş Sistemi)
*Eğer bu yeni mağazada da "Google ile Giriş" olacaksa, Google'ın bunu bilmesi lazım.*

1.  [Google Cloud Console](https://console.cloud.google.com/) -> **APIs & Services** -> **Credentials** sayfasına git.
2.  Mevcut **OAuth 2.0 Client ID** ayarına tıkla.
3.  **Authorized JavaScript origins** kısmına ekle:
    *   `https://yeni-magaza.com`
4.  **Authorized redirect URIs** kısmına ekle:
    *   `https://yeni-magaza.com/auth/callback` (Genelde frontend callback bu adrestir)
    *   *Not: Arka planda Supabase redirect yapacağı için asıl kritik olan Supabase ayarıdır, ama buraya eklemek iyidir.*
5.  **Kaydet.**

### 4. Supabase Auth (Redirect İzni)
*Supabase'in bu yeni domain'e güvenmesi lazım.*

1.  **Coolify** -> **Supabase Auth** servisine git.
2.  `Environment Variables` sekmesini aç.
3.  `GOTRUE_URI_ALLOW_LIST` (veya `ADDITIONAL_REDIRECT_URLS`) değişkenini bul.
4.  Sonuna virgül koyarak yeni domaini (wildcard ile) ekle:
    *   Mevcut: `http://localhost:**,https://*.buhar.co/**`
    *   Yeni Hali: `http://localhost:**,https://*.buhar.co/**,https://*.yeni-magaza.com/**`
5.  **Redeploy** (Sadece `supabase-auth` servisini yeniden başlatman yeterli).

### 5. Admin Paneli / Veritabanı (Mağaza Kaydı)
*Sistemin bu domaini tanıması ve ona özel ayarları bilmesi lazım.*

1.  **Admin Paneline** (`admin.buhar.co`) **Süper Admin** olarak gir.
2.  **Mağazalar** (Stores) menüsüne git -> **Yeni Mağaza Ekle**.
3.  Formu doldur:
    *   **Mağaza Adı:** Yeni Mağaza
    *   **Domain:** `yeni-magaza.com` (Buraya `https://` veya `www` yazma, sadece saf domain).
    *   **Slug:** `yeni-magaza` (Benzersiz kimlik).
4.  **Kaydet.**

**🎉 Tebrikler!** Artık `yeni-magaza.com` adresine girenler, o mağazanın logosunu, ürünlerini ve temasını görecekler.

---

## B. Acil Durum Senaryoları 🚨

### Senaryo 1: Ana Domain Değişirse (buhar.co -> baska-isim.com)
*Örnek: Marka değişikliği veya domain cezası.*

1.  **Coolify:**
    *   Bütün servislerde (Frontend, Admin, Supabase Kong, Supabase Studio) eski domaini sil, yenisini (`https://api.baska-isim.com`, `https://baska-isim.com`) yaz.
    *   Hepsini **Redeploy** et.
2.  **Frontend & Admin (.env):**
    *   Environment değişkenlerindeki `NEXT_PUBLIC_SUPABASE_URL` adreslerini yeni API adresiyle güncelle.
3.  **Supabase Auth:**
    *   `GOTRUE_SITE_URL` -> `https://api.baska-isim.com` yap.
    *   `GOTRUE_URI_ALLOW_LIST` -> Yeni domaini ekle (`https://*.baska-isim.com/**`).
4.  **Google Cloud Console:**
    *   Yeni domainleri "Authorized origins" ve "Redirect URIs" listesine ekle.

### Senaryo 2: Sunucu IP Değişirse (Hosting Taşıma)
*Örnek: Hostinger'dan AWS'ye geçiş.*

1.  **Yeni Sunucu Kurulumu:**
    *   Yeni sunucuya Docker ve Coolify kur.
2.  **Yedek Taşıma (Migration):**
    *   Eski sunucudan veritabanı yedeğini (`pg_dump`) al.
    *   Yeni sunucudaki Supabase'e geri yükle (`psql`).
    *   `storage` klasörünü (resimler) rsync ile taşı.
3.  **Cloudflare (DNS):**
    *   DNS ayarlarındaki eski IP'yi (`72.61.162.60`) sil, **Yeni IP** adresini yaz.
    *   Cloudflare Proxy (Turuncu Bulut) açık olduğu için, DNS yayılması **anında (1-2 dk)** gerçekleşir. Kullanıcılar kesinti hissetmez.

---

**⚠️ Önemli Not:** Her zaman `full_backup.sql` gibi bir veritabanı yedeğini bilgisayarında veya güvenli bir bulutta (S3/R2) sakla. Sunucu yansa bile SQL dosyası varsa her şey 15 dakikada geri gelir.

coolify frontend projelerine domainleri ekle örnek https://buhar.co,https://www.buhar.co,https://hlwlikit.com,https://www.hlwlikit.com