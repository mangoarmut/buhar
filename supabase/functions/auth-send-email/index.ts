import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.21.0"

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

interface WebhookPayload {
  type: 'PASSWORD_RECOVERY' | 'MAGIC_LINK' | 'SIGNUP' | 'INVITE' | 'EMAIL_CHANGE'
  user: {
    id: string
    email: string
    user_metadata: Record<string, any>
  }
  email_data: {
    token: string
    token_hash: string
    redirect_to: string
    email_action_type: string
    site_url: string
    token_new: string
    token_hash_new: string
  }
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const payload: WebhookPayload = await req.json()
    console.log("Auth Hook Payload:", JSON.stringify(payload))

    const { email_data, user, type } = payload
    
    // 1. Identify Store
    // Strategy: Check 'redirect_to' or 'site_url'.
    // If user comes from 'hlwlikit.com', the redirect_to should contain it if configured correctly in frontend.
    // Frontend uses: window.location.origin/auth/callback
    
    // Default to 'buhar.co' (the main project) if detection fails
    let detectedDomain = 'buhar.co'
    
    if (email_data.redirect_to && email_data.redirect_to.includes('hlwlikit.com')) {
        detectedDomain = 'hlwlikit.com'
    } else if (email_data.site_url && email_data.site_url.includes('hlwlikit.com')) {
        detectedDomain = 'hlwlikit.com'
    } else if (user.user_metadata && user.user_metadata.store_domain) {
        // Fallback: maybe we saved store_domain in metadata during signup?
        if (user.user_metadata.store_domain.includes('hlwlikit.com')) {
             detectedDomain = 'hlwlikit.com'
        }
    }

    console.log(`Detected Domain: ${detectedDomain}`)

    // 2. Fetch Store Credentials from DB
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // We need to find the store by domain.
    // Assuming 'stores' table has 'store_domain' column.
    // Let's check schema assumption. The user said logs showed: `store_domain: hlwlikit.com`. Yes.
    
    const { data: storeData, error: storeError } = await supabaseAdmin
        .from('stores')
        .select('name, integrations, store_domain')
        .ilike('store_domain', `%${detectedDomain}%`) // flexible match
        .single()

    if (storeError || !storeData) {
        console.error("Store lookup failed:", storeError)
        // If we can't find store, fallback to default enviroment variables or fail?
        // Let's fail gracefully effectively letting Supabase send its default mail? 
        // No, Auth Hook *replaces* sending if we return 200. 
        // If we error, Supabase *might* retry or fail.
        // Let's throw error so we see it in logs, but maybe return 500 so Supabase knows it failed.
        throw new Error(`Store not found for domain ${detectedDomain}`)
    }

    const { resend_api_key, resend_from_email } = storeData.integrations || {}

    if (!resend_api_key || !resend_from_email) {
        throw new Error(`Resend config missing for ${storeData.name}`)
    }

    // 3. Construct Email Content
    // We need to construct the link.
    // The link usually is: `redirect_to` + `?token=...&type=recovery` etc.
    // Supabase provides `email_data.token` and `email_data.token_hash`.
    // Actually, for PKCE flow (which is default in v2), the link is constructed differently.
    // But usually for MagicLink/Recovery, we append query params.
    
    // Construct the Action URL
    // e.g. https://buhar.co/auth/callback?token=...&type=recovery&redirect_to=...
    
    // IMPORTANT: Verify the `token` variable usage.
    // The payload `token` is the OTP or the token string.
    // The URL structure depends on how the frontend handles it.
    // Standard Supabase Link: `{{ .SiteURL }}/auth/v1/verify?token={{ .Token }}&type=signup&redirect_to={{ .RedirectTo }}`
    // But since we are sending it ourselves, We usually send to our FRONTEND Callback directly?
    // OR we send to Supabase Verify endpoint?
    
    // Sending to Frontend Callback directly (PKCE) is tricky because we need the 'code'.
    // BUT for Magic Link / Recovery, it's usually a link with token that the client SDK exchanges.
    // Actually, simply pointing to:
    // `${email_data.site_url}/auth/callback?code=${email_data.token_hash}` ?? No.
    
    // Wait, the hook gives us `token` (plain text OTP usually) and `token_hash`.
    // If `flow_type` is 'pkce', we get token_hash?
    // Let's assume standard link format required by `supabase-js` `verifyOtp`.
    
    // If type is MAGIC_LINK or PASSWORD_RECOVERY, the user clicks a link.
    // That link should verify the user.
    // Simplest is to point to Supabase verify endpoint? 
    // `Deno.env.get('SUPABASE_URL') + '/auth/v1/verify?token=' + email_data.token + '&type=' + type.toLowerCase() + '&redirect_to=' + email_data.redirect_to`
    // This will redirect them to `redirect_to` after verification.
    
    const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? ''
    
    // Adjust type string for URL
    let urlType = 'signup'
    if (type === 'PASSWORD_RECOVERY') urlType = 'recovery'
    if (type === 'MAGIC_LINK') urlType = 'magiclink'
    if (type === 'INVITE') urlType = 'invite'
    
    // Note: email_data.token is the secret.
    // For 'recovery', it's the OTP/Token.
    
    const actionUrl = `${supabaseUrl}/auth/v1/verify?token=${email_data.token}&type=${urlType}&redirect_to=${email_data.redirect_to}`

    // 4. Send Email via Resend
    let subject = 'Giriş İsteği'
    let content = ''
    
    if (type === 'PASSWORD_RECOVERY') {
        subject = `${storeData.name}: Şifre Sıfırlama`
        content = `
            <h2>Şifrenizi Sıfırlayın</h2>
            <p>Hesabınız için şifre sıfırlama talebi aldık. Aşağıdaki linke tıklayarak yeni şifrenizi belirleyebilirsiniz:</p>
            <p><a href="${actionUrl}">Şifremi Sıfırla</a></p>
            <p>Eğer bu talebi siz yapmadıysanız, bu emaili dikkate almayınız.</p>
        `
    } else if (type === 'MAGIC_LINK') {
        subject = `${storeData.name}: Giriş Linki`
        content = `
            <h2>Tek Tıkla Giriş</h2>
            <p>Giriş yapmak için aşağıdaki linke tıklayın:</p>
            <p><a href="${actionUrl}">Giriş Yap</a></p>
        `
    } else if (type === 'SIGNUP') {
        subject = `${storeData.name}: E-posta Doğrulama`
        content = `
            <h2>Hoş Geldiniz!</h2>
            <p>Hesabınızı doğrulamak için lütfen aşağıdaki linke tıklayın:</p>
            <p><a href="${actionUrl}">Hesabımı Doğrula</a></p>
        `
    }

    const resendRes = await fetch('https://api.resend.com/emails', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${resend_api_key}`
        },
        body: JSON.stringify({
            from: resend_from_email,
            to: [user.email],
            subject: subject,
            html: `
                <div style="font-family: sans-serif; padding: 20px; color: #333;">
                    <h1 style="color: #e65100;">${storeData.name}</h1>
                    ${content}
                    <hr style="margin: 20px 0; border: 0; border-top: 1px solid #eee;">
                    <p style="color: #999; font-size: 12px;">Bu işlem ${detectedDomain} üzerinden yapılmıştır.</p>
                </div>
            `
        })
    })

    const resendData = await resendRes.json()
    console.log("Resend Response:", JSON.stringify(resendData))

    if (!resendRes.ok) {
        throw new Error(`Resend API Error: ${JSON.stringify(resendData)}`)
    }

    return new Response(JSON.stringify({ success: true }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }
    })

  } catch (error) {
    console.error("Auth Hook Error:", error)
    // If we fail, return 500 so Supabase logs it (and maybe retries or fails the auth action)
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
