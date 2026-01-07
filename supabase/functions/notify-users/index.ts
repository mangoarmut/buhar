import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.21.0"
// import * as jose from "https://deno.land/x/jose@v4.14.4/index.ts" 

// NOTE: Using FCM Legacy API for simplicity as Service Account Signing in Deno requires more deps.
// Ideally usage of HTTP v1 is better, but requires storing the Private Key JSON and signing a JWT.
// For now, let's use the 'Authorization: key=SERVER_KEY' legacy method if available, 
// OR simpler: use the token directly if we assume we have a key.

// ACTUALLY: The user provided a Service Account Key ID, but I don't have the private key string to sign.
// However, the Firebase Admin SDK can be used in Node, but this is Deno.
// Strategies:
// 1. Ask user for Legacy Server Key (Cloud Messaging API (Legacy) in Console).
// 2. Ask user for Service Account JSON content to sign JWT.

// Let's implement strategy 2 (Service Account) as it's the modern standard,
// BUT fallback to a simpler structure where we fetch tokens from DB and send one by one.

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

    // Allow INSERT for orders (to notify admin)
    if (type !== 'UPDATE' && !(table === 'orders' && type === 'INSERT')) {
      return new Response(JSON.stringify({ message: 'Only UPDATE events supported (except orders INSERT)' }), { headers: corsHeaders })
    }


    let notification = null
    let storeName = ""

    // 2. Logic by Table
    if (table === 'orders') {
       // Check if status changed
       const newStatus = record.status
       const oldStatus = old_record.status
       
       // Optimization: Fetch store name if available in record
       if (record.store_id) {
           const { data: storeData } = await supabase
               .from('stores')
               .select('name')
               .eq('id', record.store_id)
               .single()
           if (storeData) {
               storeName = storeData.name
           }
       }
       
       
       if (newStatus !== oldStatus) {
         // Determine message based on status
         const statusMessages: Record<string, string> = {
            'confirmed': 'Siparişiniz onaylandı! Hazırlanmaya başlandı. 👨‍🍳',
            'shipped': 'Siparişiniz kargoya verildi! 🚚',
            'delivered': 'Siparişiniz teslim edildi. İyi günlerde kullanın! 🎉',
            'cancelled': 'Siparişiniz iptal edildi. ❌',
            'refunded': 'İade işleminiz başlatıldı. 💸',
            'completed': 'Siparişiniz tamamlandı. ✅'
         }
         
         const msg = statusMessages[newStatus]
         if (msg) {
             notification = {
                target_user_id: record.user_id,
                title: storeName ? `${storeName}` : `Sipariş Durumu`,
                message: `${msg}`,
                data: { order_id: record.id, type: 'order' }
             }
         }
       }
    } else if (table === 'orders' && type === 'INSERT') {
           // --- NEW ORDER NOTIFICATION FOR ADMINS ---
           console.log("New Order Inserted - Notifying Admins for Store:", record.store_id);
           
           const adminUserIds = new Set<string>();

           // A. Get Super Admins
           const { data: superAdmins } = await supabase.from('profiles').select('id').eq('role', 'super_admin');
           superAdmins?.forEach(u => adminUserIds.add(u.id));

           if (record.store_id) {
               // B. Get Store Owners
               const { data: owners } = await supabase.from('store_owners').select('user_id').eq('store_id', record.store_id);
               owners?.forEach(u => adminUserIds.add(u.user_id));

               // C. Get Staff with permission
               const { data: staff } = await supabase.from('user_store_access').select('user_id, permissions').eq('store_id', record.store_id);
               
               if (staff) {
                   for (const s of staff) {
                       // Check permissions
                       if (s.permissions && s.permissions.orders === true) {
                           adminUserIds.add(s.user_id);
                       }
                   }
               }
           }
           
           if (adminUserIds.size > 0) {
               notification = {
                   target_user_ids: Array.from(adminUserIds),
                   title: storeName ? `${storeName}: Yeni Sipariş! 💰` : 'Yeni Sipariş! 💰',
                   message: `Sipariş #${record.order_number} alındı. Tutar: ${record.total} TL`,
                   data: { order_id: record.id, type: 'admin_order' }
               }
           }
    } else if (table === 'contact_messages') {
       // Check if admin_reply changed
       const newReply = record.admin_reply
       const oldReply = old_record.admin_reply
       
       if (newReply && newReply !== oldReply) {
          notification = {
             target_user_id: record.user_id,
             title: 'Mesajınız Yanıtlandı 💬',
             message: 'Destek ekibimiz mesajınıza yanıt verdi.',
             data: { message_id: record.id, type: 'support' }
          }
       }
    }

    if (!notification || (!notification.target_user_id && (!notification.target_user_ids || notification.target_user_ids.length === 0))) {
       console.log("No notification to send or no target user id")
       return new Response(JSON.stringify({ message: 'Skipped' }), { headers: corsHeaders })
    }

    // 3. Fetch FCM Tokens for User(s)
    let targetUserIds = [];
    if (notification.target_user_ids) {
        targetUserIds = notification.target_user_ids;
    } else {
        targetUserIds = [notification.target_user_id];
    }

    const { data: tokens, error: tokenError } = await supabase
        .from('push_subscriptions')
        .select('fcm_token, user_id')
        .in('user_id', targetUserIds) // Use IN for multiple users

    if (tokenError || !tokens || tokens.length === 0) {
        // Fallback Logic (Only for Customer Single Target)
        if (notification.target_user_id) {
             console.log(`No FCM tokens found for user ${notification.target_user_id}. Attempting Email Fallback...`)
             // ... existing email fallback logic ...
              // --- EMAIL FALLBACK (Resend) ---
        // 1. Get Store Email Settings
        let resendApiKey = null
        let resendFromEmail = null
        
        if (record.store_id) {
             const { data: storeConfig } = await supabase
               .from('stores')
               .select('integrations')
               .eq('id', record.store_id)
               .single()
             
             if (storeConfig?.integrations) {
                 resendApiKey = storeConfig.integrations.resend_api_key
                 resendFromEmail = storeConfig.integrations.resend_from_email
             }
        }

        // 2. Check if we have an email address
        // Orders have 'customer_email', 'contact_messages' usually don't need this fallback or have email field
        const customerEmail = record.customer_email || record.email // contact_messages might use 'email' column

        if (resendApiKey && resendFromEmail && customerEmail) {
            console.log(`Sending Email to ${customerEmail} via Resend...`)
            
            const emailRes = await fetch('https://api.resend.com/emails', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'Authorization': `Bearer ${resendApiKey}`
                },
                body: JSON.stringify({
                    from: resendFromEmail,
                    to: [customerEmail],
                    subject: notification.title, // e.g. "Buhar.co: Siparişiniz Tamamlandı"
                    html: `
                        <div style="font-family: sans-serif; padding: 20px;">
                            <h2>${notification.title}</h2>
                            <p>${notification.message}</p>
                            <hr style="margin: 20px 0; border: 0; border-top: 1px solid #eee;">
                            <p style="color: #666; font-size: 14px;">Bu bilgilendirme mesajıdır.</p>
                        </div>
                    `
                })
            })
            
            const emailResult = await emailRes.json()
            console.log("Resend Result:", JSON.stringify(emailResult))
            return new Response(JSON.stringify({ message: 'Email sent (Fallback)', result: emailResult }), { headers: corsHeaders })

        } else {
             return new Response(JSON.stringify({ message: 'No tokens found and Email Email not configured' }), { headers: corsHeaders })
        }
        } else {
             console.log(`No tokens found for any admins.`)
             return new Response(JSON.stringify({ message: 'No tokens found for admins' }), { headers: corsHeaders })
        }
    }

    // 4. Send FCM Notifications (Batch or Loop)
    // We need the FCM Server Key or Service Account Access Token.
    // For now, we will use a stored secret 'FCM_SERVER_KEY' (Legacy) 
    // OR we can assume the user will set 'GOOGLE_SERVICE_ACCOUNT' json env var.
    
    // Simplest path for user right now: Legacy Server Key. 
    // It's just one string to copy paste into Supabase Secrets.
    const serverKey = Deno.env.get('FCM_SERVER_KEY')
    
    if (!serverKey) {
        console.error("Missing FCM_SERVER_KEY in Edge Function Secrets")
        return new Response(JSON.stringify({ error: "Server Configuration Error: Missing FCM Key" }), { 
            status: 500, 
            headers: corsHeaders 
        })
    }

    const results = []
    
    for (const t of tokens) {
        if (!t.fcm_token) continue;

        // Legacy FCM Endpoint (simpler for Deno without heavy auth libs)
        const res = await fetch('https://fcm.googleapis.com/fcm/send', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Authorization': `key=${serverKey}`
            },
            body: JSON.stringify({
                to: t.fcm_token,
                notification: {
                    title: notification.title,
                    body: notification.message
                },
                data: notification.data
            })
        })
        
        const json = await res.json()
        results.push(json)
    }

    // 5. INSERT into In-App Notifications Table (Persistence)
    const notificationsToInsert = [];
    
    // For single target (Customer or Support Reply)
    if (notification.target_user_id) {
        notificationsToInsert.push({
            user_id: notification.target_user_id,
            store_id: record.store_id || null,
            title: notification.title,
            body: notification.message,
            type: notification.data?.type || 'info',
            data: notification.data || {},
            is_read: false
        });
    }

    // For multiple targets (Admins)
    if (notification.target_user_ids && notification.target_user_ids.length > 0) {
        for (const uid of notification.target_user_ids) {
            notificationsToInsert.push({
                user_id: uid,
                store_id: record.store_id || null,
                title: notification.title,
                body: notification.message,
                type: notification.data?.type || 'info',
                data: notification.data || {},
                is_read: false
            });
        }
    }

    if (notificationsToInsert.length > 0) {
        const { error: insertError } = await supabase
            .from('in_app_notifications')
            .insert(notificationsToInsert);
        
        if (insertError) {
            console.error("Error inserting in-app notifications:", insertError);
        } else {
            console.log(`Inserted ${notificationsToInsert.length} in-app notifications.`);
        }
    }

    console.log("FCM Send Results:", JSON.stringify(results))

    return new Response(
      JSON.stringify({ results, inserted: notificationsToInsert.length }),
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
