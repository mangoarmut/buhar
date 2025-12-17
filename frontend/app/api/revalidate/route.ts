import { NextRequest, NextResponse } from 'next/server'
import { revalidatePath, revalidateTag } from 'next/cache'

/**
 * On-Demand Revalidation API
 * 
 * Usage:
 * POST /api/revalidate?secret=xxx&tag=settings  → Revalidate by tag
 * POST /api/revalidate?secret=xxx&path=/urunler → Revalidate by path
 * 
 * Tags: settings, products, categories, blog, all
 */

const REVALIDATE_SECRET = process.env.REVALIDATE_SECRET || 'hlw-revalidate-2024'

export async function POST(request: NextRequest) {
    try {
        const searchParams = request.nextUrl.searchParams
        const secret = searchParams.get('secret')
        const tag = searchParams.get('tag')
        const path = searchParams.get('path')

        // Auth check
        if (secret !== REVALIDATE_SECRET) {
            return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
        }

        const revalidated: string[] = []

        // Tag-based revalidation
        if (tag) {
            const validTags = ['settings', 'products', 'categories', 'blog', 'all']
            if (!validTags.includes(tag)) {
                return NextResponse.json({ error: `Invalid tag. Valid: ${validTags.join(', ')}` }, { status: 400 })
            }

            if (tag === 'all') {
                revalidateTag('settings')
                revalidateTag('products')
                revalidateTag('categories')
                revalidateTag('blog')
                revalidated.push('all tags')
            } else {
                revalidateTag(tag)
                revalidated.push(`tag:${tag}`)
            }
        }

        // Path-based revalidation
        if (path) {
            revalidatePath(path)
            revalidated.push(`path:${path}`)
        }

        // Legacy: If neither tag nor path, revalidate common paths
        if (!tag && !path) {
            // WooCommerce webhook fallback
            revalidatePath('/')
            revalidatePath('/urunler')
            revalidateTag('products')
            revalidated.push('/', '/urunler', 'tag:products')
        }

        console.log('[Revalidate]', revalidated.join(', '))

        return NextResponse.json({
            success: true,
            revalidated,
            timestamp: new Date().toISOString(),
        })
    } catch (error) {
        console.error('[Revalidate Error]', error)
        return NextResponse.json({ error: 'Internal error' }, { status: 500 })
    }
}

export async function GET(request: NextRequest) {
    const secret = request.nextUrl.searchParams.get('secret')

    return NextResponse.json({
        status: 'ok',
        authenticated: secret === REVALIDATE_SECRET,
        tags: ['settings', 'products', 'categories', 'blog', 'all'],
        usage: 'POST ?secret=xxx&tag=settings OR ?secret=xxx&path=/urunler'
    })
}

