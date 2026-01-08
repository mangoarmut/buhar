-- In-App Notifications Table for Persistence (Inbox)
CREATE TABLE IF NOT EXISTS public.in_app_notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE, -- Specific target user
  store_id uuid REFERENCES public.stores(id) ON DELETE CASCADE, -- For store-wide notifications (optional logic)
  title text NOT NULL,
  body text NOT NULL,
  type text DEFAULT 'info', -- 'order', 'stock', 'system', 'message', 'support'
  is_read boolean DEFAULT false,
  data jsonb DEFAULT '{}'::jsonb, -- deep link data: {order_id: "...", type: "..."}
  created_at timestamptz DEFAULT now()
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_in_app_notifications_user_id ON public.in_app_notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_in_app_notifications_store_id ON public.in_app_notifications(store_id);
CREATE INDEX IF NOT EXISTS idx_in_app_notifications_is_read ON public.in_app_notifications(is_read);

-- Enable RLS
ALTER TABLE public.in_app_notifications ENABLE ROW LEVEL SECURITY;

-- Policies

-- 1. Users can view their own notifications
DROP POLICY IF EXISTS "Users can view their own notifications" ON public.in_app_notifications;
CREATE POLICY "Users can view their own notifications"
  ON public.in_app_notifications FOR SELECT
  USING (auth.uid() = user_id);

-- 2. Users can update (mark as read) their own notifications
DROP POLICY IF EXISTS "Users can update their own notifications" ON public.in_app_notifications;
CREATE POLICY "Users can update their own notifications"
  ON public.in_app_notifications FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- 3. Super Admins might need to see all (optional, but good for debugging)
DROP POLICY IF EXISTS "Super Admins can view all notifications" ON public.in_app_notifications;
CREATE POLICY "Super Admins can view all notifications"
  ON public.in_app_notifications FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'super_admin')
  );

-- 4. Insert Policy (Edge Functions usually use Service Role, bypassing RLS, but if needed:)
DROP POLICY IF EXISTS "Service Role can insert notifications" ON public.in_app_notifications;
CREATE POLICY "Service Role can insert notifications"
  ON public.in_app_notifications FOR INSERT
  WITH CHECK (true); -- Usually strictly handled by service key
