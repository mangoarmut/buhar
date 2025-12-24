import { NextRequest, NextResponse } from 'next/server'

/**
 * OneSignal Notification Proxy API
 * 
 * This endpoint proxies OneSignal API calls to avoid CORS issues.
 * The admin panel calls this instead of OneSignal directly.
 * 
 * POST /api/notifications/send
 * Body: { 
 *   title: string, 
 *   message: string, 
 *   url?: string,
 *   onesignal_app_id: string,
 *   onesignal_api_key: string 
 * }
 */

export async function POST(req: NextRequest) {
  try {
    const body = await req.json()
    const { title, message, url, onesignal_app_id, onesignal_api_key } = body

    if (!onesignal_app_id || !onesignal_api_key) {
      return NextResponse.json({ error: 'Missing OneSignal credentials' }, { status: 400 })
    }

    if (!title || !message) {
      return NextResponse.json({ error: 'Title and message are required' }, { status: 400 })
    }

    // Build notification payload
    const notificationPayload: any = {
      app_id: onesignal_app_id,
      included_segments: ['Subscribed Users'],
      headings: { en: title, tr: title },
      contents: { en: message, tr: message },
    }

    // Add URL if provided
    if (url) {
      notificationPayload.url = url
    }

    // Send to OneSignal
    const response = await fetch('https://onesignal.com/api/v1/notifications', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        'Authorization': `Basic ${onesignal_api_key}`,
      },
      body: JSON.stringify(notificationPayload),
    })

    const result = await response.json()

    if (!response.ok) {
      console.error('[OneSignal Error]', result)
      return NextResponse.json({ 
        error: result.errors?.[0] || 'OneSignal API error',
        details: result 
      }, { status: response.status })
    }

    return NextResponse.json({
      success: true,
      notification_id: result.id,
      recipients: result.recipients,
    })

  } catch (error) {
    console.error('[Notification Send Error]', error)
    return NextResponse.json({ error: 'Failed to send notification' }, { status: 500 })
  }
}

// GET for testing
export async function GET() {
  return NextResponse.json({ 
    status: 'ok', 
    message: 'Use POST to send notifications',
    example: {
      title: 'Test Notification',
      message: 'Hello World!',
      onesignal_app_id: 'your-app-id',
      onesignal_api_key: 'your-api-key'
    }
  })
}
