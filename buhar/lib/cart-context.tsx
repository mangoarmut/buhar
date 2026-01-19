"use client"

import { createContext, useContext, useState, useCallback, useEffect, type ReactNode } from "react"
import type { Product, CartItem, Coupon, Variant } from "./data"
import { validateCoupon } from "@/lib/api/coupons"
import { getStoreIdBySlug } from "@/lib/api/stores"
import { siteConfig } from "@/lib/config"

interface CartContextType {
  items: CartItem[]
  addItem: (product: Product, variant?: Variant) => void
  removeItem: (productId: string, variantId?: string) => void
  updateQuantity: (productId: string, quantity: number, variantId?: string) => void
  clearCart: () => void

  // Coupon Support
  coupon: Coupon | null
  discountAmount: number
  applyCoupon: (code: string) => Promise<{ success: boolean; error?: string }>
  removeCoupon: () => void

  totalItems: number
  subtotal: number
  totalPrice: number
}

const CartContext = createContext<CartContextType | undefined>(undefined)

export function CartProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<CartItem[]>([])
  const [coupon, setCoupon] = useState<Coupon | null>(null)
  const [storeId, setStoreId] = useState<string | undefined>(undefined)
  const [mounted, setMounted] = useState(false)

  // Load Cart & Store ID
  useEffect(() => {
    setMounted(true)

    // Load Cart
    const savedCart = localStorage.getItem("cart")
    if (savedCart) {
      try {
        setItems(JSON.parse(savedCart))
      } catch (e) {
        console.error("Failed to parse cart from localStorage")
      }
    }

    // Load Coupon
    const savedCoupon = localStorage.getItem("coupon")
    if (savedCoupon) {
      try {
        setCoupon(JSON.parse(savedCoupon))
      } catch (e) { }
    }

    // Resolve Store ID
    getStoreIdBySlug(siteConfig.storeSlug).then(id => {
      if (id) setStoreId(id)
    })
  }, [])

  // Persist State
  useEffect(() => {
    if (mounted) {
      localStorage.setItem("cart", JSON.stringify(items))
      if (coupon) {
        localStorage.setItem("coupon", JSON.stringify(coupon))
      } else {
        localStorage.removeItem("coupon")
      }
    }
  }, [items, coupon, mounted])

  const addItem = useCallback((product: Product, variant?: Variant) => {
    setItems((prevItems) => {
      const existingItem = prevItems.find((item) =>
        item.id === product.id &&
        ((!item.variant && !variant) || (item.variant?.id === variant?.id))
      )

      if (existingItem) {
        return prevItems.map((item) => {
          const isMatch = item.id === product.id && ((!item.variant && !variant) || (item.variant?.id === variant?.id));
          return isMatch ? { ...item, quantity: item.quantity + 1 } : item
        })
      }

      // Use variant price if available, else product price
      const finalPrice = variant?.price || product.price
      return [...prevItems, { ...product, price: finalPrice, quantity: 1, variant }]
    })
  }, [])

  const removeItem = useCallback((productId: string, variantId?: string) => {
    setItems((prevItems) => prevItems.filter((item) => {
      if (item.id !== productId) return true;
      // Same product, check variant
      if (variantId) return item.variant?.id !== variantId;
      // If no variantId passed, remove only base product items? Or all?
      // Usually UI passes exact match. If UI passes generic remove, remove all.
      // But for safety, let's assume UI handles specific removal.
      // If item has variant but no variantId passed, keeping it (safe).
      // If item has NO variant, and no variantId passed, remove it.
      return item.variant !== undefined;
    }))
  }, [])

  const updateQuantity = useCallback((productId: string, quantity: number, variantId?: string) => {
    if (quantity <= 0) {
      setItems((prevItems) => prevItems.filter((item) => {
        if (item.id !== productId) return true;
        if (variantId) return item.variant?.id !== variantId;
        return item.variant !== undefined;
      }))
      return
    }
    setItems((prevItems) => prevItems.map((item) => {
      const isMatch = item.id === productId && ((!item.variant && !variantId) || (item.variant?.id === variantId));
      return isMatch ? { ...item, quantity } : item
    }))
  }, [])

  const clearCart = useCallback(() => {
    setItems([])
    setCoupon(null)
  }, [])

  // Coupon Logic
  const subtotal = items.reduce((sum, item) => sum + item.price * item.quantity, 0)

  const applyCoupon = useCallback(async (code: string) => {
    const result = await validateCoupon(code, subtotal, storeId)
    if (result.valid && result.coupon) {
      setCoupon(result.coupon)
      return { success: true }
    } else {
      setCoupon(null)
      return { success: false, error: result.error }
    }
  }, [subtotal, storeId])

  const removeCoupon = useCallback(() => {
    setCoupon(null)
  }, [])

  // Calculate Discount
  let discountAmount = 0
  if (coupon) {
    if (subtotal < coupon.minOrderAmount) {
      discountAmount = 0
    } else {
      switch (coupon.type) {
        case 'percentage':
        case 'percentage_discount': // Handle both naming conventions
        case 'app_download_bonus':
          discountAmount = (subtotal * coupon.value) / 100
          break

        case 'fixed':
          discountAmount = coupon.value
          break

        case 'spending_goal':
          // Config: { amount: 1000, discount_amount: 100 }
          const goalAmount = coupon.config?.amount || 0
          const goalDiscount = coupon.config?.discount_amount || 0
          if (subtotal >= goalAmount) {
            discountAmount = goalDiscount
          }
          break

        case 'buy_x_get_y':
          // Config: { buy_qty: 3, get_qty: 1 }
          // Logic: Sort items by price (asc). For every (X+Y) items, Y cheapest are free.
          // Example: Buy 3 Get 1. Customer has 4 items. Cheapest 1 is free.
          // Example: Buy 3 Get 1. Customer has 8 items. Cheapest 2 are free.

          const buyQty = Number(coupon.config?.buy_qty) || 3
          const getQty = Number(coupon.config?.get_qty) || 1
          const cycleSize = buyQty + getQty

          // Expand cart items into a flat list of prices for calculation
          const allPrices: number[] = []
          items.forEach(item => {
            for (let i = 0; i < item.quantity; i++) {
              allPrices.push(item.price)
            }
          })

          // Sort ascending (cheapest first)
          allPrices.sort((a, b) => a - b)

          const totalItemsCount = allPrices.length
          const cycles = Math.floor(totalItemsCount / cycleSize)
          const totalFreeItems = cycles * getQty

          // Sum the prices of the free items (which are at the start of the sorted array)
          for (let i = 0; i < totalFreeItems; i++) {
            discountAmount += allPrices[i]
          }
          break

        default:
          discountAmount = 0
      }
    }
  }

  // Cap discount at subtotal (cannot be negative total)
  if (discountAmount > subtotal) discountAmount = subtotal

  const totalPrice = subtotal - discountAmount

  const totalItems = items.reduce((sum, item) => sum + item.quantity, 0)

  return (
    <CartContext.Provider
      value={{
        items,
        addItem,
        removeItem,
        updateQuantity,
        clearCart,
        coupon,
        discountAmount,
        applyCoupon,
        removeCoupon,
        totalItems,
        subtotal,
        totalPrice,
      }}
    >
      {children}
    </CartContext.Provider>
  )
}

export function useCart() {
  const context = useContext(CartContext)
  if (context === undefined) {
    throw new Error("useCart must be used within a CartProvider")
  }
  return context
}

