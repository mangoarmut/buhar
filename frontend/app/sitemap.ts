import { MetadataRoute } from 'next'
import { fetchProducts, fetchCategories } from '@/lib/api'

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL || 'https://hlwlikit.com'

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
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
        const products = await fetchProducts()
        productPages = products.map((product) => ({
            url: `${SITE_URL}/urun/${product.id}`,
            lastModified: new Date(),
            changeFrequency: 'weekly' as const,
            priority: 0.8,
        }))
    } catch (error) {
        console.error('[Sitemap] Error fetching products:', error)
    }

    // Category pages
    let categoryPages: MetadataRoute.Sitemap = []
    try {
        const categories = await fetchCategories()
        categoryPages = categories.map((category) => ({
            url: `${SITE_URL}/urunler?kategori=${category.slug}`,
            lastModified: new Date(),
            changeFrequency: 'weekly' as const,
            priority: 0.7,
        }))
    } catch (error) {
        console.error('[Sitemap] Error fetching categories:', error)
    }

    return [...staticPages, ...productPages, ...categoryPages]
}
