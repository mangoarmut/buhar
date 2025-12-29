export const siteConfig = {
    name: process.env.NEXT_PUBLIC_SITE_NAME || 'Hallowen',
    description: process.env.NEXT_PUBLIC_SITE_DESCRIPTION || 'Premium Elektronik Sigara Mağazası',
    phone: process.env.NEXT_PUBLIC_SITE_PHONE || '0850 123 4567',
    email: process.env.NEXT_PUBLIC_SITE_EMAIL || 'info@hlwlikit.com',
    address: process.env.NEXT_PUBLIC_SITE_ADDRESS || 'Levent, İstanbul, Türkiye',
    url: process.env.NEXT_PUBLIC_SITE_URL || 'https://hlwlikit.com',
    storeSlug: process.env.NEXT_PUBLIC_STORE_SLUG || 'hlw-likit',
}
