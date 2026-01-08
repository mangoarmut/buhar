-- 1. Add avatar_url to CUSTOMERS table (since it's a table, not a view)
ALTER TABLE customers 
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- 2. Add avatar_url to PROFILES table (for completeness)
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- 3. Update the trigger function to capture Google profile photo AND sync to Customers
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
  google_avatar TEXT;
  full_name TEXT;
BEGIN
  -- Extract variables
  google_avatar := COALESCE(new.raw_user_meta_data->>'picture', new.raw_user_meta_data->>'avatar_url');
  full_name := COALESCE(new.raw_user_meta_data->>'full_name', (new.raw_user_meta_data->>'first_name' || ' ' || new.raw_user_meta_data->>'last_name'));

  -- 1. Insert into Profiles (Linked to Auth ID)
  INSERT INTO public.profiles (id, first_name, last_name, phone, avatar_url)
  VALUES (
    new.id,
    new.raw_user_meta_data->>'first_name',
    new.raw_user_meta_data->>'last_name',
    new.raw_user_meta_data->>'phone',
    google_avatar
  )
  ON CONFLICT (id) DO UPDATE SET avatar_url = EXCLUDED.avatar_url;

  -- 2. Upsert into Customers (Synced by Email)
  -- This ensures Google Users appear in the Customers List
  INSERT INTO public.customers (email, first_name, last_name, avatar_url, created_at, updated_at)
  VALUES (
    new.email,
    new.raw_user_meta_data->>'first_name',
    new.raw_user_meta_data->>'last_name',
    google_avatar,
    now(),
    now()
  )
  ON CONFLICT (email) DO UPDATE SET 
    avatar_url = EXCLUDED.avatar_url,
    updated_at = now();

  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 4. Sync existing Profiles/Auth to Customers (Backfill)
-- Note: This attempts to update customers who have matching emails in Profiles
UPDATE customers c
SET avatar_url = p.avatar_url
FROM profiles p
JOIN auth.users u ON p.id = u.id
WHERE c.email = u.email AND p.avatar_url IS NOT NULL;

SELECT 'Google Profil Fotoları Kurulumu Tamamlandı (Tablo Modu)' as result;
