-- Fix Admin Messages & Notifications

-- 1. Ensure contact_messages is accessible
ALTER TABLE contact_messages ENABLE ROW LEVEL SECURITY;

-- Allow admins to read all messages
CREATE POLICY "Admins can view contact messages" ON contact_messages
  FOR SELECT TO authenticated
  USING ( 
    auth.jwt() ->> 'email' IN ('admin@hlwlikit.com', 'mangoarmut@gmail.com')
    OR (select role from profiles where id = auth.uid()) IN ('super_admin', 'store_admin')
  );

-- Allow admins to delete messages
DROP POLICY IF EXISTS "Admins can delete contact messages" ON contact_messages;
CREATE POLICY "Admins can delete contact messages" ON contact_messages
  FOR DELETE TO authenticated
  USING ( 
    auth.jwt() ->> 'email' IN ('admin@hlwlikit.com', 'mangoarmut@gmail.com')
    OR (select role from profiles where id = auth.uid()) IN ('super_admin', 'store_admin')
  );

-- 2. Create Admin Notifications Table
CREATE TABLE IF NOT EXISTS admin_notifications (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  type TEXT DEFAULT 'info', -- success, warning, error, info
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS for Notifications
ALTER TABLE admin_notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Admins can view notifications" ON admin_notifications;
CREATE POLICY "Admins can view notifications" ON admin_notifications
  FOR SELECT TO authenticated
  USING ( 
    auth.jwt() ->> 'email' IN ('admin@hlwlikit.com', 'mangoarmut@gmail.com')
    OR (select role from profiles where id = auth.uid()) IN ('super_admin', 'store_admin')
  );

DROP POLICY IF EXISTS "Admins can update notifications" ON admin_notifications;
CREATE POLICY "Admins can update notifications" ON admin_notifications
  FOR UPDATE TO authenticated
  USING ( 
    auth.jwt() ->> 'email' IN ('admin@hlwlikit.com', 'mangoarmut@gmail.com')
    OR (select role from profiles where id = auth.uid()) IN ('super_admin', 'store_admin')
  );

-- 3. Trigger: Auto-notify on New Order
CREATE OR REPLACE FUNCTION notify_admin_on_new_order()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO admin_notifications (title, message, type)
  VALUES (
    'Yeni Sipariş 🔔',
    '#' || NEW.order_number || ' numaralı yeni bir sipariş alındı.',
    'success'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_new_order_notify_admin ON orders;
CREATE TRIGGER on_new_order_notify_admin
  AFTER INSERT ON orders
  FOR EACH ROW EXECUTE FUNCTION notify_admin_on_new_order();

-- 4. Trigger: Auto-notify on New Message
CREATE OR REPLACE FUNCTION notify_admin_on_new_message()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO admin_notifications (title, message, type)
  VALUES (
    'Yeni Mesaj ✉️',
    NEW.name || ' size yeni bir mesaj gönderdi.',
    'info'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_new_message_notify_admin ON contact_messages;
CREATE TRIGGER on_new_message_notify_admin
  AFTER INSERT ON contact_messages
  FOR EACH ROW EXECUTE FUNCTION notify_admin_on_new_message();
