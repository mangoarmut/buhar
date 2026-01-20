Amaç

Bu klasör, platformun operasyonel ve mimari kurallarını tanımlar. Koddan bağımsız olarak; mimari kararlar, yetki sınırları ve çalışma prensipleri burada sabitlenir.

Nihai Mimari Karar

Her mağaza: ayrı Vercel Project + ayrı Supabase Project

Admin: tek Flutter Admin UI

Bağlantı: Flutter → SuperAdmin Backend → Mağaza Backend → Supabase

DB izolasyonu: RLS değil, proje seviyesi ayrım

Neden?

Limitlerin bölünmesi

İzolasyon ve güvenlik

Operasyonel sadelik

Ölçeklenebilirlik

Anti-Pattern’ler

Tek Supabase + multi-store

Flutter’ın Supabase key bilmesi

RLS ile mağaza ayırma

Tek Vercel + env hack# buhar
# buhar
# buhar
# buhar
