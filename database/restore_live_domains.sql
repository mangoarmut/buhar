-- RESTORE LIVE DOMAINS (Use this if www.buhar.co is broken)
-- This reverts the domain names back to the production values.

-- 1. Restore buhar.co
UPDATE public.stores 
SET domain = 'buhar.co' 
WHERE domain = 'buhar.localhost' OR name ILIKE '%Buhar%';

-- 2. Restore hlwlikit.com
UPDATE public.stores 
SET domain = 'hlwlikit.com' 
WHERE domain = 'hlw.localhost' OR name ILIKE '%Hlwlikit%';

-- Verify
SELECT id, name, domain FROM public.stores;
