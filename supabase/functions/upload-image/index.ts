import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { S3Client, PutObjectCommand } from "https://esm.sh/@aws-sdk/client-s3@3.257.0"
import { getSignedUrl } from "https://esm.sh/@aws-sdk/s3-request-presigner@3.257.0"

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
    const { searchParams } = new URL(req.url)
    const filename = searchParams.get('filename')
    const contentType = searchParams.get('contentType')

    if (!filename || !contentType) {
      return new Response(JSON.stringify({ error: 'filename and contentType are required' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      })
    }

    // Initialize S3 Client (R2)
    const R2 = new S3Client({
      region: 'auto',
      endpoint: Deno.env.get('R2_ENDPOINT') ?? '',
      credentials: {
        accessKeyId: Deno.env.get('R2_ACCESS_KEY_ID') ?? '',
        secretAccessKey: Deno.env.get('R2_SECRET_ACCESS_KEY') ?? '',
      },
    })

    const BUCKET_NAME = Deno.env.get('R2_BUCKET_NAME') ?? ''
    const PUBLIC_URL = Deno.env.get('R2_PUBLIC_URL') ?? ''

    // Generate unique key. Clean extension from filename if exists, add .webp
    const timestamp = Date.now()
    const nameWithoutExt = filename.split('.').slice(0, -1).join('.') || filename
    const key = `products/${timestamp}-${nameWithoutExt}.webp`

    const command = new PutObjectCommand({
      Bucket: BUCKET_NAME,
      Key: key,
      ContentType: 'image/webp', // Force webp content type since we'll convert on client
    })

    const presignedUrl = await getSignedUrl(R2, command, { expiresIn: 3600 })

    return new Response(
      JSON.stringify({
        uploadUrl: presignedUrl,
        publicUrl: `${PUBLIC_URL}/${key}`,
        key,
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )

  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  }
})
