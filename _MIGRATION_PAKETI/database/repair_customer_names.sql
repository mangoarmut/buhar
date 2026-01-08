-- 1. Fix Existing "null null" Customers
-- We update the customers table by pulling 'full_name' from auth.users and splitting it.

UPDATE public.customers c
SET
  first_name = COALESCE(
    c.first_name,
    split_part(u.raw_user_meta_data->>'full_name', ' ', 1),
    u.raw_user_meta_data->>'name' -- Fallback for Google sometimes
  ),
  last_name = COALESCE(
    c.last_name,
    CASE 
      WHEN position(' ' in (u.raw_user_meta_data->>'full_name')) > 0 
      THEN substring(u.raw_user_meta_data->>'full_name' from position(' ' in (u.raw_user_meta_data->>'full_name')) + 1)
      ELSE '' 
    END
  )
FROM auth.users u
WHERE c.id = u.id
  AND (c.first_name IS NULL OR c.last_name IS NULL);


-- 2. Update the Trigger for Future Signups to handle 'full_name'
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
  _first_name TEXT;
  _last_name TEXT;
  _full_name TEXT;
BEGIN
  -- Extract Name Logic
  _full_name := COALESCE(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name');
  
  -- Try to get direct first/last, otherwise split full_name
  _first_name := COALESCE(new.raw_user_meta_data->>'first_name', split_part(_full_name, ' ', 1));
  
  _last_name := COALESCE(
    new.raw_user_meta_data->>'last_name',
    CASE 
      WHEN position(' ' in _full_name) > 0 
      THEN substring(_full_name from position(' ' in _full_name) + 1)
      ELSE '' 
    END
  );

  -- 1. Create Profile
  INSERT INTO public.profiles (id, first_name, last_name, phone)
  VALUES (new.id, _first_name, _last_name, new.raw_user_meta_data->>'phone');

  -- 2. Create Customer
  INSERT INTO public.customers (id, email, first_name, last_name, phone, is_active)
  VALUES (new.id, new.email, _first_name, _last_name, new.raw_user_meta_data->>'phone', true)
  ON CONFLICT (email) DO NOTHING;

  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
