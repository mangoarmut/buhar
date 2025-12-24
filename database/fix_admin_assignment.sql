DO $$
DECLARE
    v_hlw_id UUID;
    v_buhar_id UUID;
BEGIN
    -- 1. HLW Mağaza ID'sini Bul
    SELECT id INTO v_hlw_id FROM public.stores 
    WHERE name ILIKE '%HLW%' OR domain ILIKE '%hlwlikit%' LIMIT 1;

    -- 2. Buhar Mağaza ID'sini Bul
    SELECT id INTO v_buhar_id FROM public.stores 
    WHERE name ILIKE '%Buhar%' OR domain ILIKE '%buhar%' LIMIT 1;

    -- 3. Hata Kontrolü
    IF v_hlw_id IS NULL OR v_buhar_id IS NULL THEN
        RAISE WARNING 'Mağazalar bulunamadı! Lütfen isimlerin içinde HLW ve Buhar geçtiğinden emin olun.';
        RETURN;
    END IF;

    RAISE NOTICE 'HLW ID: %', v_hlw_id;
    RAISE NOTICE 'Buhar ID: %', v_buhar_id;

    -- 4. HLW Adminini Düzelt
    UPDATE public.profiles
    SET assigned_store_id = v_hlw_id
    WHERE email = 'admin@hlwlikit.com';
    
    RAISE NOTICE 'HLW Admin Updated';

    -- 5. Buhar Adminini Düzelt (Kritik Olan Bu!)
    UPDATE public.profiles
    SET assigned_store_id = v_buhar_id
    WHERE email = 'admin@buhar.co';
    
    RAISE NOTICE 'Buhar Admin Updated';

END $$;
