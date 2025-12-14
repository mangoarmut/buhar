import { NextRequest, NextResponse } from 'next/server'
import { revalidatePath } from 'next/cache'

/**
 * On-Demand Revalidation Webhook
 * 
 * Authentication via URL query parameter: ?secret=YOUR_SECRET
 * Example: /api/revalidate?secret=hlwlikit-revalidate-2024-secret
 */

export async function POST(request: NextRequest) {
    try {
        // Check secret from URL query parameter
        const secret = request.nextUrl.searchParams.get('secret')
        const expectedSecret = process.env.REVALIDATE_SECRET

        if (!expectedSecret) {
            console.error('[Revalidation] REVALIDATE_SECRET not configured')
            return NextResponse.json({ error: 'Server error' }, { status: 500 })
        }

        if (secret !== expectedSecret) {
            console.log('[Revalidation] Invalid secret')
            return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
        }

        // Get body
        const rawBody = await request.text()
        let body: Record<string, unknown> = {}
        try {
            body = JSON.parse(rawBody)
        } catch {
            // OK if empty
        }

        // Get WooCommerce resource type
        const wcResource = request.headers.get('x-wc-webhook-resource')

        const revalidated: string[] = []

        if (wcResource === 'product' || (body as { id?: unknown }).id) {
            revalidatePath('/')
            revalidatePath('/urunler')
            const slug = (body as { slug?: string }).slug || (body as { id?: string | number }).id
            if (slug) {
                revalidatePath(`/urun/${slug}`)
                revalidated.push(`/urun/${slug}`)
            }
            revalidated.push('/', '/urunler')
        } else {
            revalidatePath('/')
            revalidatePath('/urunler')
            revalidated.push('/', '/urunler')
        }

        console.log('[Revalidation] Success:', revalidated)

        return NextResponse.json({
            success: true,
            revalidated,
            timestamp: new Date().toISOString(),
        })
    } catch (error) {
        console.error('[Revalidation Error]', error)
        return NextResponse.json({ error: 'Internal error' }, { status: 500 })
    }
}

export async function GET(request: NextRequest) {
    const secret = request.nextUrl.searchParams.get('secret')
    const expectedSecret = process.env.REVALIDATE_SECRET

    return NextResponse.json({
        status: 'ok',
        authenticated: secret === expectedSecret,
    })
}
