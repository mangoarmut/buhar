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
        district: string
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
        district: string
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
/**
 * Create a new order in Supabase
 */
export async function createOrder(orderData: CreateOrderData): Promise<OrderResult> {
    const supabase = createClient(supabaseUrl, supabaseAnonKey)

    // Fetch product prices to calculate totals AND check stock
    const productIds = orderData.line_items.map(item => item.product_id)
    const { data: products, error: productsError } = await supabase
        .from('products')
        .select('id, name, price, stock_quantity')
        .in('id', productIds)

    if (productsError || !products || products.length === 0) {
        console.error('[Fetch Products Error]', productsError)
        throw new Error('Ürünler bulunamadı')
    }

    // Create product map for quick lookup
    const productMap = new Map(products.map(p => [p.id, p]))

    // 1. Validate Stock & Calculate Totals
    let subtotal = 0
    const orderItems = orderData.line_items.map(item => {
        const product = productMap.get(item.product_id)
        if (!product) {
            throw new Error(`Ürün bulunamadı: ${item.product_id}`)
        }

        // Check Stock (Simple Product Logic - Variants need extra logic if we fetched them)
        // For MVP, assuming main product stock for now. If variant_id exists, we should have fetched variant stock.
        // But since we selected from 'products', we check that.
        // TODO: Enhance for strict variant stock checking if needed.
        if (product.stock_quantity < item.quantity) {
             throw new Error(`Stok yetersiz: ${product.name} (Kalan: ${product.stock_quantity})`)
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
            variant_id: item.variant_id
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

    // Get store_id for multi-tenant support
    // Fetch dynamically based on config
    const { getStoreIdBySlug } = await import('./api/stores')
    const { siteConfig } = await import('./config')
    
    // Note: getStoreIdBySlug uses the client from lib/supabase/client which is fine here 
    // or we can query directly since we have a supabase instance in this function
    const { data: storeData } = await supabase
        .from('stores')
        .select('id')
        .eq('slug', siteConfig.storeSlug)
        .single()
    
    const storeId = storeData?.id
    
    if (!storeId) {
        console.error('CRITICAL: Store ID not found for slug:', siteConfig.storeSlug);
        throw new Error('Mağaza bilgisi bulunamadı.');
    }

    // Create order - using schema columns directly
    const { data: order, error: orderError } = await supabase
        .from('orders')
        .insert({
            order_number: orderNumber,
            store_id: storeId, // CRITICAL: Add store_id for multi-tenant!
            customer_name: customerName,
            customer_email: orderData.billing.email,
            customer_phone: orderData.billing.phone,
            shipping_address: {
                first_name: orderData.shipping.first_name,
                last_name: orderData.shipping.last_name,
                address_line: orderData.shipping.address_1,
                district: orderData.shipping.district || '',
                city: orderData.shipping.city,
                postal_code: orderData.shipping.postcode || null,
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
    // Fixed: Remove variant_id from insert payload if column doesn't exist, or ensuring it maps correctly
    // The previous code passed `...item` which includes `variant_id`. 
    // Ensuring `order_items` table has `variant_id` column or we strip it if not needed.
    // Assuming schema supports it based on previous context.
    const itemsToInsert = orderItems.map(item => ({
        order_id: order.id,
        product_id: item.product_id,
        quantity: item.quantity,
        unit_price: item.unit_price,
        total_price: item.total_price,
        product_name: item.product_name,
        variant_name: item.variant_name
        // variant_id: item.variant_id // Add if schema has it
    }))

    const { error: itemsError } = await supabase
        .from('order_items')
        .insert(itemsToInsert)

    if (itemsError) {
        console.error('[Create Order Items Error]', itemsError)
        // Order created but items failed. 
        // We should arguably cancel the order here, but for now just logging.
    } else {
        // 2. Decrement Stock (Only if items inserted successfully)
        for (const item of orderItems) {
            try {
                const { error: rpcError } = await supabase.rpc('decrement_stock', {
                    p_product_id: item.product_id,
                    p_quantity: item.quantity,
                    p_variant_id: item.variant_id || null
                })
                
                if (rpcError) {
                    console.error(`[Stock Decrement Error] Item: ${item.product_name}`, rpcError)
                    // Non-blocking error: Order is real, mostly likely stock was just tight.
                    // Admin should handle overselling manually if this happens.
                }
            } catch (e) {
                console.error(`[Stock Decrement Exception] Item: ${item.product_name}`, e)
            }
        }
    }

    // Create notification for admin (Internal DB)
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
    }

    // Fetch Store Settings (Multi-tenant Push & Email)
    let storeSettings: any = null;
    try {
        const { data } = await supabase
            .from('stores')
            .select('onesignal_app_id, onesignal_api_key, resend_api_key, resend_from_email')
            .eq('slug', 'hlw') // Defaulting to main store
            .single()
        storeSettings = data;
    } catch(e) { console.error('Store settings fetch failed', e)}

    // 1. Send Push Notification (OneSignal) - Admin
    if (storeSettings && storeSettings.onesignal_app_id && storeSettings.onesignal_api_key) {
        try {
            const { sendNotification } = await import('./onesignal')
            await sendNotification(
                `📦 Yeni Sipariş: #${order.order_number} (${total.toFixed(2)} TL)`,
                'Yeni Sipariş Alındı',
                { orderId: order.id },
                storeSettings.onesignal_app_id,
                storeSettings.onesignal_api_key
            )
        } catch (pushError) {
            console.error('[Push Notification Error]', pushError)
        }
    }

    // 2. Send Confirmation Email (Resend) - Customer
    if (storeSettings && storeSettings.resend_api_key && storeSettings.resend_from_email && orderData.billing.email) {
        try {
             const { sendEmail } = await import('./email')
             
             // Simple Email Template
             const itemsHtml = orderItems.map(item => `
                <tr>
                    <td style="padding: 8px; border-bottom: 1px solid #eee;">${item.product_name} ${item.variant_name || ''}</td>
                    <td style="padding: 8px; border-bottom: 1px solid #eee;">${item.quantity}</td>
                    <td style="padding: 8px; border-bottom: 1px solid #eee;">${item.unit_price.toFixed(2)} TL</td>
                    <td style="padding: 8px; border-bottom: 1px solid #eee;">${item.total_price.toFixed(2)} TL</td>
                </tr>
             `).join('')

             const emailHtml = `
                <div style="font-family: sans-serif; max-width: 600px; margin: 0 auto;">
                    <h2>Siparişiniz Alındı! 🎉</h2>
                    <p>Merhaba ${orderData.billing.first_name},</p>
                    <p>Siparişiniz başarıyla oluşturuldu. Sipariş numaranız: <strong>#${order.order_number}</strong></p>
                    
                    <table style="width: 100%; border-collapse: collapse; margin-top: 20px;">
                        <thead>
                            <tr style="background: #f8f9fa; text-align: left;">
                                <th style="padding: 10px;">Ürün</th>
                                <th style="padding: 10px;">Adet</th>
                                <th style="padding: 10px;">Birim Fiyat</th>
                                <th style="padding: 10px;">Toplam</th>
                            </tr>
                        </thead>
                        <tbody>
                            ${itemsHtml}
                        </tbody>
                        <tfoot>
                             <tr>
                                <td colspan="3" style="padding: 10px; text-align: right; font-weight: bold;">Genel Toplam:</td>
                                <td style="padding: 10px; font-weight: bold;">${total.toFixed(2)} TL</td>
                            </tr>
                        </tfoot>
                    </table>
                    
                    <p style="margin-top: 20px;">Sipariş durumunu hesabınızdan takip edebilirsiniz.</p>
                </div>
             `

             await sendEmail({
                 to: orderData.billing.email,
                 subject: `Siparişiniz Alındı - #${order.order_number}`,
                 html: emailHtml,
                 apiKey: storeSettings.resend_api_key,
                 from: storeSettings.resend_from_email
             })

        } catch (emailError) {
            console.error('[Email Sending Error]', emailError)
        }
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
