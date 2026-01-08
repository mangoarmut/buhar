-- HLWLikit Database Migration: Update Gallery URLs to new domain
-- Replaces old domain buhar.co with the new cdn.hlwlikit.com in the gallery_urls array

UPDATE public.products
SET gallery_urls = ARRAY(
  SELECT REPLACE(url, 'cdn.buhar.co', 'cdn.hlwlikit.com')
  FROM unnest(gallery_urls) AS url
)
WHERE gallery_urls IS NOT NULL;

-- Also ensure main image_url is updated if not already done
UPDATE public.products
SET image_url = REPLACE(image_url, 'cdn.buhar.co', 'cdn.hlwlikit.com')
WHERE image_url LIKE '%cdn.buhar.co%';

UPDATE public.product_variants
SET image_url = REPLACE(image_url, 'cdn.buhar.co', 'cdn.hlwlikit.com')
WHERE image_url LIKE '%cdn.buhar.co%';
