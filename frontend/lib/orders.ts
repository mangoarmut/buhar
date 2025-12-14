import type { WCOrder } from './types/woocommerce'

const WP_URL = process.env.NEXT_PUBLIC_WP_URL || 'https://admin.hlwlikit.com'
const WC_KEY = process.env.WC_CONSUMER_KEY
const WC_SECRET = process.env.WC_CONSUMER_SECRET

interface CreateOrderItem {
    product_id: number
    quantity: number
}

interface CreateOrderData {
    payment_method: 'bacs' | 'cod' // bacs = bank transfer, cod = cash on delivery
    payment_method_title: string
    set_paid: boolean
    billing: {
        first_name: string
        last_name: string
        address_1: string
        city: string
        postcode: string
        country: string
        email: string
        phone: string
    }
    shipping: {
        first_name: string
        last_name: string
        address_1: string
        city: string
        postcode: string
        country: string
    }
    line_items: CreateOrderItem[]
    customer_note?: string
}

/**
 * Create a new order in WooCommerce
 */
export async function createOrder(orderData: CreateOrderData): Promise<WCOrder> {
    if (!WC_KEY || !WC_SECRET) {
        throw new Error('WooCommerce credentials not configured')
    }

    const credentials = Buffer.from(`${WC_KEY}:${WC_SECRET}`).toString('base64')

    const response = await fetch(`${WP_URL}/wp-json/wc/v3/orders`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            Authorization: `Basic ${credentials}`,
        },
        body: JSON.stringify(orderData),
    })

    if (!response.ok) {
        const error = await response.text()
        console.error('[Create Order Error]', error)
        throw new Error(`Failed to create order: ${response.status}`)
    }

    return response.json()
}

/**
 * Get order by ID
 */
export async function getOrderById(orderId: number): Promise<WCOrder | null> {
    if (!WC_KEY || !WC_SECRET) {
        throw new Error('WooCommerce credentials not configured')
    }

    const credentials = Buffer.from(`${WC_KEY}:${WC_SECRET}`).toString('base64')

    try {
        const response = await fetch(`${WP_URL}/wp-json/wc/v3/orders/${orderId}`, {
            headers: {
                Authorization: `Basic ${credentials}`,
            },
        })

        if (!response.ok) {
            return null
        }

        return response.json()
    } catch {
        return null
    }
}
