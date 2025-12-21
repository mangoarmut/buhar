-- 1. Add avatar_url to customers
ALTER TABLE public.customers 
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- 2. Update handle_new_user to fetch avatar_url from metadata
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
  _first_name TEXT;
  _last_name TEXT;
  _full_name TEXT;
  _avatar_url TEXT;
  _phone TEXT;
BEGIN
  -- Extract Metadata
  _full_name := COALESCE(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name');
  _avatar_url := COALESCE(new.raw_user_meta_data->>'avatar_url', new.raw_user_meta_data->>'picture'); -- Google usually sends 'picture'
  _phone := new.raw_user_meta_data->>'phone';

  -- Extract Name Logic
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
  VALUES (new.id, _first_name, _last_name, _phone);

  -- 2. Create Customer
  INSERT INTO public.customers (id, email, first_name, last_name, phone, avatar_url, is_active)
  VALUES (new.id, new.email, _first_name, _last_name, _phone, _avatar_url, true)
  ON CONFLICT (email) DO UPDATE SET
    avatar_url = EXCLUDED.avatar_url, -- Update avatar if they re-sign up
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name;

  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. Backfill avatars for existing users
UPDATE public.customers c
SET avatar_url = COALESCE(u.raw_user_meta_data->>'avatar_url', u.raw_user_meta_data->>'picture')
FROM auth.users u
WHERE c.id = u.id 
  AND c.avatar_url IS NULL;

-- 4. Create Trigger to Sync Order Data to Customer
-- This will update the customer's phone and name from the order if they are authenticated.

CREATE OR REPLACE FUNCTION public.sync_order_to_customer()
RETURNS TRIGGER AS $$
BEGIN
  -- Only update if the order is linked to a user (customer_id or user_id)
  IF NEW.customer_id IS NOT NULL THEN
    UPDATE public.customers
    SET
      phone = COALESCE(NULLIF(NEW.customer_phone, ''), phone), -- Only update if new phone is not empty
      first_name = COALESCE(NULLIF(split_part(NEW.customer_name, ' ', 1), ''), first_name), -- Optional: update name? maybe safer to keep original? Let's keep original if exists.
      last_name = COALESCE(NULLIF(
          CASE 
            WHEN position(' ' in NEW.customer_name) > 0 
            THEN substring(NEW.customer_name from position(' ' in NEW.customer_name) + 1)
            ELSE '' 
          END, ''), last_name)
    WHERE id = NEW.customer_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Attach Trigger to Orders Table
DROP TRIGGER IF EXISTS trigger_sync_order_to_customer ON public.orders;
CREATE TRIGGER trigger_sync_order_to_customer
  AFTER INSERT ON public.orders
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_order_to_customer();
