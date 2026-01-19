# ADR-001: Store Isolation Strategy

## Durum
Onaylandı

## Karar
Her mağaza ayrı Supabase ve ayrı Vercel uygulaması kullanır.

## Gerekçe
- İzolasyon
- Limitlerin bağımsız olması
- Arıza durumunda zincirleme etki olmaması

## Alternatifler
- Tek Supabase (reddedildi)
- Tek Vercel app (reddedildi)

## Sonuç
Bakım kolay, ölçeklenebilir yapı.

