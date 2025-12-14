import Link from "next/link"
import { ArrowRight } from "lucide-react"
import { ProductCard } from "./product-card"
import type { Product } from "@/lib/data"

interface FeaturedProductsProps {
  products?: Product[]
  onQuickView?: (product: Product) => void
}

export function FeaturedProducts({ products = [], onQuickView }: FeaturedProductsProps) {
  const featuredProducts = products.slice(0, 4)

  return (
    <section className="bg-card py-16">
      <div className="container mx-auto px-4">
        <div className="mb-10 flex items-end justify-between">
          <div>
            <h2 className="text-3xl font-bold text-foreground">Öne Çıkan Ürünler</h2>
            <p className="mt-2 text-muted-foreground">En çok tercih edilen ürünlerimiz</p>
          </div>
          <Link
            href="/urunler"
            className="hidden items-center gap-1 text-sm font-medium text-primary hover:underline md:flex"
          >
            Tümünü Gör <ArrowRight className="h-4 w-4" />
          </Link>
        </div>
        <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
          {featuredProducts.map((product) => (
            <ProductCard key={product.id} product={product} onQuickView={onQuickView} />
          ))}
        </div>
      </div>
    </section>
  )
}
