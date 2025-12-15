import { createClient } from '@supabase/supabase-js'

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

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
}

interface OrderResult {
    id: string
    order_number: string
    total_amount: number
    status: string
}

/**
 * Generate a unique order number
 */
function generateOrderNumber(): string {
    const date = new Date()
    const year = date.getFullYear().toString().slice(-2)
    const month = (date.getMonth() + 1).toString().padStart(2, '0')
    const day = date.getDate().toString().padStart(2, '0')
    const random = Math.random().toString(36).substring(2, 6).toUpperCase()
    return `HLW-${year}${month}${day}-${random}`
}

/**
 * Create a new order in Supabase
 */
export async function createOrder(orderData: CreateOrderData): Promise<OrderResult> {
    const supabase = createClient(supabaseUrl, supabaseServiceKey)

    // First, get or create customer
    let customerId: string | null = null

    // Check if customer exists by email
    const { data: existingCustomer } = await supabase
        .from('customers')
        .select('id')
        .eq('email', orderData.billing.email)
        .single()

    if (existingCustomer) {
        customerId = existingCustomer.id
    } else {
        // Create new customer
        const { data: newCustomer, error: customerError } = await supabase
            .from('customers')
            .insert({
                email: orderData.billing.email,
                first_name: orderData.billing.first_name,
                last_name: orderData.billing.last_name,
                phone: orderData.billing.phone,
                address: orderData.billing.address_1,
                city: orderData.billing.city,
                is_active: true,
                total_orders: 0,
                total_spent: 0,
            })
            .select('id')
            .single()

        if (customerError) {
            console.error('[Create Customer Error]', customerError)
            throw new Error('Müşteri oluşturulamadı')
        }
        customerId = newCustomer.id
    }

    // Fetch product prices to calculate totals
    const productIds = orderData.line_items.map(item => item.product_id)
    const { data: products, error: productsError } = await supabase
        .from('products')
        .select('id, name, price, cost_price, images')
        .in('id', productIds)

    if (productsError || !products) {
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
            variant_id: item.variant_id || null,
            quantity: item.quantity,
            unit_price: unitPrice,
            total_price: totalPrice,
            cost_price: product.cost_price || 0,
            product_name: product.name,
            product_image: product.images?.[0] || null,
        }
    })

    // Calculate shipping and total
    const shippingFee = subtotal >= 500 ? 0 : 49.9 // Free shipping over 500 TL
    const codFee = orderData.payment_method === 'cod' ? 10 : 0 // COD extra fee
    const totalAmount = subtotal + shippingFee + codFee

    // Generate order number
    const orderNumber = generateOrderNumber()

    // Create order
    const { data: order, error: orderError } = await supabase
        .from('orders')
        .insert({
            order_number: orderNumber,
            customer_id: customerId,
            status: 'pending',
            subtotal: subtotal,
            shipping_fee: shippingFee,
            total_amount: totalAmount,
            payment_method: orderData.payment_method === 'bacs' ? 'bank_transfer' : 'cash_on_delivery',
            payment_status: 'pending',
            shipping_address: {
                first_name: orderData.shipping.first_name,
                last_name: orderData.shipping.last_name,
                address: orderData.shipping.address_1,
                city: orderData.shipping.city,
                postcode: orderData.shipping.postcode,
                country: orderData.shipping.country,
            },
            billing_address: {
                first_name: orderData.billing.first_name,
                last_name: orderData.billing.last_name,
                address: orderData.billing.address_1,
                city: orderData.billing.city,
                postcode: orderData.billing.postcode,
                country: orderData.billing.country,
                email: orderData.billing.email,
                phone: orderData.billing.phone,
            },
            notes: orderData.customer_note || null,
        })
        .select('id, order_number, total_amount, status')
        .single()

    if (orderError || !order) {
        console.error('[Create Order Error]', orderError)
        throw new Error('Sipariş oluşturulamadı')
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
        // Order is created, items failed - log but don't throw
    }

    // Update customer order count and total spent
    await supabase.rpc('increment_customer_stats', {
        p_customer_id: customerId,
        p_order_amount: totalAmount,
    }).catch(() => {
        // If RPC doesn't exist, update manually
        supabase
            .from('customers')
            .update({
                total_orders: (existingCustomer ? 1 : 1), // simplified
                total_spent: totalAmount,
            })
            .eq('id', customerId)
    })

    return {
        id: order.id,
        order_number: order.order_number,
        total_amount: order.total_amount,
        status: order.status,
    }
}

/**
 * Get order by ID
 */
export async function getOrderById(orderId: string): Promise<OrderResult | null> {
    const supabase = createClient(supabaseUrl, supabaseServiceKey)

    try {
        const { data: order, error } = await supabase
            .from('orders')
            .select('id, order_number, total_amount, status')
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
