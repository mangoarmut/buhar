import { NextRequest, NextResponse } from 'next/server'
import { createClient } from '@supabase/supabase-js'

// Default branding for fallback
const DEFAULT_BRANDING = {
  name: 'E-Commerce Store',
  short_name: 'Store',
  primary_color: '#3B82F6',
  background_color: '#FFFFFF',
  pwa_icon_512: '/icons/icon-512x512.png',
  pwa_icon_192: '/icons/icon-192x192.png',
}

export async function GET(request: NextRequest) {
  const supabase = createClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  )

  try {
    // Get domain from request
    const host = request.headers.get('host') || ''
    const domain = host.replace('www.', '').split(':')[0]

    // Fetch store branding
    const { data: store } = await supabase
      .from('stores')
      .select('name, branding, theme_config')
      .or(`domain.eq.${domain},custom_domain.eq.${domain}`)
      .single()

    const branding = store?.branding || {}
    const name = branding.pwa_name || store?.name || DEFAULT_BRANDING.name
    const shortName = branding.pwa_short_name || name.substring(0, 12)
    const primaryColor = branding.primary_color || store?.theme_config?.primary_color || DEFAULT_BRANDING.primary_color
    const backgroundColor = branding.background_color || DEFAULT_BRANDING.background_color

    const manifest = {
      name: name,
      short_name: shortName,
      description: `${name} - Online Alışveriş`,
      start_url: '/',
      display: 'standalone',
      orientation: 'portrait',
      background_color: backgroundColor,
      theme_color: primaryColor,
      icons: [
        {
          src: branding.pwa_icon_512 || DEFAULT_BRANDING.pwa_icon_512,
          sizes: '512x512',
          type: 'image/png',
          purpose: 'any maskable',
        },
        {
          src: branding.pwa_icon_192 || DEFAULT_BRANDING.pwa_icon_192,
          sizes: '192x192',
          type: 'image/png',
          purpose: 'any',
        },
        {
          src: branding.pwa_icon_144 || '/icons/icon-144x144.png',
          sizes: '144x144',
          type: 'image/png',
          purpose: 'any',
        },
        {
          src: branding.pwa_icon_72 || '/icons/icon-72x72.png',
          sizes: '72x72',
          type: 'image/png',
          purpose: 'any',
        },
      ],
      categories: ['shopping', 'lifestyle'],
      lang: 'tr',
      dir: 'ltr',
      prefer_related_applications: false,
    }

    return NextResponse.json(manifest, {
      headers: {
        'Content-Type': 'application/manifest+json',
        'Cache-Control': 'public, max-age=3600', // Cache for 1 hour
      },
    })
  } catch (error) {
    console.error('Manifest generation error:', error)

    // Return default manifest on error
    return NextResponse.json({
      name: DEFAULT_BRANDING.name,
      short_name: DEFAULT_BRANDING.short_name,
      start_url: '/',
      display: 'standalone',
      background_color: DEFAULT_BRANDING.background_color,
      theme_color: DEFAULT_BRANDING.primary_color,
      icons: [
        { src: DEFAULT_BRANDING.pwa_icon_512, sizes: '512x512', type: 'image/png' },
        { src: DEFAULT_BRANDING.pwa_icon_192, sizes: '192x192', type: 'image/png' },
      ],
    }, {
      headers: { 'Content-Type': 'application/manifest+json' },
    })
  }
}
