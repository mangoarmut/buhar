-- Create stock_change_requests table
CREATE TABLE IF NOT EXISTS stock_change_requests (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    product_id UUID REFERENCES products(id),
    warehouse_id UUID REFERENCES warehouses(id), -- Nullable if global stock
    variant_id UUID REFERENCES product_variants(id), -- Nullable if simple product
    requested_quantity INT NOT NULL, -- The NEW absolute quantity desired
    current_quantity INT NOT NULL, -- Snapshot at time of request
    reason TEXT,
    requester_id UUID REFERENCES auth.users(id) DEFAULT auth.uid(),
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    store_id UUID, -- For multi-tenant filtering (optional for now)
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE stock_change_requests ENABLE ROW LEVEL SECURITY;

-- Policies

-- 1. Requesters can see their own requests
DROP POLICY IF EXISTS "Users can view their own requests" ON stock_change_requests;
CREATE POLICY "Users can view their own requests" 
ON stock_change_requests FOR SELECT 
TO authenticated 
USING (auth.uid() = requester_id);

-- 2. Admins can view all requests
DROP POLICY IF EXISTS "Admins can view all requests" ON stock_change_requests;
CREATE POLICY "Admins can view all requests" 
ON stock_change_requests FOR SELECT 
TO authenticated 
USING (
  EXISTS (
    SELECT 1 FROM profiles 
    WHERE profiles.id = auth.uid() 
    AND profiles.role IN ('super_admin', 'store_admin')
  )
);

-- 3. Authenticated users (Editors) can insert requests
DROP POLICY IF EXISTS "Users can create requests" ON stock_change_requests;
CREATE POLICY "Users can create requests" 
ON stock_change_requests FOR INSERT 
TO authenticated 
WITH CHECK (auth.uid() = requester_id);

-- 4. Admins can update status (Approve/Reject)
DROP POLICY IF EXISTS "Admins can update requests" ON stock_change_requests;
CREATE POLICY "Admins can update requests" 
ON stock_change_requests FOR UPDATE 
TO authenticated 
USING (
  EXISTS (
    SELECT 1 FROM profiles 
    WHERE profiles.id = auth.uid() 
    AND profiles.role IN ('super_admin', 'store_admin')
  )
);
