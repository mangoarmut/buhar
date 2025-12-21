# Yeni Mağaza/Domain Ekleme Rehberi

Bu rehber, sisteme yeni bir domain (örn: `buhar.co`) ve mağaza eklerken yapılması gereken işlemleri sırasıyla anlatır.

## 1. Domain ve Hosting (Vercel)
Önce domaini frontend projesine yönlendirmeliyiz.

1.  **Vercel Paneli**ne gidin.
2.  `hlwlikit-frontend` projesini seçin.
3.  **Settings > Domains** sekmesine gelin.
4.  Yeni domaini (örn: `buhar.co`) ekleyin.
5.  Vercel size DNS kayıtları (A Kaydı veya CNAME) verecektir.

## 2. DNS Ayarları (Cloudflare)
Domainin trafiğini ve e-posta güvenliğini yönetmek için Cloudflare kullanıyoruz.

1.  **Cloudflare Paneli**ne gidin.
2.  Domaini seçin (Yoksa "Add Site" ile ekleyin).
3.  **DNS** sekmesine gelin:
    *   **Vercel İçin:** Vercel'in verdiği A (76.76.21.21) veya CNAME (cname.vercel-dns.com) kaydını girin. "Proxy Status" genelde **Turuncu (Proxied)** olabilir ama SSL sorunu olursa Gri (DNS Only) yapıp Vercel'in SSL almasını bekleyin.

## 3. E-posta Kurulumu (Resend)
Sipariş onay e-postaları için.

1.  **Resend Paneli**ne gidin (resend.com).
2.  **Domains** sekmesinden "Add Domain" deyin (örn: `buhar.co` veya `bildirim.buhar.co`).
    *   *Öneri: Alt domain (bildirim.buhar.co) kullanmak bazen ana domainin kurumsal mail trafiğini (Google Workspace vb.) etkilememesi için daha güvenlidir.*
3.  Resend size **MX** ve **TXT** kayıtları verecektir.
4.  **Cloudflare DNS** sekmesine gidin ve bu kayıtları tek tek ekleyin.
5.  Resend panelinde "Verify DNS" butonuna basın (Verified olana kadar bekleyin).
6.  **API Keys** sekmesine gidin:
    *   "Create API Key" deyin.
    *   İsim: `Buhar.co Key`
    *   Permission: Sending access (veya Full).
    *   **🔑 BU ANAHTARI KOPYALAYIN** (Örn: `re_123...`).

## 4. Bildirim Kurulumu (OneSignal)
Sipariş bildirimleri ve pazarlama için.

1.  **OneSignal Paneli**ne gidin ve "New App/Website" oluşturun.
2.  Platform: **Web Push**.
3.  Site Setup:
    *   Site Name: Buhar.co
    *   Site URL: https://buhar.co
4.  Kurulum bitince **Settings > Keys & IDs** ekranına gidin.
5.  **🔑 APP ID** (UUID formatında) ve **🔑 API KEY** (Uzun şifre) bilgilerini kopyalayın.

## 5. Mağazayı Sisteme Tanımlama (Admin Panel)
Son adım, topladığımız anahtarları sisteme girmek.

1.  **HLW Admin Paneli**ne girin (Süper Admin olarak).
2.  **Mağazalar (Stores)** menüsüne gidin.
3.  "Yeni Mağaza Ekle" butonuna basın.
4.  Formu doldurun:
    *   **Mağaza Adı:** Buhar.co
    *   **Domain:** buhar.co
    *   **Slug:** buhar (URL'lerde kullanılacak kısa ad, Türkçe karakter yok).
5.  Mağaza oluştuktan sonra (veya veritabanından):
    *   **OneSignal App ID:** (4. adımdan aldığınız ID)
    *   **OneSignal API Key:** (4. adımdan aldığınız Key)
    *   **Resend API Key:** (3. adımdan aldığınız Key `re_...`)
    *   **Resend From Email:** `bilgi@buhar.co` (veya `siparis@bildirim.buhar.co` - Resend'de doğruladığınız domain olmalı).

✅ **İşlem Tamam!**
Artık `buhar.co` üzerinden gelen siparişler:
*   Buhar.co'nun OneSignal hesabına bildirim atacak.
*   Buhar.co'nun Resend hesabından e-posta gönderecek.
