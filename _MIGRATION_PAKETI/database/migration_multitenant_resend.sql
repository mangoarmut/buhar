-- Add Resend columns to stores table
ALTER TABLE stores 
ADD COLUMN IF NOT EXISTS resend_api_key TEXT,
ADD COLUMN IF NOT EXISTS resend_from_email TEXT;

-- Populate HLW Likit Resend Keys
UPDATE stores
SET 
  resend_api_key = 're_Sj5KnmNu_JEZeovcsL1Nvy5i6d4g6UNFF',
  resend_from_email = 'bilgi@bildirim.hlwlikit.com'
WHERE slug = 'hlw';
