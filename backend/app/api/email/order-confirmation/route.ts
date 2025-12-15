import { NextRequest, NextResponse } from 'next/server'
import { sendOrderConfirmationEmail } from '@/lib/email'

export async function POST(request: NextRequest) {
    try {
        const body = await request.json()

        const { email, orderNumber, customerName, total, items } = body

        if (!email || !orderNumber || !customerName || !items) {
            return NextResponse.json(
                { error: 'Missing required fields' },
                { status: 400 }
            )
        }

        const success = await sendOrderConfirmationEmail(email, {
            orderNumber,
            customerName,
            total: parseFloat(total),
            items,
        })

        if (success) {
            return NextResponse.json({ success: true })
        } else {
            return NextResponse.json(
                { error: 'Failed to send email' },
                { status: 500 }
            )
        }
    } catch (error) {
        console.error('[Send Order Email Error]', error)
        return NextResponse.json(
            { error: 'Internal server error' },
            { status: 500 }
        )
    }
}
