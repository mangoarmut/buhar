-- Super Admin Atama
UPDATE public.profiles
SET role = 'super_admin'
WHERE id = (SELECT id FROM auth.users WHERE email = 'mangoarmut@gmail.com');

-- Store Admin Atama
UPDATE public.profiles
SET role = 'store_admin'
WHERE id = (SELECT id FROM auth.users WHERE email = 'admin@hlwlikit.com');

-- Kontrol Etme (Çalıştırdıktan sonra sonucu görmek için)
SELECT auth.users.email, public.profiles.role, public.profiles.assigned_store_id 
FROM public.profiles 
JOIN auth.users ON profiles.id = auth.users.id
WHERE auth.users.email IN ('mangoarmut@gmail.com', 'admin@hlwlikit.com');
