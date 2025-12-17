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
  category: string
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
}

export interface Category {
  id: string
  name: string
  slug: string
  description: string
  image: string
  productCount: number
}

export interface CartItem extends Product {
  quantity: number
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
  type: "percentage" | "fixed"
  value: number
  minOrderAmount: number
  maxUses: number
  usedCount: number
  validFrom: string
  validUntil: string
  isActive: boolean
}
