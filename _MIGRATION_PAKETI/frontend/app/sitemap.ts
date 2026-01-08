import { MetadataRoute } from 'next'
import { createClient } from '@supabase/supabase-js'
import { headers } from 'next/headers'

// Force dynamic rendering to handle multi-tenant domains
export const dynamic = 'force-dynamic'

// Supabase client (Non-auth for public data)
const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
    const supabase = createClient(supabaseUrl, supabaseAnonKey)
    const headersList = await headers()
    const domain = headersList.get('host')?.replace('www.', '').split(':')[0] || 'hlwlikit.com'
    const protocol = headersList.get('x-forwarded-proto') || 'https'
    const baseUrl = `${protocol}://${headersList.get('host')}`

    // 1. Resolve Store
    let storeId: string | null = null
    try {
        const { data: store } = await supabase
            .from('stores')
            .select('id')
            .eq('domain', domain)
            .maybeSingle()
        
        if (store) {
            storeId = store.id
        } else if (domain === 'localhost') {
            // Fallback for localhost dev
            const { data: hlw } = await supabase.from('stores').select('id').eq('domain', 'hlwlikit.com').maybeSingle()
            storeId = hlw?.id || null
        }
    } catch (e) {
        console.error('[Sitemap] Store resolution failed:', e)
    }

    // Static pages
    const staticPages = [
        '',
        '/urunler',
        '/hakkimizda',
        '/iletisim',
        '/blog'
    ].map((route) => ({
        url: `${baseUrl}${route}`,
        lastModified: new Date(),
        changeFrequency: 'daily' as const,
        priority: route === '' ? 1 : 0.8,
    }))

    // Dynamic product pages
    let productPages: MetadataRoute.Sitemap = []
    if (storeId) {
        try {
            const { data: products } = await supabase
                .from('products')
                .select('slug, updated_at')
                .eq('store_id', storeId)
                .eq('is_active', true)
                .order('created_at', { ascending: false })

            if (products) {
                productPages = products.map((product) => ({
                    url: `${baseUrl}/urun/${product.slug}`,
                    lastModified: product.updated_at ? new Date(product.updated_at) : new Date(),
                    changeFrequency: 'weekly' as const,
                    priority: 0.9, // Products are main content
                }))
            }
        } catch (error) {
            console.error('[Sitemap] Error fetching products:', error)
        }
    }

    // Category pages
    let categoryPages: MetadataRoute.Sitemap = []
    try {
        // Categories are global for now, or filtered by store? 
        // Assuming global categories for now as per previous logic, but ideally should be checked against store products.
        // For efficiency, we just fetch all active categories.
        const { data: categories } = await supabase
            .from('categories')
            .select('slug, updated_at')
            .eq('is_active', true)

        if (categories) {
            categoryPages = categories.map((category) => ({
                url: `${baseUrl}/urunler?kategori=${category.slug}`,
                lastModified: category.updated_at ? new Date(category.updated_at) : new Date(),
                changeFrequency: 'weekly' as const,
                priority: 0.8,
            }))
        }
    } catch (error) {
        console.error('[Sitemap] Error fetching categories:', error)
    }

    // Blog posts (Global or Store specific? Assuming Global for now)
    let blogPages: MetadataRoute.Sitemap = []
    try {
        const { data: posts } = await supabase
            .from('blog_posts')
            .select('slug, published_at, updated_at')
            .eq('status', 'published')

        if (posts) {
            blogPages = posts.map((post) => ({
                url: `${baseUrl}/blog/${post.slug}`,
                lastModified: post.updated_at ? new Date(post.updated_at) : new Date(post.published_at),
                changeFrequency: 'weekly' as const,
                priority: 0.7,
            }))
        }
    } catch (error) {
        console.error('[Sitemap] Error fetching blog posts:', error)
    }

    return [...staticPages, ...productPages, ...categoryPages, ...blogPages]
}
