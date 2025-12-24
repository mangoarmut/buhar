import { NextRequest, NextResponse } from 'next/server'

/**
 * Order Update Webhook - Triggers Push Notification
 * 
 * This endpoint is called by Supabase database trigger when order status changes.
 * It sends a push notification to the customer via OneSignal.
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

import { createClient } from '@supabase/supabase-js'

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

    // 1. Get store settings for OneSignal keys
    const { data: store, error: storeError } = await supabase
      .from('stores')
      .select('integrations, name')
      .eq('id', store_id)
      .single()

    if (storeError || !store) {
      console.error('[Order Webhook] Store not found:', storeError)
      return NextResponse.json({ error: 'Store not found' }, { status: 404 })
    }

    const onesignal_app_id = store.integrations?.onesignal_app_id
    const onesignal_api_key = store.integrations?.onesignal_api_key

    if (!onesignal_app_id || !onesignal_api_key) {
      console.log('[Order Webhook] OneSignal not configured, skipping push')
      return NextResponse.json({ success: true, skipped: true, reason: 'OneSignal not configured' })
    }

    // 2. Create in-app notification record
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

    // 3. Send OneSignal Push Notification
    const pushTitle = `${store.name} - Sipariş Güncelleme`
    const pushMessage = tracking_number
      ? `#${order_number} ${STATUS_LABELS[new_status] || new_status}. Takip: ${tracking_number}`
      : `#${order_number} ${STATUS_LABELS[new_status] || new_status}`

    const notificationPayload = {
      app_id: onesignal_app_id,
      // Target specific user by email tag
      filters: [
        { field: 'tag', key: 'email', relation: '=', value: customer_email }
      ],
      headings: { en: pushTitle, tr: pushTitle },
      contents: { en: pushMessage, tr: pushMessage },
      url: `https://hlwlikit.com/hesabim/siparislerim/${order_id}`,
    }

    const pushResponse = await fetch('https://onesignal.com/api/v1/notifications', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Basic ${onesignal_api_key}`,
      },
      body: JSON.stringify(notificationPayload),
    })

    const pushResult = await pushResponse.json()

    return NextResponse.json({
      success: true,
      notification_created: !!user,
      push_sent: pushResponse.ok,
      push_recipients: pushResult.recipients || 0,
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
    endpoint: 'order-update webhook',
    usage: 'POST with order_id, order_number, customer_email, new_status, store_id'
  })
}
