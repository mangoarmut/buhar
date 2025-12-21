-- Enable pgcrypto extension to generate password hashes
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Update password for the Super Admin (mangoarmut@gmail.com)
-- New Password: 123456
UPDATE auth.users
SET encrypted_password = crypt('123456', gen_salt('bf'))
WHERE email = 'mangoarmut@gmail.com';

-- Verify the update (Optional, returns the updated row)
SELECT id, email, updated_at FROM auth.users WHERE email = 'mangoarmut@gmail.com';
