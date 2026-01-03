import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { S3Client, PutObjectCommand } from "npm:@aws-sdk/client-s3@3.400.0"
import { getSignedUrl } from "npm:@aws-sdk/s3-request-presigner@3.400.0"
import { createClient } from "npm:@supabase/supabase-js@2.39.0"

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Max-Age': '86400',
}

serve(async (req) => {
  // 1. Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { 
      headers: corsHeaders,
      status: 200
    })
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? ''
    const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? ''
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''

    if (!supabaseUrl || !supabaseServiceKey) {
      throw new Error('Supabase environment variables are missing')
    }

    const authHeader = req.headers.get('Authorization')
    if (!authHeader) throw new Error('No authorization header')

    console.log('Auth Header present, length:', authHeader.length);

    const supabaseClient = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    })

    const token = authHeader.replace('Bearer ', '')
    const { data: { user }, error: authError } = await supabaseClient.auth.getUser(token)

    if (authError || !user) {
      console.error('Auth verification failed:', authError)
      throw new Error(`Unauthorized: ${authError?.message || 'No user found'}`)
    }

    // 3. Get User's Store Configuration
    const supabaseAdmin = createClient(supabaseUrl, supabaseServiceKey)
    
    // Get store ID
    const { data: profile, error: profileError } = await supabaseAdmin
      .from('profiles')
      .select('assigned_store_id')
      .eq('id', user.id)
      .maybeSingle()

    if (profileError || !profile?.assigned_store_id) {
       console.error('Store/Profile lookup error:', profileError)
       throw new Error('No assigned store found for this user.')
    }

    // Get R2 config
    const { data: store, error: storeError } = await supabaseAdmin
      .from('stores')
      .select('integrations')
      .eq('id', profile.assigned_store_id)
      .maybeSingle()

    if (storeError) throw storeError
    
    const integrations = store?.integrations || {}
    
    // Resolve R2 Config
    let r2Endpoint = integrations.r2_endpoint || Deno.env.get('R2_ENDPOINT')
    const r2AccountId = integrations.r2_account_id || Deno.env.get('R2_ACCOUNT_ID')

    if (!r2Endpoint && r2AccountId) {
      r2Endpoint = `https://${r2AccountId}.r2.cloudflarestorage.com`
    }

    const r2AccessKey = integrations.r2_access_key_id || Deno.env.get('R2_ACCESS_KEY_ID')
    const r2SecretKey = integrations.r2_secret_access_key || Deno.env.get('R2_SECRET_ACCESS_KEY')
    const bucketName = integrations.r2_bucket_name || Deno.env.get('R2_BUCKET_NAME')
    const publicUrl = integrations.r2_public_url || Deno.env.get('R2_PUBLIC_URL')

    if (!r2Endpoint || !r2AccessKey || !r2SecretKey) {
      throw new Error('R2 configuration is missing for this store.')
    }

    // 4. Process Request Params
    const { searchParams } = new URL(req.url)
    const filename = searchParams.get('filename')
    const contentType = searchParams.get('contentType')

    if (!filename || !contentType) throw new Error('Params required')

    // 5. Initialize S3 Client (R2)
    const R2 = new S3Client({
      region: 'auto',
      endpoint: r2Endpoint,
      credentials: {
        accessKeyId: r2AccessKey,
        secretAccessKey: r2SecretKey,
      },
    })

    const timestamp = Date.now()
    const nameWithoutExt = filename.split('.').slice(0, -1).join('.') || filename
    
    // Hybrid bucket strategy:
    // - If store has own bucket/CDN: use clean path (products/...)
    // - If using platform bucket: add store_id prefix for isolation
    const hasOwnBucket = integrations.r2_bucket_name && integrations.r2_public_url
    const key = hasOwnBucket 
      ? `products/${timestamp}-${nameWithoutExt}.webp`
      : `${profile.assigned_store_id}/products/${timestamp}-${nameWithoutExt}.webp`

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
        status: 200
      }
    )

  } catch (error) {
    console.error('Edge Function Error:', error.message)
    return new Response(
      JSON.stringify({ error: error.message }),
      { 
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' }
      }
    )
  }
})

