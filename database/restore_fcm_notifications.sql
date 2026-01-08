-- ==========================================
-- RESTORE FCM PUSH NOTIFICATIONS (EDGE FUNCTION TRIGGER)
-- ==========================================

-- 1. Ensure pg_net extension is enabled
CREATE EXTENSION IF NOT EXISTS pg_net;

-- 2. Update the Trigger Function to call the Edge Function
CREATE OR REPLACE FUNCTION public.trigger_notify_users()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- We use the public API URL for the edge function
  -- Ensure 'FCM_SERVER_KEY' is set in Coolify (for the edge function to use)
  -- This PL/pgSQL function just makes the HTTP POST call.
  
  PERFORM net.http_post(
      url := 'https://api.buhar.co/functions/v1/notify-users',
      headers := '{"Content-Type": "application/json", "Authorization": "Bearer "}'::jsonb, -- Service role key not strictly needed if function handles auth, but good practice. For now leaving empty bearer or using anon key.
      -- Better: The Edge function should probably be public or protected. 
      -- Let's assume standard Supabase function protection.
      -- IMPORTANT: If your function demands a Service Role key, it must be provided here.
      -- For Coolify/Self-hosted, usually Functions are protected.
      
      body := jsonb_build_object(
          'type', TG_OP,
          'table', TG_TABLE_NAME,
          'record', row_to_json(NEW),
          'old_record', row_to_json(OLD)
      )
  );

  RETURN NEW;
END;
$$;

-- 3. Re-Attach Triggers

-- A. On Order Status Change (Notify Customer)
DROP TRIGGER IF EXISTS on_order_status_change ON public.orders;
CREATE TRIGGER on_order_status_change
AFTER UPDATE ON public.orders
FOR EACH ROW
WHEN (OLD.status IS DISTINCT FROM NEW.status)
EXECUTE FUNCTION public.trigger_notify_users();

-- B. On Admin Reply (Notify Customer)
DROP TRIGGER IF EXISTS on_message_reply ON public.contact_messages;
CREATE TRIGGER on_message_reply
AFTER UPDATE ON public.contact_messages
FOR EACH ROW
WHEN (OLD.admin_reply IS DISTINCT FROM NEW.admin_reply AND NEW.admin_reply IS NOT NULL)
EXECUTE FUNCTION public.trigger_notify_users();

-- C. On New Order (Notify Admin?)
-- Usually admins subscribe to a specific topic or user ID. 
-- For now, let's keep it simple: Status changes and Replies trigger push.

-- ==========================================
-- NOTE TO USER:
-- Ensure 'FCM_SERVER_KEY' is added to Coolify Environment Variables for the 'functions' service!
-- ==========================================
