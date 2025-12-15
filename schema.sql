-- HLWLikit Database Schema (Fixed for execution)
-- Exported from buhar.co and modified

-- =============================================
-- 1. CATEGORIES (no dependencies)
-- =============================================
CREATE TABLE IF NOT EXISTS public.categories (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name character varying NOT NULL,
  slug character varying NOT NULL UNIQUE,
  description text,
  parent_id uuid,
  image_url text,
  is_active boolean DEFAULT true,
  sort_order integer DEFAULT 0,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT categories_pkey PRIMARY KEY (id),
  CONSTRAINT categories_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.categories(id)
);

-- =============================================
-- 2. PRODUCTS (depends on categories)
-- =============================================
CREATE TABLE IF NOT EXISTS public.products (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name character varying NOT NULL,
  slug character varying NOT NULL UNIQUE,
  sku character varying NOT NULL UNIQUE,
  description text,
  short_description text,
  price numeric NOT NULL DEFAULT 0,
  compare_price numeric,
  cost_price numeric,
  stock_quantity integer DEFAULT 0,
  stock_status character varying DEFAULT 'in_stock' CHECK (stock_status IN ('in_stock', 'out_of_stock', 'low_stock')),
  low_stock_threshold integer DEFAULT 5,
  category_id uuid,
  image_url text,
  gallery_urls text[],
  weight numeric,
  dimensions jsonb,
  is_active boolean DEFAULT true,
  is_featured boolean DEFAULT false,
  meta_title character varying,
  meta_description text,
  seo_title character varying,
  seo_description text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT products_pkey PRIMARY KEY (id),
  CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id)
);

-- =============================================
-- 3. PRODUCT VARIANTS (depends on products)
-- =============================================
CREATE TABLE IF NOT EXISTS public.product_variants (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  product_id uuid NOT NULL,
  name character varying NOT NULL,
  sku character varying NOT NULL UNIQUE,
  price numeric,
  stock_quantity integer DEFAULT 0,
  stock_status character varying DEFAULT 'in_stock' CHECK (stock_status IN ('in_stock', 'out_of_stock', 'low_stock')),
  options jsonb,
  image_url text,
  is_active boolean DEFAULT true,
  sort_order integer DEFAULT 0,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT product_variants_pkey PRIMARY KEY (id),
  CONSTRAINT product_variants_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id)
);

-- =============================================
-- 4. PRODUCT ATTRIBUTES
-- =============================================
CREATE TABLE IF NOT EXISTS public.product_attributes (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  display_type text NOT NULL DEFAULT 'dropdown' CHECK (display_type IN ('dropdown', 'color', 'button')),
  predefined_values jsonb DEFAULT '[]'::jsonb,
  sort_order integer DEFAULT 0,
  is_active boolean NOT NULL DEFAULT true,
  category_ids uuid[],
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT product_attributes_pkey PRIMARY KEY (id)
);

-- =============================================
-- 5. CUSTOMERS
-- =============================================
CREATE TABLE IF NOT EXISTS public.customers (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  email character varying NOT NULL UNIQUE,
  first_name character varying,
  last_name character varying,
  phone character varying,
  company character varying,
  billing_address jsonb,
  shipping_address jsonb,
  notes text,
  total_orders integer DEFAULT 0,
  total_spent numeric DEFAULT 0,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT customers_pkey PRIMARY KEY (id)
);

-- =============================================
-- 6. ORDERS
-- =============================================
CREATE TABLE IF NOT EXISTS public.orders (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  order_number character varying NOT NULL UNIQUE,
  customer_name character varying NOT NULL,
  customer_email character varying NOT NULL,
  customer_phone character varying NOT NULL,
  shipping_address jsonb NOT NULL,
  payment_method character varying NOT NULL DEFAULT 'transfer',
  subtotal numeric NOT NULL,
  shipping_cost numeric NOT NULL DEFAULT 0,
  door_fee numeric NOT NULL DEFAULT 0,
  discount_amount numeric DEFAULT 0,
  coupon_code character varying,
  total numeric NOT NULL,
  status character varying NOT NULL DEFAULT 'pending',
  notes text,
  user_id uuid,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT orders_pkey PRIMARY KEY (id)
);

-- =============================================
-- 7. ORDER ITEMS (depends on orders, products)
-- =============================================
CREATE TABLE IF NOT EXISTS public.order_items (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL,
  product_id uuid,
  product_name character varying NOT NULL,
  variant_name character varying,
  quantity integer NOT NULL DEFAULT 1,
  unit_price numeric NOT NULL,
  total_price numeric NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT order_items_pkey PRIMARY KEY (id),
  CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id),
  CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id)
);

-- =============================================
-- 8. SHIPMENTS (depends on orders)
-- =============================================
CREATE TABLE IF NOT EXISTS public.shipments (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL,
  carrier character varying,
  tracking_number character varying,
  status character varying DEFAULT 'preparing' CHECK (status IN ('preparing', 'shipped', 'in_transit', 'delivered', 'returned')),
  shipped_at timestamp with time zone,
  delivered_at timestamp with time zone,
  notes text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT shipments_pkey PRIMARY KEY (id),
  CONSTRAINT shipments_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id)
);

-- =============================================
-- 9. COUPONS
-- =============================================
CREATE TABLE IF NOT EXISTS public.coupons (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  code character varying NOT NULL UNIQUE,
  description text,
  discount_type character varying NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_shipping')),
  discount_value numeric NOT NULL DEFAULT 0,
  min_purchase_amount numeric,
  max_discount_amount numeric,
  start_date timestamp with time zone DEFAULT now(),
  end_date timestamp with time zone,
  usage_limit integer,
  used_count integer DEFAULT 0,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT coupons_pkey PRIMARY KEY (id)
);

-- =============================================
-- 10. SETTINGS
-- =============================================
CREATE TABLE IF NOT EXISTS public.settings (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  key character varying NOT NULL UNIQUE,
  value jsonb NOT NULL,
  label character varying,
  category character varying DEFAULT 'general',
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT settings_pkey PRIMARY KEY (id)
);

-- =============================================
-- 11. PROFILES (user profiles)
-- =============================================
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid NOT NULL,
  first_name text,
  last_name text,
  phone text,
  address text,
  city text,
  postal_code text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT profiles_pkey PRIMARY KEY (id)
);

-- =============================================
-- 12. NOTIFICATIONS
-- =============================================
CREATE TABLE IF NOT EXISTS public.notifications (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  title text NOT NULL,
  message text,
  type character varying DEFAULT 'info',
  is_read boolean DEFAULT false,
  user_id uuid,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT notifications_pkey PRIMARY KEY (id)
);

-- =============================================
-- 13. CONTACT MESSAGES (İletişim Formu)
-- =============================================
CREATE TABLE IF NOT EXISTS public.contact_messages (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name character varying NOT NULL,
  email character varying NOT NULL,
  phone character varying,
  subject character varying NOT NULL,
  message text NOT NULL,
  status character varying DEFAULT 'new' CHECK (status IN ('new', 'read', 'replied', 'closed')),
  admin_reply text,
  replied_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT contact_messages_pkey PRIMARY KEY (id)
);

-- =============================================
-- 14. PRODUCT REVIEWS (Ürün Yorumları)
-- =============================================
CREATE TABLE IF NOT EXISTS public.product_reviews (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  product_id uuid NOT NULL,
  user_id uuid,
  customer_name character varying NOT NULL,
  customer_email character varying NOT NULL,
  rating integer NOT NULL CHECK (rating >= 1 AND rating <= 5),
  title character varying,
  comment text NOT NULL,
  is_approved boolean DEFAULT false,
  is_featured boolean DEFAULT false,
  admin_reply text,
  replied_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT product_reviews_pkey PRIMARY KEY (id),
  CONSTRAINT product_reviews_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id)
);

-- =============================================
-- INDEXES
-- =============================================
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_slug ON products(slug);
CREATE INDEX IF NOT EXISTS idx_products_is_active ON products(is_active);
CREATE INDEX IF NOT EXISTS idx_products_is_featured ON products(is_featured);
CREATE INDEX IF NOT EXISTS idx_categories_slug ON categories(slug);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_order_items_order ON order_items(order_id);

-- =============================================
-- ROW LEVEL SECURITY (RLS)
-- =============================================
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_attributes ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE shipments ENABLE ROW LEVEL SECURITY;
ALTER TABLE coupons ENABLE ROW LEVEL SECURITY;
ALTER TABLE settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE contact_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_reviews ENABLE ROW LEVEL SECURITY;

-- Public read for products and categories
CREATE POLICY "Public read" ON products FOR SELECT USING (is_active = true);
CREATE POLICY "Public read" ON categories FOR SELECT USING (is_active = true);
CREATE POLICY "Public read" ON product_variants FOR SELECT USING (is_active = true);
CREATE POLICY "Public read" ON product_attributes FOR SELECT USING (is_active = true);
CREATE POLICY "Public read approved reviews" ON product_reviews FOR SELECT USING (is_approved = true);

-- Public insert for contact messages and reviews
CREATE POLICY "Public can create contact messages" ON contact_messages FOR INSERT WITH CHECK (true);
CREATE POLICY "Public can create reviews" ON product_reviews FOR INSERT WITH CHECK (true);

-- Service role has full access (for admin panel)
CREATE POLICY "Service full access" ON products FOR ALL USING (true);
CREATE POLICY "Service full access" ON categories FOR ALL USING (true);
CREATE POLICY "Service full access" ON product_variants FOR ALL USING (true);
CREATE POLICY "Service full access" ON product_attributes FOR ALL USING (true);
CREATE POLICY "Service full access" ON customers FOR ALL USING (true);
CREATE POLICY "Service full access" ON orders FOR ALL USING (true);
CREATE POLICY "Service full access" ON order_items FOR ALL USING (true);
CREATE POLICY "Service full access" ON shipments FOR ALL USING (true);
CREATE POLICY "Service full access" ON coupons FOR ALL USING (true);
CREATE POLICY "Service full access" ON settings FOR ALL USING (true);
CREATE POLICY "Service full access" ON profiles FOR ALL USING (true);
CREATE POLICY "Service full access" ON notifications FOR ALL USING (true);
CREATE POLICY "Service full access" ON contact_messages FOR ALL USING (true);
CREATE POLICY "Service full access" ON product_reviews FOR ALL USING (true);
