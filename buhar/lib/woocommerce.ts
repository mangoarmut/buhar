import type {
    WCProduct,
    WCCategory,
    WCOrder,
    WCCustomer,
    WCCoupon,
} from './types/woocommerce'

// WooCommerce API Configuration
const WP_URL = process.env.NEXT_PUBLIC_WP_URL || 'https://www.hlwlikit.com'
const WC_KEY = process.env.WC_CONSUMER_KEY
const WC_SECRET = process.env.WC_CONSUMER_SECRET

// Base64 encode credentials for Basic Auth
const getAuthHeader = (): Record<string, string> => {
    if (!WC_KEY || !WC_SECRET) {
        console.warn('WooCommerce credentials not configured')
        return {}
    }
    const credentials = Buffer.from(`${WC_KEY}:${WC_SECRET}`).toString('base64')
    return { Authorization: `Basic ${credentials}` }
}

// Generic fetch wrapper for WooCommerce API
async function wcFetch<T>(
    endpoint: string,
    options: RequestInit = {}
): Promise<T> {
    const url = `${WP_URL}/wp-json/wc/v3${endpoint}`

    const response = await fetch(url, {
        ...options,
        headers: {
            'Content-Type': 'application/json',
            ...getAuthHeader(),
            ...options.headers,
        },
        next: { revalidate: 60 }, // Cache for 60 seconds
    })

    if (!response.ok) {
        throw new Error(`WooCommerce API error: ${response.status} ${response.statusText}`)
    }

    return response.json()
}

// ============================================
// PRODUCTS
// ============================================

export async function getProducts(params?: {
    page?: number
    per_page?: number
    category?: number
    featured?: boolean
    on_sale?: boolean
    status?: string
    orderby?: string
    order?: 'asc' | 'desc'
}): Promise<WCProduct[]> {
    const searchParams = new URLSearchParams()

    if (params?.page) searchParams.set('page', params.page.toString())
    if (params?.per_page) searchParams.set('per_page', params.per_page.toString())
    if (params?.category) searchParams.set('category', params.category.toString())
    if (params?.featured) searchParams.set('featured', 'true')
    if (params?.on_sale) searchParams.set('on_sale', 'true')
    if (params?.status) searchParams.set('status', params.status)
    if (params?.orderby) searchParams.set('orderby', params.orderby)
    if (params?.order) searchParams.set('order', params.order)

    // Default to published products only
    if (!params?.status) searchParams.set('status', 'publish')

    const query = searchParams.toString()
    return wcFetch<WCProduct[]>(`/products${query ? `?${query}` : ''}`)
}

export async function getProduct(idOrSlug: number | string): Promise<WCProduct | null> {
    try {
        if (typeof idOrSlug === 'number') {
            return wcFetch<WCProduct>(`/products/${idOrSlug}`)
        }

        // Search by slug
        const products = await wcFetch<WCProduct[]>(`/products?slug=${idOrSlug}`)
        return products[0] || null
    } catch (error) {
        console.error('Error fetching product:', error)
        return null
    }
}

export async function getFeaturedProducts(limit = 8): Promise<WCProduct[]> {
    return getProducts({ featured: true, per_page: limit })
}

export async function getProductsByCategory(
    categorySlug: string,
    limit = 20
): Promise<WCProduct[]> {
    // First get category ID from slug
    const categories = await wcFetch<WCCategory[]>(`/products/categories?slug=${categorySlug}`)
    if (!categories.length) return []

    return getProducts({ category: categories[0].id, per_page: limit })
}

export async function getOnSaleProducts(limit = 8): Promise<WCProduct[]> {
    return getProducts({ on_sale: true, per_page: limit })
}

// ============================================
// CATEGORIES
// ============================================

export async function getCategories(params?: {
    hide_empty?: boolean
    parent?: number
    per_page?: number
}): Promise<WCCategory[]> {
    const searchParams = new URLSearchParams()

    if (params?.hide_empty !== undefined) {
        searchParams.set('hide_empty', params.hide_empty.toString())
    }
    if (params?.parent !== undefined) {
        searchParams.set('parent', params.parent.toString())
    }
    if (params?.per_page) {
        searchParams.set('per_page', params.per_page.toString())
    }

    const query = searchParams.toString()
    return wcFetch<WCCategory[]>(`/products/categories${query ? `?${query}` : ''}`)
}

export async function getCategory(idOrSlug: number | string): Promise<WCCategory | null> {
    try {
        if (typeof idOrSlug === 'number') {
            return wcFetch<WCCategory>(`/products/categories/${idOrSlug}`)
        }

        const categories = await wcFetch<WCCategory[]>(`/products/categories?slug=${idOrSlug}`)
        return categories[0] || null
    } catch (error) {
        console.error('Error fetching category:', error)
        return null
    }
}

// ============================================
// ORDERS (Admin)
// ============================================

export async function getOrders(params?: {
    page?: number
    per_page?: number
    status?: string
    customer?: number
}): Promise<WCOrder[]> {
    const searchParams = new URLSearchParams()

    if (params?.page) searchParams.set('page', params.page.toString())
    if (params?.per_page) searchParams.set('per_page', params.per_page.toString())
    if (params?.status) searchParams.set('status', params.status)
    if (params?.customer) searchParams.set('customer', params.customer.toString())

    const query = searchParams.toString()
    return wcFetch<WCOrder[]>(`/orders${query ? `?${query}` : ''}`)
}

export async function getOrder(id: number): Promise<WCOrder | null> {
    try {
        return wcFetch<WCOrder>(`/orders/${id}`)
    } catch (error) {
        console.error('Error fetching order:', error)
        return null
    }
}

// ============================================
// CUSTOMERS (Admin)
// ============================================

export async function getCustomers(params?: {
    page?: number
    per_page?: number
    role?: string
    orderby?: string
    order?: 'asc' | 'desc'
}): Promise<WCCustomer[]> {
    const searchParams = new URLSearchParams()

    if (params?.page) searchParams.set('page', params.page.toString())
    if (params?.per_page) searchParams.set('per_page', params.per_page.toString())
    if (params?.role) searchParams.set('role', params.role)
    if (params?.orderby) searchParams.set('orderby', params.orderby)
    if (params?.order) searchParams.set('order', params.order)

    const query = searchParams.toString()
    return wcFetch<WCCustomer[]>(`/customers${query ? `?${query}` : ''}`)
}

export async function getCustomer(id: number): Promise<WCCustomer | null> {
    try {
        return wcFetch<WCCustomer>(`/customers/${id}`)
    } catch (error) {
        console.error('Error fetching customer:', error)
        return null
    }
}

// ============================================
// COUPONS (Admin)
// ============================================

export async function getCoupons(params?: {
    page?: number
    per_page?: number
}): Promise<WCCoupon[]> {
    const searchParams = new URLSearchParams()

    if (params?.page) searchParams.set('page', params.page.toString())
    if (params?.per_page) searchParams.set('per_page', params.per_page.toString())

    const query = searchParams.toString()
    return wcFetch<WCCoupon[]>(`/coupons${query ? `?${query}` : ''}`)
}

export async function getCoupon(id: number): Promise<WCCoupon | null> {
    try {
        return wcFetch<WCCoupon>(`/coupons/${id}`)
    } catch (error) {
        console.error('Error fetching coupon:', error)
        return null
    }
}
