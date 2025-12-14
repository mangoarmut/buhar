import type { WCProduct, WCCategory, WCOrder, WCCustomer, WCCoupon } from './types/woocommerce'
import type { Product, Category, Order, Customer, Coupon, CartItem } from './data'

/**
 * Strip HTML tags and clean up text
 */
function stripHtml(html: string): string {
    if (!html) return ''
    // Remove HTML tags
    let text = html.replace(/<[^>]*>/g, '')
    // Decode HTML entities
    text = text.replace(/&nbsp;/g, ' ')
    text = text.replace(/&amp;/g, '&')
    text = text.replace(/&lt;/g, '<')
    text = text.replace(/&gt;/g, '>')
    text = text.replace(/&quot;/g, '"')
    text = text.replace(/&#39;/g, "'")
    // Clean up whitespace
    text = text.replace(/\s+/g, ' ').trim()
    return text
}

/**
 * Get clean short description
 * Returns empty string if description is too similar to long description or just HTML garbage
 */
function getCleanShortDescription(shortDesc: string, longDesc: string): string {
    const cleanShort = stripHtml(shortDesc)
    const cleanLong = stripHtml(longDesc)

    // If short description is empty, return empty
    if (!cleanShort || cleanShort.length < 10) return ''

    // If short description starts with the same text as long description, skip it
    if (cleanLong.startsWith(cleanShort.substring(0, 50))) return ''

    // If short description is too long (probably copy of long desc), skip it
    if (cleanShort.length > 300) return ''

    return cleanShort
}

/**
 * Transform WooCommerce Product to Frontend Product type
 */
export function transformProduct(wcProduct: WCProduct): Product {
    // Extract brand from brands array or attributes
    let brand = ''
    if (wcProduct.brands && wcProduct.brands.length > 0) {
        brand = wcProduct.brands[0].name
    } else {
        const brandAttr = wcProduct.attributes.find(
            attr => attr.name.toLowerCase() === 'marka' || attr.name.toLowerCase() === 'brand'
        )
        if (brandAttr && brandAttr.options.length > 0) {
            brand = brandAttr.options[0]
        }
    }

    // Extract nicotine from attributes
    const nicotineAttr = wcProduct.attributes.find(
        attr => attr.name.toLowerCase() === 'nikotin' || attr.name.toLowerCase() === 'nicotine'
    )
    const nicotine = nicotineAttr?.options[0]

    // Extract flavor from attributes
    const flavorAttr = wcProduct.attributes.find(
        attr => attr.name.toLowerCase() === 'aroma' || attr.name.toLowerCase() === 'flavor'
    )
    const flavor = flavorAttr?.options[0]

    // Get category slug
    const categorySlug = wcProduct.categories[0]?.slug || 'uncategorized'

    // Parse prices
    const price = parseFloat(wcProduct.price) || 0
    const regularPrice = parseFloat(wcProduct.regular_price) || price
    const originalPrice = wcProduct.on_sale && regularPrice > price ? regularPrice : undefined

    // Get clean description - use short_description if valid, otherwise empty
    const description = getCleanShortDescription(wcProduct.short_description, wcProduct.description)

    return {
        id: wcProduct.id.toString(),
        name: wcProduct.name,
        description,
        fullDescription: wcProduct.description || '', // Raw HTML for product detail page
        price,
        originalPrice,
        category: categorySlug,
        image: wcProduct.images[0]?.src || '/placeholder.jpg',
        brand,
        inStock: wcProduct.stock_status === 'instock',
        rating: parseFloat(wcProduct.average_rating) || 0,
        reviewCount: wcProduct.rating_count || 0,
        nicotine,
        flavor,
        isNew: isNewProduct(wcProduct.date_created),
        isBestSeller: wcProduct.featured || wcProduct.total_sales > 50,
    }
}

/**
 * Check if product is new (created within last 30 days)
 */
function isNewProduct(dateCreated: string): boolean {
    const createdDate = new Date(dateCreated)
    const thirtyDaysAgo = new Date()
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30)
    return createdDate > thirtyDaysAgo
}

/**
 * Transform WooCommerce Category to Frontend Category type
 */
export function transformCategory(wcCategory: WCCategory): Category {
    return {
        id: wcCategory.id.toString(),
        name: wcCategory.name,
        slug: wcCategory.slug,
        description: wcCategory.description,
        image: wcCategory.image?.src || '/placeholder-category.jpg',
        productCount: wcCategory.count,
    }
}

/**
 * Transform WooCommerce Order to Frontend Order type
 */
export function transformOrder(wcOrder: WCOrder): Order {
    const items: CartItem[] = wcOrder.line_items.map(item => ({
        id: item.product_id.toString(),
        name: item.name,
        description: '',
        price: item.price,
        category: '',
        image: item.image?.src || '/placeholder.jpg',
        brand: '',
        inStock: true,
        rating: 0,
        reviewCount: 0,
        quantity: item.quantity,
    }))

    // Map WooCommerce status to frontend status
    const statusMap: Record<string, Order['status']> = {
        'pending': 'pending',
        'processing': 'processing',
        'on-hold': 'processing',
        'completed': 'delivered',
        'cancelled': 'cancelled',
        'refunded': 'cancelled',
        'failed': 'cancelled',
    }

    return {
        id: `ORD-${wcOrder.id.toString().padStart(3, '0')}`,
        customerName: `${wcOrder.billing.first_name} ${wcOrder.billing.last_name}`,
        customerEmail: wcOrder.billing.email,
        customerPhone: wcOrder.billing.phone,
        address: `${wcOrder.billing.address_1}, ${wcOrder.billing.city}`,
        items,
        total: parseFloat(wcOrder.total),
        status: statusMap[wcOrder.status] || 'pending',
        createdAt: wcOrder.date_created,
        updatedAt: wcOrder.date_modified,
    }
}

/**
 * Transform WooCommerce Customer to Frontend Customer type
 */
export function transformCustomer(wcCustomer: WCCustomer): Customer {
    return {
        id: wcCustomer.id.toString(),
        name: `${wcCustomer.first_name} ${wcCustomer.last_name}`,
        email: wcCustomer.email,
        phone: wcCustomer.billing.phone || '',
        address: wcCustomer.billing.address_1
            ? `${wcCustomer.billing.city}, ${wcCustomer.billing.address_1}`
            : '',
        totalOrders: wcCustomer.orders_count,
        totalSpent: parseFloat(wcCustomer.total_spent) || 0,
        createdAt: wcCustomer.date_created,
        lastOrderAt: wcCustomer.date_modified, // Approximate
        status: wcCustomer.is_paying_customer ? 'active' : 'inactive',
    }
}

/**
 * Transform WooCommerce Coupon to Frontend Coupon type
 */
export function transformCoupon(wcCoupon: WCCoupon): Coupon {
    return {
        id: wcCoupon.id.toString(),
        code: wcCoupon.code.toUpperCase(),
        type: wcCoupon.discount_type === 'percent' ? 'percentage' : 'fixed',
        value: parseFloat(wcCoupon.amount) || 0,
        minOrderAmount: parseFloat(wcCoupon.minimum_amount) || 0,
        maxUses: wcCoupon.usage_limit || 0,
        usedCount: wcCoupon.usage_count || 0,
        validFrom: wcCoupon.date_created,
        validUntil: wcCoupon.date_expires || '',
        isActive: wcCoupon.status === 'publish',
    }
}

/**
 * Transform array of WooCommerce products
 */
export function transformProducts(wcProducts: WCProduct[]): Product[] {
    return wcProducts.map(transformProduct)
}

/**
 * Transform array of WooCommerce categories
 */
export function transformCategories(wcCategories: WCCategory[]): Category[] {
    return wcCategories.map(transformCategory)
}

/**
 * Transform array of WooCommerce orders
 */
export function transformOrders(wcOrders: WCOrder[]): Order[] {
    return wcOrders.map(transformOrder)
}

/**
 * Transform array of WooCommerce customers
 */
export function transformCustomers(wcCustomers: WCCustomer[]): Customer[] {
    return wcCustomers.map(transformCustomer)
}

/**
 * Transform array of WooCommerce coupons
 */
export function transformCoupons(wcCoupons: WCCoupon[]): Coupon[] {
    return wcCoupons.map(transformCoupon)
}
