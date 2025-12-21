-- Fix security warnings by setting explicit search_path for SECURITY DEFINER functions

-- 1. Fix check_login_lockout
CREATE OR REPLACE FUNCTION check_login_lockout(p_email TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth -- Explicitly set search_path
AS $$
DECLARE
    attempts INT;
    last_attempt TIMESTAMP WITH TIME ZONE;
    lockout_duration INTERVAL;
    remaining_time INTERVAL;
BEGIN
    -- ... (body remains same, just updating signature)
    -- clean up old attempts first
    DELETE FROM login_attempts 
    WHERE attempt_time < NOW() - INTERVAL '1 hour';

    -- Count failed attempts in last 30 mins
    SELECT COUNT(*), MAX(attempt_time)
    INTO attempts, last_attempt
    FROM login_attempts
    WHERE email = p_email 
    AND success = FALSE
    AND attempt_time > NOW() - INTERVAL '30 minutes';

    -- Logic for lockout
    IF attempts >= 8 THEN
        lockout_duration := INTERVAL '30 minutes';
    ELSIF attempts >= 5 THEN
        lockout_duration := INTERVAL '5 minutes';
    ELSE
        RETURN jsonb_build_object('locked', false);
    END IF;

    remaining_time := (last_attempt + lockout_duration) - NOW();

    IF remaining_time > INTERVAL '0 seconds' THEN
        RETURN jsonb_build_object(
            'locked', true,
            'remaining_seconds', EXTRACT(EPOCH FROM remaining_time)
        );
    END IF;

    RETURN jsonb_build_object('locked', false);
END;
$$;

-- 2. Fix record_login_attempt
CREATE OR REPLACE FUNCTION record_login_attempt(p_email TEXT, p_success BOOLEAN, p_ip TEXT)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth -- Explicitly set search_path
AS $$
BEGIN
    INSERT INTO login_attempts (email, success, ip_address)
    VALUES (p_email, p_success, p_ip);
END;
$$;

-- 3. Fix check_message_flood_control
CREATE OR REPLACE FUNCTION check_message_flood_control(p_user_id UUID, p_interval_seconds INT)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth -- Explicitly set search_path
AS $$
DECLARE
    last_message_time TIMESTAMP WITH TIME ZONE;
BEGIN
    SELECT created_at INTO last_message_time
    FROM contact_messages
    WHERE user_id = p_user_id
    ORDER BY created_at DESC
    LIMIT 1;

    IF last_message_time IS NOT NULL AND 
       EXTRACT(EPOCH FROM (NOW() - last_message_time)) < p_interval_seconds THEN
        RETURN FALSE; 
    END IF;

    RETURN TRUE; 
END;
$$;
