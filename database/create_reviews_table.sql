-- Create reviews table
CREATE TABLE IF NOT EXISTS reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    product_id UUID NOT NULL, -- Logical link to product, assuming products table exists or handled by app
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

-- Policies

-- Public can read active (approved) reviews
CREATE POLICY "Public read access for approved reviews" ON reviews
    FOR SELECT
    USING (status = 'approved');

-- Users can create their own reviews
CREATE POLICY "Users can create their own reviews" ON reviews
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can read their own reviews (even if pending/rejected)
CREATE POLICY "Users can read own reviews" ON reviews
    FOR SELECT
    USING (auth.uid() = user_id);

-- Admins can do everything
CREATE POLICY "Admins can do everything with reviews" ON reviews
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE profiles.id = auth.uid()
            AND profiles.role IN ('super_admin', 'store_admin', 'editor')
        )
    );

-- Trigger for updated_at
CREATE TRIGGER update_reviews_updated_at
    BEFORE UPDATE ON reviews
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
