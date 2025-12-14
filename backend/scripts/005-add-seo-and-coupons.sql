-- SEO alanları ve kuponlar için migration
-- Bu script'i Supabase'de çalıştırın

-- Products tablosuna SEO alanları ekle
ALTER TABLE products 
ADD COLUMN IF NOT EXISTS seo_title VARCHAR(255),
ADD COLUMN IF NOT EXISTS seo_description TEXT;

-- Kuponlar tablosu
CREATE TABLE IF NOT EXISTS coupons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code VARCHAR(50) UNIQUE NOT NULL,
  type VARCHAR(20) NOT NULL CHECK (type IN ('percentage', 'fixed')),
  amount DECIMAL(10, 2) NOT NULL,
  min_order_amount DECIMAL(10, 2) DEFAULT 0,
  max_uses INTEGER DEFAULT NULL,
  usage_count INTEGER DEFAULT 0,
  expires_at TIMESTAMP WITH TIME ZONE,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Order items tablosuna cost_price ekle (kar hesabı için)
ALTER TABLE order_items 
ADD COLUMN IF NOT EXISTS cost_price DECIMAL(10, 2) DEFAULT 0;

-- Kuponlar için RLS
ALTER TABLE coupons ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Authenticated users can read coupons" ON coupons
  FOR SELECT TO authenticated USING (true);

CREATE POLICY "Authenticated users can insert coupons" ON coupons
  FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "Authenticated users can update coupons" ON coupons
  FOR UPDATE TO authenticated USING (true);

CREATE POLICY "Authenticated users can delete coupons" ON coupons
  FOR DELETE TO authenticated USING (true);

-- Örnek kuponlar
INSERT INTO coupons (code, type, amount, min_order_amount, is_active, expires_at) VALUES
  ('HOSGELDIN10', 'percentage', 10, 100, true, NOW() + INTERVAL '1 year'),
  ('YAZ50', 'fixed', 50, 200, true, NOW() + INTERVAL '3 months'),
  ('OZEL25', 'percentage', 25, 500, true, NOW() + INTERVAL '6 months')
ON CONFLICT (code) DO NOTHING;
