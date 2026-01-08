-- Add a verified FCM column or ensure we can store it in the JSONB.
-- To keep it clean, let's add a specific 'token' column for FCM, 
-- or we can just treat the 'subscription' column as flexible.
-- Method A: Add 'fcm_token' column (Cleaner for querying)
-- Method B: Store { "token": "..." } in 'subscription' JSONB.

-- Let's go with Method A for explicit support, but keep it optional to not break legacy Web Push if any.

ALTER TABLE public.push_subscriptions 
ADD COLUMN IF NOT EXISTS fcm_token text,
ADD COLUMN IF NOT EXISTS platform text DEFAULT 'web'; -- android, ios, web

-- Allow user_id to be nullable if we want to store anonymous tokens? 
-- No, for now let's keep it strict to logged in users as per user request (orders).

-- Add index for faster lookups
CREATE INDEX IF NOT EXISTS idx_push_subscriptions_user_id ON public.push_subscriptions(user_id);
CREATE INDEX IF NOT EXISTS idx_push_subscriptions_fcm_token ON public.push_subscriptions(fcm_token);
