import { createClient } from '@/lib/supabase/server'
import { NextResponse } from 'next/server'
import { IyzicoClient } from '@/lib/payment/iyzico-client'
import { cookies } from 'next/headers'

export async function POST(request: Request) {
    try {
        const { orderId } = await request.json()
        
        if (!orderId) {
            return NextResponse.json({ error: 'Order ID is required' }, { status: 400 })
        }

        const supabase = await createClient()

        // 1. Fetch Order & Related Data
        const { data: order, error: orderError } = await supabase
            .from('orders')
            .select(`
                *,
                order_items (*),
                store:stores (*) 
            `)
            .eq('id', orderId)
            .single()

        if (orderError || !order) {
            return NextResponse.json({ error: 'Order not found' }, { status: 404 })
        }

        // 2. Get Payment Settings
        const store = order.store
        const paymentSettings = store.payment_settings || {}
        
        if (!paymentSettings.iyzico_enabled) {
             return NextResponse.json({ error: 'Iyzico payment is not enabled for this store' }, { status: 403 })
        }
        
        const apiKey = paymentSettings.iyzico_api_key
        const secretKey = paymentSettings.iyzico_secret_key
        // Default to production, check if there's a test mode flag (optional addition later)
        const baseUrl = 'https://api.iyzipay.com' 

        if (!apiKey || !secretKey) {
            return NextResponse.json({ error: 'Iyzico configuration is missing' }, { status: 500 })
        }

        // 3. Initialize Iyzico Client
        const iyzico = new IyzicoClient(apiKey, secretKey, baseUrl)

        // 4. Prepare Request
        // Calculate dynamic callback URL based on store domain or request host
        // Using headers to determine host for now
        const host = request.headers.get('host') || 'localhost:3000'
        const protocol = host.includes('localhost') ? 'http' : 'https'
        const callbackUrl = `${protocol}://${host}/api/payment/iyzico/callback?orderId=${orderId}`

        // Map Buyer
        const buyer = {
            id: order.customer_id || order.user_id || 'guest_user',
            name: order.customer_name.split(' ')[0] || 'Guest',
            surname: order.customer_name.split(' ').slice(1).join(' ') || 'User',
            gsmNumber: order.customer_phone || '+905555555555',
            email: order.customer_email,
            identityNumber: '11111111111', // Mandatory field, default for guests if not collected
            lastLoginDate: '2023-01-01 01:00:00',
            registrationDate: '2023-01-01 01:00:00',
            registrationAddress: order.shipping_address.address_line,
            ip: request.headers.get('x-forwarded-for') || '127.0.0.1',
            city: order.shipping_address.city,
            country: order.shipping_address.country || 'Turkey',
            zipCode: order.shipping_address.postal_code || '34732'
        }

        // Map Address
        const shippingAddress = {
            contactName: order.customer_name,
            city: order.shipping_address.city,
            country: order.shipping_address.country || 'Turkey',
            address: order.shipping_address.address_line,
            zipCode: order.shipping_address.postal_code || '34732'
        }
        
        // Billing same as shipping for now (unless we have separate billing in JSON)
        const billingAddress = {
            contactName: order.customer_name,
            city: order.shipping_address.city,
            country: order.shipping_address.country || 'Turkey',
            address: order.shipping_address.address_line,
            zipCode: order.shipping_address.postal_code || '34732'
        }

        // Map Basket Items
        const basketItems = order.order_items.map((item: any) => ({
            id: item.id,
            name: item.product_name,
            category1: 'General', // Default category
            itemType: 'PHYSICAL',
            price: item.total_price.toString()
        }))

        // Validation: Sum of item prices must equal total paid price (roughly) or Iyzico complains.
        // Actually Iyzico "price" in basket item is the total price for that row? Or unit price? 
        // Docs: "price" -> "Price of the item". Usually per-item * quantity? 
        // Wait, Iyzico Logic: basketItems sum should equal price.
        // `paidPrice` is the amount charged to card. 
        // `price` is the actual value.

        const requestData = {
            locale: 'tr',
            conversationId: order.order_number,
            price: order.total.toString(),
            paidPrice: order.total.toString(),
            currency: 'TRY',
            basketId: order.order_number,
            paymentGroup: 'PRODUCT',
            callbackUrl: callbackUrl,
            enabledInstallments: [2, 3, 6, 9],
            buyer: buyer,
            shippingAddress: shippingAddress,
            billingAddress: billingAddress,
            basketItems: basketItems
        }

        // 5. Create Form
        const result = await iyzico.createCheckoutFormInitialize(requestData)

        if (result.status === 'success') {
             return NextResponse.json({ 
                 status: 'success', 
                 paymentPageUrl: result.paymentPageUrl,
                 checkoutFormContent: result.checkoutFormContent,
                 token: result.token
             })
        } else {
            console.error('Iyzico Init Error:', result)
            return NextResponse.json({ 
                status: 'failure', 
                errorMessage: result.errorMessage,
                errorCode: result.errorCode 
            }, { status: 400 })
        }

    } catch (error: any) {
        console.error('Payment Init Exception:', error)
        return NextResponse.json({ error: error.message }, { status: 500 })
    }
}
