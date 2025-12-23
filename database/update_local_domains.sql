-- Configure stores for local multi-site testing (Explicit Schema)
-- Updates the 'domain' column in the public schema

-- 1. Buhar.co -> buhar.localhost
UPDATE public.stores 
SET domain = 'buhar.localhost' 
WHERE domain = 'buhar.co' OR name ILIKE '%Buhar%';

-- 2. Hlwlikit -> hlw.localhost
UPDATE public.stores 
SET domain = 'hlw.localhost' 
WHERE domain = 'hlwlikit.com' OR name ILIKE '%Hlwlikit%';

-- Verify the changes
SELECT id, name, domain FROM public.stores;
