-- Add OneSignal columns to stores table
ALTER TABLE stores 
ADD COLUMN IF NOT EXISTS onesignal_app_id TEXT,
ADD COLUMN IF NOT EXISTS onesignal_api_key TEXT;

-- Populate default store (HLW Likit) with provided keys
-- This ensures no downtime for the main store
UPDATE stores
SET 
  onesignal_app_id = 'c29c8504-3322-4219-ba97-c8ab15615565',
  onesignal_api_key = 'os_v2_app_ykoikbbtejbbtouxzcvrkykvmw6tbqliad7eau462vxw6wvj4zevlid4twqwqndnbjrne2x3o4z7qfgv4mb34ndulnv3yihqvy2qhry'
WHERE slug = 'hlw';
