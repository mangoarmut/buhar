-- Add user_id to contact_messages to link authenticated users
ALTER TABLE contact_messages 
ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id);

-- Add is_read_by_user to track if customer viewed the admin reply
ALTER TABLE contact_messages 
ADD COLUMN IF NOT EXISTS is_read_by_user BOOLEAN DEFAULT FALSE;

-- Function to check flood control (rate limit)
CREATE OR REPLACE FUNCTION check_message_flood_control(p_user_id UUID, p_interval_seconds INT)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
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
        RETURN FALSE; -- Flood detected
    END IF;

    RETURN TRUE; -- Safe to send
END;
$$;
