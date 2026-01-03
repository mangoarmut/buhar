"use client"

import { OptimizedImage } from "@/components/optimized-image"
import Link from "next/link"
import { ShoppingCart, Star, Heart, BarChart3, Eye } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Card, CardContent } from "@/components/ui/card"
import { useCart } from "@/lib/cart-context"
import { useFavorites } from "@/lib/favorites-context"
import { useCompare } from "@/lib/compare-context"
import { useToast } from "@/lib/toast-context"
import type { Product } from "@/lib/data"

interface ProductCardProps {
  product: Product
  onQuickView?: (product: Product) => void
}

export function ProductCard({ product, onQuickView }: ProductCardProps) {
  const { addItem } = useCart()
  const { isFavorite, toggleFavorite } = useFavorites()
  const { isInCompare, toggleCompare, canAddMore } = useCompare()
  const { addToast } = useToast()

  const handleAddToCart = () => {
    addItem(product)
    addToast({
      type: "success",
      title: "Sepete eklendi",
      description: `${product.name} sepetinize eklendi.`,
    })
  }

  const handleToggleFavorite = () => {
    toggleFavorite(product)
    addToast({
      type: isFavorite(product.id) ? "info" : "success",
      title: isFavorite(product.id) ? "Favorilerden çıkarıldı" : "Favorilere eklendi",
      description: product.name,
    })
  }

  const handleToggleCompare = () => {
    if (!isInCompare(product.id) && !canAddMore) {
      addToast({
        type: "warning",
        title: "Karşılaştırma listesi dolu",
        description: "En fazla 4 ürün karşılaştırabilirsiniz.",
      })
      return
    }
    toggleCompare(product)
    addToast({
      type: isInCompare(product.id) ? "info" : "success",
      title: isInCompare(product.id) ? "Karşılaştırmadan çıkarıldı" : "Karşılaştırmaya eklendi",
      description: product.name,
    })
  }

  return (
    <Card className="group overflow-hidden bg-card border-border hover:border-primary/50 transition-all duration-300">
      <div className="relative aspect-square overflow-hidden bg-secondary">
        <Link href={`/urun/${product.slug || product.id}`} className="relative block w-full h-full">
          <OptimizedImage
            src={product.image || "/placeholder.svg"}
            alt={product.name}
            fill
            sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw"
            className="object-cover transition-transform duration-300 group-hover:scale-105"
          />
        </Link>

        {/* Badges */}
        {product.isNew && <Badge className="absolute left-2 top-2 bg-primary text-primary-foreground">Yeni</Badge>}
        {product.isBestSeller && (
          <Badge className="absolute left-2 top-2 bg-accent text-accent-foreground">Çok Satan</Badge>
        )}
        {!product.inStock && (
          <div className="absolute inset-0 flex items-center justify-center bg-background/80">
            <Badge variant="secondary" className="text-sm">
              Stokta Yok
            </Badge>
          </div>
        )}
        {product.originalPrice && (
          <Badge className="absolute right-2 top-2 bg-destructive text-destructive-foreground">
            %{Math.round((1 - product.price / product.originalPrice) * 100)} İndirim
          </Badge>
        )}

        {/* Product Type Badge */}
        {product.productType === 'salt' && (
          <Badge className="absolute right-2 bottom-2 bg-purple-600 text-white hover:bg-purple-700">SALT</Badge>
        )}
        {product.productType === 'disposable' && (
          <Badge className="absolute right-2 bottom-2 bg-green-600 text-white hover:bg-green-700">PUFF</Badge>
        )}

        {/* Action Buttons - Visible on Hover */}
        <div className="absolute right-2 top-12 flex flex-col gap-2 opacity-0 transition-opacity group-hover:opacity-100">
          <Button
            size="icon"
            variant="secondary"
            className={`h-8 w-8 ${isFavorite(product.id) ? "bg-red-500 text-white hover:bg-red-600" : ""}`}
            onClick={handleToggleFavorite}
          >
            <Heart className={`h-4 w-4 ${isFavorite(product.id) ? "fill-current" : ""}`} />
          </Button>
          <Button
            size="icon"
            variant="secondary"
            className={`h-8 w-8 ${isInCompare(product.id) ? "bg-primary text-primary-foreground" : ""}`}
            onClick={handleToggleCompare}
          >
            <BarChart3 className="h-4 w-4" />
          </Button>
          {onQuickView && (
            <Button size="icon" variant="secondary" className="h-8 w-8" onClick={() => onQuickView(product)}>
              <Eye className="h-4 w-4" />
            </Button>
          )}
        </div>
      </div>

      <CardContent className="p-4">
        <div className="mb-2">
          {product.brand && (
            <Link
              href={`/urunler?marka=${product.brand.slug}`}
              className="text-xs text-muted-foreground hover:text-primary transition-colors"
              onClick={(e) => e.stopPropagation()}
            >
              {product.brand.name}
            </Link>
          )}
        </div>
        <Link href={`/urun/${product.slug || product.id}`}>
          <h3 className="font-semibold text-foreground line-clamp-2 hover:text-primary transition-colors">
            {product.name}
          </h3>
        </Link>
        <div className="mt-2 flex items-center gap-1">
          <Star className="h-4 w-4 fill-yellow-500 text-yellow-500" />
          <span className="text-sm text-foreground">{product.rating}</span>
          <span className="text-sm text-muted-foreground">({product.reviewCount})</span>
        </div>
        <div className="mt-3 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <span className="text-lg font-bold text-primary">₺{product.price}</span>
            {product.originalPrice && (
              <span className="text-sm text-muted-foreground line-through">₺{product.originalPrice}</span>
            )}
          </div>
          <Button
            size="sm"
            onClick={handleAddToCart}
            disabled={!product.inStock}
            className="bg-primary text-primary-foreground hover:bg-primary/90"
          >
            <ShoppingCart className="h-4 w-4" />
          </Button>
        </div>
      </CardContent>
    </Card>
  )
}
