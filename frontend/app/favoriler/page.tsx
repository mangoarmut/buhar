"use client"

import { Heart, Trash2, ShoppingCart } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Card, CardContent } from "@/components/ui/card"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { ProductCard } from "@/components/product-card"
import { useFavorites } from "@/lib/favorites-context"
import { useCart } from "@/lib/cart-context"
import { useToast } from "@/lib/toast-context"
import Link from "next/link"

export default function FavorilerPage() {
  const { favorites, clearFavorites } = useFavorites()
  const { addItem } = useCart()
  const { addToast } = useToast()

  const handleAddAllToCart = () => {
    favorites.forEach((product) => {
      if (product.inStock) {
        addItem(product)
      }
    })
    addToast({
      type: "success",
      title: "Tümü sepete eklendi",
      description: `${favorites.filter((p) => p.inStock).length} ürün sepetinize eklendi.`,
    })
  }

  return (
    <div className="min-h-screen bg-background flex flex-col">
      <Header />

      <main className="flex-1">
        <div className="container mx-auto px-4 py-8">
          <div className="flex items-center justify-between mb-8">
            <div className="flex items-center gap-3">
              <Heart className="h-8 w-8 text-red-500" />
              <div>
                <h1 className="text-3xl font-bold text-foreground">Favorilerim</h1>
                <p className="text-muted-foreground">{favorites.length} ürün</p>
              </div>
            </div>
            {favorites.length > 0 && (
              <div className="flex gap-2">
                <Button variant="outline" onClick={handleAddAllToCart}>
                  <ShoppingCart className="h-4 w-4 mr-2" />
                  Tümünü Sepete Ekle
                </Button>
                <Button variant="destructive" onClick={clearFavorites}>
                  <Trash2 className="h-4 w-4 mr-2" />
                  Temizle
                </Button>
              </div>
            )}
          </div>

          {favorites.length === 0 ? (
            <Card className="bg-card border-border">
              <CardContent className="flex flex-col items-center justify-center py-16">
                <Heart className="h-16 w-16 text-muted-foreground mb-4" />
                <h2 className="text-xl font-semibold text-foreground mb-2">Favori listeniz boş</h2>
                <p className="text-muted-foreground mb-6 text-center">
                  Beğendiğiniz ürünleri favorilere ekleyerek daha sonra kolayca bulabilirsiniz.
                </p>
                <Button asChild>
                  <Link href="/urunler">Ürünlere Göz At</Link>
                </Button>
              </CardContent>
            </Card>
          ) : (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
              {favorites.map((product) => (
                <ProductCard key={product.id} product={product} />
              ))}
            </div>
          )}
        </div>
      </main>

      <Footer />
    </div>
  )
}
