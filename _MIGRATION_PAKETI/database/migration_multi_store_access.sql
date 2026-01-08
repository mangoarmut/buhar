-- Multi-Store Multi-Role Access System Migration
-- This migration adds support for:
-- 1. Store Owner role (can own multiple stores)
-- 2. Multi-store access for users
-- 3. Permission-based access control

-- Step 1: Add store_owner role to user_role enum
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_type t 
    JOIN pg_enum e ON t.oid = e.enumtypid  
    WHERE t.typname = 'user_role' AND e.enumlabel = 'store_owner'
  ) THEN
    ALTER TYPE user_role ADD VALUE 'store_owner';
  END IF;
END $$;

-- Step 2: Create user_store_access table for permission-based access
CREATE TABLE IF NOT EXISTS user_store_access (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  permissions JSONB DEFAULT '{
    "dashboard": true,
    "orders": true,
    "products": true,
    "customers": true,
    "warehouse": false,
    "stock": false,
    "settings": false,
    "users": false
  }'::jsonb,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, store_id)
);

-- Step 3: Create store_owners table for quick ownership lookup
CREATE TABLE IF NOT EXISTS store_owners (
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  store_id UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT NOW(),
  PRIMARY KEY (user_id, store_id)
);

-- Step 4: Create helper function to get user's accessible stores
CREATE OR REPLACE FUNCTION get_user_stores(p_user_id UUID)
RETURNS TABLE (
  store_id UUID,
  store_name TEXT,
  store_domain TEXT,
  permissions JSONB,
  is_owner BOOLEAN
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    s.id as store_id,
    s.name as store_name,
    s.domain as store_domain,
    COALESCE(usa.permissions, '{}'::jsonb) as permissions,
    EXISTS(SELECT 1 FROM store_owners so WHERE so.user_id = p_user_id AND so.store_id = s.id) as is_owner
  FROM stores s
  LEFT JOIN user_store_access usa ON usa.store_id = s.id AND usa.user_id = p_user_id
  LEFT JOIN profiles p ON p.id = p_user_id
  WHERE 
    -- Super admin sees all stores
    p.role = 'super_admin'
    -- Store owner sees their stores
    OR (p.role = 'store_owner' AND EXISTS (
      SELECT 1 FROM store_owners so 
      WHERE so.user_id = p_user_id AND so.store_id = s.id
    ))
    -- Store admin sees assigned stores
    OR EXISTS (
      SELECT 1 FROM user_store_access usa2
      WHERE usa2.user_id = p_user_id AND usa2.store_id = s.id
    )
    -- Fallback: assigned_store_id (legacy)
    OR s.id = p.assigned_store_id
  ORDER BY s.name;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 5: Create function to check user permission for a store
CREATE OR REPLACE FUNCTION check_user_permission(
  p_user_id UUID,
  p_store_id UUID,
  p_permission TEXT
)
RETURNS BOOLEAN AS $$
DECLARE
  v_role TEXT;
  v_permissions JSONB;
BEGIN
  -- Get user role
  SELECT role INTO v_role FROM profiles WHERE id = p_user_id;
  
  -- Super admin has all permissions
  IF v_role = 'super_admin' THEN
    RETURN TRUE;
  END IF;
  
  -- Store owner has all permissions for their stores
  IF v_role = 'store_owner' AND EXISTS (
    SELECT 1 FROM store_owners WHERE user_id = p_user_id AND store_id = p_store_id
  ) THEN
    RETURN TRUE;
  END IF;
  
  -- Check user_store_access permissions
  SELECT permissions INTO v_permissions 
  FROM user_store_access 
  WHERE user_id = p_user_id AND store_id = p_store_id;
  
  IF v_permissions IS NULL THEN
    RETURN FALSE;
  END IF;
  
  RETURN COALESCE((v_permissions->>p_permission)::boolean, FALSE);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 6: Add indexes for performance
CREATE INDEX IF NOT EXISTS idx_user_store_access_user_id ON user_store_access(user_id);
CREATE INDEX IF NOT EXISTS idx_user_store_access_store_id ON user_store_access(store_id);
CREATE INDEX IF NOT EXISTS idx_store_owners_user_id ON store_owners(user_id);
CREATE INDEX IF NOT EXISTS idx_store_owners_store_id ON store_owners(store_id);

-- Step 7: Enable RLS on new tables
ALTER TABLE user_store_access ENABLE ROW LEVEL SECURITY;
ALTER TABLE store_owners ENABLE ROW LEVEL SECURITY;

-- Step 8: Create RLS policies
-- user_store_access policies
DROP POLICY IF EXISTS "Users can view their own store access" ON user_store_access;
CREATE POLICY "Users can view their own store access"
  ON user_store_access FOR SELECT
  USING (
    auth.uid() = user_id 
    OR EXISTS (
      SELECT 1 FROM profiles 
      WHERE id = auth.uid() AND role = 'super_admin'
    )
  );

DROP POLICY IF EXISTS "Super admins can manage all store access" ON user_store_access;
CREATE POLICY "Super admins can manage all store access"
  ON user_store_access FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE id = auth.uid() AND role = 'super_admin'
    )
  );

-- store_owners policies
DROP POLICY IF EXISTS "Users can view their own store ownership" ON store_owners;
CREATE POLICY "Users can view their own store ownership"
  ON store_owners FOR SELECT
  USING (
    auth.uid() = user_id 
    OR EXISTS (
      SELECT 1 FROM profiles 
      WHERE id = auth.uid() AND role = 'super_admin'
    )
  );

DROP POLICY IF EXISTS "Super admins can manage all store ownership" ON store_owners;
CREATE POLICY "Super admins can manage all store ownership"
  ON store_owners FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM profiles 
      WHERE id = auth.uid() AND role = 'super_admin'
    )
  );

-- Step 9: Migrate existing data (optional)
-- Convert existing store_admin users to use user_store_access
INSERT INTO user_store_access (user_id, store_id, permissions)
SELECT 
  id as user_id,
  assigned_store_id as store_id,
  '{
    "dashboard": true,
    "orders": true,
    "products": true,
    "customers": true,
    "warehouse": true,
    "stock": true,
    "settings": true,
    "users": false
  }'::jsonb as permissions
FROM profiles
WHERE role = 'store_admin' 
  AND assigned_store_id IS NOT NULL
ON CONFLICT (user_id, store_id) DO NOTHING;

COMMENT ON TABLE user_store_access IS 'Defines which stores a user can access and their permissions for each store';
COMMENT ON TABLE store_owners IS 'Tracks store ownership for store_owner role users';
COMMENT ON FUNCTION get_user_stores IS 'Returns all stores accessible by a user with their permissions';
COMMENT ON FUNCTION check_user_permission IS 'Checks if a user has a specific permission for a store';
