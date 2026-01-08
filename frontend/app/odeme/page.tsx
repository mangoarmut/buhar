"use client"

import type React from "react"

import { useState, useEffect } from "react"
import Link from "next/link"
import Image from "next/image"
import { useRouter } from "next/navigation"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { useCart } from "@/lib/cart-context"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group"
import { Separator } from "@/components/ui/separator"
import { Checkbox } from "@/components/ui/checkbox"
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger, DialogDescription } from "@/components/ui/dialog"
import { ScrollArea } from "@/components/ui/scroll-area"
import { ArrowLeft, Truck, Shield, Lock, CheckCircle2, Building2, Wallet, Loader2 } from "lucide-react"
import { createClient } from "@/lib/supabase/client"
import { NotificationBanner } from "@/components/pwa/notification-banner"
import ReactMarkdown from 'react-markdown' // Optional if using markdown, or just render text

interface PaymentMethod {
  id: string
  title: string
  description: string
  additional_fee: number
  details: any
}

export default function CheckoutPage() {
  const router = useRouter()
  const { items, totalPrice, clearCart } = useCart()
  const [paymentMethod, setPaymentMethod] = useState("")
  const [availableMethods, setAvailableMethods] = useState<PaymentMethod[]>([])
  const [isLoadingMethods, setIsLoadingMethods] = useState(true)
  const [isProcessing, setIsProcessing] = useState(false)
  const [isComplete, setIsComplete] = useState(false)
  const [orderNumber, setOrderNumber] = useState("")
  const [error, setError] = useState("")
  const [userId, setUserId] = useState<string | null>(null)
  const [userEmail, setUserEmail] = useState<string | null>(null)

  // Store settings for checkout
  const [allowGuestCheckout, setAllowGuestCheckout] = useState(true)
  const [courierService, setCourierService] = useState<{
    enabled: boolean
    regions: Array<{ city: string; fee: number; min_order: number }>
  }>({ enabled: false, regions: [] })
  const [deliveryMethod, setDeliveryMethod] = useState<"standard" | "courier">("standard")

  // COD Payment Settings (NEW - Cash & POS separate)
  const [codCashEnabled, setCodCashEnabled] = useState(true)
  const [codCashFee, setCodCashFee] = useState(10)
  const [codPosEnabled, setCodPosEnabled] = useState(false)
  const [codPosCommission, setCodPosCommission] = useState(3)

  // Policies
  const [policyTerms, setPolicyTerms] = useState("")
  const [policyPrivacy, setPolicyPrivacy] = useState("")

  // Form state
  const [formData, setFormData] = useState({
    firstName: "",
    lastName: "",
    email: "",
    phone: "",
    address: "",
    city: "",
    district: "",
    postcode: "",
    customerNote: "",
  })

  // Fetch payment methods and user data
  useEffect(() => {
    const supabase = createClient()

    const loadData = async () => {
      setIsLoadingMethods(true)
      try {
        // Parallel Fetch: User, Payment Methods, Store Settings
        const [userRes, methodsRes, storeRes] = await Promise.all([
          supabase.auth.getUser(),
          supabase.from('payment_methods').select('*').eq('is_active', true).order('id'),
          supabase.from('stores')
            .select('theme_config, shipping_settings, payment_settings, policy_terms, policy_privacy')
            .eq('domain', window.location.hostname.replace('www.', ''))
            .single()
        ])

        // 1. Handle User
        const user = userRes.data.user
        if (user) {
          setUserId(user.id)
          setUserEmail(user.email || null)
          const fullName = user.user_metadata?.full_name || user.user_metadata?.name || ""
          const nameParts = fullName.split(" ")
          setFormData(prev => ({
            ...prev,
            email: user.email || "",
            firstName: nameParts[0] || "",
            lastName: nameParts.slice(1).join(" ") || "",
          }))
        }

        // 2. Handle Store Settings
        const store = storeRes.data
        let iyzicoEnabled = false

        if (store) {
          // Guest & Courier
          const checkoutSettings = store.theme_config?.checkout_settings || {}
          setAllowGuestCheckout(checkoutSettings.allow_guest_checkout !== false)

          const courierSettings = store.shipping_settings?.courier_service || {}
          setCourierService({
            enabled: courierSettings.enabled || false,
            regions: courierSettings.regions || []
          })

          // COD Settings
          setCodCashEnabled(store.payment_settings?.cod_cash_enabled !== false)
          setCodCashFee(store.payment_settings?.cod_cash_fee || 10)
          setCodPosEnabled(store.payment_settings?.cod_pos_enabled || false)
          setCodPosCommission(store.payment_settings?.cod_pos_commission || 3)

          // Policies
          setPolicyTerms(store.policy_terms || "Sözleşme metni bulunamadı.")
          setPolicyPrivacy(store.policy_privacy || "Gizlilik politikası bulunamadı.")

          // Iyzico Check
          iyzicoEnabled = store.payment_settings?.iyzico_enabled === true

          // Check Guest Redirect
          if (!user && checkoutSettings.allow_guest_checkout === false) {
            router.push('/giris?redirect=/odeme')
            return // Stop loading
          }
        }

        // 3. Handle Payment Methods (Combine with Iyzico)
        let methods = (methodsRes.data || []) as PaymentMethod[]

        // Inject Iyzico if enabled
        if (iyzicoEnabled) {
          const iyzicoMethod: PaymentMethod = {
            id: 'credit_card',
            title: 'Kredi / Banka Kartı',
            description: '3D Secure ile güvenli ödeme (Iyzico)',
            additional_fee: 0,
            details: {}
          }
          // Put it at the top or based on preference? Let's put it at top.
          methods = [iyzicoMethod, ...methods]
        }

        setAvailableMethods(methods)
        if (methods.length > 0) {
          setPaymentMethod(methods[0].id)
        }

      } catch (e) {
        console.error("Load data error:", e)
      } finally {
        setIsLoadingMethods(false)
      }
    }

    loadData()
  }, [router])

  // Scroll to top when order is complete
  useEffect(() => {
    if (isComplete) {
      window.scrollTo({ top: 0, behavior: 'smooth' })
    }
  }, [isComplete])

  const selectedMethodObj = availableMethods.find(m => m.id === paymentMethod)

  // Shipping cost calculation with courier option
  const courierRegion = courierService.regions.find(r => r.city === formData.city)
  const isCourierAvailable = courierService.enabled && courierRegion && totalPrice >= (courierRegion.min_order || 0)
  const standardShippingCost = totalPrice >= 500 ? 0 : 29.9
  const courierFee = courierRegion?.fee || 0
  const shippingCost = deliveryMethod === "courier" && isCourierAvailable ? courierFee : standardShippingCost

  // COD Fee calculation (Cash = fixed, POS = percentage)
  const calculateCodFee = () => {
    if (paymentMethod === 'cod_cash') {
      return codCashFee
    } else if (paymentMethod === 'cod_pos') {
      return Math.round(totalPrice * codPosCommission / 100 * 100) / 100 // Round to 2 decimals
    }
    return selectedMethodObj?.additional_fee || 0
  }
  const codFee = calculateCodFee()
  const grandTotal = totalPrice + shippingCost + codFee

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => {
    setFormData((prev) => ({
      ...prev,
      [e.target.name]: e.target.value,
    }))
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setIsProcessing(true)
    setError("")

    if (!paymentMethod) {
      setError("Lütfen bir ödeme yöntemi seçin.")
      setIsProcessing(false)
      return
    }

    try {
      const response = await fetch("/api/orders", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          ...formData,
          paymentMethod,
          userId, // For customer notifications
          items: items.map((item) => ({
            id: item.id,
            quantity: item.quantity,
          })),
        }),
      })

      const data = await response.json()

      if (!response.ok) {
        throw new Error(data.error || "Sipariş oluşturulurken bir hata oluştu")
      }

      // Handle Credit Card Redirect (Iyzico)
      if (paymentMethod === 'credit_card') {
        try {
          const paymentRes = await fetch('/api/payment/iyzico/init', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ orderId: data.orderId || data.orderNumber }) // Ensure we pass the ID
          })
          const paymentData = await paymentRes.json()

          if (paymentData.status === 'success' && paymentData.paymentPageUrl) {
            window.location.href = paymentData.paymentPageUrl
            return // Stop execution here
          } else {
            throw new Error(paymentData.errorMessage || "Ödeme sayfası oluşturulamadı")
          }
        } catch (paymentErr: any) {
          console.error("Payment init error:", paymentErr)
          setError(paymentErr.message || "Ödeme başlatılamadı. Lütfen tekrar deneyin.")
          setIsProcessing(false)
          return
        }
      }

      setOrderNumber(data.orderNumber || data.orderId)
      setIsComplete(true)
      clearCart()
    } catch (err) {
      console.error("Order error:", err)
      setError(err instanceof Error ? err.message : "Bir hata oluştu")
    } finally {
      // Only set false if we didn't redirect (redirect unmounts page anyway)
      if (paymentMethod !== 'credit_card') {
        setIsProcessing(false)
      }
    }
  }

  if (items.length === 0 && !isComplete) {
    return (
      <div className="flex min-h-screen flex-col">
        <Header />
        <main className="flex-1">
          <div className="container mx-auto px-4 py-16">
            <div className="flex flex-col items-center justify-center text-center">
              <div className="rounded-full bg-muted p-6 mb-6">
                <Truck className="h-12 w-12 text-muted-foreground" />
              </div>
              <h1 className="text-2xl font-bold text-foreground">Sepetiniz Boş</h1>
              <p className="text-muted-foreground mt-2 mb-6">Ödeme yapmak için sepetinize ürün ekleyin.</p>
              <Button asChild className="bg-primary text-primary-foreground">
                <Link href="/urunler">
                  <ArrowLeft className="mr-2 h-4 w-4" />
                  Ürünlere Git
                </Link>
              </Button>
            </div>
          </div>
        </main>
        <Footer />
      </div>
    )
  }

  if (isComplete) {
    const isBankTransfer = paymentMethod === 'eft';
    const bankDetails = selectedMethodObj?.details || {};

    return (
      <div className="flex min-h-screen flex-col">
        <Header />
        <main className="flex-1">
          <div className="container mx-auto px-4 py-16">
            <div className="max-w-lg mx-auto text-center">
              <div className="rounded-full bg-green-500/10 p-6 mb-6 inline-flex">
                <CheckCircle2 className="h-16 w-16 text-green-500" />
              </div>
              <h1 className="text-3xl font-bold text-foreground mb-4">Siparişiniz Alındı!</h1>
              <p className="text-muted-foreground mb-2">
                Siparişiniz başarıyla oluşturuldu. En kısa sürede kargoya verilecektir.
              </p>
              <div className="bg-card border border-border rounded-lg p-4 my-6">
                <p className="text-sm text-muted-foreground">Sipariş Numarası</p>
                <p className="text-2xl font-bold text-primary">#{orderNumber}</p>
              </div>

              {isBankTransfer && (
                <div className="bg-secondary rounded-lg p-4 mb-6 text-left">
                  <p className="font-medium text-foreground mb-2">Havale Bilgileri</p>
                  <div className="text-sm text-muted-foreground space-y-1">
                    <p>Banka: {bankDetails.bank_name || 'Hallowen Bank'}</p>
                    <p>IBAN: {bankDetails.iban || 'TR00 ...'}</p>
                    <p>Hesap Sahibi: {bankDetails.account_holder || 'Hallowen Ltd. Şti.'}</p>
                    <p className="text-primary font-medium mt-2">
                      Açıklama kısmına sipariş numaranızı yazmayı unutmayın!
                    </p>
                  </div>
                </div>
              )}

              {/* Push Notification Banner */}
              <NotificationBanner variant="order" />

              <p className="text-sm text-muted-foreground mb-6">Sipariş detaylarını hesabınızdan takip edebilirsiniz.</p>
              <div className="flex flex-col sm:flex-row gap-4 justify-center">
                <Button asChild variant="outline">
                  <Link href="/hesabim/siparislerim">Siparişlerimi Gör</Link>
                </Button>
                <Button asChild className="bg-primary text-primary-foreground">
                  <Link href="/urunler">Alışverişe Devam Et</Link>
                </Button>
              </div>
            </div>
          </div>
        </main>
        <Footer />
      </div>
    )
  }

  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1">
        <div className="container mx-auto px-4 py-8">
          <div className="mb-8">
            <Link
              href="/sepet"
              className="inline-flex items-center text-sm text-muted-foreground hover:text-foreground"
            >
              <ArrowLeft className="mr-2 h-4 w-4" />
              Sepete Dön
            </Link>
          </div>

          <h1 className="text-3xl font-bold text-foreground mb-8">Ödeme</h1>

          {error && (
            <div className="mb-6 p-4 bg-destructive/10 border border-destructive/20 rounded-lg text-destructive">
              {error}
            </div>
          )}

          <form onSubmit={handleSubmit}>
            <div className="grid gap-8 lg:grid-cols-3">
              <div className="lg:col-span-2 space-y-8">
                {/* Shipping Information */}
                <div className="rounded-lg border border-border bg-card p-6">
                  <h2 className="text-lg font-semibold text-foreground mb-4 flex items-center gap-2">
                    <Truck className="h-5 w-5 text-primary" />
                    Teslimat Bilgileri
                  </h2>
                  <div className="grid gap-4 sm:grid-cols-2">
                    <div>
                      <Label htmlFor="firstName">Ad</Label>
                      <Input
                        id="firstName"
                        name="firstName"
                        value={formData.firstName}
                        onChange={handleInputChange}
                        placeholder="Adınız"
                        className="mt-1 bg-secondary"
                        required
                      />
                    </div>
                    <div>
                      <Label htmlFor="lastName">Soyad</Label>
                      <Input
                        id="lastName"
                        name="lastName"
                        value={formData.lastName}
                        onChange={handleInputChange}
                        placeholder="Soyadınız"
                        className="mt-1 bg-secondary"
                        required
                      />
                    </div>
                    <div className="sm:col-span-2">
                      <Label htmlFor="email">E-posta</Label>
                      <Input
                        id="email"
                        name="email"
                        type="email"
                        value={formData.email}
                        onChange={handleInputChange}
                        placeholder="ornek@email.com"
                        className={`mt-1 bg-secondary ${userEmail ? 'opacity-70 cursor-not-allowed' : ''}`}
                        required
                        readOnly={!!userEmail}
                      />
                      {userEmail && (
                        <p className="text-xs text-muted-foreground mt-1">
                          Google hesabınızla giriş yaptığınız için email değiştirilemez
                        </p>
                      )}
                    </div>
                    <div className="sm:col-span-2">
                      <Label htmlFor="phone">Telefon</Label>
                      <Input
                        id="phone"
                        name="phone"
                        type="tel"
                        value={formData.phone}
                        onChange={handleInputChange}
                        placeholder="05XX XXX XX XX"
                        className="mt-1 bg-secondary"
                        required
                      />
                    </div>
                    <div className="sm:col-span-2">
                      <Label htmlFor="address">Adres</Label>
                      <Input
                        id="address"
                        name="address"
                        value={formData.address}
                        onChange={handleInputChange}
                        placeholder="Mahalle, Sokak, Bina No, Daire"
                        className="mt-1 bg-secondary"
                        required
                      />
                    </div>
                    <div>
                      <Label htmlFor="city">Şehir</Label>
                      <Input
                        id="city"
                        name="city"
                        value={formData.city}
                        onChange={handleInputChange}
                        placeholder="İstanbul"
                        className="mt-1 bg-secondary"
                        required
                      />
                    </div>
                    <div>
                      <Label htmlFor="district">İlçe</Label>
                      <Input
                        id="district"
                        name="district"
                        value={formData.district}
                        onChange={handleInputChange}
                        placeholder="Kadıköy"
                        className="mt-1 bg-secondary"
                        required
                      />
                    </div>
                    <div className="sm:col-span-2">
                      <Label htmlFor="postcode">Posta Kodu (Opsiyonel)</Label>
                      <Input
                        id="postcode"
                        name="postcode"
                        value={formData.postcode}
                        onChange={handleInputChange}
                        placeholder="34000"
                        className="mt-1 bg-secondary"
                      />
                    </div>
                    <div className="sm:col-span-2">
                      <Label htmlFor="customerNote">Sipariş Notu (Opsiyonel)</Label>
                      <Textarea
                        id="customerNote"
                        name="customerNote"
                        value={formData.customerNote}
                        onChange={handleInputChange}
                        placeholder="Siparişinizle ilgili özel notlar..."
                        className="mt-1 bg-secondary"
                        rows={3}
                      />
                    </div>
                  </div>
                </div>

                {/* Delivery Method - Only show if courier is available */}
                {courierService.enabled && (
                  <div className="rounded-lg border border-border bg-card p-6">
                    <h2 className="text-lg font-semibold text-foreground mb-4 flex items-center gap-2">
                      <Truck className="h-5 w-5 text-primary" />
                      Teslimat Yöntemi
                    </h2>
                    <RadioGroup value={deliveryMethod} onValueChange={(val) => setDeliveryMethod(val as "standard" | "courier")} className="space-y-3">
                      {/* Standard Shipping */}
                      <div className={`flex items-center gap-3 p-4 rounded-lg border ${deliveryMethod === "standard" ? "border-primary bg-primary/5" : "border-border"}`}>
                        <RadioGroupItem value="standard" id="delivery-standard" />
                        <Label htmlFor="delivery-standard" className="flex-1 cursor-pointer">
                          <div className="font-medium">Standart Kargo</div>
                          <div className="text-sm text-muted-foreground">2-4 iş günü teslim</div>
                        </Label>
                        <span className={`font-semibold ${standardShippingCost === 0 ? 'text-green-500' : 'text-foreground'}`}>
                          {standardShippingCost === 0 ? 'Ücretsiz' : `${standardShippingCost.toFixed(2)} ₺`}
                        </span>
                      </div>

                      {/* Courier Option */}
                      <div className={`flex items-center gap-3 p-4 rounded-lg border ${!isCourierAvailable
                        ? 'border-border/50 opacity-50 cursor-not-allowed'
                        : deliveryMethod === "courier"
                          ? "border-orange-500 bg-orange-500/5"
                          : "border-border"
                        }`}>
                        <RadioGroupItem value="courier" id="delivery-courier" disabled={!isCourierAvailable} />
                        <Label htmlFor="delivery-courier" className="flex-1 cursor-pointer">
                          <div className="font-medium flex items-center gap-2">
                            🏍️ Motorlu Kurye
                            {isCourierAvailable && <span className="text-xs bg-orange-500 text-white px-2 py-0.5 rounded-full">Aynı Gün</span>}
                          </div>
                          <div className="text-sm text-muted-foreground">
                            {isCourierAvailable
                              ? `${formData.city} için anlık teslimat`
                              : courierRegion
                                ? `Min. sipariş: ${courierRegion.min_order}₺`
                                : 'Bu şehir için mevcut değil'
                            }
                          </div>
                        </Label>
                        <span className={`font-semibold ${courierFee === 0 ? 'text-green-500' : 'text-orange-500'}`}>
                          {isCourierAvailable ? (courierFee === 0 ? 'Ücretsiz' : `${courierFee.toFixed(2)} ₺`) : '-'}
                        </span>
                      </div>
                    </RadioGroup>
                  </div>
                )}

                {/* Payment Method */}
                <div className="rounded-lg border border-border bg-card p-6">
                  <h2 className="text-lg font-semibold text-foreground mb-4 flex items-center gap-2">
                    <Building2 className="h-5 w-5 text-primary" />
                    Ödeme Yöntemi
                  </h2>

                  {isLoadingMethods ? (
                    <div className="text-center py-8">
                      <Loader2 className="h-8 w-8 animate-spin mx-auto text-muted-foreground" />
                      <p className="text-sm text-muted-foreground mt-2">Ödeme yöntemleri yükleniyor...</p>
                    </div>
                  ) : (
                    <RadioGroup value={paymentMethod} onValueChange={setPaymentMethod} className="space-y-3">
                      {availableMethods.map((method) => (
                        <div
                          key={method.id}
                          className={`flex items-center gap-3 p-4 rounded-lg border ${paymentMethod === method.id ? "border-primary bg-primary/5" : "border-border"}`}
                        >
                          <RadioGroupItem value={method.id} id={method.id} />
                          <Label htmlFor={method.id} className="flex-1 flex items-center gap-3 cursor-pointer">
                            {method.id === 'cod' ? <Wallet className="h-5 w-5" /> : <Building2 className="h-5 w-5" />}
                            <div>
                              <p className="font-medium">{method.title}</p>
                              <p className="text-xs text-muted-foreground">
                                {method.description || (method.additional_fee > 0 ? `+${method.additional_fee} TL hizmet bedeli` : "")}
                              </p>
                            </div>
                            {method.additional_fee > 0 && (
                              <div className="text-xs font-semibold bg-accent px-2 py-1 rounded">
                                +${method.additional_fee} TL
                              </div>
                            )}
                          </Label>
                        </div>
                      ))}
                    </RadioGroup>
                  )}

                  {/* Show Bank Details if EFT select AND fetched */}
                  {paymentMethod === "eft" && selectedMethodObj?.details && (
                    <div className="mt-6 p-4 rounded-lg bg-secondary">
                      <p className="font-medium text-foreground mb-2">Banka Hesap Bilgileri</p>
                      <div className="text-sm text-muted-foreground space-y-1">
                        <p>Banka: {selectedMethodObj.details.bank_name || 'Belirtilmemiş'}</p>
                        <p>IBAN: {selectedMethodObj.details.iban || 'TR...'}</p>
                        <p>Hesap Sahibi: {selectedMethodObj.details.account_holder || 'Firma'}</p>
                      </div>
                    </div>
                  )}
                </div>

                {/* Terms */}
                <div className="flex items-start gap-3 p-4 rounded-lg border-2 border-primary/30 bg-primary/5">
                  <Checkbox id="terms" required className="mt-0.5 border-2 border-primary data-[state=checked]:bg-primary" />
                  <Label htmlFor="terms" className="text-sm text-foreground leading-relaxed cursor-pointer">

                    {/* Terms Dialog */}
                    <Dialog>
                      <DialogTrigger asChild>
                        <span className="text-primary font-medium hover:underline cursor-pointer">Satış Sözleşmesi</span>
                      </DialogTrigger>
                      <DialogContent className="max-w-2xl max-h-[80vh]">
                        <DialogHeader>
                          <DialogTitle>Mesafeli Satış Sözleşmesi</DialogTitle>
                        </DialogHeader>
                        <ScrollArea className="h-[60vh] mt-4 p-4 border rounded-md">
                          <div className="prose prose-sm dark:prose-invert">
                            <ReactMarkdown>{policyTerms}</ReactMarkdown>
                          </div>
                        </ScrollArea>
                      </DialogContent>
                    </Dialog>
                    {" "}ve{" "}
                    {/* Privacy Dialog */}
                    <Dialog>
                      <DialogTrigger asChild>
                        <span className="text-primary font-medium hover:underline cursor-pointer">Gizlilik Politikası</span>
                      </DialogTrigger>
                      <DialogContent className="max-w-2xl max-h-[80vh]">
                        <DialogHeader>
                          <DialogTitle>Gizlilik Politikası ve KVKK</DialogTitle>
                        </DialogHeader>
                        <ScrollArea className="h-[60vh] mt-4 p-4 border rounded-md">
                          <div className="prose prose-sm dark:prose-invert">
                            <ReactMarkdown>{policyPrivacy}</ReactMarkdown>
                          </div>
                        </ScrollArea>
                      </DialogContent>
                    </Dialog>
                    'nı okudum ve kabul ediyorum.
                  </Label>
                </div>
              </div>

              {/* Order Summary */}
              <div className="lg:col-span-1">
                <div className="sticky top-24 rounded-lg border border-border bg-card p-6">
                  <h2 className="text-lg font-semibold text-foreground mb-4">Sipariş Özeti</h2>

                  <div className="space-y-3 max-h-64 overflow-y-auto">
                    {items.map((item) => (
                      <div key={item.id} className="flex gap-3">
                        <div className="relative h-16 w-16 shrink-0 overflow-hidden rounded-lg bg-secondary">
                          <Image src={item.image || "/placeholder.svg"} alt={item.name} fill className="object-cover" />
                        </div>
                        <div className="flex-1 min-w-0">
                          <p className="text-sm font-medium text-foreground truncate">{item.name}</p>
                          <p className="text-xs text-muted-foreground">{item.quantity} adet</p>
                          <p className="text-sm font-semibold text-primary">
                            {(item.price * item.quantity).toFixed(2)} TL
                          </p>
                        </div>
                      </div>
                    ))}
                  </div>

                  <Separator className="my-4" />

                  <div className="space-y-3">
                    <div className="flex justify-between text-sm">
                      <span className="text-muted-foreground">Ara Toplam</span>
                      <span className="text-foreground">{totalPrice.toFixed(2)} TL</span>
                    </div>
                    <div className="flex justify-between text-sm">
                      <span className="text-muted-foreground">Kargo</span>
                      <span className={shippingCost === 0 ? "text-green-500" : "text-foreground"}>
                        {shippingCost === 0 ? "Ücretsiz" : `${shippingCost.toFixed(2)} TL`}
                      </span>
                    </div>
                    {codFee > 0 && (
                      <div className="flex justify-between text-sm">
                        <span className="text-muted-foreground">Kapıda Ödeme</span>
                        <span className="text-foreground">{codFee.toFixed(2)} TL</span>
                      </div>
                    )}
                  </div>

                  <Separator className="my-4" />

                  <div className="flex justify-between">
                    <span className="text-lg font-semibold text-foreground">Toplam</span>
                    <span className="text-lg font-bold text-primary">{grandTotal.toFixed(2)} TL</span>
                  </div>

                  <Button
                    type="submit"
                    className="w-full mt-6 bg-primary text-primary-foreground hover:bg-primary/90"
                    size="lg"
                    disabled={isProcessing || isLoadingMethods || !paymentMethod}
                  >
                    {isProcessing ? (
                      <>
                        <Loader2 className="mr-2 h-5 w-5 animate-spin" />
                        İşleniyor...
                      </>
                    ) : (
                      <>
                        <Lock className="mr-2 h-5 w-5" />
                        Siparişi Onayla
                      </>
                    )}
                  </Button>

                  <div className="mt-6 flex items-center justify-center gap-4 text-xs text-muted-foreground">
                    <div className="flex items-center gap-1">
                      <Shield className="h-4 w-4" />
                      <span>SSL Güvenli</span>
                    </div>
                    <div className="flex items-center gap-1">
                      <Lock className="h-4 w-4" />
                      <span>256-bit Şifreleme</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </form>
        </div>
      </main>
      <Footer />
    </div>
  )
}
