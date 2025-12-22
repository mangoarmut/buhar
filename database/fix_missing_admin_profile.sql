-- 1. Manually sync the missing user from auth.users to public.profiles
INSERT INTO public.profiles (id, email, first_name, last_name, role)
SELECT 
    id, 
    email, 
    'Buhar', -- Default First Name
    'Admin', -- Default Last Name
    'store_admin' -- Correct Role
FROM auth.users
WHERE email = 'admin@buhar.co'
AND NOT EXISTS (
    SELECT 1 FROM public.profiles WHERE profiles.id = auth.users.id
);

-- 2. Ensure the role and store assignment is correct (in case profile existed but was wrong)
UPDATE public.profiles
SET 
    role = 'store_admin',
    assigned_store_id = (SELECT id FROM stores WHERE slug = 'buhar'),
    first_name = COALESCE(first_name, 'Buhar'),
    last_name = COALESCE(last_name, 'Admin')
WHERE email = 'admin@buhar.co';

-- 3. Check Trigger Status (Optional debugging)
-- If this keeps happening, we might need to recreate the trigger.
-- But for now, let's fix the data.
