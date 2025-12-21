-- Add allowed_roles column to categories table
DO $$ BEGIN
    ALTER TABLE categories ADD COLUMN allowed_roles TEXT[] DEFAULT NULL;
EXCEPTION
    WHEN duplicate_column THEN null;
END $$;

-- Update RLS Policies

-- 1. Public Read Access:
-- Allow read if allowed_roles is NULL (public) OR empty
-- OR if the user has one of the allowed roles.
DROP POLICY IF EXISTS "Public can view categories" ON categories;

CREATE POLICY "Public can view categories" ON categories
    FOR SELECT
    TO anon, authenticated
    USING (
        allowed_roles IS NULL 
        OR allowed_roles = '{}'
        OR (
            auth.role() = 'authenticated' AND 
            EXISTS (
                SELECT 1 FROM profiles
                WHERE profiles.id = auth.uid()
                AND profiles.role::text = ANY(allowed_roles)
            )
        )
    );

-- 2. Admin Write Access (Unchanged, but ensuring safety)
DROP POLICY IF EXISTS "Admins can manage categories" ON categories;
CREATE POLICY "Admins can manage categories" ON categories
    FOR ALL
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('store_admin', 'super_admin')
        )
    );

-- Notify Postgrest to reload schema
NOTIFY pgrst, 'reload config';
