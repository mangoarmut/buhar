import { createClient } from "@/lib/supabase/server"
import type { DbProduct } from "./db-types"
import type { Product } from "../data"
import { transformProduct, transformProducts } from "./transformers"

export interface ProductQueryOptions {
    limit?: number
    offset?: number
    categorySlug?: string
    featured?: boolean
    search?: string
    page?: number
    per_page?: number
}

// Liste için minimal alanlar (ürün kartları)
const CARD_FIELDS = `
  id, name, slug, price, compare_price, 
  image_url, is_featured, stock_status, short_description,
  created_at, category:categories(id, name, slug)
`

// Detay sayfası için tüm alanlar
const DETAIL_FIELDS = `*, category:categories(id, name, slug)`

/**
 * Tüm aktif ürünleri getirir
 */
export async function getProducts(options: ProductQueryOptions = {}): Promise<Product[]> {
    const supabase = await createClient()
    const { limit = 50, offset = 0, featured, search, page, per_page } = options

    // page/per_page varsa offset hesapla
    const actualOffset = page && per_page ? (page - 1) * per_page : offset
    const actualLimit = per_page || limit

    let query = supabase
        .from("products")
        .select(CARD_FIELDS)
        .eq("is_active", true)
        .order("created_at", { ascending: false })
        .range(actualOffset, actualOffset + actualLimit - 1)

    if (featured) {
        query = query.eq("is_featured", true)
    }

    if (search) {
        query = query.or(`name.ilike.%${search}%`)
    }

    const { data, error } = await query

    if (error) {
        console.error("Error fetching products:", error)
        return []
    }

    return transformProducts(data as unknown as DbProduct[])
}

/**
 * Slug veya ID'ye göre tek bir ürün getirir
 */
export async function getProductBySlug(slugOrId: string): Promise<Product | null> {
    const supabase = await createClient()

    // Önce slug ile dene
    let { data: product, error } = await supabase
        .from("products")
        .select(DETAIL_FIELDS)
        .eq("slug", slugOrId)
        .eq("is_active", true)
        .single()

    // Slug bulunamazsa ID ile dene
    if (!product) {
        const result = await supabase
            .from("products")
            .select(DETAIL_FIELDS)
            .eq("id", slugOrId)
            .eq("is_active", true)
            .single()

        product = result.data
        error = result.error
    }

    if (error || !product) {
        console.error("Error fetching product:", error)
        return null
    }

    return transformProduct(product as DbProduct)
}

/**
 * Öne çıkan ürünleri getirir
 */
export async function getFeaturedProducts(limit = 8): Promise<Product[]> {
    return getProducts({ featured: true, limit })
}

/**
 * Kategoriye göre ürünleri getirir
 */
export async function getProductsByCategory(categorySlug: string, limit = 20): Promise<Product[]> {
    const supabase = await createClient()

    const { data: category } = await supabase
        .from("categories")
        .select("id")
        .eq("slug", categorySlug)
        .single()

    if (!category) {
        return []
    }

    const { data, error } = await supabase
        .from("products")
        .select(CARD_FIELDS)
        .eq("category_id", category.id)
        .eq("is_active", true)
        .order("created_at", { ascending: false })
        .limit(limit)

    if (error) {
        console.error("Error fetching products by category:", error)
        return []
    }

    return transformProducts(data as unknown as DbProduct[])
}

/**
 * İlgili ürünleri getirir (aynı kategoriden)
 */
export async function getRelatedProducts(productId: string, limit = 4): Promise<Product[]> {
    const supabase = await createClient()

    const { data: product } = await supabase
        .from("products")
        .select("category_id")
        .eq("id", productId)
        .single()

    if (!product?.category_id) {
        return getProducts({ limit })
    }

    const { data, error } = await supabase
        .from("products")
        .select(CARD_FIELDS)
        .eq("category_id", product.category_id)
        .neq("id", productId)
        .eq("is_active", true)
        .limit(limit)

    if (error) {
        console.error("Error fetching related products:", error)
        return []
    }

    return transformProducts(data as unknown as DbProduct[])
}
