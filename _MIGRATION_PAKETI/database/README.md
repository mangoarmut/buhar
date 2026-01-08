# Hlwlikit Database Setup (Standalone)

Bu klasör, Hlwlikit E-Ticaret altyapısını **kendi Supabase projenizde** (Multi-tenant sistemden bağımsız olarak) kurmanız için gereken tüm veritabanı şemalarını ve migration dosyalarını içerir.

## Kurulum Adımları

1.  **Supabase Projesi Oluşturun**: [database.new](https://database.new) adresinden yeni bir proje açın.
2.  **SQL Editörünü Açın**: Supabase panelindeki SQL Editor sekmesine gidin.
3.  **Dosyaları Sırasıyla Çalıştırın**: Aşağıdaki dosyaları sırasıyla kopyayıp çalıştırın (Run). Hata alırsanız panik yapmayın, bazıları zaten var olan tabloları düzeltmek içindir.

### 1. Temel Şema ve Tablolar
*   `migration_multitenant.sql`: Ana tabloları (products, orders vb.) ve fonksiyonları oluşturur.
*   `create_promotions_table.sql`: Kampanya sistemini kurar.
*   `create_reviews_table.sql`: Yorum sistemini ekler.
*   `create_store_settings_table.sql`: Mağaza ayarları tablosunu ekler.
*   `notifications_schema.sql`: Bildirim sistemini ekler.
*   `shipping_companies_schema.sql`: Kargo firmaları yapısını ekler.

### 2. Düzeltmeler ve İyileştirmeler (Fixes)
Bu dosyalar, geliştirme sürecinde tespit edilen eksikleri giderir. Kesinlikle çalıştırın.
*   `fix_missing_tables_and_columns.sql`: Eksik sütunları ve tabloları tamamlar (CRITICAL).
*   `fix_orders_rls_for_flutter.sql`: Admin panelin siparişleri görebilmesini sağlar (CRITICAL).
*   `migration_category_access.sql`: Kategori bazlı yetkilendirme sistemi.
*   `fix_schema_and_link.sql`: İlişkilerin (Foreign Keys) doğru kurulduğundan emin olur.

### 3. Kullanıcı Yetkileri (Auth & Roles)
*   `migration_roles.sql`: Kullanıcı rolleri ve triggerları.
*   `migration_policies.sql`: RLS (Row Level Security) güvenlik politikaları.
*   `make_super_admin.sql`: İlk admin kullanıcınızı yetkilendirmek için bu dosyanın içindeki `user_id` kısmını kendi ID'nizle değiştirip çalıştırın.

## Frontend ve Admin Bağlantısı

Veritabanı kurulduktan sonra `.env` dosyalarınıza **kendi proje bilgilerinizi** girmeniz yeterlidir.

**Frontend (.env.local):**
```bash
NEXT_PUBLIC_SUPABASE_URL=https://sizin-proje-id.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=sizin-anon-key
```

**Admin Flutter (dart-define veya .env):**
```bash
SUPABASE_URL=https://sizin-proje-id.supabase.co
SUPABASE_ANON_KEY=sizin-anon-key
```

Bu kadar! Artık sisteminiz tamamen size özel ve bağımsız çalışacak. 🚀
