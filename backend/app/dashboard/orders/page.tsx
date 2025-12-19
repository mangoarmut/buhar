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

  // Build query - include order items and customer via foreign key
  let dbQuery = supabase.from("orders").select(
    `
      *,
      customer:customers(first_name, last_name, email, phone),
      items:order_items!order_items_order_id_fkey(id, product_name, variant_name, quantity, unit_price, total_price)
    `,
    { count: "exact" },
  )

  // Apply status filter
  if (status && status !== "all") {
    dbQuery = dbQuery.eq("status", status)
  }

  // Apply search filter (order_number only - customer search requires join)
  if (query) {
    dbQuery = dbQuery.ilike("order_number", `%${query}%`)
  }

  // Apply pagination and ordering
  const { data, error, count } = await dbQuery.order(sortColumn, { ascending }).range(from, to)

  if (error) {
    console.error("Error fetching orders:", error)
    return { orders: [], totalCount: 0 }
  }

  return { orders: data || [], totalCount: count || 0 }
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
