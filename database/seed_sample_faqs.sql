-- Insert sample FAQs for the main store (assuming store ID is known or inserting for all)
-- Ideally, this should be run by the user or admin after selecting their store ID.

-- Example for a specific store (replace STORE_ID with actual UUID)
-- INSERT INTO public.store_faqs (store_id, question, answer, display_order)
-- VALUES 
-- ('STORE_ID', 'Kargo kaç günde ulaşır?', 'Siparişleriniz aynı gün kargoya verilir. Teslimat süresi bulunduğunuz ile göre 1-3 iş günüdür.', 0),
-- ('STORE_ID', 'Kapıda ödeme var mı?', 'Evet, Aras Kargo güvencesiyle kapıda nakit veya kredi kartı ile ödeme yapabilirsiniz.', 1),
-- ('STORE_ID', 'Ürünler orijinal mi?', 'Tüm ürünlerimiz %100 orijinal ve kapalı kutudur. Sorgulama kodları ile orijinalliği teyit edebilirsiniz.', 2),
-- ('STORE_ID', 'İade ve değişim var mı?', 'Açılmamış ve jelatini bozulmamış ürünlerde 14 gün içinde değişim ve iade hakkınız saklıdır.', 3);
