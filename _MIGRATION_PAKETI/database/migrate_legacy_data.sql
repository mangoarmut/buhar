DO $$
DECLARE
    v_target_store_id UUID;
BEGIN
    -- 1. Hedef Mağazayı Bul (Örn: 'HLW' veya 'Buhar' içeren ilk mağaza)
    -- Veya direkt ID verebilirsiniz. Şimdilik 'HLW' arıyoruz, yoksa ilk mağazayı alıyoruz.
    SELECT id INTO v_target_store_id 
    FROM public.stores 
    WHERE name ILIKE '%HLW%' OR domain ILIKE '%hlwlikit%'
    LIMIT 1;

    -- Eğer HLW yoksa, herhangi bir mağazayı al (Fallback)
    IF v_target_store_id IS NULL THEN
        SELECT id INTO v_target_store_id FROM public.stores LIMIT 1;
    END IF;

    IF v_target_store_id IS NOT NULL THEN
        RAISE NOTICE 'Target Store Found: %', v_target_store_id;

        -- 2. Sahipsiz Markaları Ata
        UPDATE public.brands
        SET store_id = v_target_store_id
        WHERE store_id IS NULL;
        RAISE NOTICE 'Brands Updated';

        -- 3. Sahipsiz Kategorileri Ata
        UPDATE public.categories
        SET store_id = v_target_store_id
        WHERE store_id IS NULL;
        RAISE NOTICE 'Categories Updated';

        -- 4. Sahipsiz Özellikleri Ata
        UPDATE public.attributes
        SET store_id = v_target_store_id
        WHERE store_id IS NULL;
        RAISE NOTICE 'Attributes Updated';
        
    ELSE
        RAISE WARNING 'No store found! Please create a store first.';
    END IF;
END $$;
