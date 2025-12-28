import { NextRequest, NextResponse } from 'next/server'
import { createClient } from '@supabase/supabase-js'
import sharp from 'sharp'

export const dynamic = 'force-dynamic'

// const supabase = createClient(
//   process.env.NEXT_PUBLIC_SUPABASE_URL || '',
//   process.env.SUPABASE_SERVICE_ROLE_KEY || ''
// )

// Icon sizes to generate
const ICON_SIZES = [
  { name: 'pwa_icon_512', size: 512 },
  { name: 'pwa_icon_192', size: 192 },
  { name: 'pwa_icon_144', size: 144 },
  { name: 'pwa_icon_72', size: 72 },
  { name: 'apple_touch_icon', size: 180 },
  { name: 'favicon_32', size: 32 },
  { name: 'favicon_16', size: 16 },
]

export async function POST(request: NextRequest) {
  const supabase = createClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL || '',
    process.env.SUPABASE_SERVICE_ROLE_KEY || ''
  )

  try {
    const formData = await request.formData()
    const file = formData.get('file') as File
    const storeId = formData.get('storeId') as string
    const domain = formData.get('domain') as string

    if (!file || !storeId) {
      return NextResponse.json({ error: 'File and storeId required' }, { status: 400 })
    }

    // Read file buffer
    const buffer = Buffer.from(await file.arrayBuffer())
    
    // Generate all icon sizes
    const branding: Record<string, string> = {}
    
    for (const { name, size } of ICON_SIZES) {
      // Resize image
      const resizedBuffer = await sharp(buffer)
        .resize(size, size, { fit: 'cover' })
        .png()
        .toBuffer()

      // Upload to Supabase Storage
      const fileName = `${domain || storeId}/${name}_${size}x${size}.png`
      const { error: uploadError } = await supabase.storage
        .from('branding')
        .upload(fileName, resizedBuffer, {
          contentType: 'image/png',
          upsert: true,
        })

      if (uploadError) {
        console.error(`Failed to upload ${name}:`, uploadError)
        continue
      }

      // Get public URL
      const { data: urlData } = supabase.storage
        .from('branding')
        .getPublicUrl(fileName)

      branding[name] = urlData.publicUrl
    }

    // Also save original as logo
    const originalFileName = `${domain || storeId}/logo_original.png`
    await supabase.storage
      .from('branding')
      .upload(originalFileName, buffer, {
        contentType: 'image/png',
        upsert: true,
      })
    
    const { data: logoUrl } = supabase.storage
      .from('branding')
      .getPublicUrl(originalFileName)
    
    branding.logo_url = logoUrl.publicUrl

    // Update store branding in database
    const { error: updateError } = await supabase
      .from('stores')
      .update({ 
        branding: branding,
        logo_url: branding.logo_url // Also update legacy field
      })
      .eq('id', storeId)

    if (updateError) {
      return NextResponse.json({ error: 'Failed to update store' }, { status: 500 })
    }

    return NextResponse.json({ 
      success: true, 
      branding,
      message: `Generated ${ICON_SIZES.length} icon sizes`
    })

  } catch (error) {
    console.error('Icon generation error:', error)
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 })
  }
}
