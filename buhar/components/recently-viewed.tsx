"use client"

import Link from "next/link"
import { OptimizedImage } from "@/components/optimized-image"
import { Clock, ChevronRight } from "lucide-react"
import { Card, CardContent } from "@/components/ui/card"
import { useRecentlyViewed } from "@/lib/recently-viewed-context"

export function RecentlyViewed() {
  const { recentlyViewed } = useRecentlyViewed()

  if (recentlyViewed.length === 0) return null

  return (
    <section className="py-8 border-t border-border">
      <div className="container mx-auto px-4">
        <div className="flex items-center justify-between mb-6">
          <div className="flex items-center gap-2">
            <Clock className="h-5 w-5 text-muted-foreground" />
            <h2 className="text-xl font-bold text-foreground">Son Görüntülenen Ürünler</h2>
          </div>
          <Link href="/urunler" className="flex items-center gap-1 text-sm text-primary hover:underline">
            Tümünü Gör <ChevronRight className="h-4 w-4" />
          </Link>
        </div>
        <div className="flex gap-4 overflow-x-auto pb-2">
          {recentlyViewed.map((product) => (
            <Link key={product.id} href={`/urun/${product.slug || product.id}`} className="shrink-0">
              <Card className="w-40 bg-card border-border hover:border-primary/50 transition-colors">
                <CardContent className="p-3">
                  <div className="relative aspect-square rounded-lg overflow-hidden bg-secondary mb-2">
                    <OptimizedImage src={product.image || "/placeholder.svg"} alt={product.name} fill sizes="160px" className="object-cover" />
                  </div>
                  <p className="text-sm font-medium text-foreground line-clamp-1">{product.name}</p>
                  <p className="text-sm font-bold text-primary">₺{product.price}</p>
                </CardContent>
              </Card>
            </Link>
          ))}
        </div>
      </div>
    </section>
  )
}
