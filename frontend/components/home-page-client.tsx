"use client"

import { useState } from "react"
import { FeaturedProducts } from "./featured-products"
import { QuickViewModal } from "./quick-view-modal"
import type { Product } from "@/lib/data"

interface HomePageClientProps {
    products: Product[]
}

export function HomePageClient({ products }: HomePageClientProps) {
    const [quickViewProduct, setQuickViewProduct] = useState<Product | null>(null)

    return (
        <>
            <FeaturedProducts products={products} onQuickView={setQuickViewProduct} />
            <QuickViewModal product={quickViewProduct} onClose={() => setQuickViewProduct(null)} />
        </>
    )
}
