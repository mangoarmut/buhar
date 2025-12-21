-- Add shipping details to orders table
ALTER TABLE orders 
ADD COLUMN IF NOT EXISTS shipping_company VARCHAR(100),
ADD COLUMN IF NOT EXISTS tracking_number VARCHAR(100);

-- Notify
SELECT 'Orders tablosuna kargo sütunları eklendi' as result;
