import { createClient } from '@supabase/supabase-js'

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

interface CreateOrderItem {
    product_id: string
    quantity: number
    variant_id?: string
}

interface CreateOrderData {
    payment_method: 'bacs' | 'cod' // bacs = bank transfer, cod = cash on delivery
    payment_method_title: string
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
    user_id?: string // Optional user ID for logged-in customers
}

interface OrderResult {
    id: string
    order_number: string
    total: number
    status: string
}

const ORDER_PREFIX = "ORD"; // Admin can change: HLW, SPR, MNG, etc.
const ORDER_START_NUM = 100 // Start from 100

/**
 * Generate a unique sequential order number: HLW-100, HLW-101, etc.
 */
async function generateOrderNumber(supabase: any): Promise<string> {
    // Find the highest existing order number with this prefix
    const { data } = await supabase
        .from('orders')
        .select('order_number')
        .ilike('order_number', `${ORDER_PREFIX}-%`)
        .order('created_at', { ascending: false })
        .limit(50)

    let maxNum = ORDER_START_NUM - 1 // Start from 99 so first is 100

    if (data) {
        for (const order of data) {
            const match = order.order_number.match(new RegExp(`^${ORDER_PREFIX}-(\\d+)$`, 'i'))
            if (match) {
                const num = parseInt(match[1])
                if (num > maxNum) maxNum = num
            }
        }
    }

    const nextNum = maxNum + 1
    return `${ORDER_PREFIX}-${nextNum}`
}

/**
 * Create a new order in Supabase
 */
export async function createOrder(orderData: CreateOrderData): Promise<OrderResult> {
    const supabase = createClient(supabaseUrl, supabaseAnonKey)

    // Fetch product prices to calculate totals
    const productIds = orderData.line_items.map(item => item.product_id)
    const { data: products, error: productsError } = await supabase
        .from('products')
        .select('id, name, price')
        .in('id', productIds)

    if (productsError || !products || products.length === 0) {
        console.error('[Fetch Products Error]', productsError)
        throw new Error('Ürünler bulunamadı')
    }

    // Create product map for quick lookup
    const productMap = new Map(products.map(p => [p.id, p]))

    // Calculate order total
    let subtotal = 0
    const orderItems = orderData.line_items.map(item => {
        const product = productMap.get(item.product_id)
        if (!product) {
            throw new Error(`Ürün bulunamadı: ${item.product_id}`)
        }
        const unitPrice = product.price
        const totalPrice = unitPrice * item.quantity
        subtotal += totalPrice

        return {
            product_id: item.product_id,
            quantity: item.quantity,
            unit_price: unitPrice,
            total_price: totalPrice,
            product_name: product.name,
            variant_name: item.variant_id ? `Varyant: ${item.variant_id}` : null,
        }
    })

    // Calculate shipping and door fee
    const shippingCost = subtotal >= 500 ? 0 : 49.9 // Free shipping over 500 TL
    const doorFee = orderData.payment_method === 'cod' ? 10 : 0 // COD extra fee
    const total = subtotal + shippingCost + doorFee

    // Generate order number
    const orderNumber = await generateOrderNumber(supabase)

    // Customer full name
    const customerName = `${orderData.billing.first_name} ${orderData.billing.last_name}`

    // Create order - using schema columns directly
    const { data: order, error: orderError } = await supabase
        .from('orders')
        .insert({
            order_number: orderNumber,
            customer_name: customerName,
            customer_email: orderData.billing.email,
            customer_phone: orderData.billing.phone,
            shipping_address: {
                first_name: orderData.shipping.first_name,
                last_name: orderData.shipping.last_name,
                address: orderData.shipping.address_1,
                city: orderData.shipping.city,
                postcode: orderData.shipping.postcode,
                country: orderData.shipping.country,
            },
            payment_method: orderData.payment_method === 'bacs' ? 'transfer' : 'door',
            subtotal: subtotal,
            shipping_cost: shippingCost,
            door_fee: doorFee,
            discount_amount: 0,
            total: total,
            status: 'pending',
            notes: orderData.customer_note || null,
            user_id: orderData.user_id || null, // For customer notifications
        })
        .select('id, order_number, total, status')
        .single()

    if (orderError || !order) {
        console.error('[Create Order Error]', orderError)
        throw new Error('Sipariş oluşturulamadı: ' + (orderError?.message || 'Bilinmeyen hata'))
    }

    // Create order items
    const itemsToInsert = orderItems.map(item => ({
        ...item,
        order_id: order.id,
    }))

    const { error: itemsError } = await supabase
        .from('order_items')
        .insert(itemsToInsert)

    if (itemsError) {
        console.error('[Create Order Items Error]', itemsError)
        // Order is created, items failed - still return order
    }

    // Create notification for admin
    try {
        await supabase
            .from('notifications')
            .insert({
                title: `🛒 Yeni Sipariş: ${order.order_number}`,
                message: `${customerName} tarafından ${total.toFixed(2)} TL tutarında yeni sipariş alındı.`,
                type: 'order',
                is_read: false,
                user_id: null, // null = admin notification (for all admins)
            })
    } catch (notifError) {
        console.error('[Create Notification Error]', notifError)
        // Don't fail order if notification fails
    }

    return {
        id: order.id,
        order_number: order.order_number,
        total: order.total,
        status: order.status,
    }
}

/**
 * Get order by ID
 */
export async function getOrderById(orderId: string): Promise<OrderResult | null> {
    const supabase = createClient(supabaseUrl, supabaseAnonKey)

    try {
        const { data: order, error } = await supabase
            .from('orders')
            .select('id, order_number, total, status')
            .eq('id', orderId)
            .single()

        if (error || !order) {
            return null
        }

        return order
    } catch {
        return null
    }
}
