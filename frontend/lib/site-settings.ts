import { cache } from 'react'

/**
 * WordPress Site Settings API
 * Fetches site name, description, logo from WordPress
 * Cached with ISR for performance
 */

export interface SiteSettings {
    name: string
    description: string
    url: string
    logo: string | null
    favicon: string | null
}

const WP_URL = process.env.NEXT_PUBLIC_WP_URL || 'https://www.hlwlikit.com'

// Cache the fetch for deduplication within a request
export const getSiteSettings = cache(async (): Promise<SiteSettings> => {
    try {
        // Fetch basic site info
        const response = await fetch(`${WP_URL}/wp-json`, {
            next: { revalidate: 3600 }, // 1 hour cache
        })

        if (!response.ok) {
            throw new Error('Failed to fetch site settings')
        }

        const data = await response.json()

        // Try to get site icon
        let logo: string | null = null
        let favicon: string | null = null

        try {
            const mediaResponse = await fetch(`${WP_URL}/wp-json/wp/v2/media?per_page=1&media_type=image`, {
                next: { revalidate: 3600 },
            })
            // Site icon would need custom endpoint or theme customizer API
        } catch {
            // Ignore media fetch errors
        }

        return {
            name: data.name || 'Hallowen',
            description: data.description || '',
            url: data.url || WP_URL,
            logo,
            favicon,
        }
    } catch (error) {
        console.error('[Site Settings] Error:', error)
        // Return defaults on error
        return {
            name: 'Hallowen',
            description: 'Premium Elektronik Sigara Mağazası',
            url: WP_URL,
            logo: null,
            favicon: null,
        }
    }
})

// Get WooCommerce store settings
export const getStoreSettings = cache(async () => {
    try {
        const consumerKey = process.env.WC_CONSUMER_KEY
        const consumerSecret = process.env.WC_CONSUMER_SECRET

        if (!consumerKey || !consumerSecret) {
            throw new Error('WooCommerce credentials not set')
        }

        const auth = Buffer.from(`${consumerKey}:${consumerSecret}`).toString('base64')

        const response = await fetch(`${WP_URL}/wp-json/wc/v3/settings/general`, {
            headers: {
                Authorization: `Basic ${auth}`,
            },
            next: { revalidate: 3600 },
        })

        if (!response.ok) {
            throw new Error('Failed to fetch store settings')
        }

        const settings = await response.json()

        // Parse settings array into object
        const settingsMap: Record<string, string> = {}
        for (const setting of settings) {
            settingsMap[setting.id] = setting.value
        }

        return {
            storeName: settingsMap.woocommerce_store_address || '',
            storeCity: settingsMap.woocommerce_store_city || '',
            storeCountry: settingsMap.woocommerce_default_country || 'TR',
            currency: settingsMap.woocommerce_currency || 'TRY',
            currencyPosition: settingsMap.woocommerce_currency_pos || 'left',
        }
    } catch (error) {
        console.error('[Store Settings] Error:', error)
        return {
            storeName: '',
            storeCity: '',
            storeCountry: 'TR',
            currency: 'TRY',
            currencyPosition: 'left',
        }
    }
})
