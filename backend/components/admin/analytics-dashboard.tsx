"use client"

import { useEffect, useState } from "react"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { 
  BarChart, 
  Bar, 
  XAxis, 
  YAxis, 
  CartesianGrid, 
  Tooltip, 
  ResponsiveContainer,
} from "recharts"
import { Loader2, TrendingUp, Package, Clock, Truck, CheckCircle } from "lucide-react"

interface AnalyticsData {
  salesChart: { date: string; total: number }[]
  statusCounts: { pending: number; processing: number; shipped: number; delivered: number; cancelled: number }
  topProducts: { name: string; quantity: number; revenue: number }[]
  summary: { totalRevenue: number; totalOrders: number; averageOrder: number }
}

export function AnalyticsDashboard() {
  const [data, setData] = useState<AnalyticsData | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    async function fetchAnalytics() {
      try {
        const res = await fetch("/api/analytics")
        if (res.ok) {
          const json = await res.json()
          setData(json)
        }
      } catch (error) {
        console.error("Analytics fetch error:", error)
      } finally {
        setLoading(false)
      }
    }
    fetchAnalytics()
  }, [])

  const formatCurrency = (value: number) =>
    new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY" }).format(value)

  if (loading) {
    return (
      <div className="flex items-center justify-center py-12">
        <Loader2 className="h-8 w-8 animate-spin text-muted-foreground" />
      </div>
    )
  }

  if (!data) {
    return (
      <div className="text-center py-12 text-muted-foreground">
        Analiz verileri yüklenemedi.
      </div>
    )
  }

  return (
    <div className="space-y-6">
      {/* Status Cards */}
      <div className="grid gap-4 grid-cols-2 lg:grid-cols-4">
        <Card className="bg-card border-border">
          <CardContent className="p-4">
            <div className="flex items-center gap-3">
              <div className="p-2 rounded-full bg-amber-500/20">
                <Clock className="h-5 w-5 text-amber-400" />
              </div>
              <div>
                <p className="text-2xl font-bold text-card-foreground">{data.statusCounts.pending}</p>
                <p className="text-xs text-amber-400">Bekleyen</p>
              </div>
            </div>
          </CardContent>
        </Card>
        <Card className="bg-card border-border">
          <CardContent className="p-4">
            <div className="flex items-center gap-3">
              <div className="p-2 rounded-full bg-blue-500/20">
                <Package className="h-5 w-5 text-blue-400" />
              </div>
              <div>
                <p className="text-2xl font-bold text-card-foreground">{data.statusCounts.processing}</p>
                <p className="text-xs text-blue-400">Hazırlanıyor</p>
              </div>
            </div>
          </CardContent>
        </Card>
        <Card className="bg-card border-border">
          <CardContent className="p-4">
            <div className="flex items-center gap-3">
              <div className="p-2 rounded-full bg-purple-500/20">
                <Truck className="h-5 w-5 text-purple-400" />
              </div>
              <div>
                <p className="text-2xl font-bold text-card-foreground">{data.statusCounts.shipped}</p>
                <p className="text-xs text-purple-400">Kargoda</p>
              </div>
            </div>
          </CardContent>
        </Card>
        <Card className="bg-card border-border">
          <CardContent className="p-4">
            <div className="flex items-center gap-3">
              <div className="p-2 rounded-full bg-green-500/20">
                <CheckCircle className="h-5 w-5 text-green-400" />
              </div>
              <div>
                <p className="text-2xl font-bold text-card-foreground">{data.statusCounts.delivered}</p>
                <p className="text-xs text-green-400">Teslim Edildi</p>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Charts Row */}
      <div className="grid gap-6 lg:grid-cols-2">
        {/* Sales Chart */}
        <Card className="bg-card border-border">
          <CardHeader>
            <CardTitle className="text-base flex items-center gap-2 text-card-foreground">
              <TrendingUp className="h-4 w-4" />
              Son 7 Gün Satışlar
            </CardTitle>
          </CardHeader>
          <CardContent>
            {data.salesChart.length > 0 ? (
              <ResponsiveContainer width="100%" height={250}>
                <BarChart data={data.salesChart}>
                  <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
                  <XAxis dataKey="date" fontSize={12} stroke="hsl(var(--muted-foreground))" />
                  <YAxis fontSize={12} tickFormatter={(v) => `₺${v}`} stroke="hsl(var(--muted-foreground))" />
                  <Tooltip 
                    formatter={(value: number) => [formatCurrency(value), "Satış"]}
                    contentStyle={{ 
                      backgroundColor: 'hsl(var(--card))', 
                      border: '1px solid hsl(var(--border))', 
                      borderRadius: '8px',
                      color: 'hsl(var(--card-foreground))'
                    }}
                    labelStyle={{ color: "hsl(var(--card-foreground))" }}
                  />
                  <Bar dataKey="total" fill="hsl(var(--primary))" radius={[4, 4, 0, 0]} />
                </BarChart>
              </ResponsiveContainer>
            ) : (
              <div className="h-[250px] flex items-center justify-center text-muted-foreground">
                Son 7 günde satış verisi yok.
              </div>
            )}
          </CardContent>
        </Card>

        {/* Top Products */}
        <Card className="bg-card border-border">
          <CardHeader>
            <CardTitle className="text-base flex items-center gap-2 text-card-foreground">
              <Package className="h-4 w-4" />
              En Çok Satan Ürünler
            </CardTitle>
          </CardHeader>
          <CardContent>
            {data.topProducts.length > 0 ? (
              <div className="space-y-4">
                {data.topProducts.map((product, index) => (
                  <div key={product.name} className="flex items-center justify-between">
                    <div className="flex items-center gap-3">
                      <span className="text-xs font-bold text-muted-foreground w-5">{index + 1}.</span>
                      <div>
                        <p className="text-sm font-medium text-card-foreground line-clamp-1">{product.name}</p>
                        <p className="text-xs text-muted-foreground">{product.quantity} adet satıldı</p>
                      </div>
                    </div>
                    <span className="text-sm font-semibold text-primary">
                      {formatCurrency(product.revenue)}
                    </span>
                  </div>
                ))}
              </div>
            ) : (
              <div className="h-[200px] flex items-center justify-center text-muted-foreground">
                Henüz satış verisi yok.
              </div>
            )}
          </CardContent>
        </Card>
      </div>

      {/* Summary */}
      <Card className="bg-card border-border">
        <CardContent className="p-6">
          <div className="grid gap-4 sm:grid-cols-3 text-center">
            <div>
              <p className="text-sm text-primary">Toplam Ciro</p>
              <p className="text-2xl font-bold text-card-foreground">{formatCurrency(data.summary.totalRevenue)}</p>
            </div>
            <div>
              <p className="text-sm text-primary">Toplam Sipariş</p>
              <p className="text-2xl font-bold text-card-foreground">{data.summary.totalOrders}</p>
            </div>
            <div>
              <p className="text-sm text-primary">Ortalama Sipariş</p>
              <p className="text-2xl font-bold text-card-foreground">{formatCurrency(data.summary.averageOrder)}</p>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
