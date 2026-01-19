# Workflows

## Mağaza Oluşturma Akışı

1. Yeni Supabase projesi oluşturulur
2. Şema migrate edilir
3. ENV bilgileri Vercel’e girilir
4. Vercel uygulaması deploy edilir
5. Domain bağlanır (opsiyonel)

## Geliştirme Akışı

- Feature branch açılır
- Lokal test yapılır
- PR açılır
- Manual review
- Main branch merge
- Otomatik Vercel deploy

## Release Akışı

- DB değişikliği varsa migration
- ENV değişikliği kontrolü
- Admin UI backward compatibility kontrolü
- Canlıya alma

## Acil Durum (Fallback)

- Supabase down:
  - Yeni provider’a geçiş planı devreye girer
- Mail servisi down:
  - Sistem mail olmadan çalışmaya devam eder

