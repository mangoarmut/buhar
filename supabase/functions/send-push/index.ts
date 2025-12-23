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

    // 1. Parse Request Payload
    const { user_id, title, body, url, data } = await req.json()

    if (!user_id || !title || !body) {
      return new Response(JSON.stringify({ error: 'Missing required fields: user_id, title, body' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // 2. Fetch Store Settings to get OneSignal Keys
    const { data: store, error: storeError } = await supabase
      .from('stores')
      .select('integrations')
      .limit(1)
      .maybeSingle()

    if (storeError || !store) throw new Error('Store config not found')
    
    // Parse integrations JSON
    const integrations = store.integrations || {}
    const appId = integrations.onesignal_app_id || integrations.onesignalAppId
    const apiKey = integrations.onesignal_api_key || integrations.onesignalApiKey

    if (!appId || !apiKey) {
      console.log('OneSignal keys missing in store settings')
      return new Response(JSON.stringify({ message: 'OneSignal not configured in Store Settings' }), { 
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
      })
    }

    // 3. Send to OneSignal
    console.log(`Sending OneSignal Push to ${user_id}`)
    
    const requestBody = {
      app_id: appId,
      include_aliases: {
          external_id: [user_id] 
      },
      target_channel: "push",
      headings: { en: title },
      contents: { en: body },
      url: url,
      data: data || {}
    }

    const osRes = await fetch("https://onesignal.com/api/v1/notifications", {
      method: "POST",
      headers: {
        "Content-Type": "application/json; charset=utf-8",
        "Authorization": `Basic ${apiKey}`
      },
      body: JSON.stringify(requestBody)
    })

    const osData = await osRes.json()
    console.log("OneSignal Response:", osData)

    if (osData.errors) {
        return new Response(JSON.stringify({ error: osData.errors }), {
            status: 400,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        })
    }

    return new Response(
      JSON.stringify({ success: true, oneSignal: osData }),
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
