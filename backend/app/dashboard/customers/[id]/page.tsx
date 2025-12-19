import { createClient } from "@/lib/supabase/server"
import { notFound } from "next/navigation"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table"
import { ArrowLeft, Mail, Phone, MapPin, Building2, Package, CreditCard } from "lucide-react"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"
import Link from "next/link"

async function getCustomer(id: string) {
  const supabase = await createClient()

  const { data: customer, error } = await supabase.from("customers").select("*").eq("id", id).single()

  if (error || !customer) return null

  // Fetch orders using customer_id OR user_id (if available)
  // Since 'or' query on foreign keys can be tricky, we'll try a simpler approach if user_id matches
  let query = supabase
    .from("orders")
    .select(`
      *,
      order_items(*)
    `)

  if (customer.id) {
    // Check both columns: customer_id is the foreign key, but id is also the user_id in our new setup
    query = query.or(`customer_id.eq.${id},user_id.eq.${id}`)
  } else {
    query = query.eq("customer_id", id)
  }

  const { data: orders } = await query
    .order("created_at", { ascending: false })
    .limit(10)

  return { customer, orders: orders || [] }
}

export default async function CustomerDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params
  const data = await getCustomer(id)

  if (!data) {
    notFound()
  }

  const { customer, orders } = data

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat("tr-TR", {
      style: "currency",
      currency: "TRY",
    }).format(amount)
  }

  const formatDate = (dateString: string) => {
    return new Date(dateString).toLocaleDateString("tr-TR", {
      day: "2-digit",
      month: "2-digit",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    })
  }

  const statusLabels: Record<string, { label: string; className: string }> = {
    pending: { label: "Beklemede", className: "bg-yellow-100 text-yellow-800" },
    processing: { label: "İşleniyor", className: "bg-blue-100 text-blue-800" },
    shipped: { label: "Kargoda", className: "bg-purple-100 text-purple-800" },
    delivered: { label: "Teslim Edildi", className: "bg-green-100 text-green-800" },
    cancelled: { label: "İptal", className: "bg-red-100 text-red-800" },
  }

  const shippingAddress = customer.shipping_address as { address?: string; city?: string; district?: string } | null
  const billingAddress = customer.billing_address as { address?: string; city?: string; district?: string } | null

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center gap-4">
        <Button variant="ghost" size="icon" asChild>
          <Link href="/dashboard/customers">
            <ArrowLeft className="h-4 w-4" />
          </Link>
        </Button>
        <div className="flex items-center gap-4 flex-1">
          <Avatar className="h-16 w-16 border-2 border-border">
            <AvatarImage src={customer.avatar_url || ""} alt={`${customer.first_name} ${customer.last_name}`} />
            <AvatarFallback className="text-xl">
              {customer.first_name?.[0]}
              {customer.last_name?.[0]}
            </AvatarFallback>
          </Avatar>
          <div>
            <h2 className="text-xl font-bold tracking-tight lg:text-2xl">
              {customer.first_name} {customer.last_name}
            </h2>
            <p className="text-sm text-muted-foreground">Müşteri Profili</p>
          </div>
        </div>
        <Badge
          variant={customer.is_active ? "default" : "secondary"}
          className={customer.is_active ? "bg-green-100 text-green-800" : ""}
        >
          {customer.is_active ? "Aktif" : "Pasif"}
        </Badge>
      </div>

      <div className="grid gap-6 lg:grid-cols-3">
        {/* İletişim Bilgileri */}
        <Card>
          <CardHeader>
            <CardTitle className="text-base">İletişim Bilgileri</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="flex items-center gap-3">
              <Mail className="h-4 w-4 text-muted-foreground" />
              <div>
                <p className="text-sm font-medium">E-posta</p>
                <p className="text-sm text-muted-foreground">{customer.email}</p>
              </div>
            </div>
            {customer.phone && (
              <div className="flex items-center gap-3">
                <Phone className="h-4 w-4 text-muted-foreground" />
                <div>
                  <p className="text-sm font-medium">Telefon</p>
                  <p className="text-sm text-muted-foreground">{customer.phone}</p>
                </div>
              </div>
            )}
            {customer.company && (
              <div className="flex items-center gap-3">
                <Building2 className="h-4 w-4 text-muted-foreground" />
                <div>
                  <p className="text-sm font-medium">Şirket</p>
                  <p className="text-sm text-muted-foreground">{customer.company}</p>
                </div>
              </div>
            )}
          </CardContent>
        </Card>

        {/* İstatistikler */}
        <Card>
          <CardHeader>
            <CardTitle className="text-base">İstatistikler</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="flex items-center gap-3">
              <Package className="h-4 w-4 text-muted-foreground" />
              <div>
                <p className="text-sm font-medium">Toplam Sipariş</p>
                <p className="text-2xl font-bold">{customer.total_orders}</p>
              </div>
            </div>
            <div className="flex items-center gap-3">
              <CreditCard className="h-4 w-4 text-muted-foreground" />
              <div>
                <p className="text-sm font-medium">Toplam Harcama</p>
                <p className="text-2xl font-bold">{formatCurrency(customer.total_spent)}</p>
              </div>
            </div>
            <div className="text-sm text-muted-foreground">Kayıt Tarihi: {formatDate(customer.created_at)}</div>
          </CardContent>
        </Card>

        {/* Adres Bilgileri */}
        <Card>
          <CardHeader>
            <CardTitle className="text-base">Adres Bilgileri</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            {shippingAddress && (
              <div className="flex items-start gap-3">
                <MapPin className="h-4 w-4 text-muted-foreground mt-0.5" />
                <div>
                  <p className="text-sm font-medium">Teslimat Adresi</p>
                  <p className="text-sm text-muted-foreground">
                    {shippingAddress.address}
                    {shippingAddress.district && `, ${shippingAddress.district}`}
                    {shippingAddress.city && ` / ${shippingAddress.city}`}
                  </p>
                </div>
              </div>
            )}
            {billingAddress && (
              <div className="flex items-start gap-3">
                <MapPin className="h-4 w-4 text-muted-foreground mt-0.5" />
                <div>
                  <p className="text-sm font-medium">Fatura Adresi</p>
                  <p className="text-sm text-muted-foreground">
                    {billingAddress.address}
                    {billingAddress.district && `, ${billingAddress.district}`}
                    {billingAddress.city && ` / ${billingAddress.city}`}
                  </p>
                </div>
              </div>
            )}
            {!shippingAddress && !billingAddress && <p className="text-sm text-muted-foreground">Adres bilgisi yok</p>}
          </CardContent>
        </Card>
      </div>

      {/* Notlar */}
      {customer.notes && (
        <Card>
          <CardHeader>
            <CardTitle className="text-base">Notlar</CardTitle>
          </CardHeader>
          <CardContent>
            <p className="text-sm text-muted-foreground whitespace-pre-wrap">{customer.notes}</p>
          </CardContent>
        </Card>
      )}

      {/* Son Siparişler */}
      <Card>
        <CardHeader>
          <CardTitle className="text-base">Son Siparişler</CardTitle>
        </CardHeader>
        <CardContent>
          {orders.length === 0 ? (
            <div className="flex flex-col items-center justify-center py-8 text-muted-foreground">
              <Package className="h-8 w-8 mb-2" />
              <p>Henüz sipariş yok</p>
            </div>
          ) : (
            <div className="rounded-md border">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Sipariş No</TableHead>
                    <TableHead>Tarih</TableHead>
                    <TableHead>Durum</TableHead>
                    <TableHead>Ürün Sayısı</TableHead>
                    <TableHead className="text-right">Tutar</TableHead>
                    <TableHead className="w-16"></TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {orders.map((order: any) => (
                    <TableRow key={order.id}>
                      <TableCell className="font-mono text-sm">#{order.order_number}</TableCell>
                      <TableCell className="text-muted-foreground">{formatDate(order.created_at)}</TableCell>
                      <TableCell>
                        <Badge className={statusLabels[order.status]?.className || ""}>
                          {statusLabels[order.status]?.label || order.status}
                        </Badge>
                      </TableCell>
                      <TableCell>{order.order_items?.length || 0} ürün</TableCell>
                      <TableCell className="text-right font-medium">{formatCurrency(order.total_amount || (order as any).total || 0)}</TableCell>
                      <TableCell>
                        <Button variant="ghost" size="sm" asChild>
                          <Link href={`/dashboard/orders/${order.id}`}>Detay</Link>
                        </Button>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  )
}
