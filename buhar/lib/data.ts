// Type definitions for the frontend
// Data is fetched from WooCommerce API via lib/woocommerce.ts

export interface Product {
  id: string
  slug?: string
  name: string
  description: string
  fullDescription?: string // HTML content from WooCommerce
  price: number
  originalPrice?: number
  category: string | { name: string; slug: string }
  image: string
  brand?: {
    name: string
    slug: string
  }
  brand_id?: string
  inStock: boolean
  rating: number
  reviewCount: number
  nicotine?: string
  flavor?: string
  isNew?: boolean
  isBestSeller?: boolean
  specifications?: {
    name: string
    value: string
    code: string
  }[]
  variants?: Variant[]
  productType?: 'standard' | 'salt' | 'disposable'
}

export interface Variant {
  id: string
  name: string
  price?: number
  stock: number
  sku: string
  options: Record<string, string>
}

export interface Category {
  id: string
  name: string
  slug: string
  description: string
  image: string
  productCount: number
  parentId?: string | null
  parent_id?: string | null // Sync with DB column name style for ease
}

export interface CartItem extends Product {
  quantity: number
  variant?: Variant
}

export interface Order {
  id: string
  customerName: string
  customerEmail: string
  customerPhone: string
  address: string
  items: CartItem[]
  total: number
  status: "pending" | "processing" | "shipped" | "delivered" | "cancelled"
  createdAt: string
  updatedAt: string
}

export interface Customer {
  id: string
  name: string
  email: string
  phone: string
  address: string
  totalOrders: number
  totalSpent: number
  createdAt: string
  lastOrderAt: string
  status: "active" | "inactive"
}

export interface Coupon {
  id: string
  code: string
  type: string // "percentage" | "fixed" | "buy_x_get_y" | "spending_goal" | "app_download_bonus"
  value: number
  minOrderAmount: number
  maxUses: number
  usedCount: number
  validFrom: string
  validUntil: string
  isActive: boolean
  config?: any // For complex rules like buy_x_get_y
}
