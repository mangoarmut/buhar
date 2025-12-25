import { NextRequest, NextResponse } from 'next/server'
import { createOrder } from '@/lib/orders'

export async function POST(request: NextRequest) {
    try {
        const body = await request.json()

        const {
            firstName,
            lastName,
            email,
            phone,
            address,
            city,
            district,
            postcode,
            paymentMethod,
            items,
            customerNote,
        } = body

        // Validate required fields
        if (!firstName || !lastName || !email || !phone || !address || !city || !district || !items?.length) {
            return NextResponse.json(
                { error: 'Gerekli alanlar eksik' },
                { status: 400 }
            )
        }

        // Map payment method
        const paymentMethodMap: Record<string, { method: 'bacs' | 'cod'; title: string }> = {
            'bank-transfer': { method: 'bacs', title: 'Havale / EFT' },
            'cash-on-delivery': { method: 'cod', title: 'Kapıda Ödeme' },
            'eft': { method: 'bacs', title: 'Havale / EFT' },
            'cod': { method: 'cod', title: 'Kapıda Ödeme' },
        }

        const payment = paymentMethodMap[paymentMethod]
        if (!payment) {
            return NextResponse.json(
                { error: 'Geçersiz ödeme yöntemi' },
                { status: 400 }
            )
        }

        const orderData = {
            payment_method: payment.method,
            payment_method_title: payment.title,
            billing: {
                first_name: firstName,
                last_name: lastName,
                address_1: address,
                city: city,
                district: district,
                postcode: postcode || '',
                country: 'TR',
                email: email,
                phone: phone,
            },
            shipping: {
                first_name: firstName,
                last_name: lastName,
                address_1: address,
                city: city,
                district: district,
                postcode: postcode || '',
                country: 'TR',
            },
            line_items: items.map((item: { id: string; quantity: number; variantId?: string }) => ({
                product_id: item.id,
                quantity: item.quantity,
                variant_id: item.variantId,
            })),
            customer_note: customerNote || undefined,
            user_id: body.userId || undefined, // Pass user_id for notifications
        }

        // Create order in Supabase
        const order = await createOrder(orderData)

        return NextResponse.json({
            success: true,
            orderId: order.id,
            orderNumber: order.order_number,
            total: order.total,
        })
    } catch (error) {
        console.error('[Create Order API Error]', error)
        return NextResponse.json(
            { error: error instanceof Error ? error.message : 'Sipariş oluşturulurken bir hata oluştu' },
            { status: 500 }
        )
    }
}
