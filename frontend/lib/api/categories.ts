import { createClient } from "@/lib/supabase/server"
import type { DbCategory } from "./db-types"
import type { Category } from "../data"
import { transformCategory } from "./transformers"

/**
 * Tüm aktif kategorileri getirir
 */
export async function getCategories(options?: {
    hide_empty?: boolean
    parent?: number
    per_page?: number
}): Promise<Category[]> {
    const supabase = await createClient()

    let query = supabase
        .from("categories")
        .select("*")
        .eq("is_active", true)
        .order("sort_order", { ascending: true })

    if (options?.per_page) {
        query = query.limit(options.per_page)
    }

    const { data: categories, error } = await query

    if (error) {
        console.error("Error fetching categories:", error)
        return []
    }

    // Her kategori için ürün sayısını al
    const categoriesWithCounts = await Promise.all(
        (categories as DbCategory[]).map(async (category) => {
            const { count } = await supabase
                .from("products")
                .select("*", { count: "exact", head: true })
                .eq("category_id", category.id)
                .eq("is_active", true)

            return transformCategory(category, count || 0)
        })
    )

    // hide_empty ise ürün sayısı 0 olanları filtrele
    if (options?.hide_empty) {
        return categoriesWithCounts.filter(cat => cat.productCount > 0)
    }

    return categoriesWithCounts
}

/**
 * Slug'a göre tek bir kategori getirir
 */
export async function getCategoryBySlug(slug: string): Promise<Category | null> {
    const supabase = await createClient()

    const { data, error } = await supabase
        .from("categories")
        .select("*")
        .eq("slug", slug)
        .eq("is_active", true)
        .single()

    if (error || !data) {
        console.error("Error fetching category:", error)
        return null
    }

    const { count } = await supabase
        .from("products")
        .select("*", { count: "exact", head: true })
        .eq("category_id", data.id)
        .eq("is_active", true)

    return transformCategory(data as DbCategory, count || 0)
}
