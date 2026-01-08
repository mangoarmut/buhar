-- 1. Add avatar_url to profiles table
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- 2. Update the trigger function to capture Google profile photo
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, first_name, last_name, phone, avatar_url)
  VALUES (
    new.id,
    new.raw_user_meta_data->>'first_name',
    new.raw_user_meta_data->>'last_name',
    new.raw_user_meta_data->>'phone',
    -- Google usually sends 'picture' or 'avatar_url'
    COALESCE(new.raw_user_meta_data->>'picture', new.raw_user_meta_data->>'avatar_url')
  );
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. Re-create Customers View to include avatar_url and Aggregated Stats
-- This view satisfies the Customer model in Flutter
CREATE OR REPLACE VIEW customers AS
SELECT 
  p.id,
  p.first_name,
  p.last_name,
  u.email,
  p.phone,
  p.avatar_url, -- NEW: Include avatar in the view
  p.created_at,
  p.updated_at,
  -- Address data (if stored in profiles or mocking null for now)
  jsonb_build_object('city', p.city, 'address', p.address) as billing_address,
  jsonb_build_object('city', p.city, 'address', p.address) as shipping_address,
  -- Aggregated Stats from Orders
  COALESCE(count(o.id), 0) as total_orders,
  COALESCE(sum(o.total_amount), 0) as total_spent,
  -- Active status (check if user is not deleted/banned, using auth.users or profiles logic)
  true as is_active -- Default true for now
FROM profiles p
JOIN auth.users u ON p.id = u.id
LEFT JOIN orders o ON p.id = o.user_id
GROUP BY p.id, u.email;

-- 4. Grant access to admin roles
GRANT SELECT ON customers TO authenticated;
-- Adjust RLS or specific grants if needed (usually Views use owner's permissions or underlying tables' RLS)
