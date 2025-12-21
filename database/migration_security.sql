-- Create table for tracking login attempts
CREATE TABLE IF NOT EXISTS public.login_attempts (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    ip_address TEXT,
    email TEXT,
    attempt_count INT DEFAULT 0,
    last_attempt_at TIMESTAMPTZ DEFAULT now(),
    locked_until TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Enable RLS but allow public access via RPC (functions are security definer)
ALTER TABLE public.login_attempts ENABLE ROW LEVEL SECURITY;

-- Index for faster lookups
CREATE INDEX IF NOT EXISTS idx_login_attempts_ip_email ON public.login_attempts(ip_address, email);

-- Function to check if a user/IP is locked out
CREATE OR REPLACE FUNCTION public.check_login_lockout(p_ip TEXT, p_email TEXT)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_record RECORD;
    v_now TIMESTAMPTZ := now();
BEGIN
    SELECT * INTO v_record 
    FROM public.login_attempts 
    WHERE (ip_address = p_ip OR email = p_email)
    ORDER BY last_attempt_at DESC 
    LIMIT 1;

    IF v_record IS NULL THEN
        RETURN json_build_object('locked', false, 'message', 'OK');
    END IF;

    -- Check if currently locked
    IF v_record.locked_until IS NOT NULL AND v_record.locked_until > v_now THEN
        RETURN json_build_object(
            'locked', true, 
            'message', 'Çok fazla başarısız deneme. Lütfen daha sonra tekrar deneyin.',
            'until', v_record.locked_until
        );
    END IF;

    -- Not locked
    RETURN json_build_object('locked', false, 'message', 'OK', 'count', v_record.attempt_count);
END;
$$;

-- Function to record a login attempt (success or failure)
CREATE OR REPLACE FUNCTION public.record_login_attempt(p_ip TEXT, p_email TEXT, p_success BOOLEAN)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_record RECORD;
    v_now TIMESTAMPTZ := now();
    v_count INT := 0;
    v_lock_until TIMESTAMPTZ;
BEGIN
    -- Get last record
    SELECT * INTO v_record 
    FROM public.login_attempts 
    WHERE (ip_address = p_ip OR email = p_email)
    ORDER BY last_attempt_at DESC 
    LIMIT 1;

    IF v_record IS NOT NULL THEN
        -- Check if previous lock expired, if so verify if we should reset or keep counting?
        -- Strategy: If lock expired > 1 hour ago, reset count? 
        -- User Logic: 
        -- 5 fail -> 5 min lock
        -- Then expire. 
        -- Then if fail again -> ? (User said: "5 dk sonra 3 yanlış giren 30 dk")
        -- So we need to keep history of "recent locks" or just "attempt_count" that doesn't fully reset?
        
        -- Simplified Logic for "5 min then 3 wrong -> 30 min":
        -- If lock expired recently (within 1 hour), we keep the high attempt count?
        -- No, simpler is: 
        -- If success -> DELETE record or Reset count to 0.
        -- If fail -> Increment.
        
        IF v_record.locked_until IS NOT NULL AND v_record.locked_until < v_now THEN
             -- Lock expired.
             -- If it was a 5 min lock (count >= 5), now we allow attempts.
             -- But if they fail again, we want stricter penalty.
             v_count := v_record.attempt_count;
        ELSE
             v_count := v_record.attempt_count;
        END IF;
    END IF;

    IF p_success THEN
        -- Reset on success
        DELETE FROM public.login_attempts WHERE ip_address = p_ip OR email = p_email;
        RETURN json_build_object('success', true);
    ELSE
        -- Failure
        v_count := COALESCE(v_count, 0) + 1;
        
        -- Determine lock duration
        IF v_count >= 8 THEN
             -- 5 initial + 3 more = 8 -> 30 min lock
             v_lock_until := v_now + interval '30 minutes';
        ELSIF v_count >= 5 THEN
             -- 5 attempts -> 5 min lock
             -- But if we are already at 6, 7? 
             -- If we just came out of a 5 min lock (at count 5), and fail (count 6), should we lock again?
             -- User said: "5 dk sonra 3 yanlış giren". Which means valid attempts are allowed between?
             -- Actually, if they are unlocked, they have 3 attempts.
             -- So: at 5 -> lock 5m. 
             -- At 6 (fail) -> No lock? 
             -- At 7 (fail) -> No lock?
             -- At 8 (fail) -> Lock 30m.
             
             -- Wait, if v_count is 6, it means they failed once after 5-lock.
             -- If v_count is 5, they just hit the limit.
             
             IF v_count = 5 THEN
                 v_lock_until := v_now + interval '5 minutes';
             ELSIF v_count >= 8 THEN
                 v_lock_until := v_now + interval '30 minutes';
             END IF;
        END IF;

        -- Insert or Update
        IF v_record IS NOT NULL THEN
            UPDATE public.login_attempts 
            SET attempt_count = v_count, last_attempt_at = v_now, locked_until = COALESCE(v_lock_until, v_record.locked_until) -- Keep existing lock if any? No, usually we overwrite.
            WHERE id = v_record.id;
        ELSE
            INSERT INTO public.login_attempts (ip_address, email, attempt_count, last_attempt_at, locked_until)
            VALUES (p_ip, p_email, v_count, v_now, v_lock_until);
        END IF;
        
        RETURN json_build_object('success', false, 'count', v_count, 'locked_until', v_lock_until);
    END IF;
END;
$$;
