"use client"

import { useState } from "react"
import { ProductSection } from "./product-section"
import { QuickViewModal } from "./quick-view-modal"
import type { Product } from "@/lib/data"

export interface HomeSectionData {
    id: string
    title: string
    subtitle?: string
    products: Product[]
    viewAllLink?: string
}

interface HomePageClientProps {
    // Legacy support (optional, can be removed if fully migrated)
    featuredProducts?: Product[]
    podProducts?: Product[]
    liquidProducts?: Product[]

    // New Dynamic Sections
    sections?: HomeSectionData[]
}

export function HomePageClient({ featuredProducts, podProducts, liquidProducts, sections }: HomePageClientProps) {
    const [quickViewProduct, setQuickViewProduct] = useState<Product | null>(null)

    // Fallback: If no sections provided, use legacy props (or empty)
    const activeSections = sections || [
        {
            id: 'legacy-featured',
            title: 'Öne Çıkan Ürünler',
            subtitle: 'En çok tercih edilen ürünlerimiz',
            products: featuredProducts || [],
            viewAllLink: '/urunler'
        },
        {
            id: 'legacy-pod',
            title: 'Pod Sistemler',
            subtitle: 'Yeni nesil pod cihazlar',
            products: podProducts || [],
            viewAllLink: '/urunler?kategori=pod-sistemler'
        },
        {
            id: 'legacy-liquid',
            title: 'Premium Likitler',
            subtitle: 'En sevilen salt likit çeşitleri',
            products: liquidProducts || [],
            viewAllLink: '/urunler?kategori=likitler'
        }
    ].filter(s => s.products.length > 0);

    return (
        <>
            {activeSections.map((section) => (
                <ProductSection
                    key={section.id}
                    title={section.title}
                    subtitle={section.subtitle || ''}
                    products={section.products}
                    viewAllLink={section.viewAllLink || '/urunler'}
                    onQuickView={setQuickViewProduct}
                />
            ))}

            <QuickViewModal product={quickViewProduct} onClose={() => setQuickViewProduct(null)} />
        </>
    )
}
