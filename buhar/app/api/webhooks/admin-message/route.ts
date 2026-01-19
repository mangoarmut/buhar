import { NextRequest, NextResponse } from 'next/server'
import webpush from 'web-push'
import { createClient } from '@supabase/supabase-js'

/**
 * Admin Message Webhook - Triggers Push Notification
 * 
 * This endpoint is called when admin sends a message/reply to customer.
 * It sends a push notification to the customer via Native Web Push.
 * 
 * POST /api/webhooks/admin-message
 * Body: { 
 *   user_email: string,
 *   message_preview: string,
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

export async function POST(req: NextRequest) {
  try {
    const body = await req.json()
    const { user_email, message_preview, store_id, subject } = body

    if (!user_email || !store_id) {
      return NextResponse.json({ error: 'Missing required fields' }, { status: 400 })
    }

    // 1. Get store info
    const { data: store, error: storeError } = await supabase
      .from('stores')
      .select('name')
      .eq('id', store_id)
      .single()

    if (storeError || !store) {
      console.error('[Admin Message Webhook] Store not found:', storeError)
      return NextResponse.json({ error: 'Store not found' }, { status: 404 })
    }

    // 2. Find user and create in-app notification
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

    // 3. Send Native Web Push Notification
    if (!VAPID_PUBLIC_KEY || !VAPID_PRIVATE_KEY) {
      console.log('[Admin Message Webhook] VAPID keys not configured, skipping push')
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
    const pushTitle = `💬 ${store.name}`
    const pushMessage = subject || message_preview?.substring(0, 50) || 'Yeni bir mesajınız var.'

    const payload = JSON.stringify({
      title: pushTitle,
      body: pushMessage,
      icon: '/android-chrome-192x192.png',
      url: '/hesabim/mesajlarim',
      tag: 'admin-message',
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
        
        await supabase
          .from('push_subscriptions')
          .update({ last_used_at: new Date().toISOString() })
          .eq('id', sub.id)
      } catch (err: any) {
        failed++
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
    console.error('[Admin Message Webhook Error]', error)
    return NextResponse.json({ error: 'Webhook processing failed' }, { status: 500 })
  }
}

export async function GET() {
  return NextResponse.json({ 
    status: 'ok', 
    endpoint: 'admin-message webhook (Native Web Push)'
  })
}
