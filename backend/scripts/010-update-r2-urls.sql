-- R2 URL Güncelleme Script'i
-- Local path'leri R2 URL'lerine çevirir

-- R2 base URL'inizi buraya yazın
-- Örnek: https://cdn.buhar.co/products
-- NOT: Sondaki / olmadan yazın

-- 1. Products tablosundaki image_url'leri güncelle
UPDATE products
SET image_url = 'https://cdn.buhar.co/products' || image_url
WHERE image_url LIKE '/%' 
  AND image_url NOT LIKE 'http%';

-- 2. Categories tablosundaki image_url'leri güncelle
UPDATE categories
SET image_url = 'https://cdn.buhar.co/products' || image_url
WHERE image_url LIKE '/%' 
  AND image_url NOT LIKE 'http%';

-- 3. Gallery URL'lerini güncelle (varsa)
UPDATE products
SET gallery_urls = (
  SELECT array_agg(
    CASE 
      WHEN url LIKE '/%' AND url NOT LIKE 'http%' 
      THEN 'https://cdn.buhar.co/products' || url
      ELSE url
    END
  )
  FROM unnest(gallery_urls) AS url
)
WHERE gallery_urls IS NOT NULL 
  AND array_length(gallery_urls, 1) > 0
  AND EXISTS (
    SELECT 1 FROM unnest(gallery_urls) AS g 
    WHERE g LIKE '/%' AND g NOT LIKE 'http%'
  );

-- 4. Sonucu kontrol et
SELECT 'Güncelleme tamamlandı!' as sonuc;
