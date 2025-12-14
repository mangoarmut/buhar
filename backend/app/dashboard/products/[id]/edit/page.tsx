import { notFound } from "next/navigation"
import { ProductForm } from "@/components/admin/products/product-form"
import { createClient } from "@/lib/supabase/server"

async function getProduct(id: string) {
  const supabase = await createClient()

  const { data: product, error } = await supabase.from("products").select("*").eq("id", id).single()

  if (error || !product) return null

  // Varyasyonları ayrı çek
  const { data: variants } = await supabase
    .from("product_variants")
    .select("*")
    .eq("product_id", id)
    .order("sort_order")

  return { ...product, variants: variants || [] }
}

async function getCategories() {
  const supabase = await createClient()
  const { data } = await supabase.from("categories").select("*").eq("is_active", true).order("sort_order")
  return data || []
}

export default async function EditProductPage(props: { params: Promise<{ id: string }> }) {
  const params = await props.params
  const [product, categories] = await Promise.all([getProduct(params.id), getCategories()])

  if (!product) {
    notFound()
  }

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold tracking-tight">Ürün Düzenle</h2>
        <p className="text-muted-foreground">{product.name}</p>
      </div>

      <ProductForm product={product} categories={categories} />
    </div>
  )
}
