import { NextRequest, NextResponse } from 'next/server'

/**
 * Admin Message Webhook - Triggers Push Notification
 * 
 * This endpoint is called when admin sends a message/reply to customer.
 * It sends a push notification to the customer via OneSignal.
 * 
 * POST /api/webhooks/admin-message
 * Body: { 
 *   user_email: string,
 *   message_preview: string,
 *   store_id: string
 * }
 */

import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
)

export async function POST(req: NextRequest) {
  try {
    const body = await req.json()
    const { user_email, message_preview, store_id, subject } = body

    if (!user_email || !store_id) {
      return NextResponse.json({ error: 'Missing required fields' }, { status: 400 })
    }

    // 1. Get store settings for OneSignal keys
    const { data: store, error: storeError } = await supabase
      .from('stores')
      .select('integrations, name')
      .eq('id', store_id)
      .single()

    if (storeError || !store) {
      console.error('[Admin Message Webhook] Store not found:', storeError)
      return NextResponse.json({ error: 'Store not found' }, { status: 404 })
    }

    const onesignal_app_id = store.integrations?.onesignal_app_id
    const onesignal_api_key = store.integrations?.onesignal_api_key

    if (!onesignal_app_id || !onesignal_api_key) {
      console.log('[Admin Message Webhook] OneSignal not configured, skipping push')
      return NextResponse.json({ success: true, skipped: true, reason: 'OneSignal not configured' })
    }

    // 2. Create in-app notification record
    const { data: user } = await supabase
      .from('auth.users')
      .select('id')
      .eq('email', user_email)
      .single()

    if (user) {
      await supabase.from('notifications').insert({
        user_id: user.id,
        store_id,
        type: 'admin_message',
        title: `💬 ${store.name}'den yeni mesaj`,
        message: message_preview?.substring(0, 100) || 'Yeni bir mesajınız var.',
        data: { subject },
        is_read: false,
      })
    }

    // 3. Send OneSignal Push Notification
    const pushTitle = `💬 ${store.name}`
    const pushMessage = subject || message_preview?.substring(0, 50) || 'Yeni bir mesajınız var.'

    const notificationPayload = {
      app_id: onesignal_app_id,
      filters: [
        { field: 'tag', key: 'email', relation: '=', value: user_email }
      ],
      headings: { en: pushTitle, tr: pushTitle },
      contents: { en: pushMessage, tr: pushMessage },
      url: `https://hlwlikit.com/hesabim/mesajlarim`,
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
    console.error('[Admin Message Webhook Error]', error)
    return NextResponse.json({ error: 'Webhook processing failed' }, { status: 500 })
  }
}

export async function GET() {
  return NextResponse.json({ 
    status: 'ok', 
    endpoint: 'admin-message webhook'
  })
}
