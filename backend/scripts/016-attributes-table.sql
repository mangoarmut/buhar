-- Global Product Attributes (Dinamik Özellik Yönetimi)
-- Renk, Nikotin, Aroma, Coil, Beden gibi özellikleri admin'den yönetin

CREATE TABLE IF NOT EXISTS product_attributes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL, -- "Renk", "Nikotin Seviyesi", "Aroma"
  slug TEXT NOT NULL UNIQUE,
  display_type TEXT NOT NULL DEFAULT 'dropdown' CHECK (display_type IN ('dropdown', 'color', 'button')),
  -- Ön tanımlı değerler (admin'den düzenlenebilir)
  predefined_values JSONB DEFAULT '[]'::jsonb,
  -- Örnek: [{"value": "Kırmızı", "hex": "#ff0000"}, {"value": "18mg"}]
  sort_order INT DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- RLS
ALTER TABLE product_attributes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read access for attributes" ON product_attributes;
CREATE POLICY "Public read access for attributes" ON product_attributes
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Admins can manage attributes" ON product_attributes;
CREATE POLICY "Admins can manage attributes" ON product_attributes
  FOR ALL USING (true) WITH CHECK (true);

-- Trigger for updated_at
CREATE TRIGGER update_product_attributes_updated_at
  BEFORE UPDATE ON product_attributes
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();
