-- =====================================================
-- ADD SHIPPING & PAYMENT SETTINGS TO STORES TABLE
-- =====================================================

-- 1. Add new JSONB columns for shipping and payment settings
ALTER TABLE stores ADD COLUMN IF NOT EXISTS shipping_settings JSONB DEFAULT '{}';
ALTER TABLE stores ADD COLUMN IF NOT EXISTS payment_settings JSONB DEFAULT '{}';

-- 2. Update HLW Likit store with default settings
UPDATE stores SET 
  shipping_settings = jsonb_build_object(
    'free_shipping_threshold', 500,
    'default_shipping_cost', 49.90,
    'cod_fee', 10,
    'shipping_zones', jsonb_build_array(
      jsonb_build_object('zone', 'Türkiye', 'cost', 49.90, 'free_above', 500)
    )
  ),
  payment_settings = jsonb_build_object(
    'bank_transfer_enabled', true,
    'cod_enabled', true,
    'bank_accounts', jsonb_build_array(
      jsonb_build_object(
        'bank_name', 'Ziraat Bankası',
        'account_holder', 'HLW Likit',
        'iban', 'TR00 0000 0000 0000 0000 0000 00',
        'is_default', true
      )
    )
  ),
  contact_info = jsonb_build_object(
    'phone', '0555 555 55 55',
    'email', 'info@hlwlikit.com',
    'address', 'Karşıyaka, İzmir',
    'whatsapp', '905555555555'
  )
WHERE domain = 'hlwlikit.com';

-- 3. Verify the update
SELECT 
  name,
  shipping_settings,
  payment_settings,
  contact_info
FROM stores 
WHERE domain = 'hlwlikit.com';
