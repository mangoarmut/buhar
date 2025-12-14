import { MetadataRoute } from 'next'

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL || 'https://hlwlikit.com'

export default function robots(): MetadataRoute.Robots {
    return {
        rules: [
            {
                userAgent: '*',
                allow: '/',
                disallow: ['/api/', '/sepet', '/odeme', '/favoriler', '/karsilastir'],
            },
        ],
        sitemap: `${SITE_URL}/sitemap.xml`,
    }
}
