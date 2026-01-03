import { NextRequest, NextResponse } from 'next/server'
import webpush from 'web-push'
import { createClient } from '@supabase/supabase-js'

/**
 * Order Update Webhook - Triggers Push Notification
 * 
 * This endpoint is called by Supabase database trigger when order status changes.
 * It sends a push notification to the customer via Native Web Push.
 * 
 * POST /api/webhooks/order-update
 * Body: { 
 *   order_id: string,
 *   order_number: string,
 *   customer_email: string,
 *   new_status: string,
 *   store_id: string
 * }
 */

// Initialize web-push
const VAPID_PUBLIC_KEY = process.env.NEXT_PUBLIC_VAPID_PUBLIC_KEY!
const VAPID_PRIVATE_KEY = process.env.VAPID_PRIVATE_KEY!
const VAPID_SUBJECT = process.env.VAPID_SUBJECT || 'mailto:admin@hlwlikit.com'

if (VAPID_PUBLIC_KEY && VAPID_PRIVATE_KEY) {
  webpush.setVapidDetails(VAPID_SUBJECT, VAPID_PUBLIC_KEY, VAPID_PRIVATE_KEY)
}

const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
)

// Status labels in Turkish
const STATUS_LABELS: Record<string, string> = {
  'pending': '⏳ Beklemede',
  'confirmed': '✅ Onaylandı',
  'processing': '📦 Hazırlanıyor',
  'shipped': '🚚 Kargoya Verildi',
  'delivered': '🎉 Teslim Edildi',
  'cancelled': '❌ İptal Edildi',
  'refunded': '💰 İade Edildi',
}

export async function POST(req: NextRequest) {
  try {
    const body = await req.json()
    const { order_id, order_number, customer_email, new_status, store_id, tracking_number } = body

    if (!order_id || !new_status || !store_id) {
      return NextResponse.json({ error: 'Missing required fields' }, { status: 400 })
    }

    // 1. Get store info
    const { data: store, error: storeError } = await supabase
      .from('stores')
      .select('name')
      .eq('id', store_id)
      .single()

    if (storeError || !store) {
      console.error('[Order Webhook] Store not found:', storeError)
      return NextResponse.json({ error: 'Store not found' }, { status: 404 })
    }

    // 2. Find user by email and create in-app notification
    const { data: user } = await supabase
      .from('auth.users')
      .select('id')
      .eq('email', customer_email)
      .single()

    if (user) {
      await supabase.from('notifications').insert({
        user_id: user.id,
        store_id,
        type: 'order_update',
        title: `Sipariş Durumu: ${STATUS_LABELS[new_status] || new_status}`,
        message: tracking_number 
          ? `#${order_number} numaralı siparişiniz ${STATUS_LABELS[new_status] || new_status}. Takip No: ${tracking_number}` 
          : `#${order_number} numaralı siparişiniz ${STATUS_LABELS[new_status] || new_status}.`,
        data: { order_id, order_number, new_status, tracking_number },
        is_read: false,
      })
    }

    // 3. Send Native Web Push Notification
    if (!VAPID_PUBLIC_KEY || !VAPID_PRIVATE_KEY) {
      console.log('[Order Webhook] VAPID keys not configured, skipping push')
      return NextResponse.json({ success: true, skipped: true, reason: 'VAPID not configured' })
    }

    // Get user's push subscriptions
    const { data: subscriptions } = await supabase
      .from('push_subscriptions')
      .select('*')
      .eq('user_id', user?.id)

    if (!subscriptions || subscriptions.length === 0) {
      return NextResponse.json({ 
        success: true, 
        notification_created: !!user,
        push_sent: false,
        reason: 'No push subscriptions found'
      })
    }

    // Prepare push payload
    const pushTitle = `${store.name} - Sipariş Güncelleme`
    const pushMessage = tracking_number
      ? `#${order_number} ${STATUS_LABELS[new_status] || new_status}. Takip: ${tracking_number}`
      : `#${order_number} ${STATUS_LABELS[new_status] || new_status}`

    const payload = JSON.stringify({
      title: pushTitle,
      body: pushMessage,
      icon: '/android-chrome-192x192.png',
      url: `/hesabim/siparislerim/${order_id}`,
      tag: `order-${order_id}`,
    })

    // Send to all user subscriptions
    let sent = 0
    let failed = 0

    for (const sub of subscriptions) {
      try {
        await webpush.sendNotification(
          {
            endpoint: sub.endpoint,
            keys: { p256dh: sub.p256dh, auth: sub.auth }
          },
          payload
        )
        sent++
        
        // Update last_used_at
        await supabase
          .from('push_subscriptions')
          .update({ last_used_at: new Date().toISOString() })
          .eq('id', sub.id)
      } catch (err: any) {
        failed++
        // Remove invalid subscriptions
        if (err.statusCode === 404 || err.statusCode === 410) {
          await supabase.from('push_subscriptions').delete().eq('id', sub.id)
        }
      }
    }

    return NextResponse.json({
      success: true,
      notification_created: !!user,
      push_sent: sent > 0,
      push_recipients: sent,
      push_failed: failed,
    })

  } catch (error) {
    console.error('[Order Webhook Error]', error)
    return NextResponse.json({ error: 'Webhook processing failed' }, { status: 500 })
  }
}

// Health check
export async function GET() {
  return NextResponse.json({ 
    status: 'ok', 
    endpoint: 'order-update webhook (Native Web Push)',
    usage: 'POST with order_id, order_number, customer_email, new_status, store_id'
  })
}
