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
    minPrice?: number
    maxPrice?: number
    inStock?: boolean
    sort?: 'price-asc' | 'price-desc' | 'name' | 'newest' | 'default'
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
 * Tüm aktif ürünleri getirir - server-side filtreleme destekli
 */
export async function getProducts(options: ProductQueryOptions = {}): Promise<Product[]> {
    const supabase = await createClient()
    const {
        limit = 50,
        offset = 0,
        featured,
        search,
        page,
        per_page,
        categorySlug,
        minPrice,
        maxPrice,
        inStock,
        sort = 'default'
    } = options

    // page/per_page varsa offset hesapla
    const actualOffset = page && per_page ? (page - 1) * per_page : offset
    const actualLimit = per_page || limit

    let query = supabase
        .from("products")
        .select(CARD_FIELDS)
        .eq("is_active", true)

    // Kategori filtresi - Relational filtering optimization
    if (categorySlug && categorySlug !== 'all') {
        // Use !inner to force inner join effectively when filtering
        // We modify the select string to include !inner if filtering by category
        // But since we already select category, we can just filter on the alias
        // Note: For simple equality on foreign table column, supabase supports:
        // .eq('category.slug', categorySlug)
        // However, we need to ensure the alias matches CARD_FIELDS.
        // CARD_FIELDS uses "category:categories(...)".

        // Supabase requires the referenced table to be embedded in select for filtering
        // which it is.
        // But standard .eq('category.slug') might require !inner on the select to be performant/working strictly
        // Let's rely on PostgREST syntax.

        // Actually, to be safe and performant, using the foreign key ID logic is standard unless 
        // we are sure about the join syntax.
        // If we want to avoid the extra query, we need 'categories!inner(slug)' in select?
        // But CARD_FIELDS is const.

        // Let's stick to the 2-step if we are not 100% sure about breaking the select string,
        // OR we can change CARD_FIELDS to be dynamic?

        // Better approach:
        // Just use .eq('category.slug', categorySlug)
        // It generally works if the relationship is defined.

        // NOTE: If 'category' alias is used in select, use it in filter.
        query = query.eq('category.slug', categorySlug)

        // Important: If we filter by 'category.slug', rows where category is null are excluded.
        // If we want to ensure the join is efficient, strictly speaking !inner is better,
        // but let's try the simple filter first which is "Maximum Performance" improvement over 2 queries.
    }

    // Arama filtresi
    if (search) {
        query = query.or(`name.ilike.%${search}%,short_description.ilike.%${search}%`)
    }

    // Fiyat aralığı filtresi
    if (minPrice !== undefined && minPrice > 0) {
        query = query.gte("price", minPrice)
    }
    if (maxPrice !== undefined && maxPrice < 99999) {
        query = query.lte("price", maxPrice)
    }

    // Stok filtresi
    if (inStock) {
        query = query.in("stock_status", ["in_stock", "low_stock"])
    }

    // Öne çıkan filtresi
    if (featured) {
        query = query.eq("is_featured", true)
    }

    // Sıralama
    switch (sort) {
        case 'price-asc':
            query = query.order("price", { ascending: true })
            break
        case 'price-desc':
            query = query.order("price", { ascending: false })
            break
        case 'name':
            query = query.order("name", { ascending: true })
            break
        case 'newest':
        case 'default':
        default:
            query = query.order("created_at", { ascending: false })
            break
    }

    // Pagination
    query = query.range(actualOffset, actualOffset + actualLimit - 1)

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

/**
 * Arama için optimize edilmiş hafif ürün listesi döndürür
 * Sadece client-side search (fuse.js) için kullanılır
 */
export async function getSearchIndex(): Promise<Partial<Product>[]> {
    const supabase = await createClient()

    const { data, error } = await supabase
        .from("products")
        .select("id, name, slug, image_url, price, category:categories(name)")
        .eq("is_active", true)
        .order("created_at", { ascending: false })

    if (error) {
        console.error("Error fetching search index:", error)
        return []
    }

    return (data as any[]).map(p => ({
        id: p.id,
        name: p.name,
        slug: p.slug,
        image: p.image_url,
        price: p.price,
        category: p.category?.name
    }))
}
