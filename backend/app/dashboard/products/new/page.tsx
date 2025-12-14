import { ProductForm } from "@/components/admin/products/product-form"
import { createClient } from "@/lib/supabase/server"

async function getCategories() {
  const supabase = await createClient()
  const { data } = await supabase.from("categories").select("*").eq("is_active", true).order("sort_order")
  return data || []
}

export default async function NewProductPage() {
  const categories = await getCategories()

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold tracking-tight">Yeni Ürün Ekle</h2>
        <p className="text-muted-foreground">Mağazanıza yeni bir ürün ekleyin</p>
      </div>

      <ProductForm categories={categories} />
    </div>
  )
}
