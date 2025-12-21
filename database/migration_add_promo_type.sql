-- Add 'percentage_discount' to promotion_type enum
-- Safe way to add enum value if it doesn't exist

DO $$
BEGIN
    ALTER TYPE promotion_type ADD VALUE 'percentage_discount';
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;
