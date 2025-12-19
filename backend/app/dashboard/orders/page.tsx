import { createClient } from "@/lib/supabase/server"
import { OrdersTableClient } from "@/components/admin/orders/orders-table-client"

interface SearchParams {
  page?: string
  limit?: string
  q?: string
  status?: string
  sort?: string
  order?: string
}

async function getOrdersWithPagination(searchParams: SearchParams) {
  const supabase = await createClient()

  const page = Number.parseInt(searchParams.page || "1")
  const limit = Number.parseInt(searchParams.limit || "20")
  const query = searchParams.q || ""
  const status = searchParams.status || "all"
  const sortBy = searchParams.sort || "created"
  const sortOrder = searchParams.order || "desc"

  // Valid sort columns
  const validSortColumns: Record<string, string> = {
    created: "created_at",
    total: "total_amount",
    order_number: "order_number"
  }

  const sortColumn = validSortColumns[sortBy] || "created_at"
  const ascending = sortOrder === "asc"

  const from = (page - 1) * limit
  const to = from + limit - 1

  // Build query - include order items
  let dbQuery = supabase.from("orders").select(
    `
      *,
      items:order_items!order_items_order_id_fkey(id, product_name, variant_name, quantity, unit_price, total_price)
    `,
    { count: "exact" },
  )

  // Apply status filter
  if (status && status !== "all") {
    dbQuery = dbQuery.eq("status", status)
  }

  // Apply search filter
  if (query) {
    dbQuery = dbQuery.ilike("order_number", `%${query}%`)
  }

  // Apply pagination and ordering
  const { data: ordersData, error, count } = await dbQuery.order(sortColumn, { ascending }).range(from, to)

  if (error) {
    console.error("Error fetching orders:", error)
    return { orders: [], totalCount: 0 }
  }

  if (!ordersData || ordersData.length === 0) {
    return { orders: [], totalCount: 0 }
  }

  // Manually enrich with customer data to avoid join errors
  // Collect all potential user IDs (checking both user_id and customer_id fields just in case)
  const userIds = Array.from(new Set(ordersData.map(o => o.user_id || o.customer_id).filter(Boolean)))

  let customersMap: Record<string, any> = {}

  if (userIds.length > 0) {
    const { data: customers } = await supabase
      .from('customers')
      .select('id, first_name, last_name, email, phone')
      .in('id', userIds)

    if (customers) {
      console.log(`[Orders Page] Fetched ${customers.length} customers successfully.`)
      customers.forEach(c => {
        customersMap[c.id] = c
      })
    } else {
      console.log(`[Orders Page] No customers found for the provided IDs.`)
    }
  }

  // Attach customer to orders
  const enrichedOrders = ordersData.map(order => {
    const userId = order.user_id || order.customer_id
    const customer = customersMap[userId] || null
    return {
      ...order,
      customer: customer,
      // Ensure user_id is set for the Test Push button if it was missing
      user_id: userId
    }
  })

  return { orders: enrichedOrders, totalCount: count || 0 }
}

export default async function OrdersPage({
  searchParams,
}: {
  searchParams: Promise<SearchParams>
}) {
  const params = await searchParams
  const { orders, totalCount } = await getOrdersWithPagination(params)

  const page = Number.parseInt(params.page || "1")
  const limit = Number.parseInt(params.limit || "10")
  const totalPages = Math.ceil(totalCount / limit)

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-xl font-semibold text-card-foreground">Siparişler</h1>
        <p className="text-sm text-muted-foreground mt-1">Tüm siparişleri görüntüleyin ve yönetin</p>
      </div>

      <OrdersTableClient
        orders={orders}
        totalCount={totalCount}
        currentPage={page}
        totalPages={totalPages}
        limit={limit}
        currentQuery={params.q || ""}
        currentStatus={params.status || "all"}
        currentSort={params.sort || "created"}
        currentOrder={params.order || "desc"}
      />
    </div>
  )
}
