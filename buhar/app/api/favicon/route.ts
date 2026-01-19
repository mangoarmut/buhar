import { NextRequest, NextResponse } from 'next/server'
import { createClient } from '@supabase/supabase-js'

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
      .select('branding')
      .or(`domain.eq.${domain},custom_domain.eq.${domain}`)
      .single()

    const branding = store?.branding || {}

    // If store has custom favicon, redirect to it
    if (branding.favicon_32) {
      return NextResponse.redirect(branding.favicon_32)
    }

    // Otherwise, return default favicon
    return NextResponse.redirect(new URL('/favicon.ico', request.url))

  } catch (error) {
    console.error('Favicon route error:', error)
    return NextResponse.redirect(new URL('/favicon.ico', request.url))
  }
}
