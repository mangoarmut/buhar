-- Admin Notifications Table
-- Used for in-app notifications (bell icon)

CREATE TABLE IF NOT EXISTS public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  message text NOT NULL,
  type text DEFAULT 'info', -- info, warning, success, error
  is_read boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- RLS
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Policies
-- Admins can read all notifications
CREATE POLICY "Admins can read notifications" ON public.notifications
FOR SELECT USING (auth.role() = 'authenticated');

-- Admins can update (mark as read)
CREATE POLICY "Admins can update notifications" ON public.notifications
FOR UPDATE USING (auth.role() = 'authenticated');

-- Trigger to auto-create notification on new order (Optional but good)
-- (We will leave this for later or implementing via Edge Functions)
