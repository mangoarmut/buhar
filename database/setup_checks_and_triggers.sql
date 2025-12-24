-- === STEP 1: TEŞHİS (DIAGNOSIS) ===
-- Bu sorguyu çalıştırıp adminlerin hangi mağazaya baktığını gözünle gör.
/*
SELECT 
    public.profiles.email, 
    public.stores.name AS bagli_oldugu_magaza, 
    public.profiles.assigned_store_id
FROM public.profiles
JOIN public.stores ON public.profiles.assigned_store_id = public.stores.id;
*/

-- === STEP 2: OTOMATİK PİLOT (AUTO-ASSIGN TRIGGER) ===
-- Bu trigger, Flutter tarafından store_id gönderilmese bile,
-- ekleyen kişinin profiline bakıp doğru ID'yi yapıştırır.

-- 1. Fonksiyonu Oluştur
CREATE OR REPLACE FUNCTION public.set_store_id_automatically()
RETURNS TRIGGER AS $$
BEGIN
  -- Eğer store_id boşsa veya null ise, kullanıcının profilinden al
  IF NEW.store_id IS NULL THEN
      NEW.store_id := (SELECT assigned_store_id FROM public.profiles WHERE id = auth.uid());
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Trigger'ı Products Tablosuna Bağla
DROP TRIGGER IF EXISTS trigger_set_product_store_id ON public.products;

CREATE TRIGGER trigger_set_product_store_id
BEFORE INSERT ON public.products
FOR EACH ROW
EXECUTE FUNCTION public.set_store_id_automatically();

-- 3. Trigger'ı Orders Tablosuna da Bağlayalım (Garanti olsun)
DROP TRIGGER IF EXISTS trigger_set_order_store_id ON public.orders;

CREATE TRIGGER trigger_set_order_store_id
BEFORE INSERT ON public.orders
FOR EACH ROW
EXECUTE FUNCTION public.set_store_id_automatically();

DO $$
BEGIN
  RAISE NOTICE 'Otomatik Pilot Devrede! Artık ürün ve siparişler otomatik olarak doğru mağazaya gidecek.';
END $$;
