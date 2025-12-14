-- Settings Tablosu
-- Mağaza ayarlarını key-value formatında saklar

CREATE TABLE IF NOT EXISTS settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key VARCHAR(100) UNIQUE NOT NULL,
  value JSONB NOT NULL,
  label VARCHAR(255),
  category VARCHAR(50) DEFAULT 'general',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS
ALTER TABLE settings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow all settings" ON settings FOR ALL USING (true);

-- Varsayılan ayarları ekle
INSERT INTO settings (key, value, label, category) VALUES
-- Kargo Ayarları
('shipping_free_limit', '{"amount": 500}', 'Ücretsiz Kargo Limiti (TL)', 'shipping'),
('shipping_default_fee', '{"amount": 49.9}', 'Varsayılan Kargo Ücreti (TL)', 'shipping'),
('cod_extra_fee', '{"amount": 10}', 'Kapıda Ödeme Ek Ücreti (TL)', 'payment'),

-- Teslimat Seçenekleri
('delivery_options', '{
  "courier": {"enabled": true, "label": "Kargo ile Gönderim"},
  "store_pickup": {"enabled": true, "label": "Mağazadan Teslim Al"}
}', 'Teslimat Seçenekleri', 'shipping'),

-- Banka Hesap Bilgileri
('bank_accounts', '[
  {"bank": "Ziraat Bankası", "iban": "TR00 0000 0000 0000 0000 0000 00", "name": "Buhar.co Ltd. Şti."},
  {"bank": "Garanti BBVA", "iban": "TR00 0000 0000 0000 0000 0000 00", "name": "Buhar.co Ltd. Şti."}
]', 'Banka Hesap Bilgileri', 'payment'),

-- Ödeme Yöntemleri
('payment_methods', '{
  "transfer": {"enabled": true, "label": "Havale/EFT"},
  "door": {"enabled": true, "label": "Kapıda Ödeme"}
}', 'Ödeme Yöntemleri', 'payment'),

-- Mağaza Bilgileri
('store_info', '{
  "name": "Buhar.co",
  "email": "info@buhar.co",
  "phone": "+90 555 123 4567",
  "address": "Örnek Mah. Test Sok. No:1",
  "city": "İstanbul",
  "working_hours": "Pazartesi-Cumartesi: 09:00-19:00"
}', 'Mağaza Bilgileri', 'store'),

-- SEO / Genel
('site_title', '{"value": "Buhar.co - Elektronik Sigara ve Likit"}', 'Site Başlığı', 'general'),
('site_description', '{"value": "Türkiye''nin en güvenilir elektronik sigara ve likit mağazası"}', 'Site Açıklaması', 'general')

ON CONFLICT (key) DO NOTHING;

SELECT 'Settings tablosu oluşturuldu!' as result;
