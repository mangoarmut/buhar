import { createClient } from "@/lib/supabase/server"
import { StatsCard } from "@/components/admin/stats-card"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Package, ShoppingCart, TrendingUp, ArrowRight, DollarSign } from "lucide-react"
import Link from "next/link"
import { Button } from "@/components/ui/button"
import { AnalyticsDashboard } from "@/components/admin/analytics-dashboard"

async function getDashboardStats() {
  const supabase = await createClient()

  const [productsResult, ordersResult, customersResult, recentOrdersResult, orderItemsResult] = await Promise.all([
    supabase.from("products").select("id, stock_status, cost_price", { count: "exact" }),
    supabase.from("orders").select("id, total_amount, status", { count: "exact" }),
    supabase.from("customers").select("id", { count: "exact" }),
    supabase
      .from("orders")
      .select(`
        *,
        customer:customers(first_name, last_name, email)
      `)
      .order("created_at", { ascending: false })
      .limit(5),
    supabase.from("order_items").select(`
        quantity,
        unit_price,
        total_price,
        cost_price,
        order:orders!inner(status)
      `),
  ])

  const totalProducts = productsResult.count || 0
  const totalOrders = ordersResult.count || 0
  const totalCustomers = customersResult.count || 0

  // Calculate revenue (only from non-cancelled/refunded orders)
  const totalRevenue =
    ordersResult.data
      ?.filter((o) => o.status !== "cancelled" && o.status !== "refunded")
      .reduce((sum, o) => sum + (o.total_amount || 0), 0) || 0

  const validOrderItems =
    orderItemsResult.data?.filter(
      (item: any) => item.order?.status !== "cancelled" && item.order?.status !== "refunded",
    ) || []

  const totalCost = validOrderItems.reduce((sum: number, item: any) => {
    const costPrice = item.cost_price || 0
    return sum + costPrice * (item.quantity || 1)
  }, 0)

  const totalItemsRevenue = validOrderItems.reduce((sum: number, item: any) => {
    return sum + (item.total_price || 0)
  }, 0)

  const netProfit = totalItemsRevenue - totalCost
  const profitMargin = totalItemsRevenue > 0 ? (netProfit / totalItemsRevenue) * 100 : 0

  const lowStockProducts =
    productsResult.data?.filter((p) => p.stock_status === "low_stock" || p.stock_status === "out_of_stock").length || 0

  return {
    totalProducts,
    totalOrders,
    totalRevenue,
    netProfit,
    profitMargin,
    lowStockProducts,
    recentOrders: recentOrdersResult.data || [],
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

export default async function DashboardPage() {
  const stats = await getDashboardStats()

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat("tr-TR", {
      style: "currency",
      currency: "TRY",
    }).format(amount)
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-xl font-semibold text-gray-900 dark:text-white">Gösterge Paneli</h1>
        <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">E-ticaret mağazanızın genel durumu</p>
      </div>

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <StatsCard
          title="Toplam Ciro"
          value={formatCurrency(stats.totalRevenue)}
          description="tüm siparişler"
          icon={TrendingUp}
        />
        <StatsCard
          title="Net Kâr"
          value={formatCurrency(stats.netProfit)}
          description={`%${stats.profitMargin.toFixed(1)} kâr marjı`}
          icon={DollarSign}
          trend={{ value: stats.profitMargin, isPositive: stats.netProfit > 0 }}
        />
        <StatsCard title="Toplam Sipariş" value={stats.totalOrders} description="tüm zamanlar" icon={ShoppingCart} />
        <StatsCard
          title="Toplam Ürün"
          value={stats.totalProducts}
          description={`${stats.lowStockProducts} adet az stokta`}
          icon={Package}
        />
      </div>

      {/* Analytics Charts */}
      <AnalyticsDashboard />

      {/* Profit Summary Card */}
      <Card className="border-gray-200 dark:border-neutral-800 bg-white dark:bg-black">
        <CardHeader className="border-b border-gray-100 dark:border-neutral-800">
          <CardTitle className="text-sm font-semibold text-gray-900 dark:text-white">Kâr Özeti</CardTitle>
          <CardDescription className="text-gray-500 dark:text-gray-400">Gelir ve maliyet analizi</CardDescription>
        </CardHeader>
        <CardContent className="pt-4">
          <div className="grid gap-4 sm:grid-cols-3">
            <div className="rounded-lg border border-gray-200 dark:border-neutral-800 bg-gray-50 dark:bg-neutral-900 p-4">
              <p className="text-xs text-gray-500 dark:text-gray-400 mb-1">Toplam Ciro</p>
              <p className="text-xl font-bold text-gray-900 dark:text-white">{formatCurrency(stats.totalRevenue)}</p>
            </div>
            <div className="rounded-lg border border-gray-200 dark:border-neutral-800 bg-gray-50 dark:bg-neutral-900 p-4">
              <p className="text-xs text-gray-500 dark:text-gray-400 mb-1">Tahmini Maliyet</p>
              <p className="text-xl font-bold text-gray-600 dark:text-gray-300">{formatCurrency(stats.totalRevenue - stats.netProfit)}</p>
            </div>
            <div className="rounded-lg border border-green-500/30 bg-green-500/10 p-4">
              <p className="text-xs text-green-500 mb-1">Net Kâr</p>
              <p className="text-xl font-bold text-green-400">{formatCurrency(stats.netProfit)}</p>
              <p className="text-xs text-green-500 mt-1">%{stats.profitMargin.toFixed(1)} marj</p>
            </div>
          </div>
          <p className="text-xs text-gray-400 dark:text-gray-500 mt-3">
            * Maliyet bilgisi girilmemiş ürünler için maliyet 0 olarak hesaplanmıştır.
          </p>
        </CardContent>
      </Card>

      {/* Recent Orders */}
      <Card className="border-gray-200 dark:border-neutral-800 bg-white dark:bg-black">
        <CardHeader className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between border-b border-gray-100 dark:border-neutral-800">
          <div>
            <CardTitle className="text-sm font-semibold text-gray-900 dark:text-white lg:text-base">Son Siparişler</CardTitle>
            <CardDescription className="text-xs text-gray-500 dark:text-gray-400">Son gelen siparişlerin listesi</CardDescription>
          </div>
          <Button
            asChild
            variant="outline"
            size="sm"
            className="border-gray-200 dark:border-gray-700 text-gray-600 dark:text-gray-300 w-full sm:w-auto bg-transparent"
          >
            <Link href="/dashboard/orders">
              Tümünü Gör
              <ArrowRight className="ml-2 h-4 w-4" />
            </Link>
          </Button>
        </CardHeader>
        <CardContent className="p-0">
          <div className="divide-y divide-gray-100 dark:divide-neutral-800">
            {stats.recentOrders.length === 0 ? (
              <p className="text-center text-gray-500 dark:text-gray-400 py-8">Henüz sipariş bulunmuyor</p>
            ) : (
              stats.recentOrders.map((order) => (
                <div
                  key={order.id}
                  className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between hover:bg-gray-50 dark:hover:bg-neutral-900 transition-colors"
                >
                  <div className="space-y-1">
                    <p className="font-medium text-sm text-gray-900 dark:text-white">{order.order_number}</p>
                    <p className="text-xs text-gray-500 dark:text-gray-400">
                      {order.customer ? `${order.customer.first_name} ${order.customer.last_name}` : "Misafir"}
                    </p>
                  </div>
                  <div className="flex items-center justify-between gap-4 sm:justify-end">
                    <Badge variant={statusLabels[order.status]?.variant || "secondary"} className="text-xs">
                      {statusLabels[order.status]?.label || order.status}
                    </Badge>
                    <span className="font-semibold text-sm text-gray-900 dark:text-white">{formatCurrency(order.total_amount)}</span>
                  </div>
                </div>
              ))
            )}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
