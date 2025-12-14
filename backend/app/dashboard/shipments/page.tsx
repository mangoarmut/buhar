import { createClient } from "@/lib/supabase/server"
import { ShipmentsTableClient } from "@/components/admin/shipments/shipments-table-client"

interface PageProps {
  searchParams: Promise<{
    page?: string
    limit?: string
    q?: string
    status?: string
    sort?: string
    order?: string
  }>
}

async function getShipments(page: number, limit: number, query: string, status: string, sortBy: string, sortOrder: string) {
  const supabase = await createClient()
  const offset = (page - 1) * limit

  // Valid sort columns
  const validSortColumns: Record<string, string> = {
    created: "created_at",
    tracking: "tracking_number",
    carrier: "carrier"
  }
  
  const sortColumn = validSortColumns[sortBy] || "created_at"
  const ascending = sortOrder === "asc"

  let countQuery = supabase.from("shipments").select("*", { count: "exact", head: true })
  let dataQuery = supabase
    .from("shipments")
    .select(`*, order:orders(order_number, customer:customers(first_name, last_name))`)
    .order(sortColumn, { ascending })
    .range(offset, offset + limit - 1)

  if (query) {
    const searchFilter = `tracking_number.ilike.%${query}%,carrier.ilike.%${query}%`
    countQuery = countQuery.or(searchFilter)
    dataQuery = dataQuery.or(searchFilter)
  }

  if (status && status !== "all") {
    countQuery = countQuery.eq("status", status)
    dataQuery = dataQuery.eq("status", status)
  }

  const [{ count }, { data }] = await Promise.all([countQuery, dataQuery])

  return {
    shipments: data || [],
    totalCount: count || 0,
    totalPages: Math.ceil((count || 0) / limit),
  }
}

export default async function ShipmentsPage({ searchParams }: PageProps) {
  const params = await searchParams
  const page = Number.parseInt(params.page || "1")
  const limit = Number.parseInt(params.limit || "10")
  const query = params.q || ""
  const status = params.status || "all"
  const sortBy = params.sort || "created"
  const sortOrder = params.order || "desc"

  const { shipments, totalCount, totalPages } = await getShipments(page, limit, query, status, sortBy, sortOrder)

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl font-bold tracking-tight lg:text-2xl">Kargo Yönetimi</h2>
        <p className="text-sm text-muted-foreground">Kargo ve gönderi takibi yapın</p>
      </div>

      <ShipmentsTableClient
        shipments={shipments}
        totalCount={totalCount}
        currentPage={page}
        totalPages={totalPages}
        limit={limit}
        currentQuery={query}
        currentStatus={status}
        currentSort={sortBy}
        currentOrder={sortOrder}
      />
    </div>
  )
}
