export interface Category {
  id: string
  name: string
  slug: string
  description: string | null
  parent_id: string | null
  image_url: string | null
  is_active: boolean
  sort_order: number
  created_at: string
  updated_at: string
}

export interface Product {
  id: string
  name: string
  slug: string
  sku: string
  description: string | null
  short_description: string | null
  price: number
  compare_price: number | null
  cost_price: number | null
  stock_quantity: number
  stock_status: "in_stock" | "out_of_stock" | "low_stock"
  low_stock_threshold: number
  category_id: string | null
  image_url: string | null
  gallery_urls: string[] | null
  weight: number | null
  dimensions: { length?: number; width?: number; height?: number } | null
  is_active: boolean
  is_featured: boolean
  meta_title: string | null
  meta_description: string | null
  created_at: string
  updated_at: string
  category?: Category
  brand_id?: string | null
  brand?: Brand
}

export interface Brand {
  id: string
  name: string
  slug: string
  logo_url: string | null
  description: string | null
  is_active: boolean
  created_at: string
  updated_at: string
}

export interface Customer {
  id: string
  email: string
  first_name: string | null
  last_name: string | null
  phone: string | null
  avatar_url?: string | null
  company: string | null
  billing_address: Address | null
  shipping_address: Address | null
  notes: string | null
  total_orders: number
  total_spent: number
  is_active: boolean
  created_at: string
  updated_at: string
}

export interface Address {
  street?: string
  city?: string
  district?: string
  postal_code?: string
  country?: string
}

export interface Order {
  id: string
  order_number: string
  customer_id: string | null
  user_id?: string | null
  status: "pending" | "processing" | "shipped" | "delivered" | "cancelled" | "refunded"
  payment_status: "pending" | "paid" | "failed" | "refunded"
  payment_method: string | null
  subtotal: number
  tax_amount: number
  shipping_amount: number
  discount_amount: number
  total_amount: number
  currency: string
  billing_address: Address | null
  shipping_address: Address | null
  notes: string | null
  admin_notes: string | null
  created_at: string
  updated_at: string
  customer?: Customer
  // Denormalized fields for guest orders or history
  customer_name?: string | null
  customer_email?: string | null
  customer_phone?: string | null
  items?: OrderItem[]
}

export interface OrderItem {
  id: string
  order_id: string
  product_id: string | null
  product_name: string
  product_sku: string | null
  quantity: number
  unit_price: number
  total_price: number
  created_at: string
}

export interface Shipment {
  id: string
  order_id: string
  carrier: string | null
  tracking_number: string | null
  status: "preparing" | "shipped" | "in_transit" | "delivered" | "returned"
  shipped_at: string | null
  delivered_at: string | null
  notes: string | null
  created_at: string
  updated_at: string
}

export interface ProductVariant {
  id?: string
  product_id?: string
  name: string
  sku: string
  price: number | null
  stock_quantity: number
  stock_status?: "in_stock" | "out_of_stock" | "low_stock"
  options: Record<string, { value: string; hex?: string }>
  image_url?: string | null
  is_active?: boolean
  sort_order?: number
  created_at?: string
  updated_at?: string
}

export interface ProductWithVariants extends Product {
  variants?: ProductVariant[]
}

export interface Coupon {
  id: string
  code: string
  type: "percentage" | "fixed"
  amount: number
  min_order_amount: number
  max_uses: number | null
  usage_count: number
  expires_at: string | null
  is_active: boolean
  created_at: string
  updated_at: string
}
