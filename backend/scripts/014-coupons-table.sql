-- Coupons Table for Discount System

-- Drop existing table to ensure schema is correct (Fixes "column does not exist" errors)
DROP TABLE IF EXISTS coupons CASCADE;

CREATE TABLE coupons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code VARCHAR(50) NOT NULL UNIQUE,
  description TEXT,
  discount_type VARCHAR(20) NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_shipping')),
  discount_value DECIMAL(10,2) NOT NULL DEFAULT 0, -- Percentage or Amount
  min_purchase_amount DECIMAL(10,2), -- Minimum cart subtotal required
  max_discount_amount DECIMAL(10,2), -- Max discount for percentage types
  start_date TIMESTAMP WITH TIME ZONE DEFAULT now(),
  end_date TIMESTAMP WITH TIME ZONE,
  usage_limit INT, -- Total number of times this coupon can be used
  used_count INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- RLS Policies
ALTER TABLE coupons ENABLE ROW LEVEL SECURITY;

-- Admins can do everything
CREATE POLICY "Admins can manage coupons" ON coupons
  FOR ALL
  USING (true) -- In production, check for admin role
  WITH CHECK (true);

-- Customers can read active coupons (technically we verify via API, but for flexibility)
CREATE POLICY "Public read access for coupons" ON coupons
  FOR SELECT
  USING (true);

-- Trigger for updated_at
CREATE TRIGGER update_coupons_updated_at
  BEFORE UPDATE ON coupons
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Seed Data (Example Coupons)
INSERT INTO coupons (code, description, discount_type, discount_value, min_purchase_amount, is_active)
VALUES 
  ('MERHABA10', 'Yeni üyelere özel %10 indirim', 'percentage', 10, 0, true),
  ('YAZ2024', 'Yaz indirimi 50 TL', 'fixed_amount', 50, 500, true),
  ('KARGO0', 'Ücretsiz Kargo Fırsatı', 'free_shipping', 0, 300, true)
ON CONFLICT (code) DO NOTHING;

-- Add coupon columns to orders table
ALTER TABLE orders 
ADD COLUMN IF NOT EXISTS coupon_code VARCHAR(50),
ADD COLUMN IF NOT EXISTS discount_amount DECIMAL(10,2) DEFAULT 0;
