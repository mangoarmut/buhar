-- Migration to populate Legal Policies for Buhar.co and HLW Likit

-- 1. DEFINE VARIABLES (Logic handles by WHERE clause)

-- ==========================================
-- PRIVACY POLICY (GİZLİLİK POLİTİKASI)
-- ==========================================
UPDATE stores 
SET policy_privacy = '# Gizlilik Politikası ve KVKK Aydınlatma Metni

**Son Güncelleme:** 08.01.2024

Buhar.co ve HLW Likit ("Şirket") olarak, kişisel verilerinizin güvenliği hususuna azami hassasiyet göstermekteyiz. 6698 sayılı Kişisel Verilerin Korunması Kanunu ("KVKK") uyarınca, kişisel verileriniz aşağıda açıklanan kapsamda işlenmektedir.

### 1. İşlenen Kişisel Veriler
Sitemiz üzerinden alışveriş yaparken veya üye olurken aşağıdaki verileriniz işlenebilir:
*   **Kimlik Bilgileri:** Ad, Soyad.
*   **İletişim Bilgileri:** Telefon numarası, E-posta adresi, Teslimat adresi.
*   **İşlem Güvenliği:** IP adresi, Giriş-Çıkış kayıtları, Şifre bilgileri (hashlenmiş olarak).
*   **Müşteri İşlem Bilgileri:** Sipariş geçmişi, Sepet bilgileri.

### 2. Kişisel Verilerin İşlenme Amacı
Kişisel verileriniz şu amaçlarla işlenmektedir:
*   Mesafeli Satış Sözleşmesi''nin ifası ve siparişlerin teslim edilmesi.
*   Fatura düzenlenmesi ve yasal yükümlülüklerin yerine getirilmesi.
*   Müşteri destek hizmetlerinin yürütülmesi (WhatsApp, E-posta destek).
*   Bilgi güvenliği süreçlerinin yürütülmesi.

### 3. Verilerin Aktarımı
Kişisel verileriniz, yasal zorunluluklar (Adli makamlar vb.) ve hizmetin ifası için gerekli olan iş ortaklarımız (Kargo firmaları, Ödeme altyapısı sağlayıcıları) dışında üçüncü kişilerle paylaşılmamaktadır.

### 4. Haklarınız
KVKK''nın 11. maddesi uyarınca; verilerinizin işlenip işlenmediğini öğrenme, düzeltme talep etme, silinmesini isteme ve kanuna aykırı işleme nedeniyle zararın giderilmesini talep etme hakkına sahipsiniz.

Talepleriniz için sitemizdeki iletişim kanalları üzerinden bize ulaşabilirsiniz.'
WHERE domain LIKE '%buhar.co%' OR domain LIKE '%hlwlikit.com%';

-- ==========================================
-- TERMS OF SERVICE (MESAFELİ SATIŞ SÖZLEŞMESİ)
-- ==========================================
UPDATE stores 
SET policy_terms = '# Mesafeli Satış Sözleşmesi

**MADDE 1 - TARAFLAR**

**SATICI:**
Ünvanı: Buhar.co / HLW Likit Sistemleri
E-posta: info@buhar.co

**ALICI:**
Siteden alışveriş yapan müşteri.

**MADDE 2 - KONU**
İşbu sözleşmenin konusu, ALICI''nın SATICI''ya ait internet sitesinden elektronik ortamda siparişini yaptığı aşağıda nitelikleri ve satış fiyatı belirtilen ürünün satışı ve teslimi ile ilgili olarak 6502 sayılı Tüketicinin Korunması Hakkında Kanun ve Mesafeli Sözleşmeler Yönetmeliği hükümleri gereğince tarafların hak ve yükümlülüklerinin saptanmasıdır.

**MADDE 3 - CAYMA HAKKI VE İSTİSNALARI**

**3.1.** ALICI, ürünün kendisine veya gösterdiği adresteki kişi/kuruluşa tesliminden itibaren 14 (on dört) gün içinde hiçbir gerekçe göstermeksizin cayma hakkını kullanabilir.

**3.2. CAYMA HAKKI KULLANILAMAYACAK ÜRÜNLER (Elektronik Sigara ve Likit Ürünleri Özelinde):**
Yönetmelik gereği; **ambalajı açılmış, denenmiş, koruyucu bandı sökülmüş** ürünlerde sağlık ve hijyen açısından uygun olmadığı için **CAYMA HAKKI KULLANILAMAZ.**
*   Likitler: Şişe kapağı açıldıktan sonra iade edilemez.
*   Cihazlar/Podlar: Kartuşu doldurulmuş, ağızlık kısmı kullanılmış ürünler iade edilemez.

**MADDE 4 - TESLİMAT**
Ürün, ALICI''nın sipariş formunda belirttiği adrese, anlaşmalı kargo şirketi veya "Motorlu Kurye" hizmeti seçildiyse kurye aracılığıyla teslim edilir. Teslimat süresi yasal 30 günlük süreyi aşamaz.

**MADDE 5 - GENEL HÜKÜMLER**
ALICI, internet sitesinde sözleşme konusu ürünün temel nitelikleri, satış fiyatı ve ödeme şekli ile teslimata ilişkin ön bilgileri okuyup bilgi sahibi olduğunu ve elektronik ortamda gerekli teyidi verdiğini beyan eder.

**MADDE 6 - YETKİLİ MAHKEME**
İşbu sözleşmenin uygulanmasında, Tüketici Hakem Heyetleri ile ALICI''nın veya SATICI''nın yerleşim yerindeki Tüketici Mahkemeleri yetkilidir.'
WHERE domain LIKE '%buhar.co%' OR domain LIKE '%hlwlikit.com%';
