"use client"

import Image from "next/image"
import Link from "next/link"
import { BarChart3, X, ShoppingCart, Check, Minus } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Card, CardContent } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { useCompare } from "@/lib/compare-context"
import { useCart } from "@/lib/cart-context"
import { useToast } from "@/lib/toast-context"

export default function KarsilastirPage() {
  const { compareList, removeFromCompare, clearCompare } = useCompare()
  const { addItem } = useCart()
  const { addToast } = useToast()

  const handleAddToCart = (product: (typeof compareList)[0]) => {
    addItem(product)
    addToast({
      type: "success",
      title: "Sepete eklendi",
      description: product.name,
    })
  }

  const specs = [
    { label: "Marka", key: "brand" },
    { label: "Kategori", key: "category" },
    { label: "Fiyat", key: "price", render: (v: number) => `₺${v}` },
    { label: "Puan", key: "rating", render: (v: number) => `${v} / 5` },
    { label: "Değerlendirme", key: "reviewCount", render: (v: number) => `${v} yorum` },
    { label: "Nikotin", key: "nicotine", render: (v: string | undefined) => v || "-" },
    { label: "Aroma", key: "flavor", render: (v: string | undefined) => v || "-" },
    { label: "Stok Durumu", key: "inStock", render: (v: boolean) => (v ? "Stokta" : "Stok Dışı") },
  ]

  return (
    <div className="min-h-screen bg-background flex flex-col">
      <Header />

      <main className="flex-1">
        <div className="container mx-auto px-4 py-8">
          <div className="flex items-center justify-between mb-8">
            <div className="flex items-center gap-3">
              <BarChart3 className="h-8 w-8 text-primary" />
              <div>
                <h1 className="text-3xl font-bold text-foreground">Ürün Karşılaştırma</h1>
                <p className="text-muted-foreground">{compareList.length} ürün</p>
              </div>
            </div>
            {compareList.length > 0 && (
              <Button variant="destructive" onClick={clearCompare}>
                <X className="h-4 w-4 mr-2" />
                Listeyi Temizle
              </Button>
            )}
          </div>

          {compareList.length === 0 ? (
            <Card className="bg-card border-border">
              <CardContent className="flex flex-col items-center justify-center py-16">
                <BarChart3 className="h-16 w-16 text-muted-foreground mb-4" />
                <h2 className="text-xl font-semibold text-foreground mb-2">Karşılaştırma listeniz boş</h2>
                <p className="text-muted-foreground mb-6 text-center">
                  Ürün kartlarındaki karşılaştırma butonuna tıklayarak ürünleri ekleyin.
                </p>
                <Button asChild>
                  <Link href="/urunler">Ürünlere Göz At</Link>
                </Button>
              </CardContent>
            </Card>
          ) : compareList.length === 1 ? (
            <Card className="bg-card border-border">
              <CardContent className="flex flex-col items-center justify-center py-16">
                <BarChart3 className="h-16 w-16 text-muted-foreground mb-4" />
                <h2 className="text-xl font-semibold text-foreground mb-2">En az 2 ürün gerekli</h2>
                <p className="text-muted-foreground mb-6 text-center">
                  Karşılaştırma yapabilmek için en az 2 ürün eklemelisiniz.
                </p>
                <Button asChild>
                  <Link href="/urunler">Daha Fazla Ürün Ekle</Link>
                </Button>
              </CardContent>
            </Card>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full border-collapse">
                {/* Product Images & Names */}
                <thead>
                  <tr>
                    <th className="p-4 text-left text-sm font-medium text-muted-foreground border-b border-border w-40">
                      Ürün
                    </th>
                    {compareList.map((product) => (
                      <th key={product.id} className="p-4 text-center border-b border-border min-w-[200px]">
                        <div className="relative">
                          <button
                            className="absolute -top-2 -right-2 h-6 w-6 rounded-full bg-destructive text-destructive-foreground flex items-center justify-center hover:bg-destructive/90"
                            onClick={() => removeFromCompare(product.id)}
                          >
                            <X className="h-3 w-3" />
                          </button>
                          <div className="relative h-32 w-32 mx-auto mb-3 rounded-lg overflow-hidden bg-secondary">
                            <Image
                              src={product.image || "/placeholder.svg"}
                              alt={product.name}
                              fill
                              className="object-cover"
                            />
                          </div>
                          <Link
                            href={`/urun/${product.slug || product.id}`}
                            className="font-semibold text-foreground hover:text-primary transition-colors line-clamp-2"
                          >
                            {product.name}
                          </Link>
                          {product.originalPrice && (
                            <Badge className="mt-2 bg-destructive text-destructive-foreground">
                              %{Math.round((1 - product.price / product.originalPrice) * 100)} İndirim
                            </Badge>
                          )}
                        </div>
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {specs.map((spec) => (
                    <tr key={spec.key} className="border-b border-border">
                      <td className="p-4 text-sm font-medium text-muted-foreground">{spec.label}</td>
                      {compareList.map((product) => {
                        const value = product[spec.key as keyof typeof product]
                        return (
                          <td key={product.id} className="p-4 text-center">
                            <span className="text-foreground">
                              {spec.render ? (
                                spec.render(value as never)
                              ) : typeof value === "boolean" ? (
                                value ? (
                                  <Check className="h-5 w-5 text-green-500 mx-auto" />
                                ) : (
                                  <Minus className="h-5 w-5 text-muted-foreground mx-auto" />
                                )
                              ) : (
                                value || "-"
                              )}
                            </span>
                          </td>
                        )
                      })}
                    </tr>
                  ))}
                  {/* Add to Cart Row */}
                  <tr>
                    <td className="p-4"></td>
                    {compareList.map((product) => (
                      <td key={product.id} className="p-4 text-center">
                        <Button onClick={() => handleAddToCart(product)} disabled={!product.inStock} className="w-full">
                          <ShoppingCart className="h-4 w-4 mr-2" />
                          Sepete Ekle
                        </Button>
                      </td>
                    ))}
                  </tr>
                </tbody>
              </table>
            </div>
          )}
        </div>
      </main>

      <Footer />
    </div>
  )
}
