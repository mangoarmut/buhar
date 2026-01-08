import { NextRequest, NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'

/**
 * POST /api/push/subscribe
 * Save a push subscription to the database
 */
export async function POST(request: NextRequest) {
    try {
        const body = await request.json()
        const { subscription, storeId } = body

        if (!subscription?.endpoint || !subscription?.keys?.p256dh || !subscription?.keys?.auth) {
            return NextResponse.json(
                { error: 'Invalid subscription data' },
                { status: 400 }
            )
        }

        const supabase = await createClient()
        
        // Get current user (optional - can subscribe without login)
        const { data: { user } } = await supabase.auth.getUser()

        // Upsert subscription (update if endpoint exists)
        const { data, error } = await supabase
            .from('push_subscriptions')
            .upsert({
                user_id: user?.id || null,
                store_id: storeId || null,
                endpoint: subscription.endpoint,
                p256dh: subscription.keys.p256dh,
                auth: subscription.keys.auth,
                user_agent: request.headers.get('user-agent') || null,
                last_used_at: new Date().toISOString()
            }, {
                onConflict: 'endpoint'
            })
            .select()
            .single()

        if (error) {
            console.error('Push subscription error:', error)
            return NextResponse.json(
                { error: 'Failed to save subscription' },
                { status: 500 }
            )
        }

        return NextResponse.json({ success: true, id: data.id })
    } catch (error) {
        console.error('Push subscribe error:', error)
        return NextResponse.json(
            { error: 'Internal server error' },
            { status: 500 }
        )
    }
}

/**
 * DELETE /api/push/subscribe
 * Remove a push subscription
 */
export async function DELETE(request: NextRequest) {
    try {
        const body = await request.json()
        const { endpoint } = body

        if (!endpoint) {
            return NextResponse.json(
                { error: 'Endpoint required' },
                { status: 400 }
            )
        }

        const supabase = await createClient()
        
        await supabase
            .from('push_subscriptions')
            .delete()
            .eq('endpoint', endpoint)

        return NextResponse.json({ success: true })
    } catch (error) {
        console.error('Push unsubscribe error:', error)
        return NextResponse.json(
            { error: 'Internal server error' },
            { status: 500 }
        )
    }
}
