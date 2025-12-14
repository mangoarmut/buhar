import { notFound } from "next/navigation"
import { createClient } from "@/lib/supabase/server"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { ArrowLeft, Package, MapPin, CreditCard, User, Mail, Phone } from "lucide-react"
import Link from "next/link"
import { Separator } from "@/components/ui/separator"
import { OrderLabelCopy } from "@/components/admin/orders/order-label-copy"

async function getOrder(id: string) {
  const supabase = await createClient()

  const { data: order, error: orderError } = await supabase
    .from("orders")
    .select("*")
    .eq("id", id)
    .single()

  if (orderError || !order) return null

  const { data: items } = await supabase
    .from("order_items")
    .select("*")
    .eq("order_id", id)

  return {
    ...order,
    items: items || [],
  }
}

const statusLabels: Record<string, { label: string; variant: "default" | "secondary" | "destructive" | "outline" }> = {
  pending: { label: "Beklemede", variant: "secondary" },
  processing: { label: "Hazırlanıyor", variant: "default" },
  shipped: { label: "Kargoda", variant: "outline" },
  delivered: { label: "Teslim Edildi", variant: "default" },
  cancelled: { label: "İptal", variant: "destructive" },
  refunded: { label: "İade", variant: "destructive" },
}

export default async function OrderDetailPage(props: { params: Promise<{ id: string }> }) {
  const params = await props.params
  const order = await getOrder(params.id)

  if (!order) {
    notFound()
  }

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat("tr-TR", {
      style: "currency",
      currency: "TRY",
    }).format(amount || 0)
  }

  const formatDate = (dateString: string) => {
    return new Date(dateString).toLocaleDateString("tr-TR", {
      day: "2-digit",
      month: "long",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    })
  }

  const shippingAddress = order.shipping_address as { address?: string; city?: string; postalCode?: string } | null

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-4">
          <Button asChild variant="outline" size="icon" className="bg-transparent">
            <Link href="/dashboard/orders">
              <ArrowLeft className="h-4 w-4" />
            </Link>
          </Button>
          <div>
            <h2 className="text-2xl font-bold tracking-tight">{order.order_number}</h2>
            <p className="text-muted-foreground">{formatDate(order.created_at)}</p>
          </div>
        </div>
        <Badge
          variant={statusLabels[order.status]?.variant || "secondary"}
          className={
            order.status === "delivered"
              ? "bg-green-100 text-green-800 hover:bg-green-100"
              : order.status === "shipped"
                ? "bg-blue-100 text-blue-800 hover:bg-blue-100"
                : ""
          }
        >
          {statusLabels[order.status]?.label || order.status}
        </Badge>
      </div>

      <div className="grid gap-6 lg:grid-cols-3">
        {/* Order Items */}
        <div className="space-y-6 lg:col-span-2">
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Package className="h-5 w-5" />
                Sipariş Kalemleri
              </CardTitle>
            </CardHeader>
            <CardContent>
              {order.items && order.items.length > 0 ? (
                <div className="space-y-4">
                  {order.items.map((item: any) => (
                    <div key={item.id} className="flex items-center justify-between rounded-lg border border-border p-4">
                      <div className="flex items-center gap-4">
                        <div className="flex h-12 w-12 items-center justify-center rounded-md bg-muted">
                          <Package className="h-5 w-5 text-muted-foreground" />
                        </div>
                        <div>
                          <p className="font-medium">{item.product_name}</p>
                          {item.variant_name && (
                            <p className="text-sm text-muted-foreground">{item.variant_name}</p>
                          )}
                        </div>
                      </div>
                      <div className="text-right">
                        <p className="font-medium">{formatCurrency(item.total_price)}</p>
                        <p className="text-sm text-muted-foreground">
                          {item.quantity} x {formatCurrency(item.unit_price)}
                        </p>
                      </div>
                    </div>
                  ))}
                </div>
              ) : (
                <p className="text-center text-muted-foreground py-8">Sipariş kalemi bulunamadı</p>
              )}

              {/* Totals */}
              <div className="mt-6 space-y-2 border-t border-border pt-4">
                <div className="flex justify-between text-sm">
                  <span className="text-muted-foreground">Ara Toplam</span>
                  <span>{formatCurrency(order.subtotal)}</span>
                </div>
                <div className="flex justify-between text-sm">
                  <span className="text-muted-foreground">Kargo</span>
                  <span>{order.shipping_cost === 0 ? 'Ücretsiz' : formatCurrency(order.shipping_cost)}</span>
                </div>
                {order.door_fee > 0 && (
                  <div className="flex justify-between text-sm">
                    <span className="text-muted-foreground">Kapıda Ödeme Ücreti</span>
                    <span>{formatCurrency(order.door_fee)}</span>
                  </div>
                )}
                <Separator className="my-2" />
                <div className="flex justify-between text-lg font-semibold">
                  <span>Toplam</span>
                  <span className="text-primary">{formatCurrency(order.total)}</span>
                </div>
              </div>
            </CardContent>
          </Card>
        </div>

        {/* Sidebar */}
        <div className="space-y-6">
          {/* Etiket Kopyalama */}
          <OrderLabelCopy
            orderNumber={order.order_number}
            customerName={order.customer_name}
            customerPhone={order.customer_phone}
            shippingAddress={shippingAddress}
            items={order.items.map((item: any) => ({
              id: item.id,
              product_name: item.product_name,
              variant_name: item.variant_name,
              quantity: item.quantity,
            }))}
          />

          {/* Customer */}
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <User className="h-5 w-5" />
                Müşteri Bilgileri
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-3">
              <div className="flex items-center gap-2">
                <User className="h-4 w-4 text-muted-foreground" />
                <span className="font-medium">{order.customer_name}</span>
              </div>
              <div className="flex items-center gap-2">
                <Mail className="h-4 w-4 text-muted-foreground" />
                <span>{order.customer_email}</span>
              </div>
              <div className="flex items-center gap-2">
                <Phone className="h-4 w-4 text-muted-foreground" />
                <span>{order.customer_phone}</span>
              </div>
            </CardContent>
          </Card>

          {/* Addresses */}
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <MapPin className="h-5 w-5" />
                Teslimat Adresi
              </CardTitle>
            </CardHeader>
            <CardContent>
              {shippingAddress ? (
                <div className="space-y-1">
                  <p>{shippingAddress.address}</p>
                  <p>{shippingAddress.city} {shippingAddress.postalCode}</p>
                </div>
              ) : (
                <p className="text-muted-foreground">Adres bilgisi yok</p>
              )}
            </CardContent>
          </Card>

          {/* Payment */}
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <CreditCard className="h-5 w-5" />
                Ödeme Bilgileri
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-2">
              <div className="flex justify-between text-sm">
                <span className="text-muted-foreground">Yöntem</span>
                <span className={order.payment_method === 'transfer' ? 'text-blue-600 font-medium' : 'text-orange-600 font-medium'}>
                  {order.payment_method === 'transfer' ? 'Havale/EFT' : order.payment_method === 'door' ? 'Kapıda Ödeme' : order.payment_method}
                </span>
              </div>
              <div className="flex justify-between text-sm">
                <span className="text-muted-foreground">Durum</span>
                <span className={order.status === 'delivered' ? 'text-green-600' : 'text-orange-600'}>
                  {order.status === 'delivered' ? 'Tamamlandı' : 'Bekliyor'}
                </span>
              </div>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  )
}
