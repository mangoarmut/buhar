-- Shipping Companies Table
CREATE TABLE IF NOT EXISTS public.shipping_companies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  tracking_url_pattern text, -- URL pattern to auto-link tracking number, e.g. https://tracker.com?q={0}
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- RLS
ALTER TABLE public.shipping_companies ENABLE ROW LEVEL SECURITY;

-- Policies: Public Read (for frontend), Admin Write
CREATE POLICY "Public read shipping companies" ON public.shipping_companies
FOR SELECT USING (true);

CREATE POLICY "Admin manage shipping companies" ON public.shipping_companies
FOR ALL USING (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND profiles.role IN ('super_admin', 'store_admin', 'editor')
  )
);

-- Insert Defaults
INSERT INTO public.shipping_companies (name, is_active)
VALUES 
  ('Yurtiçi Kargo', true),
  ('Aras Kargo', true),
  ('MNG Kargo', true),
  ('PTT Kargo', true),
  ('Sürat Kargo', true),
  ('UPS Kargo', true)
ON CONFLICT DO NOTHING; -- No unique constraint on name yet, but this is safe for initial run

SELECT 'Kargo firmaları tablosu oluşturuldu.' as result;
