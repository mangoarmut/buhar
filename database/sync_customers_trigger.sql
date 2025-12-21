-- 1. Update the Trigger Function to Sync Customers
-- This ensures every NEW sign-up is automatically added to the 'customers' table.

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  -- 1. Create Profile (Existing Logic)
  INSERT INTO public.profiles (id, first_name, last_name, phone)
  VALUES (
    new.id,
    new.raw_user_meta_data->>'first_name',
    new.raw_user_meta_data->>'last_name',
    new.raw_user_meta_data->>'phone'
  );

  -- 2. Create Customer (New Logic)
  -- We use the SAME ID as the Auth ID (new.id) to keep them linked 1:1.
  -- Using ON CONFLICT DO NOTHING to prevent errors if they already exist (e.g. guest checkout with same email).
  INSERT INTO public.customers (
    id,
    email,
    first_name,
    last_name,
    phone,
    is_active
  )
  VALUES (
    new.id,
    new.email,
    new.raw_user_meta_data->>'first_name',
    new.raw_user_meta_data->>'last_name',
    new.raw_user_meta_data->>'phone',
    true
  )
  ON CONFLICT (email) DO UPDATE SET
    -- Optional: Link the existing customer record to this user if desired found by email
    -- For now, we prefer to keep the ID if possible, but email conflict prevents ID update easily.
    -- So we just update the metadata.
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name,
    phone = EXCLUDED.phone;

  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- 2. Backfill Existing Users (Run Once)
-- This takes all CURRENT registered users and puts them into the 'customers' table if they aren't there.

INSERT INTO public.customers (id, email, first_name, last_name, phone, is_active)
SELECT 
  id,
  email,
  raw_user_meta_data->>'first_name',
  raw_user_meta_data->>'last_name',
  raw_user_meta_data->>'phone',
  true
FROM auth.users
ON CONFLICT (email) DO NOTHING;

-- Done!
