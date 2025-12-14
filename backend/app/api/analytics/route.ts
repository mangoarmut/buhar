import { createClient } from "@/lib/supabase/server"
import { NextResponse } from "next/server"

export async function GET() {
  const supabase = await createClient()

  // 1. Son 7 günün satışları
  const sevenDaysAgo = new Date()
  sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7)

  const { data: recentOrders } = await supabase
    .from("orders")
    .select("total, created_at, status")
    .gte("created_at", sevenDaysAgo.toISOString())
    .order("created_at", { ascending: true })

  // Günlük satışları grupla
  const dailySales: Record<string, number> = {}
  recentOrders?.forEach(order => {
    const date = new Date(order.created_at).toLocaleDateString("tr-TR", { day: "2-digit", month: "short" })
    dailySales[date] = (dailySales[date] || 0) + (order.total || 0)
  })

  const salesChart = Object.entries(dailySales).map(([date, total]) => ({
    date,
    total: Math.round(total * 100) / 100
  }))

  // 2. Sipariş durumu özeti
  const { data: allOrders } = await supabase
    .from("orders")
    .select("status")

  const statusCounts: Record<string, number> = {
    pending: 0,
    processing: 0,
    shipped: 0,
    delivered: 0,
    cancelled: 0
  }

  allOrders?.forEach(order => {
    if (statusCounts[order.status] !== undefined) {
      statusCounts[order.status]++
    }
  })

  // 3. En çok satan ürünler (order_items üzerinden)
  const { data: orderItems } = await supabase
    .from("order_items")
    .select("product_name, quantity, total_price")

  const productSales: Record<string, { quantity: number; revenue: number }> = {}
  orderItems?.forEach(item => {
    if (!productSales[item.product_name]) {
      productSales[item.product_name] = { quantity: 0, revenue: 0 }
    }
    productSales[item.product_name].quantity += item.quantity
    productSales[item.product_name].revenue += item.total_price
  })

  const topProducts = Object.entries(productSales)
    .map(([name, data]) => ({ name, ...data }))
    .sort((a, b) => b.revenue - a.revenue)
    .slice(0, 5)

  // 4. Özet metrikler
  const { data: totalData } = await supabase
    .from("orders")
    .select("total")
  
  const totalRevenue = totalData?.reduce((sum, o) => sum + (o.total || 0), 0) || 0
  const totalOrders = allOrders?.length || 0

  return NextResponse.json({
    salesChart,
    statusCounts,
    topProducts,
    summary: {
      totalRevenue: Math.round(totalRevenue * 100) / 100,
      totalOrders,
      averageOrder: totalOrders > 0 ? Math.round((totalRevenue / totalOrders) * 100) / 100 : 0
    }
  })
}
