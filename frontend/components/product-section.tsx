"use client"

import Link from "next/link"
import { ArrowRight } from "lucide-react"
import { ProductCard } from "./product-card"
import type { Product } from "@/lib/data"

interface ProductSectionProps {
    title: string
    subtitle?: string
    products: Product[]
    viewAllLink?: string
    onQuickView?: (product: Product) => void
}

export function ProductSection({
    title,
    subtitle,
    products = [],
    viewAllLink,
    onQuickView
}: ProductSectionProps) {
    if (products.length === 0) return null

    return (
        <section className="bg-card py-12 border-t border-border/50">
            <div className="container mx-auto px-4">
                <div className="mb-8 flex items-end justify-between">
                    <div>
                        <h2 className="text-2xl sm:text-3xl font-bold text-foreground">{title}</h2>
                        {subtitle && <p className="mt-2 text-muted-foreground">{subtitle}</p>}
                    </div>
                    {viewAllLink && (
                        <Link
                            href={viewAllLink}
                            className="hidden items-center gap-1 text-sm font-medium text-primary hover:underline md:flex"
                        >
                            Tümünü Gör <ArrowRight className="h-4 w-4" />
                        </Link>
                    )}
                </div>
                <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
                    {products.slice(0, 4).map((product) => (
                        <ProductCard key={product.id} product={product} onQuickView={onQuickView} />
                    ))}
                </div>
            </div>
        </section>
    )
}
