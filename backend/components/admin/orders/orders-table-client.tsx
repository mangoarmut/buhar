"use client"

import { useState, useEffect, useCallback, useMemo, useTransition } from "react"
import { useRouter, useSearchParams, usePathname } from "next/navigation"
import type { Order, Customer } from "@/lib/types"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import {
  Search,
  ShoppingCart,
  ChevronLeft,
  ChevronRight,
  ChevronDown,
  ChevronUp,
  Eye,
  Package,
  Truck,
  User,
  MapPin,
  CreditCard,
  Calendar,
  Send
} from "lucide-react"
import { CreateShipmentDialog } from "@/components/admin/orders/create-shipment-dialog"
import Link from "next/link"
import { createClient } from "@/lib/supabase/client"
import { toast } from "sonner"
import { cn } from "@/lib/utils"

interface OrderWithCustomer extends Omit<Order, 'customer'> {
  customer?: Customer | null
}

interface OrdersTableClientProps {
  orders: OrderWithCustomer[]
  totalCount: number
  currentPage: number
  totalPages: number
  limit: number
  currentQuery: string
  currentStatus: string
  currentSort: string
  currentOrder: string
}

const statusConfig: Record<string, { label: string; color: string; bgColor: string }> = {
  pending: { label: "Beklemede", color: "text-amber-400", bgColor: "bg-amber-500/20" },
  processing: { label: "Hazırlanıyor", color: "text-blue-400", bgColor: "bg-blue-500/20" },
  shipped: { label: "Kargoda", color: "text-purple-400", bgColor: "bg-purple-500/20" },
  delivered: { label: "Teslim Edildi", color: "text-green-400", bgColor: "bg-green-500/20" },
  cancelled: { label: "İptal", color: "text-red-400", bgColor: "bg-red-500/20" },
  refunded: { label: "İade", color: "text-gray-400", bgColor: "bg-gray-500/20" },
}

const paymentStatusConfig: Record<string, { label: string; color: string }> = {
  pending: { label: "Bekliyor", color: "text-amber-400" },
  paid: { label: "Ödendi", color: "text-green-400" },
  failed: { label: "Başarısız", color: "text-red-400" },
  refunded: { label: "İade Edildi", color: "text-muted-foreground" },
}

export function OrdersTableClient({
  orders,
  totalCount,
  currentPage,
  totalPages,
  limit,
  currentQuery,
  currentStatus,
  currentSort,
  currentOrder,
}: OrdersTableClientProps) {
  const router = useRouter()
  const pathname = usePathname()
  const searchParams = useSearchParams()
  const [isPending, startTransition] = useTransition()
  const supabase = useMemo(() => createClient(), [])

  const [searchInput, setSearchInput] = useState(currentQuery)
  const [expandedId, setExpandedId] = useState<string | null>(null)
  const [updatingStatus, setUpdatingStatus] = useState<string | null>(null)

  useEffect(() => {
    const timer = setTimeout(() => {
      if (searchInput !== currentQuery) {
        updateURL({ q: searchInput, page: "1" })
      }
    }, 300)
    return () => clearTimeout(timer)
  }, [searchInput])

  const updateURL = useCallback(
    (updates: Record<string, string>) => {
      const params = new URLSearchParams(searchParams.toString())

      Object.entries(updates).forEach(([key, value]) => {
        if (value && value !== "all" && value !== "") {
          params.set(key, value)
        } else {
          params.delete(key)
        }
      })

      startTransition(() => {
        router.push(`${pathname}?${params.toString()}`)
      })
    },
    [searchParams, pathname, router],
  )

  const handleStatusFilter = (status: string) => {
    updateURL({ status, page: "1" })
  }

  const handleLimitChange = (newLimit: string) => {
    updateURL({ limit: newLimit, page: "1" })
  }

  const handleSort = (column: string) => {
    let newOrder = "asc"
    if (currentSort === column && currentOrder === "asc") {
      newOrder = "desc"
    }
    updateURL({ sort: column, order: newOrder, page: "1" })
  }

  // Sortable column header component  
  const SortHeader = ({ column, label, className = "" }: { column: string; label: string; className?: string }) => (
    <div
      className={cn("flex items-center gap-1 cursor-pointer hover:text-primary transition-colors", className)}
      onClick={() => handleSort(column)}
    >
      <span>{label}</span>
      {currentSort === column && (
        currentOrder === "asc"
          ? <ChevronUp className="h-3 w-3 text-primary" />
          : <ChevronDown className="h-3 w-3 text-primary" />
      )}
    </div>
  )

  const handlePageChange = (newPage: number) => {
    updateURL({ page: newPage.toString() })
  }

  const handleStatusChange = async (orderId: string, newStatus: string) => {
    setUpdatingStatus(orderId)
    try {
      // First get the order to find user_id and order_number
      const { data: order, error: fetchError } = await supabase
        .from("orders")
        .select("user_id, order_number")
        .eq("id", orderId)
        .single()

      if (fetchError) throw fetchError

      // Update order status
      const { error } = await supabase
        .from("orders")
        .update({ status: newStatus })
        .eq("id", orderId)

      if (error) throw error

      // Send notification to customer if they have a user_id
      console.log('[Notification Debug] Order user_id:', order?.user_id)
      if (order?.user_id) {
        let shippingInfo = ""

        // If shipped, get cargo tracking info
        if (newStatus === "shipped") {
          const { data: shipment } = await supabase
            .from("shipments")
            .select("carrier, tracking_number")
            .eq("order_id", orderId)
            .maybeSingle()

          if (shipment?.carrier && shipment?.tracking_number) {
            shippingInfo = ` ${shipment.carrier} ile gönderildi. Takip No: ${shipment.tracking_number}`
          } else if (shipment?.carrier) {
            shippingInfo = ` ${shipment.carrier} ile gönderildi.`
          }
        }

        const statusMessages: Record<string, { title: string; message: string }> = {
          pending: { title: "⏳ Sipariş Alındı", message: `#${order.order_number} numaralı siparişiniz alındı.` },
          processing: { title: "📦 Sipariş Hazırlanıyor", message: `#${order.order_number} numaralı siparişiniz hazırlanıyor.` },
          shipped: { title: "🚚 Kargoya Verildi", message: `#${order.order_number} numaralı siparişiniz kargoya verildi!${shippingInfo}` },
          delivered: { title: "✅ Teslim Edildi", message: `#${order.order_number} numaralı siparişiniz teslim edildi.` },
          cancelled: { title: "❌ İptal Edildi", message: `#${order.order_number} numaralı siparişiniz iptal edildi.` },
        }

        const notif = statusMessages[newStatus] || {
          title: "📋 Sipariş Güncellendi",
          message: `#${order.order_number} numaralı siparişinizin durumu güncellendi.`
        }

        const { error: notifError } = await supabase.from("notifications").insert({
          title: notif.title,
          message: notif.message,
          type: "order",
          is_read: false,
          user_id: order.user_id,
        })

        if (notifError) {
          console.error('[Notification Error]', notifError)
        } else {
          console.log('[Notification Success] Sent to user:', order.user_id)
        }

        // --- SEND WEB PUSH ---
        try {
          const pushRes = await fetch('/api/admin/push/send', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
              userId: order.user_id,
              title: notif.title,
              message: notif.message,
              url: `/hesabim/siparisler/${orderId}` // Deep link to order
            })
          })
          const pushData = await pushRes.json()
          console.log('[Push Result]', pushData)

          if (!pushRes.ok) {
            console.error('[Push Error Status]', pushRes.status, pushData)
          }
        } catch (pushError) {
          console.error('[Push Error]', pushError)
        }
        // ---------------------

      } else {
        console.log('[Notification Debug] No user_id - notification not sent')
      }

      toast.success(`Sipariş durumu: ${statusConfig[newStatus]?.label}`)
      router.refresh()
    } catch (error) {
      toast.error("Durum güncellenirken hata oluştu")
    } finally {
      setUpdatingStatus(null)
    }
  }

  const handleTestPush = async (order: OrderWithCustomer) => {
    if (!order.user_id) {
      toast.error("Bağlı kullanıcı yok")
      return
    }

    try {
      const res = await fetch('/api/admin/push/send', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          userId: order.user_id,
          title: "Test Bildirimi",
          message: "Bu bir manuel test bildirimidir.",
          url: `/hesabim/siparisler/${order.id}`
        })
      })
      const data = await res.json()
      console.log('[Test Push Result]', data)
      if (data.success) {
        toast.success(`Test bildirimi gönderildi: ${data.sent} başarılı`)
      } else {
        toast.error(`Hata: ${data.message || 'Gönderilemedi'}`)
      }
    } catch (err) {
      console.error('[Test Push Error]', err)
      toast.error("Test bildirimi gönderilirken hata oluştu")
    }
  }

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

  const toggleExpand = (orderId: string) => {
    setExpandedId(expandedId === orderId ? null : orderId)
  }

  return (
    <>
      {/* Filters */}
      <div className="bg-card border border-border rounded-lg p-4 mb-4">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex flex-col gap-4 sm:flex-row sm:items-center flex-1">
            <div className="relative flex-1 w-full sm:max-w-sm">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input
                placeholder="Sipariş no ile ara..."
                value={searchInput}
                onChange={(e) => setSearchInput(e.target.value)}
                className="pl-9 bg-secondary border-border"
              />
            </div>
            <Select value={currentStatus} onValueChange={handleStatusFilter}>
              <SelectTrigger className="w-full sm:w-[150px] bg-secondary border-border">
                <SelectValue placeholder="Durum" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">Tümü</SelectItem>
                <SelectItem value="pending">Beklemede</SelectItem>
                <SelectItem value="processing">Hazırlanıyor</SelectItem>
                <SelectItem value="shipped">Kargoda</SelectItem>
                <SelectItem value="delivered">Teslim Edildi</SelectItem>
                <SelectItem value="cancelled">İptal</SelectItem>
              </SelectContent>
            </Select>
          </div>

          <Select value={limit.toString()} onValueChange={handleLimitChange}>
            <SelectTrigger className="w-[100px] bg-secondary border-border">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="10">10</SelectItem>
              <SelectItem value="25">25</SelectItem>
              <SelectItem value="50">50</SelectItem>
            </SelectContent>
          </Select>
        </div>
      </div>

      {/* Mobile Cards View */}
      <div className="md:hidden space-y-3">
        {isPending ? (
          <div className="bg-card border border-border rounded-lg px-6 py-12 text-center text-muted-foreground">
            Yükleniyor...
          </div>
        ) : orders.length === 0 ? (
          <div className="bg-card border border-border rounded-lg px-6 py-12 text-center text-muted-foreground">
            <ShoppingCart className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Sipariş bulunamadı</p>
          </div>
        ) : (
          orders.map((order) => {
            const status = statusConfig[order.status] || statusConfig.pending
            const paymentStatus = paymentStatusConfig[order.payment_status] || paymentStatusConfig.pending

            return (
              <div key={order.id} className="bg-card border border-border rounded-lg p-4">
                <div className="flex items-center justify-between mb-3">
                  <span className="text-sm font-mono text-primary font-semibold">#{order.order_number}</span>
                  <span className={cn("px-2 py-1 text-xs font-medium rounded-full", status.bgColor, status.color)}>
                    {status.label}
                  </span>
                </div>
                <div className="space-y-2 text-sm">
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Müşteri:</span>
                    <span className="text-card-foreground font-medium truncate ml-2 text-right">
                      {order.customer && (order.customer.first_name || order.customer.last_name) ? `${order.customer.first_name || ''} ${order.customer.last_name || ''}`.trim() : (order.customer_name || "Misafir")}
                    </span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Tutar:</span>
                    <span className="text-card-foreground font-semibold">
                      {formatCurrency(order.total_amount || (order as any).total || 0)}
                    </span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Ödeme:</span>
                    <span className={cn("font-medium", paymentStatus.color)}>{paymentStatus.label}</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Tarih:</span>
                    <span className="text-card-foreground">{formatDate(order.created_at)}</span>
                  </div>
                </div>
                <div className="flex gap-2 mt-4 pt-3 border-t border-border">
                  <CreateShipmentDialog
                    orderId={order.id}
                    orderNumber={order.order_number}
                  >
                    <Button variant="outline" size="sm" className="flex-1">
                      <Truck className="h-4 w-4 mr-1" />
                      Kargo Gir
                    </Button>
                  </CreateShipmentDialog>
                  <Button
                    variant="outline"
                    size="sm"
                    className="flex-1"
                    onClick={() => toggleExpand(order.id)}
                  >
                    {expandedId === order.id ? "Gizle" : "Detaylar"}
                  </Button>
                  <Button variant="outline" size="sm" asChild className="flex-1">
                    <Link href={`/dashboard/orders/${order.id}`}>
                      <Eye className="h-4 w-4 mr-1" />
                      Görüntüle
                    </Link>
                  </Button>
                  <Button
                    variant="outline"
                    size="sm"
                    className="flex-none px-2"
                    onClick={() => handleTestPush(order)}
                    title="Test Bildirimi Gönder"
                  >
                    <Send className="h-4 w-4" />
                  </Button>
                </div>

                {/* Expanded Mobile Content */}
                {expandedId === order.id && (
                  <div className="mt-4 pt-4 border-t border-border space-y-4">
                    {/* Order Items */}
                    <div>
                      <p className="text-xs font-medium text-muted-foreground uppercase mb-2">Ürünler</p>
                      {Array.isArray(order.items) && order.items.length > 0 ? (
                        <div className="space-y-2">
                          {order.items.map((item: any, idx: number) => (
                            <div key={item.id || idx} className="flex justify-between text-sm">
                              <div>
                                <p className="text-card-foreground">{item.product_name}</p>
                                {item.variant_name && <p className="text-xs text-primary">{item.variant_name}</p>}
                              </div>
                              <div className="text-right">
                                <p className="text-card-foreground">{item.quantity} x {formatCurrency(item.unit_price || 0)}</p>
                              </div>
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="text-sm text-muted-foreground">Ürün bilgisi yok</p>
                      )}
                    </div>

                    {/* Status Update */}
                    <div className="flex items-center gap-2">
                      <Label className="text-sm text-muted-foreground shrink-0">Durum:</Label>
                      <Select
                        value={order.status}
                        onValueChange={(val) => handleStatusChange(order.id, val)}
                        disabled={updatingStatus === order.id}
                      >
                        <SelectTrigger className="bg-secondary border-border">
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          <SelectItem value="pending">Beklemede</SelectItem>
                          <SelectItem value="processing">Hazırlanıyor</SelectItem>
                          <SelectItem value="shipped">Kargoda</SelectItem>
                          <SelectItem value="delivered">Teslim Edildi</SelectItem>
                          <SelectItem value="cancelled">İptal</SelectItem>
                        </SelectContent>
                      </Select>
                    </div>
                  </div>
                )}
              </div>
            )
          })
        )}

        {/* Mobile Pagination */}
        <div className="bg-card border border-border rounded-lg px-4 py-3 flex items-center justify-between text-sm text-muted-foreground">
          <div>Toplam {totalCount}</div>
          <div className="flex items-center gap-2">
            <Button
              variant="ghost"
              size="sm"
              onClick={() => handlePageChange(currentPage - 1)}
              disabled={currentPage <= 1 || isPending}
            >
              <ChevronLeft className="h-4 w-4" />
            </Button>
            <span className="px-2">{currentPage} / {totalPages || 1}</span>
            <Button
              variant="ghost"
              size="sm"
              onClick={() => handlePageChange(currentPage + 1)}
              disabled={currentPage >= totalPages || isPending}
            >
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
        </div>
      </div>

      {/* Desktop Table View */}
      <div className="hidden md:block bg-card border border-border rounded-lg overflow-hidden">
        {/* Horizontal scroll wrapper */}
        <div className="overflow-x-auto">
          {/* Header */}
          <div className="grid grid-cols-[100px_1fr_120px_100px_100px_80px_100px] gap-4 px-6 py-3 bg-secondary/50 border-b border-border text-xs font-medium text-muted-foreground uppercase tracking-wider min-w-[700px]">
            <SortHeader column="order_number" label="Sipariş No" />
            <div>Müşteri</div>
            <SortHeader column="total" label="Tutar" className="justify-end" />
            <div className="text-center">Durum</div>
            <div className="text-center">Ödeme</div>
            <SortHeader column="created" label="Tarih" />
            <div></div>
          </div>

          {/* Body */}
          <div className="divide-y divide-border min-w-[700px]">
            {isPending ? (
              <div className="px-6 py-12 text-center text-muted-foreground">Yükleniyor...</div>
            ) : orders.length === 0 ? (
              <div className="px-6 py-12 text-center text-muted-foreground">
                <ShoppingCart className="h-12 w-12 mx-auto mb-4 opacity-50" />
                <p>Sipariş bulunamadı</p>
              </div>
            ) : (
              orders.map((order) => {
                const status = statusConfig[order.status] || statusConfig.pending
                const paymentStatus = paymentStatusConfig[order.payment_status] || paymentStatusConfig.pending

                return (
                  <div key={order.id}>
                    {/* Row */}
                    <div
                      className={cn(
                        "grid grid-cols-[100px_1fr_120px_100px_100px_80px_100px] gap-4 px-6 py-4 items-center cursor-pointer transition-colors",
                        expandedId === order.id
                          ? "bg-secondary/50"
                          : "hover:bg-secondary/30"
                      )}
                      onClick={() => toggleExpand(order.id)}
                    >
                      {/* Order Number */}
                      <div className="text-sm font-mono text-primary">
                        #{order.order_number}
                      </div>

                      {/* Customer */}
                      <div className="flex flex-col">
                        <span className="text-sm font-medium text-card-foreground truncate">
                          {order.customer && (order.customer.first_name || order.customer.last_name) ? `${order.customer.first_name || ''} ${order.customer.last_name || ''}`.trim() : (order.customer_name || "Misafir")}
                        </span>
                        <span className="text-xs text-muted-foreground truncate">
                          {order.customer?.email || order.customer_email || "—"}
                        </span>
                      </div>

                      {/* Amount */}
                      <div className="text-right">
                        <span className="text-sm font-semibold text-card-foreground">
                          {formatCurrency(order.total_amount || (order as any).total || 0)}
                        </span>
                      </div>

                      {/* Status */}
                      <div className="flex justify-center">
                        <span className={cn("px-2 py-1 text-xs font-medium rounded-full", status.bgColor, status.color)}>
                          {status.label}
                        </span>
                      </div>

                      {/* Payment */}
                      <div className="text-center">
                        <span className={cn("text-xs font-medium", paymentStatus.color)}>
                          {paymentStatus.label}
                        </span>
                      </div>

                      {/* Date */}
                      <div className="text-xs text-muted-foreground">
                        {formatDate(order.created_at)}
                      </div>

                      {/* Actions */}
                      <div className="flex items-center justify-end gap-2 pr-2">
                        <Button
                          variant="ghost"
                          size="icon"
                          className="h-8 w-8 hover:bg-muted"
                          asChild
                          onClick={(e) => e.stopPropagation()}
                        >
                          <Link href={`/dashboard/orders/${order.id}`}>
                            <Eye className="h-4 w-4 text-muted-foreground hover:text-foreground" />
                          </Link>
                        </Button>
                        <Button
                          variant="ghost"
                          size="icon"
                          className="h-8 w-8 hover:bg-muted"
                          onClick={(e) => {
                            e.stopPropagation()
                            handleTestPush(order)
                          }}
                          title="Test Bildirimi Gönder"
                        >
                          <Send className="h-4 w-4 text-muted-foreground hover:text-primary" />
                        </Button>
                        <Button
                          variant="ghost"
                          size="icon"
                          className="h-8 w-8 hover:bg-muted"
                          onClick={(e) => {
                            e.stopPropagation()
                            toggleExpand(order.id)
                          }}
                        >
                          {expandedId === order.id ? (
                            <ChevronUp className="h-4 w-4 text-muted-foreground" />
                          ) : (
                            <ChevronDown className="h-4 w-4 text-muted-foreground" />
                          )}
                        </Button>
                      </div>
                    </div>

                    {/* Expanded Content */}
                    {expandedId === order.id && (
                      <div className="px-6 py-6 bg-secondary/30 border-t border-border">
                        {/* Order Items Table */}
                        <div className="mb-6">
                          <div className="flex items-center gap-2 text-sm font-medium text-card-foreground mb-3">
                            <ShoppingCart className="h-4 w-4 text-primary" />
                            Sipariş Ürünleri
                          </div>
                          <div className="bg-card border border-border rounded-lg overflow-hidden">
                            <div className="grid grid-cols-[1fr_100px_100px_100px] gap-4 px-4 py-2 bg-secondary/50 text-xs font-medium text-muted-foreground uppercase">
                              <div>Ürün</div>
                              <div className="text-center">Adet</div>
                              <div className="text-right">Birim Fiyat</div>
                              <div className="text-right">Toplam</div>
                            </div>
                            <div className="divide-y divide-border">
                              {Array.isArray(order.items) && order.items.length > 0 ? (
                                order.items.map((item: any, idx: number) => (
                                  <div key={item.id || idx} className="grid grid-cols-[1fr_100px_100px_100px] gap-4 px-4 py-3 items-center">
                                    <div>
                                      <p className="text-sm font-medium text-card-foreground">{item.product_name}</p>
                                      {item.variant_name && (
                                        <p className="text-xs text-primary">{item.variant_name}</p>
                                      )}
                                    </div>
                                    <div className="text-center text-sm text-card-foreground">{item.quantity}</div>
                                    <div className="text-right text-sm text-muted-foreground">{formatCurrency(item.unit_price || 0)}</div>
                                    <div className="text-right text-sm font-medium text-card-foreground">{formatCurrency(item.total_price || 0)}</div>
                                  </div>
                                ))
                              ) : (
                                <div className="px-4 py-6 text-center text-sm text-muted-foreground">
                                  Ürün bilgisi bulunamadı
                                </div>
                              )}
                            </div>
                          </div>
                        </div>

                        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
                          {/* Customer Info */}
                          <div className="space-y-3">
                            <div className="flex items-center gap-2 text-sm font-medium text-card-foreground">
                              <User className="h-4 w-4 text-primary" />
                              Müşteri Bilgileri
                            </div>
                            <div className="space-y-1 text-sm">
                              <p className="text-card-foreground font-medium">{order.customer && (order.customer.first_name || order.customer.last_name) ? `${order.customer.first_name || ''} ${order.customer.last_name || ''}`.trim() : (order.customer_name || "—")}</p>
                              <p className="text-muted-foreground">{order.customer?.email || order.customer_email || "—"}</p>
                              <p className="text-muted-foreground">{order.customer?.phone || order.customer_phone || "—"}</p>
                            </div>
                          </div>

                          {/* Shipping Address */}
                          <div className="space-y-3">
                            <div className="flex items-center gap-2 text-sm font-medium text-card-foreground">
                              <MapPin className="h-4 w-4 text-primary" />
                              Teslimat Adresi
                            </div>
                            <div className="text-sm text-muted-foreground">
                              {order.shipping_address ? (
                                typeof order.shipping_address === 'object' ? (
                                  <div className="space-y-1">
                                    {(order.shipping_address as any).street && <p>{(order.shipping_address as any).street}</p>}
                                    {(order.shipping_address as any).district && <p>{(order.shipping_address as any).district}</p>}
                                    {((order.shipping_address as any).city || (order.shipping_address as any).postal_code) && (
                                      <p>{(order.shipping_address as any).city} {(order.shipping_address as any).postal_code}</p>
                                    )}
                                  </div>
                                ) : (
                                  <p>{order.shipping_address}</p>
                                )
                              ) : (
                                <p>Adres bilgisi yok</p>
                              )}
                            </div>
                          </div>

                          {/* Order Summary */}
                          <div className="space-y-3">
                            <div className="flex items-center gap-2 text-sm font-medium text-card-foreground">
                              <CreditCard className="h-4 w-4 text-primary" />
                              Sipariş Özeti
                            </div>
                            <div className="space-y-2 text-sm">
                              <div className="flex justify-between">
                                <span className="text-muted-foreground">Ara Toplam:</span>
                                <span className="text-card-foreground">{formatCurrency(order.subtotal || 0)}</span>
                              </div>
                              <div className="flex justify-between">
                                <span className="text-muted-foreground">Kargo:</span>
                                <span className="text-card-foreground">{formatCurrency(order.shipping_amount || 0)}</span>
                              </div>
                              {(order.discount_amount || 0) > 0 && (
                                <div className="flex justify-between">
                                  <span className="text-muted-foreground">İndirim:</span>
                                  <span className="text-green-400">-{formatCurrency(order.discount_amount || 0)}</span>
                                </div>
                              )}
                              <div className="flex justify-between pt-2 border-t border-border font-semibold">
                                <span className="text-card-foreground">Toplam:</span>
                                <span className="text-primary">{formatCurrency(order.total_amount || (order as any).total || 0)}</span>
                              </div>
                            </div>
                          </div>
                        </div>

                        {/* Status Update + Actions */}
                        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mt-6 pt-4 border-t border-border">
                          <div className="flex items-center gap-4">
                            <Label className="text-sm text-muted-foreground">Durumu Güncelle:</Label>
                            <Select
                              value={order.status}
                              onValueChange={(val) => handleStatusChange(order.id, val)}
                              disabled={updatingStatus === order.id}
                            >
                              <SelectTrigger className="w-[160px] bg-secondary border-border">
                                <SelectValue />
                              </SelectTrigger>
                              <SelectContent>
                                <SelectItem value="pending">Beklemede</SelectItem>
                                <SelectItem value="processing">Hazırlanıyor</SelectItem>
                                <SelectItem value="shipped">Kargoda</SelectItem>
                                <SelectItem value="delivered">Teslim Edildi</SelectItem>
                                <SelectItem value="cancelled">İptal</SelectItem>
                              </SelectContent>
                            </Select>
                          </div>

                          <div className="flex items-center gap-2 w-full sm:w-auto">
                            <CreateShipmentDialog
                              orderId={order.id}
                              orderNumber={order.order_number}
                            />
                            <Button
                              variant="outline"
                              asChild
                              className="border-border hover:bg-secondary w-full sm:w-auto"
                            >
                              <Link href={`/dashboard/orders/${order.id}`}>
                                <Eye className="mr-2 h-4 w-4" />
                                Detaylı Görüntüle
                              </Link>
                            </Button>
                          </div>
                        </div>
                      </div>
                    )}
                  </div>
                )
              })
            )}
          </div>
        </div>

        {/* Footer / Pagination */}
        <div className="px-6 py-3 border-t border-border flex items-center justify-between text-sm text-muted-foreground">
          <div>
            Toplam {totalCount} sipariş
          </div>
          <div className="flex items-center gap-2">
            <Button
              variant="ghost"
              size="sm"
              onClick={() => handlePageChange(currentPage - 1)}
              disabled={currentPage <= 1 || isPending}
            >
              <ChevronLeft className="h-4 w-4" />
            </Button>
            <span className="px-2">
              {currentPage} / {totalPages || 1}
            </span>
            <Button
              variant="ghost"
              size="sm"
              onClick={() => handlePageChange(currentPage + 1)}
              disabled={currentPage >= totalPages || isPending}
            >
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
        </div>
      </div>
    </>
  )
}
