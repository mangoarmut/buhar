import { createClient } from "@/lib/supabase/server"

export interface Brand {
    id: string
    name: string
    slug: string
    logo_url: string | null
    productCount?: number
}

export async function getBrands(): Promise<Brand[]> {
    const supabase = await createClient()

    const { data, error } = await supabase
        .from("brands")
        .select("id, name, slug, logo_url")
        .eq("is_active", true)
        .order("name")

    if (error) {
        console.error("Error fetching brands:", error)
        return []
    }

    // Get product counts
    const brandsWithCounts = await Promise.all(
        (data as any[]).map(async (brand) => {
            const { count } = await supabase
                .from("products")
                .select("*", { count: "exact", head: true })
                .eq("brand_id", brand.id)
                .eq("is_active", true)

            return {
                ...brand,
                productCount: count || 0
            }
        })
    )

    // Filter empty if needed, or return all
    return brandsWithCounts.filter(b => b.productCount > 0)
}
