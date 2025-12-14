import { createClient } from "@/lib/supabase/server"
import { DiscountsTableClient } from "@/components/admin/discounts/discounts-table-client"
import { Button } from "@/components/ui/button"
import { Plus } from "lucide-react"
import Link from "next/link"

interface PageProps {
  searchParams: Promise<{
    page?: string
    limit?: string
    q?: string
    status?: string
  }>
}

async function getCoupons(page: number, limit: number, query: string, status: string) {
  const supabase = await createClient()
  const offset = (page - 1) * limit

  let countQuery = supabase.from("coupons").select("*", { count: "exact", head: true })
  let dataQuery = supabase
    .from("coupons")
    .select("*")
    .order("created_at", { ascending: false })
    .range(offset, offset + limit - 1)

  if (query) {
    countQuery = countQuery.ilike("code", `%${query}%`)
    dataQuery = dataQuery.ilike("code", `%${query}%`)
  }

  if (status === "active") {
    countQuery = countQuery.eq("is_active", true)
    dataQuery = dataQuery.eq("is_active", true)
  } else if (status === "inactive") {
    countQuery = countQuery.eq("is_active", false)
    dataQuery = dataQuery.eq("is_active", false)
  }

  const [{ count }, { data }] = await Promise.all([countQuery, dataQuery])

  return {
    coupons: data || [],
    totalCount: count || 0,
    totalPages: Math.ceil((count || 0) / limit),
  }
}

export default async function DiscountsPage({ searchParams }: PageProps) {
  const params = await searchParams
  const page = Number.parseInt(params.page || "1")
  const limit = Number.parseInt(params.limit || "10")
  const query = params.q || ""
  const status = params.status || "all"

  const { coupons, totalCount, totalPages } = await getCoupons(page, limit, query, status)

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h2 className="text-xl font-bold tracking-tight lg:text-2xl">İndirimler</h2>
          <p className="text-sm text-muted-foreground">Kupon kodları ve promosyonları yönetin</p>
        </div>
        <Button asChild className="w-full sm:w-auto">
          <Link href="/dashboard/discounts/new">
            <Plus className="mr-2 h-4 w-4" />
            Yeni Kupon
          </Link>
        </Button>
      </div>

      <DiscountsTableClient
        coupons={coupons}
        totalCount={totalCount}
        currentPage={page}
        totalPages={totalPages}
        limit={limit}
        currentQuery={query}
        currentStatus={status}
      />
    </div>
  )
}
