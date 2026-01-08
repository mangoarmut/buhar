-- Function to automatically assign role and store based on email domain
CREATE OR REPLACE FUNCTION public.handle_new_user_role()
RETURNS TRIGGER AS $$
DECLARE
  v_store_id UUID;
  v_email_domain TEXT;
BEGIN
  -- Extract domain from email (e.g., 'admin@buhar.co' -> 'buhar.co')
  v_email_domain := substring(NEW.email from position('@' in NEW.email) + 1);

  -- Check if this domain matches a Store's domain
  SELECT id INTO v_store_id
  FROM public.stores
  WHERE domain = v_email_domain OR domain = 'www.' || v_email_domain
  LIMIT 1;

  -- If a matching store is found, make them Store Admin
  IF v_store_id IS NOT NULL THEN
    UPDATE public.profiles
    SET 
      role = 'store_admin',
      assigned_store_id = v_store_id
    WHERE id = NEW.id;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger: Runs AFTER a row is inserted into public.profiles
-- Note: profiles are inserted via handle_new_user trigger on auth.users, 
-- so we trigger this after that insert happens.
DROP TRIGGER IF EXISTS on_profile_created_auto_role ON public.profiles;

CREATE TRIGGER on_profile_created_auto_role
  AFTER INSERT ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user_role();
