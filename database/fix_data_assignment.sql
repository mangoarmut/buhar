-- FIX DATA MISMATCH (Assign All Data to admin@hlwlikit.com's Store)

DO $$
DECLARE
  target_store_id UUID;
  my_admin_email TEXT := 'admin@hlwlikit.com'; -- The user's email from screenshot
BEGIN
  -- 1. Find the store assigned to this admin
  SELECT assigned_store_id INTO target_store_id 
  FROM public.profiles 
  WHERE email = my_admin_email OR id = (SELECT id FROM auth.users WHERE email = my_admin_email LIMIT 1);

  -- 2. If found, update EVERYTHING to belong to this store
  IF target_store_id IS NOT NULL THEN
    RAISE NOTICE 'Assigning data to Store ID: %', target_store_id;

    -- Orders
    UPDATE public.orders SET store_id = target_store_id;
    
    -- Products
    UPDATE public.products SET store_id = target_store_id;
    
    -- Customers
    UPDATE public.customers SET store_id = target_store_id;

    -- Messages
    UPDATE public.contact_messages SET store_id = target_store_id;

    -- Reviews
    UPDATE public.reviews SET store_id = target_store_id;
    
  ELSE
    RAISE NOTICE 'Store not found for email: %', my_admin_email;
  END IF;
END $$;
