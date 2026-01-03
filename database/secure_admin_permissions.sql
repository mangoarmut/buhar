-- 1. SECURE STORES ACCESS
-- Drop existing "Public read" which allowed everyone (including authenticated) to see everything
DROP POLICY IF EXISTS "Public read stores" ON stores;
DROP POLICY IF EXISTS "Super Admin full access stores" ON stores;

-- Allow Anon (Frontend) to see all stores (required for domain resolution)
-- But prevent Authenticated users from using this policy being "Public"
CREATE POLICY "Anon public read stores"
ON stores FOR SELECT TO anon
USING (true);

-- Super Admin: Full Access
CREATE POLICY "Super Admin full access stores"
ON stores TO authenticated
USING ( public.is_super_admin() );

-- Store Admin: Read ONLY their assigned store
CREATE POLICY "Store Admin read own store"
ON stores FOR SELECT TO authenticated
USING (
  (select role from profiles where id = auth.uid()) = 'store_admin'
  AND
  id = (select assigned_store_id from profiles where id = auth.uid())
);

-- 2. SECURE NOTIFICATIONS
-- Add store_id to notifications for segregation
ALTER TABLE admin_notifications ADD COLUMN IF NOT EXISTS store_id UUID REFERENCES stores(id);

-- Update Trigger for Orders to include store_id
CREATE OR REPLACE FUNCTION notify_admin_on_new_order()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO admin_notifications (title, message, type, store_id)
  VALUES (
    'Yeni Sipariş 🔔',
    '#' || NEW.order_number || ' numaralı yeni bir sipariş alındı.',
    'success',
    NEW.store_id -- Capture the store ID from the order
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Update RLS for Notifications
DROP POLICY IF EXISTS "Admins can view notifications" ON admin_notifications;
DROP POLICY IF EXISTS "Admins can update notifications" ON admin_notifications;

-- Super Admin sees ALL
CREATE POLICY "Super Admin view notifications"
ON admin_notifications FOR SELECT TO authenticated
USING ( public.is_super_admin() );

CREATE POLICY "Super Admin update notifications"
ON admin_notifications FOR UPDATE TO authenticated
USING ( public.is_super_admin() );

-- Store Admin sees OWN store notifications only
CREATE POLICY "Store Admin view notifications"
ON admin_notifications FOR SELECT TO authenticated
USING (
  (select role from profiles where id = auth.uid()) = 'store_admin'
  AND
  (store_id = (select assigned_store_id from profiles where id = auth.uid()) OR store_id IS NULL)
);

CREATE POLICY "Store Admin update notifications"
ON admin_notifications FOR UPDATE TO authenticated
USING (
  (select role from profiles where id = auth.uid()) = 'store_admin'
  AND
  (store_id = (select assigned_store_id from profiles where id = auth.uid()) OR store_id IS NULL)
);


-- 3. SECURE MESSAGES
-- Remove hardcoded email access (fix_admin_features.sql reset)
DROP POLICY IF EXISTS "Admins can view contact messages" ON contact_messages;
DROP POLICY IF EXISTS "Admins can delete contact messages" ON contact_messages;
DROP POLICY IF EXISTS "Admins can view messages" ON contact_messages;
DROP POLICY IF EXISTS "Admins can update messages" ON contact_messages;

-- Strict Policy: ONLY Super Admin sees messages (since we don't have store_id on messages yet)
-- If you want Store Admin to see messages, we need to add store_id to contact_messages first.
-- For now, respecting "restrict... super_admin tek" (others only their own).
-- Since messages are unassigned, they are "global" or need assignment.
-- Defaulting to Super Admin only.

CREATE POLICY "Super Admin manage messages"
ON contact_messages TO authenticated
USING ( public.is_super_admin() );

-- Cleanup: Remove previous "Admins can..." policies that might be lingering
DROP POLICY IF EXISTS "Admins can view contact messages" ON contact_messages;

