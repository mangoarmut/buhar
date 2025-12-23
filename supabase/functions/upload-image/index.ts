import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { S3Client, PutObjectCommand } from "https://esm.sh/@aws-sdk/client-s3@3.257.0"
import { getSignedUrl } from "https://esm.sh/@aws-sdk/s3-request-presigner@3.257.0"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7"

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Max-Age': '86400',
}

serve(async (req) => {
  // Handle CORS preflight requests
  if (req.method === 'OPTIONS') {
    return new Response('ok', { 
      status: 200, 
      headers: corsHeaders 
    })
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? ''
    const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? ''
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''

    // 1. Authenticate User
    const authHeader = req.headers.get('Authorization')
    if (!authHeader) throw new Error('No authorization header')

    const supabaseClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    })

    const { data: { user }, error: authError } = await supabaseClient.auth.getUser()
    if (authError || !user) throw new Error('Unauthorized')

    // 2. Get User's Store Configuration (Using Service Role for Admin Access)
    const supabaseAdmin = createClient(supabaseUrl, supabaseServiceKey)
    
    // Get store ID from profile
    const { data: profile, error: profileError } = await supabaseAdmin
      .from('profiles')
      .select('assigned_store_id')
      .eq('id', user.id)
      .maybeSingle()

    if (profileError) throw profileError
    if (!profile?.assigned_store_id) throw new Error('No assigned store found for user')

    // Get R2 config from store integrations
    const { data: store, error: storeError } = await supabaseAdmin
      .from('stores')
      .select('integrations')
      .eq('id', profile.assigned_store_id)
      .maybeSingle()

    if (storeError) throw storeError
    const integrations = store?.integrations || {}
    
    // Resolve R2 Config (Priority: Store DB Settings > Env Vars)
    // NOTE: In the database they are usually saved as r2_access_key_id etc.
    const r2Endpoint = integrations.r2_endpoint || Deno.env.get('R2_ENDPOINT')
    const r2AccessKey = integrations.r2_access_key_id || Deno.env.get('R2_ACCESS_KEY_ID')
    const r2SecretKey = integrations.r2_secret_access_key || Deno.env.get('R2_SECRET_ACCESS_KEY')
    const bucketName = integrations.r2_bucket_name || Deno.env.get('R2_BUCKET_NAME')
    const publicUrl = integrations.r2_public_url || Deno.env.get('R2_PUBLIC_URL')

    if (!r2Endpoint || !r2AccessKey || !r2SecretKey) {
      console.error('Store integration check failed:', { r2Endpoint, r2AccessKey, hasSecret: !!r2SecretKey })
      throw new Error('R2 configuration is missing for this store. Please complete Store Settings -> System & API.')
    }

    // 3. Process Request Params
    const { searchParams } = new URL(req.url)
    const filename = searchParams.get('filename')
    const contentType = searchParams.get('contentType')

    if (!filename || !contentType) {
      return new Response(JSON.stringify({ error: 'filename and contentType are required' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // 4. Initialize S3 Client (R2)
    const R2 = new S3Client({
      region: 'auto',
      endpoint: r2Endpoint,
      credentials: {
        accessKeyId: r2AccessKey,
        secretAccessKey: r2SecretKey,
      },
    })

    // Generate unique key (always .webp)
    const timestamp = Date.now()
    const nameWithoutExt = filename.split('.').slice(0, -1).join('.') || filename
    const key = `products/${timestamp}-${nameWithoutExt}.webp`

    const command = new PutObjectCommand({
      Bucket: bucketName,
      Key: key,
      ContentType: 'image/webp',
    })

    const presignedUrl = await getSignedUrl(R2, command, { expiresIn: 3600 })

    return new Response(
      JSON.stringify({
        uploadUrl: presignedUrl,
        publicUrl: `${publicUrl}/${key}`,
        key,
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )

  } catch (error) {
    console.error('Dynamic Upload Error:', error.message)
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
