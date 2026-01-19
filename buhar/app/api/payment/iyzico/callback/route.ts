import { createClient } from '@/lib/supabase/server'
import { NextResponse } from 'next/server'
import { IyzicoClient } from '@/lib/payment/iyzico-client'
import { cookies } from 'next/headers'

export async function POST(request: Request) {
    try {
        // Parse Body (x-www-form-urlencoded usually from Iyzico, but Next.js formData handles it)
        const formData = await request.formData()
        const token = formData.get('token') as string
        
        // Parse Query Params
        const { searchParams } = new URL(request.url)
        const orderId = searchParams.get('orderId')

        if (!token || !orderId) {
             return NextResponse.json({ error: 'Missing token or orderId' }, { status: 400 })
        }

        const supabase = await createClient()

        // 1. Fetch Order & Keys
        const { data: order, error: orderError } = await supabase
            .from('orders')
            .select('*, store:stores(*)')
            .eq('id', orderId)
            .single()

        if (orderError || !order) {
             return NextResponse.redirect(new URL(`/odeme?error=order_not_found`, request.url))
        }

        const store = order.store
        const paymentSettings = store.payment_settings || {}
        const apiKey = paymentSettings.iyzico_api_key
        const secretKey = paymentSettings.iyzico_secret_key

        if (!apiKey || !secretKey) {
             return NextResponse.redirect(new URL(`/odeme?error=config_missing`, request.url))
        }

        // 2. Verify with Iyzico
        const iyzico = new IyzicoClient(apiKey, secretKey, 'https://api.iyzipay.com')
        const result = await iyzico.retrieveCheckoutForm(token)

        if (result.status === 'success' && result.paymentStatus === 'SUCCESS') {
            // 3. Payment Successful
            await supabase
                .from('orders')
                .update({ 
                    status: 'approved', // or 'processing'
                    payment_method: 'credit_card',
                    // potentially store payment_id: result.paymentId 
                })
                .eq('id', orderId)

            // Redirect to Success Page
            return NextResponse.redirect(new URL(`/siparis/tamamlandi?id=${orderId}`, request.url))
        } else {
             // 4. Payment Failed
             const errorMessage = result.errorMessage || 'Ödeme başarısız oldu.'
             return NextResponse.redirect(new URL(`/odeme?error=${encodeURIComponent(errorMessage)}`, request.url))
        }

    } catch (error: any) {
        console.error('Payment Callback Error:', error)
        return NextResponse.redirect(new URL(`/odeme?error=system_error`, request.url))
    }
}
