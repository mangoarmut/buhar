"use client"

import { OptimizedImage } from "@/components/optimized-image"
import Link from "next/link"
import { X, ShoppingCart, Heart, Minus, Plus, Star, BarChart3 } from "lucide-react"
import { useState } from "react"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { useCart } from "@/lib/cart-context"
import { useFavorites } from "@/lib/favorites-context"
import { useCompare } from "@/lib/compare-context"
import { useToast } from "@/lib/toast-context"
import type { Product } from "@/lib/data"

interface QuickViewModalProps {
  product: Product | null
  onClose: () => void
}

export function QuickViewModal({ product, onClose }: QuickViewModalProps) {
  const [quantity, setQuantity] = useState(1)
  const { addItem } = useCart()
  const { isFavorite, toggleFavorite } = useFavorites()
  const { isInCompare, toggleCompare, canAddMore } = useCompare()
  const { addToast } = useToast()

  if (!product) return null

  const handleAddToCart = () => {
    for (let i = 0; i < quantity; i++) {
      addItem(product)
    }
    addToast({
      type: "success",
      title: "Sepete eklendi",
      description: `${quantity} adet ${product.name} sepetinize eklendi.`,
    })
    onClose()
  }

  const handleToggleFavorite = () => {
    toggleFavorite(product)
    addToast({
      type: isFavorite(product.id) ? "info" : "success",
      title: isFavorite(product.id) ? "Favorilerden çıkarıldı" : "Favorilere eklendi",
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
  }

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-background/80 backdrop-blur-sm">
      <div className="relative w-full max-w-3xl bg-card border border-border rounded-xl shadow-2xl overflow-hidden">
        <Button variant="ghost" size="icon" className="absolute right-4 top-4 z-10" onClick={onClose}>
          <X className="h-5 w-5" />
        </Button>

        <div className="grid md:grid-cols-2 gap-6 p-6">
          {/* Image */}
          <div className="relative aspect-square bg-secondary rounded-lg overflow-hidden">
            <OptimizedImage src={product.image || "/placeholder.svg"} alt={product.name} fill sizes="(max-width: 768px) 100vw, 400px" className="object-cover" />
            {product.originalPrice && (
              <Badge className="absolute left-2 top-2 bg-destructive text-destructive-foreground">
                %{Math.round((1 - product.price / product.originalPrice) * 100)} İndirim
              </Badge>
            )}
          </div>

          {/* Details */}
          <div className="flex flex-col">
            <span className="text-sm text-muted-foreground">{product.brand}</span>
            <h2 className="text-2xl font-bold text-foreground mt-1">{product.name}</h2>

            <div className="flex items-center gap-2 mt-3">
              <div className="flex items-center gap-1">
                <Star className="h-4 w-4 fill-yellow-500 text-yellow-500" />
                <span className="font-medium">{product.rating}</span>
              </div>
              <span className="text-muted-foreground">({product.reviewCount} değerlendirme)</span>
            </div>

            <p className="text-muted-foreground mt-4 line-clamp-3">{product.description}</p>

            {(product.nicotine || product.flavor) && (
              <div className="flex gap-2 mt-4">
                {product.nicotine && <Badge variant="outline">{product.nicotine}</Badge>}
                {product.flavor && <Badge variant="outline">{product.flavor}</Badge>}
              </div>
            )}

            <div className="flex items-center gap-3 mt-6">
              <span className="text-3xl font-bold text-primary">₺{product.price}</span>
              {product.originalPrice && (
                <span className="text-xl text-muted-foreground line-through">₺{product.originalPrice}</span>
              )}
            </div>

            {/* Quantity Selector */}
            <div className="flex items-center gap-4 mt-6">
              <span className="text-sm text-muted-foreground">Adet:</span>
              <div className="flex items-center gap-2 border border-border rounded-lg">
                <Button
                  variant="ghost"
                  size="icon"
                  className="h-8 w-8"
                  onClick={() => setQuantity(Math.max(1, quantity - 1))}
                >
                  <Minus className="h-4 w-4" />
                </Button>
                <span className="w-8 text-center font-medium">{quantity}</span>
                <Button variant="ghost" size="icon" className="h-8 w-8" onClick={() => setQuantity(quantity + 1)}>
                  <Plus className="h-4 w-4" />
                </Button>
              </div>
            </div>

            {/* Actions */}
            <div className="flex gap-3 mt-6">
              <Button
                className="flex-1 bg-primary text-primary-foreground hover:bg-primary/90"
                onClick={handleAddToCart}
                disabled={!product.inStock}
              >
                <ShoppingCart className="h-4 w-4 mr-2" />
                Sepete Ekle
              </Button>
              <Button
                variant="outline"
                size="icon"
                className={isFavorite(product.id) ? "border-red-500 text-red-500" : ""}
                onClick={handleToggleFavorite}
              >
                <Heart className={`h-4 w-4 ${isFavorite(product.id) ? "fill-current" : ""}`} />
              </Button>
              <Button
                variant="outline"
                size="icon"
                className={isInCompare(product.id) ? "border-primary text-primary" : ""}
                onClick={handleToggleCompare}
              >
                <BarChart3 className="h-4 w-4" />
              </Button>
            </div>

            <Link
              href={`/urun/${product.slug || product.id}`}
              className="text-center text-sm text-primary hover:underline mt-4"
              onClick={onClose}
            >
              Ürün detayına git
            </Link>
          </div>
        </div>
      </div>
    </div>
  )
}
