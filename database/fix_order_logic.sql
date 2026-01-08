-- ==========================================
-- 1. DROP EXISTING TRIGGERS (CLEANUP)
-- ==========================================
DROP TRIGGER IF EXISTS trg_decrement_stock ON public.order_items;
DROP TRIGGER IF EXISTS trg_notify_admin_new_order ON public.orders;
DROP TRIGGER IF EXISTS trg_notify_user_order_update ON public.orders;

DROP FUNCTION IF EXISTS public.fn_decrement_stock_trigger();
DROP FUNCTION IF EXISTS public.fn_notify_admin_new_order();
DROP FUNCTION IF EXISTS public.fn_notify_user_order_update();

-- ==========================================
-- 2. STOCK DECREMENT LOGIC
-- ==========================================
-- Verify decrement_stock function exists (using the one from migration_decrement_stock.sql)
-- If not, we recreate it here just in case.

CREATE OR REPLACE FUNCTION public.fn_decrement_stock_trigger()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Call the decrement_stock function for the inserted item
  -- Assumes decrement_stock(product_id, quantity, variant_id) exists
  PERFORM public.decrement_stock(NEW.product_id, NEW.quantity, NEW.variant_id);
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_decrement_stock
AFTER INSERT ON public.order_items
FOR EACH ROW
EXECUTE FUNCTION public.fn_decrement_stock_trigger();


-- ==========================================
-- 3. ADMIN NOTIFICATION (NEW ORDER)
-- ==========================================
-- Inserts into 'in_app_notifications' when a new order is received.
-- Target: store_id (so all admins of that store see it) or specific admins (harder to know).
-- We will rely on store_id. Admins filtering by store_id should see it.

CREATE OR REPLACE FUNCTION public.fn_notify_admin_new_order()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_title text;
  v_body text;
BEGIN
  v_title := '🛒 Yeni Sipariş: ' || NEW.order_number;
  v_body := NEW.customer_name || ' tarafından ' || NEW.total || ' TL tutarında sipariş alındı.';

  INSERT INTO public.in_app_notifications (
    store_id,
    title,
    body,
    type,
    data,
    is_read
  ) VALUES (
    NEW.store_id,
    v_title,
    v_body,
    'order',
    jsonb_build_object('order_id', NEW.id, 'order_number', NEW.order_number),
    false
  );

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_notify_admin_new_order
AFTER INSERT ON public.orders
FOR EACH ROW
EXECUTE FUNCTION public.fn_notify_admin_new_order();


-- ==========================================
-- 4. USER NOTIFICATION (ORDER STATUS CHANGE)
-- ==========================================
-- Inserts into 'in_app_notifications' when order status changes.
-- Target: user_id (The customer).

CREATE OR REPLACE FUNCTION public.fn_notify_user_order_update()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_title text;
  v_body text;
BEGIN
  -- Only notify if status actually changed
  IF OLD.status IS DISTINCT FROM NEW.status THEN
    
    -- Customize message based on status
    IF NEW.status = 'processing' THEN
        v_title := 'Siparişiniz Hazırlanıyor 📦';
        v_body := 'Siparişiniz işleme alındı ve hazırlanıyor.';
    ELSIF NEW.status = 'shipped' THEN
        v_title := 'Siparişiniz Kargoda 🚚';
        v_body := 'Siparişiniz kargoya verildi. Takip edebilirsiniz.';
    ELSIF NEW.status = 'delivered' THEN
        v_title := 'Sipariş Teslim Edildi ✅';
        v_body := 'Siparişiniz size ulaştı. Bizi tercih ettiğiniz için teşekkürler!';
    ELSIF NEW.status = 'cancelled' THEN
        v_title := 'Sipariş İptal Edildi ❌';
        v_body := 'Siparişiniz iptal edildi.';
    ELSE
        v_title := 'Sipariş Durumu Güncellendi';
        v_body := 'Siparişinizin yeni durumu: ' || NEW.status;
    END IF;

    -- Only insert if user_id is present (not a guest checkout without user context)
    IF NEW.user_id IS NOT NULL THEN
        INSERT INTO public.in_app_notifications (
            user_id,
            store_id,
            title,
            body,
            type,
            data,
            is_read
        ) VALUES (
            NEW.user_id,
            NEW.store_id,
            v_title,
            v_body,
            'order_update',
            jsonb_build_object('order_id', NEW.id, 'order_number', NEW.order_number, 'status', NEW.status),
            false
        );
    END IF;

  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_notify_user_order_update
AFTER UPDATE ON public.orders
FOR EACH ROW
EXECUTE FUNCTION public.fn_notify_user_order_update();
