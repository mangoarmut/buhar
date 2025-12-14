-- Attribute'lara kategori bağlantısı ekle
-- Bu sayede her attribute sadece ilgili kategorilerdeki ürünlerde görünür

-- category_ids sütunu ekle (null = tüm kategorilerde görünür)
ALTER TABLE product_attributes 
ADD COLUMN IF NOT EXISTS category_ids UUID[] DEFAULT NULL;

-- Örnek güncelleme: Nikotin ve Aroma sadece Liquid kategorisinde görünsün
-- UPDATE product_attributes SET category_ids = ARRAY['liquid-kategori-id-buraya']::uuid[] WHERE slug = 'nikotin';
-- UPDATE product_attributes SET category_ids = ARRAY['liquid-kategori-id-buraya']::uuid[] WHERE slug = 'aroma';

-- Renk tüm kategorilerde görünsün (category_ids = NULL)
-- UPDATE product_attributes SET category_ids = NULL WHERE slug = 'renk';

COMMENT ON COLUMN product_attributes.category_ids IS 'Attribute hangi kategorilerde görünür. NULL = tüm kategorilerde görünür.';

SELECT 'Attribute category filter migration complete!' as result;
