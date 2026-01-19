-- Add missing push_subscriptions table

CREATE TABLE IF NOT EXISTS public.push_subscriptions (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    user_id uuid,
    store_id uuid,
    endpoint text NOT NULL UNIQUE,
    p256dh text NOT NULL,
    auth text NOT NULL,
    user_agent text,
    created_at timestamp with time zone DEFAULT now(),
    last_used_at timestamp with time zone,
    CONSTRAINT push_subscriptions_pkey PRIMARY KEY (id)
);

-- RLS
ALTER TABLE public.push_subscriptions ENABLE ROW LEVEL SECURITY;

-- Service role full access
CREATE POLICY "Service full access" ON public.push_subscriptions FOR ALL USING (true);

-- Users can insert their own
CREATE POLICY "Users can insert own subscription" ON public.push_subscriptions FOR INSERT WITH CHECK (auth.uid() = user_id OR user_id IS NULL);

-- Users can delete their own (by endpoint)
CREATE POLICY "Users can delete own subscription" ON public.push_subscriptions FOR DELETE USING (auth.uid() = user_id OR user_id IS NULL);
