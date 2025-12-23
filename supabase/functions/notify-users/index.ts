import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.21.0"

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // 1. Parse Database Webhook Payload
    const payload = await req.json()
    console.log("Webhook Payload:", JSON.stringify(payload))

    const { type, table, record, old_record } = payload

    if (type !== 'UPDATE') {
      return new Response(JSON.stringify({ message: 'Only UPDATE events supported' }), { headers: corsHeaders })
    }

    // 2. Fetch Store Settings to get OneSignal Keys
    // We assume single store mainly, or we could look up store_id if records have it
    // For now, let's just fetch the first active store's keys as a fallback or assume store_id is relevant
    const { data: store, error: storeError } = await supabase
      .from('stores')
      .select('integrations')
      .limit(1)
      .maybeSingle()

    if (storeError || !store) throw new Error('Store config not found')
    
    // Parse integrations JSON
    const integrations = store.integrations || {}
    // Support both naming conventions just in case
    const appId = integrations.onesignal_app_id || integrations.onesignalAppId
    const apiKey = integrations.onesignal_api_key || integrations.onesignalApiKey

    if (!appId || !apiKey) {
      console.log('OneSignal keys missing in store settings')
      return new Response(JSON.stringify({ message: 'OneSignal not configured' }), { headers: corsHeaders })
    }

    let notification = null

    // 3. Logic by Table
    if (table === 'orders') {
       // Check if status changed
       const newStatus = record.status
       const oldStatus = old_record.status
       
       if (newStatus !== oldStatus) {
         // Determine message based on status
         const statusMessages: Record<string, string> = {
            'confirmed': 'Siparişiniz onaylandı! Hazırlanmaya başlandı.',
            'shipped': 'Siparişiniz kargoya verildi! 🚚',
            'delivered': 'Siparişiniz teslim edildi. İyi günlerde kullanın! 🎉',
            'cancelled': 'Siparişiniz iptal edildi.',
            'refunded': 'İade işleminiz başlatıldı.'
         }
         
         const msg = statusMessages[newStatus]
         if (msg) {
            notification = {
               user_ids: [record.customer_name], // Wait, we need external_user_id (usually user UUID or email)
               // Ideally we should use user_id if logged in, or email if guest? 
               // OneSignal best practice: external_user_id = supabase auth id
               target_user_id: record.user_id, // This field must exist on orders
               title: `Sipariş Durumu: ${newStatus.toUpperCase()}`,
               message: msg,
               data: { order_id: record.id, type: 'order' }
            }
         }
       }
    } else if (table === 'contact_messages') {
       // Check if admin_reply changed (was null/empty, now has content)
       const newReply = record.admin_reply
       const oldReply = old_record.admin_reply
       
       if (newReply && newReply !== oldReply) {
          notification = {
             // For guest messages, we can't notify via Push unless they are subscribed via email or player_id
             // But if user_id exists (logged in user sent support msg), we notify them
             target_user_id: record.user_id,
             title: 'Mesajınız Yanıtlandı 💬',
             message: 'Destek ekibimiz mesajınıza yanıt verdi. Okumak için tıklayın.',
             data: { message_id: record.id, type: 'support' }
          }
       }
    }

    if (!notification || !notification.target_user_id) {
       console.log("No notification to send or no target user id")
       return new Response(JSON.stringify({ message: 'Skipped' }), { headers: corsHeaders })
    }

    // 4. Send to OneSignal
    console.log(`Sending OneSignal to ${notification.target_user_id}`)
    
    // OneSignal API v9 Reference
    const body = {
      app_id: appId,
      include_aliases: {
          external_id: [notification.target_user_id] 
      },
      target_channel: "push",
      headings: { en: notification.title },
      contents: { en: notification.message },
      data: notification.data
    }

    const osRes = await fetch("https://onesignal.com/api/v1/notifications", {
      method: "POST",
      headers: {
        "Content-Type": "application/json; charset=utf-8",
        "Authorization": `Basic ${apiKey}`
      },
      body: JSON.stringify(body)
    })

    const osData = await osRes.json()
    console.log("OneSignal Response:", osData)

    return new Response(
      JSON.stringify(osData),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    console.error("Function Error:", error)
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
