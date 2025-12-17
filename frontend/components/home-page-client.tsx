"use client"

import { useState } from "react"
import { ProductSection } from "./product-section"
import { QuickViewModal } from "./quick-view-modal"
import type { Product } from "@/lib/data"

interface HomePageClientProps {
    featuredProducts: Product[]
    podProducts: Product[]
    liquidProducts: Product[]
}

export function HomePageClient({ featuredProducts, podProducts, liquidProducts }: HomePageClientProps) {
    const [quickViewProduct, setQuickViewProduct] = useState<Product | null>(null)

    return (
        <>
            <ProductSection
                title="Öne Çıkan Ürünler"
                subtitle="En çok tercih edilen ürünlerimiz"
                products={featuredProducts}
                viewAllLink="/urunler"
                onQuickView={setQuickViewProduct}
            />

            <ProductSection
                title="Pod Sistemler"
                subtitle="Yeni nesil pod cihazlar"
                products={podProducts}
                viewAllLink="/urunler?kategori=pod-sistemler"
                onQuickView={setQuickViewProduct}
            />

            <ProductSection
                title="Premium Likitler"
                subtitle="En sevilen salt likit çeşitleri"
                products={liquidProducts}
                viewAllLink="/urunler?kategori=likitler"
                onQuickView={setQuickViewProduct}
            />

            <QuickViewModal product={quickViewProduct} onClose={() => setQuickViewProduct(null)} />
        </>
    )
}
