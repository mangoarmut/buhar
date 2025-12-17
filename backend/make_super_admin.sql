-- 1. Ensure required columns exist (Fix for missing columns)
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS full_name TEXT;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS email TEXT;

-- 2. Insert or Update the User using Dynamic SQL
DO $$
BEGIN
    EXECUTE '
        INSERT INTO public.profiles (id, full_name, email, role, assigned_store_id) 
        VALUES (
            ''59e19e51-573c-4620-86e8-1b6f0f6fbd0b'', 
            ''Armut Mango'', 
            ''mangoarmut@gmail.com'', 
            ''super_admin'', 
            NULL
        ) 
        ON CONFLICT (id) DO UPDATE 
        SET 
            role = ''super_admin'',
            assigned_store_id = NULL,
            full_name = EXCLUDED.full_name,
            email = EXCLUDED.email;
    ';
END
$$;
