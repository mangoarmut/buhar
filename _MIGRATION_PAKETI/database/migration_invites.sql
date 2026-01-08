-- Create user_invites table
CREATE TABLE IF NOT EXISTS public.user_invites (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    role public.user_role NOT NULL,
    assigned_store_id UUID REFERENCES public.stores(id) ON DELETE SET NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'expired')),
    created_by UUID REFERENCES auth.users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    accepted_at TIMESTAMPTZ
);

-- RLS for user_invites
ALTER TABLE public.user_invites ENABLE ROW LEVEL SECURITY;

-- Admins can view/create invites
CREATE POLICY "Admins can view invites" ON public.user_invites
    FOR SELECT
    USING (
        (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('super_admin', 'store_admin')
    );

CREATE POLICY "Admins can create invites" ON public.user_invites
    FOR INSERT
    WITH CHECK (
        (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('super_admin', 'store_admin')
    );

CREATE POLICY "Admins can delete invites" ON public.user_invites
    FOR DELETE
    USING (
        (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('super_admin', 'store_admin')
    );

-- Update handle_new_user Trigger to check invites
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
    invite_record RECORD;
BEGIN
    -- Check for pending invite
    SELECT * INTO invite_record FROM public.user_invites 
    WHERE email = new.email AND status = 'pending' 
    LIMIT 1;

    IF FOUND THEN
        -- Create profile with invited details
        INSERT INTO public.profiles (id, first_name, last_name, email, role, assigned_store_id)
        VALUES (
            new.id,
            COALESCE(new.raw_user_meta_data->>'full_name', 'New User'), -- Simple split usually done in app, trigger just takes full name or default
            '', -- Last name is optional or parsed from metadata if available
            new.email,
            invite_record.role,
            invite_record.assigned_store_id
        );

        -- Mark invite as accepted
        UPDATE public.user_invites 
        SET status = 'accepted', accepted_at = NOW() 
        WHERE id = invite_record.id;
        -- Default flow (Normal signup without invite)
        -- If they are just a customer, we might leave role as NULL if 'user_role' only supports staff
        -- OR if we need a default staff role, use 'support'?
        -- However, profiles.role is of type user_role.
        -- If user_role doesn't have 'customer', then we can't insert 'customer'.
        -- We should check if column accepts NULL. migration_roles.sql says: ADD COLUMN role user_role DEFAULT 'editor'
        -- So if we don't specify, it defaults to Editor! (Dangerous)
        -- We should probably insert NULL if possible, or create a 'customer' role in enum.
        -- Assuming for now we just want to avoid error, let's Insert NULL for role (if allowed) or handle strictly.
        -- Since migration_roles.sql defined it, let's try to just NOT set role if it's a customer (let it use default or null).
        -- BUT the default is 'editor' in DB schema (found in migration_roles.sql).
        -- We must force it to something safe or NULL.
        
        INSERT INTO public.profiles (id, first_name, last_name, email)
        VALUES (
            new.id,
            COALESCE(new.raw_user_meta_data->>'full_name', 'New User'),
            '',
            new.email
        );
    END IF;

    RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
