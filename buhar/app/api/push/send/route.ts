import { NextRequest, NextResponse } from 'next/server'
import webpush from 'web-push'
import { createClient } from '@supabase/supabase-js'

// Initialize web-push with VAPID keys
const VAPID_PUBLIC_KEY = process.env.NEXT_PUBLIC_VAPID_PUBLIC_KEY!
const VAPID_PRIVATE_KEY = process.env.VAPID_PRIVATE_KEY!
const VAPID_SUBJECT = process.env.VAPID_SUBJECT || 'mailto:admin@hlwlikit.com'

if (VAPID_PUBLIC_KEY && VAPID_PRIVATE_KEY) {
    webpush.setVapidDetails(VAPID_SUBJECT, VAPID_PUBLIC_KEY, VAPID_PRIVATE_KEY)
}

// Service role client definition moved inside handler to prevent build-time error

interface PushPayload {
    title: string
    body: string
    icon?: string
    badge?: string
    url?: string
    tag?: string
    data?: Record<string, any>
}

/**
 * POST /api/push/send
 * Send push notification to specific users or all store subscribers
 * 
 * Body:
 * - userId?: string - Send to specific user
 * - storeId?: string - Send to all store subscribers
 * - endpoint?: string - Send to specific endpoint
 * - title: string - Notification title
 * - body: string - Notification body
 * - url?: string - Click action URL
 * - icon?: string - Notification icon
 */
/**
 * Options method for CORS preflight
 */
export async function OPTIONS() {
    return NextResponse.json({}, {
        headers: {
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods': 'POST, OPTIONS',
            'Access-Control-Allow-Headers': 'Content-Type, Authorization',
        },
    })
}

export async function POST(request: NextRequest) {
    // Service role client for reading all subscriptions
    const supabaseAdmin = createClient(
        process.env.NEXT_PUBLIC_SUPABASE_URL!,
        process.env.SUPABASE_SERVICE_ROLE_KEY!
    )

    // CORS headers for the response
    const corsHeaders = {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'POST, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    }

    try {
        // Verify authorization (admin only)
        const authHeader = request.headers.get('authorization')
        const apiKey = process.env.PUSH_API_SECRET || 'hlwlikit-push-secret'

        if (authHeader !== `Bearer ${apiKey}`) {
            return NextResponse.json(
                { error: 'Unauthorized' },
                { status: 401, headers: corsHeaders }
            )
        }

        const body = await request.json()
        const { userId, storeId, endpoint, title, body: messageBody, url, icon } = body

        if (!title || !messageBody) {
            return NextResponse.json(
                { error: 'Title and body are required' },
                { status: 400, headers: corsHeaders }
            )
        }

        // Build query for subscriptions
        let query = supabaseAdmin.from('push_subscriptions').select('*')

        if (endpoint) {
            query = query.eq('endpoint', endpoint)
        } else if (userId) {
            query = query.eq('user_id', userId)
        } else if (storeId) {
            query = query.eq('store_id', storeId)
        } else {
            return NextResponse.json(
                { error: 'Must specify userId, storeId, or endpoint' },
                { status: 400, headers: corsHeaders }
            )
        }

        const { data: subscriptions, error } = await query

        if (error) {
            console.error('Error fetching subscriptions:', error)
            return NextResponse.json(
                { error: 'Failed to fetch subscriptions' },
                { status: 500, headers: corsHeaders }
            )
        }

        if (!subscriptions || subscriptions.length === 0) {
            return NextResponse.json({
                success: true,
                sent: 0,
                message: 'No subscriptions found'
            }, { headers: corsHeaders })
        }

        // Prepare push payload
        const payload: PushPayload = {
            title,
            body: messageBody,
            icon: icon || '/android-chrome-192x192.png',
            badge: '/android-chrome-192x192.png',
            url: url || '/',
            tag: `notification-${Date.now()}`,
            data: { url: url || '/' }
        }

        // --- NEW: Persist to 'notifications' table ---
        if (userId) {
            try {
                await supabaseAdmin.from('notifications').insert({
                    user_id: userId,
                    title: title,
                    message: messageBody,
                    type: 'info', // Default type, could add logic to vary based on context
                    is_read: false,
                })
            } catch (persistError) {
                console.error('Failed to persist notification:', persistError)
                // Non-blocking: continue to send push
            }
        }
        // ---------------------------------------------

        // Send to all subscriptions
        const results = await Promise.allSettled(
            subscriptions.map(async (sub) => {
                const pushSubscription = {
                    endpoint: sub.endpoint,
                    keys: {
                        p256dh: sub.p256dh,
                        auth: sub.auth
                    }
                }

                try {
                    await webpush.sendNotification(
                        pushSubscription,
                        JSON.stringify(payload)
                    )

                    // Update last_used_at
                    await supabaseAdmin
                        .from('push_subscriptions')
                        .update({ last_used_at: new Date().toISOString() })
                        .eq('id', sub.id)

                    return { success: true, endpoint: sub.endpoint }
                } catch (err: any) {
                    // Handle expired/invalid subscriptions
                    if (err.statusCode === 404 || err.statusCode === 410) {
                        // Remove invalid subscription
                        await supabaseAdmin
                            .from('push_subscriptions')
                            .delete()
                            .eq('id', sub.id)

                        return { success: false, expired: true, endpoint: sub.endpoint }
                    }
                    throw err
                }
            })
        )

        const sent = results.filter(r => r.status === 'fulfilled' && (r.value as any).success).length
        const failed = results.filter(r => r.status === 'rejected' || !(r.value as any).success).length
        const expired = results.filter(r =>
            r.status === 'fulfilled' && (r.value as any).expired
        ).length

        return NextResponse.json({
            success: true,
            sent,
            failed,
            expired,
            total: subscriptions.length
        }, { headers: corsHeaders })

    } catch (error) {
        console.error('Push send error:', error)
        return NextResponse.json(
            { error: 'Internal server error' },
            {
                status: 500, headers: {
                    'Access-Control-Allow-Origin': '*',
                    'Access-Control-Allow-Methods': 'POST, OPTIONS',
                    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
                }
            }
        )
    }
}
