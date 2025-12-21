-- Add is_read column if it doesn't exist
ALTER TABLE contact_messages 
ADD COLUMN IF NOT EXISTS is_read BOOLEAN DEFAULT FALSE;

-- Add admin_reply column if it doesn't exist
ALTER TABLE contact_messages 
ADD COLUMN IF NOT EXISTS admin_reply TEXT;

-- Add replied_at column if it doesn't exist
ALTER TABLE contact_messages 
ADD COLUMN IF NOT EXISTS replied_at TIMESTAMPTZ;

-- Function to update replied_at automatically when admin_reply is set
CREATE OR REPLACE FUNCTION set_replied_at()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.admin_reply IS NOT NULL AND OLD.admin_reply IS NULL THEN
        NEW.replied_at = NOW();
        NEW.is_read = TRUE; -- Auto mark as read if replied
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for replied_at
DROP TRIGGER IF EXISTS trigger_set_replied_at ON contact_messages;
CREATE TRIGGER trigger_set_replied_at
    BEFORE UPDATE ON contact_messages
    FOR EACH ROW
    EXECUTE FUNCTION set_replied_at();

-- Update RLS to allow Admins to update (for read/reply)
-- Assuming 'contact_messages' already has RLS enabled.
-- We need to ensure policies allow SELECT and UPDATE for admins.

DROP POLICY IF EXISTS "Admins can view messages" ON contact_messages;
CREATE POLICY "Admins can view messages" ON contact_messages
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('super_admin', 'store_admin', 'editor', 'support')
        )
    );

DROP POLICY IF EXISTS "Admins can update messages" ON contact_messages;
CREATE POLICY "Admins can update messages" ON contact_messages
    FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('super_admin', 'store_admin', 'support')
        )
    );
