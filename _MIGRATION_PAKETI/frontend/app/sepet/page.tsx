"use client"

import { useState, useEffect } from "react"
import { useStoreSettings } from "@/hooks/use-store-settings"
import { createClient } from "@/lib/supabase/client"

import { OptimizedImage } from "@/components/optimized-image"
import Link from "next/link"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { useCart } from "@/lib/cart-context"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Separator } from "@/components/ui/separator"
import { Minus, Plus, Trash2, ShoppingBag, ArrowLeft, CreditCard, Truck } from "lucide-react"

export default function CartPage() {
  const { items, removeItem, updateQuantity, subtotal, discountAmount, totalPrice, clearCart, coupon, applyCoupon, removeCoupon } = useCart()
  const { settings } = useStoreSettings()
  const [user, setUser] = useState<any>(null)

  // Coupon UI State
  const [couponCode, setCouponCode] = useState("")
  const [couponLoading, setCouponLoading] = useState(false)
  const [couponError, setCouponError] = useState("")
  const [couponSuccess, setCouponSuccess] = useState("")

  useEffect(() => {
    const supabase = createClient()
    supabase.auth.getUser().then(({ data }: { data: { user: any } }) => {
      setUser(data.user)
    })
  }, [])

  const handleApplyCoupon = async () => {
    if (!couponCode) return
    setCouponLoading(true)
    setCouponError("")
    setCouponSuccess("")

    const res = await applyCoupon(couponCode)
    if (res.success) {
      setCouponSuccess("Kupon uygulandı!")
      setCouponCode("") // clear input
    } else {
      setCouponError(res.error || "Hata oluştu")
    }
    setCouponLoading(false)
  }

  if (items.length === 0) {
    return (
      <div className="flex min-h-screen flex-col">
        <Header />
        <main className="flex-1">
          <div className="container mx-auto px-4 py-16">
            <div className="flex flex-col items-center justify-center text-center">
              <div className="rounded-full bg-muted p-6 mb-6">
                <ShoppingBag className="h-12 w-12 text-muted-foreground" />
              </div>
              <h1 className="text-2xl font-bold text-foreground">Sepetiniz Boş</h1>
              <p className="text-muted-foreground mt-2 mb-6">Henüz sepetinize ürün eklemediniz.</p>
              <Button asChild className="bg-primary text-primary-foreground">
                <Link href="/urunler">
                  <ArrowLeft className="mr-2 h-4 w-4" />
                  Alışverişe Başla
                </Link>
              </Button>
            </div>
          </div>
        </main>
        <Footer />
      </div>
    )
  }

  const shippingCost = totalPrice >= 500 ? 0 : 29.9
  const grandTotal = totalPrice + shippingCost

  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1">
        <div className="container mx-auto px-4 py-8">
          <div className="mb-8 flex items-center justify-between">
            <h1 className="text-3xl font-bold text-foreground">Sepetim</h1>
            <Button variant="ghost" className="text-destructive hover:text-destructive" onClick={clearCart}>
              <Trash2 className="mr-2 h-4 w-4" />
              Sepeti Temizle
            </Button>
          </div>

          <div className="grid gap-8 lg:grid-cols-3">
            {/* Cart Items */}
            <div className="lg:col-span-2">
              <div className="rounded-lg border border-border bg-card">
                {items.map((item, index) => (
                  <div key={item.id}>
                    <div className="flex gap-4 p-4">
                      {/* Product Image */}
                      <div className="relative h-24 w-24 shrink-0 overflow-hidden rounded-lg bg-secondary">
                        <OptimizedImage src={item.image || "/placeholder.svg"} alt={item.name} fill className="object-cover" />
                      </div>

                      {/* Product Details */}
                      <div className="flex flex-1 flex-col">
                        <div className="flex justify-between">
                          <div>
                            <p className="text-xs text-muted-foreground">
                              {typeof item.brand === 'object' ? item.brand?.name : item.brand}
                            </p>
                            <Link href={`/urun/${item.id}`}>
                              <h3 className="font-semibold text-foreground hover:text-primary transition-colors">
                                {item.name}
                              </h3>
                            </Link>
                          </div>
                          <Button
                            variant="ghost"
                            size="icon"
                            className="text-muted-foreground hover:text-destructive"
                            onClick={() => removeItem(item.id)}
                          >
                            <Trash2 className="h-4 w-4" />
                          </Button>
                        </div>

                        <div className="mt-auto flex items-center justify-between">
                          {/* Quantity Controls */}
                          <div className="flex items-center rounded-lg border border-border">
                            <Button
                              variant="ghost"
                              size="icon"
                              className="h-8 w-8"
                              onClick={() => updateQuantity(item.id, item.quantity - 1)}
                            >
                              <Minus className="h-3 w-3" />
                            </Button>
                            <span className="w-8 text-center text-sm font-medium text-foreground">{item.quantity}</span>
                            <Button
                              variant="ghost"
                              size="icon"
                              className="h-8 w-8"
                              onClick={() => updateQuantity(item.id, item.quantity + 1)}
                            >
                              <Plus className="h-3 w-3" />
                            </Button>
                          </div>

                          {/* Price */}
                          <div className="text-right">
                            <p className="font-bold text-primary">{(item.price * item.quantity).toFixed(2)} TL</p>
                            {item.quantity > 1 && (
                              <p className="text-xs text-muted-foreground">{item.price} TL / adet</p>
                            )}
                          </div>
                        </div>
                      </div>
                    </div>
                    {index < items.length - 1 && <Separator />}
                  </div>
                ))}
              </div>

              {/* Continue Shopping */}
              <div className="mt-6">
                <Link href="/urunler">
                  <Button variant="outline">
                    <ArrowLeft className="mr-2 h-4 w-4" />
                    Alışverişe Devam Et
                  </Button>
                </Link>
              </div>
            </div>

            {/* Order Summary */}
            <div className="lg:col-span-1">
              <div className="sticky top-24 rounded-lg border border-border bg-card p-6">
                <h2 className="text-lg font-semibold text-foreground mb-4">Sipariş Özeti</h2>

                {/* Coupon Code */}
                <div className="mb-4">
                  {coupon ? (
                    <div className="bg-green-50 border border-green-200 rounded-md p-3 flex items-center justify-between">
                      <div>
                        <p className="text-sm font-bold text-green-800">{coupon.code}</p>
                        <p className="text-xs text-green-600">Kupon uygulandı</p>
                      </div>
                      <Button variant="ghost" size="sm" onClick={removeCoupon} className="text-red-500 hover:text-red-700 h-auto p-1">
                        Kaldır
                      </Button>
                    </div>
                  ) : (
                    <>
                      <div className="flex gap-2">
                        <Input
                          placeholder="Kupon Kodu"
                          className="bg-secondary border-border"
                          value={couponCode}
                          onChange={(e) => setCouponCode(e.target.value)}
                        />
                        <Button variant="outline" onClick={handleApplyCoupon} disabled={couponLoading}>
                          {couponLoading ? "..." : "Uygula"}
                        </Button>
                      </div>
                      {couponError && <p className="text-xs text-red-500 mt-2">{couponError}</p>}
                      {couponSuccess && <p className="text-xs text-green-500 mt-2">{couponSuccess}</p>}
                    </>
                  )}
                </div>

                <Separator className="my-4" />

                {/* Summary Details */}
                <div className="space-y-3">
                  <div className="flex justify-between text-sm">
                    <span className="text-muted-foreground">Ara Toplam</span>
                    <span className="text-foreground">{subtotal.toFixed(2)} TL</span>
                  </div>

                  {discountAmount > 0 && (
                    <div className="flex justify-between text-sm text-green-600 font-medium">
                      <span>İndirim ({coupon?.code})</span>
                      <span>-{discountAmount.toFixed(2)} TL</span>
                    </div>
                  )}

                  <div className="flex justify-between text-sm">
                    <span className="text-muted-foreground">Kargo</span>
                    <span className={shippingCost === 0 ? "text-green-500" : "text-foreground"}>
                      {shippingCost === 0 ? "Ücretsiz" : `${shippingCost.toFixed(2)} TL`}
                    </span>
                  </div>
                  {totalPrice < 500 && (
                    <p className="text-xs text-muted-foreground">
                      {(500 - totalPrice).toFixed(2)} TL daha ekleyin, kargo ücretsiz!
                    </p>
                  )}
                </div>

                <Separator className="my-4" />

                <div className="flex justify-between">
                  <span className="text-lg font-semibold text-foreground">Toplam</span>
                  <span className="text-lg font-bold text-primary">{grandTotal.toFixed(2)} TL</span>
                </div>

                {settings.member_only_checkout && !user ? (
                  <div className="space-y-3 mt-6">
                    <div className="text-sm text-yellow-600 bg-yellow-50 p-3 rounded-md border border-yellow-200">
                      Ödeme yapabilmek için üye girişi yapmanız gerekmektedir.
                    </div>
                    <Button
                      asChild
                      className="w-full bg-secondary text-foreground hover:bg-secondary/90"
                      size="lg"
                    >
                      <Link href="/giris?redirect=/sepet">
                        Giriş Yap / Üye Ol
                      </Link>
                    </Button>
                  </div>
                ) : (
                  <Button
                    asChild
                    className="w-full mt-6 bg-primary text-primary-foreground hover:bg-primary/90"
                    size="lg"
                  >
                    <Link href="/odeme">
                      <CreditCard className="mr-2 h-5 w-5" />
                      Ödemeye Geç
                    </Link>
                  </Button>
                )}

                {/* Trust Badges */}
                <div className="mt-6 flex items-center justify-center gap-4 text-xs text-muted-foreground">
                  <div className="flex items-center gap-1">
                    <Truck className="h-4 w-4" />
                    <span>Hızlı Kargo</span>
                  </div>
                  <div className="flex items-center gap-1">
                    <CreditCard className="h-4 w-4" />
                    <span>Güvenli Ödeme</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </main>
      <Footer />
    </div>
  )
}
