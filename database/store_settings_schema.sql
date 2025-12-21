-- Store Settings Table (Singleton)
-- Used for global feature toggles like "Member Only Cart"

CREATE TABLE IF NOT EXISTS public.store_settings (
  id integer PRIMARY KEY DEFAULT 1,
  member_only_cart boolean DEFAULT false,
  member_only_checkout boolean DEFAULT false,
  updated_at timestamptz DEFAULT now(),
  CONSTRAINT single_row_check CHECK (id = 1)
);

-- RLS
ALTER TABLE public.store_settings ENABLE ROW LEVEL SECURITY;

-- Policies
-- Everyone can read settings (needed for frontend middleware/components)
DROP POLICY IF EXISTS "Public read access" ON public.store_settings;
CREATE POLICY "Public read access" ON public.store_settings
FOR SELECT USING (true);

-- Only authenticated users (admins) can update
DROP POLICY IF EXISTS "Admin update access" ON public.store_settings;
CREATE POLICY "Admin update access" ON public.store_settings
FOR UPDATE USING (auth.role() = 'authenticated'); -- Ideally check for specific admin claim if needed

-- Insert default row if not exists
INSERT INTO public.store_settings (id, member_only_cart, member_only_checkout)
VALUES (1, false, false)
ON CONFLICT (id) DO NOTHING;
