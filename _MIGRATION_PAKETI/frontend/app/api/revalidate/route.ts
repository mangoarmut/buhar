import { NextRequest, NextResponse } from 'next/server'
import { revalidateTag, revalidatePath } from 'next/cache'

/**
 * On-Demand Revalidation API
 * 
 * This endpoint allows the admin panel to trigger cache invalidation
 * when store settings, products, or other data changes.
 * 
 * Usage (from admin panel):
 * POST /api/revalidate
 * Body: { "tags": ["store-settings"], "secret": "your-secret" }
 * 
 * Available tags:
 * - store-settings: Clears store settings cache (IBAN, kargo, etc.)
 * - products: Clears product listing cache
 * - categories: Clears category cache
 * - all: Clears everything
 */

const REVALIDATION_SECRET = process.env.REVALIDATION_SECRET || 'hlwlikit-revalidate-secret-2024'

export async function POST(req: NextRequest) {
  try {
    const body = await req.json()
    const { tags, paths, secret } = body

    // Verify secret
    if (secret !== REVALIDATION_SECRET) {
      return NextResponse.json({ error: 'Invalid secret' }, { status: 401 })
    }

    const revalidated: string[] = []

    // Revalidate by tags
    if (tags && Array.isArray(tags)) {
      for (const tag of tags) {
        try {
          revalidateTag(tag)
          revalidated.push(`tag:${tag}`)
        } catch (e) {
          console.error(`Failed to revalidate tag ${tag}:`, e)
        }
      }
    }

    // Revalidate by paths
    if (paths && Array.isArray(paths)) {
      for (const path of paths) {
        try {
          revalidatePath(path)
          revalidated.push(`path:${path}`)
        } catch (e) {
          console.error(`Failed to revalidate path ${path}:`, e)
        }
      }
    }

    // Special "all" tag - revalidate common paths
    if (tags?.includes('all')) {
      const commonPaths = ['/', '/urunler', '/kategoriler', '/hakkimizda', '/iletisim']
      for (const path of commonPaths) {
        try {
          revalidatePath(path)
          revalidated.push(`path:${path}`)
        } catch (e) {
          console.error(`Failed to revalidate path ${path}:`, e)
        }
      }
    }

    return NextResponse.json({
      success: true,
      revalidated,
      timestamp: new Date().toISOString(),
    })
  } catch (error) {
    console.error('Revalidation error:', error)
    return NextResponse.json({ error: 'Revalidation failed' }, { status: 500 })
  }
}

// Also support GET for simple cache busting (e.g., webhook calls)
export async function GET(req: NextRequest) {
  const { searchParams } = new URL(req.url)
  const tag = searchParams.get('tag')
  const path = searchParams.get('path')
  const secret = searchParams.get('secret')

  if (secret !== REVALIDATION_SECRET) {
    return NextResponse.json({ error: 'Invalid secret' }, { status: 401 })
  }

  const revalidated: string[] = []

  if (tag) {
    revalidateTag(tag)
    revalidated.push(`tag:${tag}`)
  }

  if (path) {
    revalidatePath(path)
    revalidated.push(`path:${path}`)
  }

  return NextResponse.json({
    success: true,
    revalidated,
    timestamp: new Date().toISOString(),
  })
}
