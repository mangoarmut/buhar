-- Supabase Realtime için notifications tablosunu etkinleştir
-- Bu scripti Supabase Dashboard > SQL Editor'de çalıştırın

-- Realtime yayınını etkinleştir
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;

-- RLS politikasını güncelle - tüm bildirimler okunabilir olsun (admin panel için)
DROP POLICY IF EXISTS "Kullanıcılar kendi bildirimlerini okuyabilir" ON notifications;
DROP POLICY IF EXISTS "Kullanıcılar kendi bildirimlerini güncelleyebilir" ON notifications;

-- Yeni politikalar: Auth kullanıcılar tüm bildirimleri yönetebilir
CREATE POLICY "Auth kullanıcılar bildirimleri okuyabilir"
ON notifications FOR SELECT
TO authenticated
USING (true);

CREATE POLICY "Auth kullanıcılar bildirimleri güncelleyebilir"
ON notifications FOR UPDATE
TO authenticated
USING (true);

CREATE POLICY "Auth kullanıcılar bildirim ekleyebilir"
ON notifications FOR INSERT
TO authenticated
WITH CHECK (true);

CREATE POLICY "Auth kullanıcılar bildirim silebilir"
ON notifications FOR DELETE
TO authenticated
USING (true);

-- Test bildirimi ekle
INSERT INTO notifications (title, message, type, is_read)
VALUES 
  ('Yeni Sipariş!', 'Sipariş #1001 oluşturuldu. Toplam: 450 TL', 'order', false),
  ('Stok Uyarısı', 'iPhone 15 Pro ürününün stoğu 5 adede düştü.', 'stock', false),
  ('Yeni Müşteri', 'Ahmet Yılmaz sisteme kayıt oldu.', 'customer', true);
