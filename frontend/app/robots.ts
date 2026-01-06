import { MetadataRoute } from 'next'
import { headers } from 'next/headers'

export default async function robots(): Promise<MetadataRoute.Robots> {
    const headersList = await headers()
    const domain = headersList.get('host') || 'hlwlikit.com'
    const protocol = headersList.get('x-forwarded-proto') || 'https'
    const baseUrl = `${protocol}://${domain}`

    return {
        rules: [
            {
                userAgent: '*',
                allow: '/',
                disallow: [
                    '/api/', 
                    '/sepet', 
                    '/odeme', 
                    '/favoriler', 
                    '/karsilastir',
                    '/hesabim/',
                    '/giris',
                    '/kayit-ol',
                    '/admin/',
                    '/sifremi-unuttum'
                ],
            },
        ],
        sitemap: `${baseUrl}/sitemap.xml`,
    }
}
