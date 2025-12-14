-- product_attributes tablosuna eksik sütunları ekle
-- Bu migration'ı Supabase SQL Editor'de çalıştırın

-- is_active sütunu ekle
ALTER TABLE product_attributes 
ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT true;

-- sort_order sütunu ekle (eğer yoksa)
ALTER TABLE product_attributes 
ADD COLUMN IF NOT EXISTS sort_order INT DEFAULT 0;

-- category_ids sütunu ekle (kategori bazlı filtreleme için)
ALTER TABLE product_attributes 
ADD COLUMN IF NOT EXISTS category_ids UUID[] DEFAULT NULL;

-- updated_at sütunu ekle (eğer yoksa)
ALTER TABLE product_attributes 
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT now();

-- Kontrol et
SELECT column_name, data_type, is_nullable, column_default 
FROM information_schema.columns 
WHERE table_name = 'product_attributes'
ORDER BY ordinal_position;
