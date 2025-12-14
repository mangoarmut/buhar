import { createClient } from "@/lib/supabase/server"
import { ProductsTableClient } from "@/components/admin/products/products-table-client"
import { Button } from "@/components/ui/button"
import { Plus } from "lucide-react"
import Link from "next/link"

interface PageProps {
  searchParams: Promise<{
    page?: string
    limit?: string
    q?: string
    status?: string
    sort?: string
    order?: string
    category?: string
    featured?: string
  }>
}

async function getProducts(
  page: number, 
  limit: number, 
  query: string, 
  status: string, 
  sortBy: string, 
  sortOrder: string,
  categoryId: string,
  featured: string
) {
  const supabase = await createClient()
  const offset = (page - 1) * limit

  // Valid sort columns
  const validSortColumns: Record<string, string> = {
    name: "name",
    sku: "sku", 
    price: "price",
    stock: "stock_quantity",
    created: "created_at"
  }
  
  const sortColumn = validSortColumns[sortBy] || "created_at"
  const ascending = sortOrder === "asc"

  let countQuery = supabase.from("products").select("*", { count: "exact", head: true })
  let dataQuery = supabase
    .from("products")
    .select(`*, category:categories(id, name)`)
    .order(sortColumn, { ascending })
    .range(offset, offset + limit - 1)

  if (query) {
    const searchFilter = `name.ilike.%${query}%,sku.ilike.%${query}%`
    countQuery = countQuery.or(searchFilter)
    dataQuery = dataQuery.or(searchFilter)
  }

  if (status && status !== "all") {
    countQuery = countQuery.eq("stock_status", status)
    dataQuery = dataQuery.eq("stock_status", status)
  }

  if (categoryId && categoryId !== "all") {
    countQuery = countQuery.eq("category_id", categoryId)
    dataQuery = dataQuery.eq("category_id", categoryId)
  }

  if (featured === "yes") {
    countQuery = countQuery.eq("is_featured", true)
    dataQuery = dataQuery.eq("is_featured", true)
  } else if (featured === "no") {
    countQuery = countQuery.eq("is_featured", false)
    dataQuery = dataQuery.eq("is_featured", false)
  }

  const [{ count }, { data }] = await Promise.all([countQuery, dataQuery])

  return {
    products: data || [],
    totalCount: count || 0,
    totalPages: Math.ceil((count || 0) / limit),
  }
}

async function getCategories() {
  const supabase = await createClient()
  const { data } = await supabase.from("categories").select("id, name").order("name")
  return data || []
}

export default async function ProductsPage({ searchParams }: PageProps) {
  const params = await searchParams
  const page = Number.parseInt(params.page || "1")
  const limit = Number.parseInt(params.limit || "10")
  const query = params.q || ""
  const status = params.status || "all"
  const sortBy = params.sort || "created"
  const sortOrder = params.order || "desc"
  const categoryId = params.category || "all"
  const featured = params.featured || "all"

  const [{ products, totalCount, totalPages }, categories] = await Promise.all([
    getProducts(page, limit, query, status, sortBy, sortOrder, categoryId, featured),
    getCategories()
  ])

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold text-card-foreground">Ürünler</h1>
          <p className="text-sm text-muted-foreground mt-1">Mağazanızdaki tüm ürünleri yönetin</p>
        </div>
      </div>

      <ProductsTableClient
        products={products}
        totalCount={totalCount}
        currentPage={page}
        totalPages={totalPages}
        limit={limit}
        currentQuery={query}
        currentStatus={status}
        currentSort={sortBy}
        currentOrder={sortOrder}
        currentCategory={categoryId}
        currentFeatured={featured}
        categories={categories}
      />
    </div>
  )
}
