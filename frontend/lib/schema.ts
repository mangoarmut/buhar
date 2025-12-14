import type { Product } from '@/lib/data'

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL || 'https://hlwlikit.com'

/**
 * Generate Schema.org JSON-LD for a product
 */
export function generateProductSchema(product: Product) {
    return {
        '@context': 'https://schema.org',
        '@type': 'Product',
        name: product.name,
        description: product.description,
        image: product.image,
        url: `${SITE_URL}/urun/${product.id}`,
        brand: {
            '@type': 'Brand',
            name: product.brand || 'Hallowen',
        },
        offers: {
            '@type': 'Offer',
            price: product.price,
            priceCurrency: 'TRY',
            availability: product.inStock
                ? 'https://schema.org/InStock'
                : 'https://schema.org/OutOfStock',
            seller: {
                '@type': 'Organization',
                name: 'Hallowen',
            },
        },
        ...(product.rating && {
            aggregateRating: {
                '@type': 'AggregateRating',
                ratingValue: product.rating,
                reviewCount: product.reviewCount || 1,
            },
        }),
    }
}

/**
 * Generate Schema.org JSON-LD for the organization/website
 */
export function generateOrganizationSchema() {
    return {
        '@context': 'https://schema.org',
        '@type': 'Organization',
        name: 'Hallowen',
        url: SITE_URL,
        logo: `${SITE_URL}/placeholder-logo.png`,
        contactPoint: {
            '@type': 'ContactPoint',
            telephone: '+90-850-123-4567',
            contactType: 'customer service',
            availableLanguage: 'Turkish',
        },
        sameAs: [
            'https://www.facebook.com/vapezone',
            'https://www.instagram.com/vapezone',
            'https://twitter.com/vapezone',
        ],
    }
}

/**
 * Generate Schema.org JSON-LD for breadcrumbs
 */
export function generateBreadcrumbSchema(items: { name: string; url: string }[]) {
    return {
        '@context': 'https://schema.org',
        '@type': 'BreadcrumbList',
        itemListElement: items.map((item, index) => ({
            '@type': 'ListItem',
            position: index + 1,
            name: item.name,
            item: item.url,
        })),
    }
}

/**
 * Generate Schema.org JSON-LD for a WebSite with search
 */
export function generateWebsiteSchema() {
    return {
        '@context': 'https://schema.org',
        '@type': 'WebSite',
        name: 'Hallowen',
        url: SITE_URL,
        potentialAction: {
            '@type': 'SearchAction',
            target: {
                '@type': 'EntryPoint',
                urlTemplate: `${SITE_URL}/urunler?arama={search_term_string}`,
            },
            'query-input': 'required name=search_term_string',
        },
    }
}
