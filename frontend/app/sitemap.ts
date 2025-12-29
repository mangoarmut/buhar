import { MetadataRoute } from 'next'
import { createClient } from '@supabase/supabase-js'

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL || 'https://hlwlikit.com'

// Force dynamic rendering to avoid build-time errors
export const dynamic = 'force-dynamic'

// Sitemap için cookies kullanmayan basit Supabase client
const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
    const supabase = createClient(supabaseUrl, supabaseAnonKey)

    // Static pages
    const staticPages = [
        {
            url: SITE_URL,
            lastModified: new Date(),
            changeFrequency: 'daily' as const,
            priority: 1,
        },
        {
            url: `${SITE_URL}/urunler`,
            lastModified: new Date(),
            changeFrequency: 'daily' as const,
            priority: 0.9,
        },
        {
            url: `${SITE_URL}/hakkimizda`,
            lastModified: new Date(),
            changeFrequency: 'monthly' as const,
            priority: 0.5,
        },
        {
            url: `${SITE_URL}/iletisim`,
            lastModified: new Date(),
            changeFrequency: 'monthly' as const,
            priority: 0.5,
        },
    ]

    // Dynamic product pages
    let productPages: MetadataRoute.Sitemap = []
    try {
        // Fetch Store ID logic replicated (or we can assume 'hlw-likit' slug if constant, but better dynamic)
        const storeSlug = process.env.NEXT_PUBLIC_STORE_SLUG || 'hlw'
        const { data: store } = await supabase.from('stores').select('id').eq('slug', storeSlug).single()
        const storeId = store?.id

        let query = supabase
            .from('products')
            .select('id, slug, updated_at')
            .eq('is_active', true)
        
        if (storeId) {
            query = query.eq('store_id', storeId)
        }

        const { data: products } = await query.order('created_at', { ascending: false })

        if (products) {
            productPages = products.map((product) => ({
                url: `${SITE_URL}/urun/${product.slug || product.id}`,
                lastModified: product.updated_at ? new Date(product.updated_at) : new Date(),
                changeFrequency: 'weekly' as const,
                priority: 0.8,
            }))
        }
    } catch (error) {
        console.error('[Sitemap] Error fetching products:', error)
    }

    // Category pages
    let categoryPages: MetadataRoute.Sitemap = []
    try {
        const { data: categories } = await supabase
            .from('categories')
            .select('id, slug, updated_at')
            .eq('is_active', true)

        if (categories) {
            categoryPages = categories.map((category) => ({
                url: `${SITE_URL}/urunler?kategori=${category.slug}`,
                lastModified: category.updated_at ? new Date(category.updated_at) : new Date(),
                changeFrequency: 'weekly' as const,
                priority: 0.7,
            }))
        }
    } catch (error) {
        console.error('[Sitemap] Error fetching categories:', error)
    }

    // Blog posts
    let blogPages: MetadataRoute.Sitemap = []
    try {
        const { data: posts } = await supabase
            .from('blog_posts')
            .select('slug, published_at, updated_at')
            .eq('status', 'published')

        if (posts) {
            // Add blog index page
            blogPages.push({
                url: `${SITE_URL}/blog`,
                lastModified: new Date(),
                changeFrequency: 'daily' as const,
                priority: 0.8,
            })

            // Add individual blog posts
            posts.forEach((post) => {
                blogPages.push({
                    url: `${SITE_URL}/blog/${post.slug}`,
                    lastModified: post.updated_at ? new Date(post.updated_at) : new Date(post.published_at),
                    changeFrequency: 'weekly' as const,
                    priority: 0.7,
                })
            })
        }
    } catch (error) {
        console.error('[Sitemap] Error fetching blog posts:', error)
    }

    return [...staticPages, ...productPages, ...categoryPages, ...blogPages]
}
