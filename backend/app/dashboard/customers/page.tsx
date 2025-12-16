import { createClient } from "@/lib/supabase/server"
import { CustomersTableClient } from "@/components/admin/customers/customers-table-client"

interface SearchParams {
  page?: string
  limit?: string
  q?: string
  status?: string
  sort?: string
  order?: string
}

async function getCustomersWithPagination(searchParams: SearchParams) {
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
    name: "first_name",
    email: "email",
    orders: "order_count"
  }

  const sortColumn = validSortColumns[sortBy] || "created_at"
  const ascending = sortOrder === "asc"

  const from = (page - 1) * limit
  const to = from + limit - 1

  let dbQuery = supabase.from("customers").select("*", { count: "exact" })

  // Apply status filter
  if (status === "active") {
    dbQuery = dbQuery.eq("is_active", true)
  } else if (status === "inactive") {
    dbQuery = dbQuery.eq("is_active", false)
  }

  // Apply search filter
  if (query) {
    dbQuery = dbQuery.or(
      `email.ilike.%${query}%,first_name.ilike.%${query}%,last_name.ilike.%${query}%,phone.ilike.%${query}%`,
    )
  }

  const { data, error, count } = await dbQuery.order(sortColumn, { ascending }).range(from, to)

  if (error) {
    console.error("Error fetching customers:", error)
    return { customers: [], totalCount: 0 }
  }

  return { customers: data || [], totalCount: count || 0 }
}

export default async function CustomersPage({
  searchParams,
}: {
  searchParams: Promise<SearchParams>
}) {
  const params = await searchParams
  const { customers, totalCount } = await getCustomersWithPagination(params)

  const page = Number.parseInt(params.page || "1")
  const limit = Number.parseInt(params.limit || "10")
  const totalPages = Math.ceil(totalCount / limit)

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl sm:text-2xl font-bold tracking-tight">Müşteri Yönetimi</h2>
        <p className="text-sm text-muted-foreground">Kayıtlı müşterilerinizi görüntüleyin ve yönetin</p>
      </div>

      <CustomersTableClient
        customers={customers}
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
