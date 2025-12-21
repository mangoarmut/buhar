interface NotificationPayload {
  contents: { [key: string]: string }
  headings?: { [key: string]: string }
  subtitle?: { [key: string]: string }
  data?: any
  included_segments?: string[]
  include_player_ids?: string[]
}

export async function sendNotification(
  message: string, 
  heading: string = 'Yeni Bildirim',
  data: any = {},
  appId?: string,
  apiKey?: string
): Promise<boolean> {
  // Use passed keys or fall back to env (for backward compatibility or default)
  const finalAppId = appId || process.env.ONESIGNAL_APP_ID
  const finalApiKey = apiKey || process.env.ONESIGNAL_API_KEY

  if (!finalAppId || !finalApiKey) {
    console.warn('[OneSignal] Credentials missing (AppID or Key). Skipping notification.')
    return false
  }

  const payload: NotificationPayload = {
    contents: { en: message, tr: message },
    headings: { en: heading, tr: heading },
    included_segments: ['All'], // Send to all subscribed users (Admins of that app)
    data: data,
  }

  try {
    const response = await fetch('https://onesignal.com/api/v1/notifications', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Basic ${finalApiKey}`,
      },
      body: JSON.stringify({
        app_id: finalAppId,
        ...payload
      }),
    })

    const responseData = await response.json()
    
    if (responseData.errors) {
      console.error('[OneSignal] Error sending notification:', responseData.errors)
      return false
    }

    console.log('[OneSignal] Notification sent successfully:', responseData)
    return true
  } catch (error) {
    console.error('[OneSignal] Exception sending notification:', error)
    return false
  }
}
