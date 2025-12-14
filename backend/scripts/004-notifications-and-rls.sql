-- Bildirimler tablosu oluştur
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  message TEXT,
  type VARCHAR(50) DEFAULT 'info', -- info, success, warning, error
  is_read BOOLEAN DEFAULT false,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Index'ler
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON notifications(created_at DESC);

-- RLS (Row Level Security) politikalarını aktif et
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE shipments ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Products için RLS politikaları
CREATE POLICY "Herkes ürünleri okuyabilir" ON products FOR SELECT USING (true);
CREATE POLICY "Sadece auth kullanıcılar ürün ekleyebilir" ON products FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Sadece auth kullanıcılar ürün güncelleyebilir" ON products FOR UPDATE USING (auth.role() = 'authenticated');
CREATE POLICY "Sadece auth kullanıcılar ürün silebilir" ON products FOR DELETE USING (auth.role() = 'authenticated');

-- Categories için RLS politikaları
CREATE POLICY "Herkes kategorileri okuyabilir" ON categories FOR SELECT USING (true);
CREATE POLICY "Sadece auth kullanıcılar kategori ekleyebilir" ON categories FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Sadece auth kullanıcılar kategori güncelleyebilir" ON categories FOR UPDATE USING (auth.role() = 'authenticated');
CREATE POLICY "Sadece auth kullanıcılar kategori silebilir" ON categories FOR DELETE USING (auth.role() = 'authenticated');

-- Customers için RLS politikaları
CREATE POLICY "Auth kullanıcılar müşterileri okuyabilir" ON customers FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar müşteri ekleyebilir" ON customers FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar müşteri güncelleyebilir" ON customers FOR UPDATE USING (auth.role() = 'authenticated');

-- Orders için RLS politikaları
CREATE POLICY "Auth kullanıcılar siparişleri okuyabilir" ON orders FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar sipariş ekleyebilir" ON orders FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar sipariş güncelleyebilir" ON orders FOR UPDATE USING (auth.role() = 'authenticated');

-- Order Items için RLS politikaları
CREATE POLICY "Auth kullanıcılar sipariş kalemlerini okuyabilir" ON order_items FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar sipariş kalemi ekleyebilir" ON order_items FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar sipariş kalemi güncelleyebilir" ON order_items FOR UPDATE USING (auth.role() = 'authenticated');

-- Shipments için RLS politikaları
CREATE POLICY "Auth kullanıcılar kargoları okuyabilir" ON shipments FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar kargo ekleyebilir" ON shipments FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar kargo güncelleyebilir" ON shipments FOR UPDATE USING (auth.role() = 'authenticated');

-- Product Variants için RLS politikaları
CREATE POLICY "Herkes varyasyonları okuyabilir" ON product_variants FOR SELECT USING (true);
CREATE POLICY "Auth kullanıcılar varyasyon ekleyebilir" ON product_variants FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar varyasyon güncelleyebilir" ON product_variants FOR UPDATE USING (auth.role() = 'authenticated');
CREATE POLICY "Auth kullanıcılar varyasyon silebilir" ON product_variants FOR DELETE USING (auth.role() = 'authenticated');

-- Notifications için RLS politikaları
CREATE POLICY "Kullanıcılar kendi bildirimlerini okuyabilir" ON notifications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Kullanıcılar kendi bildirimlerini güncelleyebilir" ON notifications FOR UPDATE USING (auth.uid() = user_id);

-- Yeni sipariş geldiğinde bildirim oluştur (trigger function)
CREATE OR REPLACE FUNCTION create_order_notification()
RETURNS TRIGGER AS $$
DECLARE
  admin_user_id UUID;
BEGIN
  -- İlk admin kullanıcıyı bul (gerçek uygulamada tüm adminlere bildirim gönderilmeli)
  SELECT id INTO admin_user_id FROM auth.users LIMIT 1;
  
  IF admin_user_id IS NOT NULL THEN
    INSERT INTO notifications (title, message, type, user_id)
    VALUES (
      'Yeni Sipariş',
      'Yeni bir sipariş geldi: ' || NEW.order_number,
      'info',
      admin_user_id
    );
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger oluştur
DROP TRIGGER IF EXISTS order_notification_trigger ON orders;
CREATE TRIGGER order_notification_trigger
  AFTER INSERT ON orders
  FOR EACH ROW
  EXECUTE FUNCTION create_order_notification();

-- Örnek bildirimler ekle (test için)
INSERT INTO notifications (title, message, type, user_id)
SELECT 
  'Hoş Geldiniz',
  'E-ticaret admin panelinize hoş geldiniz!',
  'success',
  id
FROM auth.users
LIMIT 1;

INSERT INTO notifications (title, message, type, user_id)
SELECT 
  'Stok Uyarısı',
  '3 ürün stok seviyesi kritik seviyede',
  'warning',
  id
FROM auth.users
LIMIT 1;

INSERT INTO notifications (title, message, type, user_id)
SELECT 
  'Yeni Müşteri',
  'Sisteme yeni bir müşteri kaydı eklendi',
  'info',
  id
FROM auth.users
LIMIT 1;
