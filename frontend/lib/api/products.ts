import { createClient } from "@/lib/supabase/server"
import type { DbProduct } from "./db-types"
import type { Product } from "../data"
import { transformProduct, transformProducts } from "./transformers"

import { getStoreIdBySlug } from "./stores";

export interface ProductQueryOptions {
    limit?: number
    offset?: number
    categorySlug?: string
    brandSlug?: string
    featured?: boolean
    search?: string
    page?: number
    per_page?: number
    minPrice?: number
    maxPrice?: number
    inStock?: boolean
    sort?: 'price-asc' | 'price-desc' | 'name' | 'newest' | 'default'
    bestSeller?: boolean
}

import { siteConfig } from "../config"

// Liste için minimal alanlar (ürün kartları)
// View already has json objects for category/brand
const CARD_FIELDS = `
  id, name, slug, price, compare_price, 
  image_url, is_featured, stock_quantity, short_description,
  created_at, category:categories!products_category_id_fkey(name, slug),
  brand:brands(name, slug),
  product_attributes (
      attribute_values (
        value,
        attributes (
          name,
          code
        )
      )
  )
`

// Detay sayfası için tüm alanlar
const DETAIL_FIELDS = `*, category:categories!products_category_id_fkey(name, slug), variants:product_variants(*), product_attributes(attribute_values(value, attributes(name, code))), brand:brands(*)`

export async function fetchProducts(options: ProductQueryOptions = {}): Promise<{ data: Product[], count: number }> {
    const supabase = await createClient()
    const {
        limit = 12,
        offset = 0,
        categorySlug,
        featured,
        search,
        page,
        per_page,
        minPrice,
        maxPrice,
        inStock,
        sort = 'default'
    } = options

    // page/per_page varsa offset hesapla
    const actualOffset = page && per_page ? (page - 1) * per_page : offset
    const actualLimit = per_page || limit

    // Fetch Store ID dynamically
    const storeId = await getStoreIdBySlug(siteConfig.storeSlug)

    let query = supabase
        .from("products") 
        .select(CARD_FIELDS, { count: "exact" })
        .eq('is_active', true) 
        .is('deleted_at', null) // Exclude soft-deleted
    
    if (storeId) {
        query = query.eq('store_id', storeId)
    }

    // Kategori filtresi - Multi-Category Support via Pivot Table
    if (categorySlug && categorySlug !== 'all') {
        const { data: cat } = await supabase
            .from('categories')
            .select('id')
            .eq('slug', categorySlug)
            .single()

        if (cat) {
            // Find aliased products in this category from pivot table
            const { data: pivotData } = await supabase
                .from('product_categories')
                .select('product_id')
                .eq('category_id', cat.id)
            
            if (pivotData && pivotData.length > 0) {
                const productIds = pivotData.map(p => p.product_id)
                query = query.in('id', productIds)
            } else {
                // Fallback: Check legacy column just in case pivot is empty but legacy is set
                query = query.eq('category_id', cat.id) 
            }
        } else {
            return { data: [], count: 0 }
        }
    }

    // Marka filtresi - Disabled for Single Tenant (No brand column)
    if (options.brandSlug) {
        // query = query.eq('brand->>slug', options.brandSlug)
        // Ignoring brand filter for now as column doesn't exist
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

    // Çok satan filtresi (Legacy bestSeller option)
    if (options.bestSeller) {
        query = query.eq("is_bestseller", true)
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

    const { data, error, count } = await query

    if (error) {
        console.error("Error fetching products:", error)
        return { data: [], count: 0 }
    }

    return { data: transformProducts(data as unknown as DbProduct[]), count: count || 0 }
}

// Helper to get array from fetchProducts
async function fetchProductsArray(options: ProductQueryOptions): Promise<Product[]> {
    const { data } = await fetchProducts(options)
    return data
}

export async function getProductBySlug(slug: string): Promise<Product | null> {
    const supabase = await createClient()
    
    let query = supabase
        .from("products")
        .select(DETAIL_FIELDS)
        .eq("slug", slug)
    
    // Fetch Store ID dynamically
    const storeId = await getStoreIdBySlug(siteConfig.storeSlug)
    if (storeId) {
        query = query.eq("store_id", storeId)
    }

    const { data, error } = await query.single()

    if (error || !data) {
        return null
    }

    return transformProduct(data as unknown as DbProduct)
}

/**
 * Öne çıkan ürünleri getirir
 */
export async function getFeaturedProducts(limit = 8): Promise<Product[]> {
    return fetchProductsArray({ featured: true, limit })
}

/**
 * Kategoriye göre ürünleri getirir
 */
export async function getProductsByCategory(categorySlug: string, options: { limit?: number } = {}): Promise<Product[]> {
    return fetchProductsArray({ categorySlug, limit: options.limit || 20 })
}

/**
 * İlgili ürünleri getirir (aynı kategoriden)
 */
export async function getRelatedProducts(productId: string, limit = 4): Promise<Product[]> {
    // Use internal query for ID
    const supabase = await createClient()
    const { data: currentProduct } = await supabase
        .from("products")
        .select("category:categories!products_category_id_fkey(slug)")
        .eq("id", productId)
        .single()

    // Check if category exists and has slug
    const categorySlug = (currentProduct?.category as any)?.slug

    if (!categorySlug) {
        const { data } = await fetchProducts({ limit })
        return data
    }

    // Fetch products by category, excluding current
    // We can't easily exclude ID in fetchProducts options yet.
    // So we fetch limit + 1 and filter.
    const { data: products } = await fetchProducts({ categorySlug, limit: limit + 1 })
    return products.filter(p => p.id !== productId).slice(0, limit)
}

export async function fetchCategories(options: { hide_empty?: boolean, per_page?: number } = {}) {
    const supabase = await createClient()
    const limit = options.per_page || 100
    
    const { data, error } = await supabase
        .from('categories')
        .select('id, name, slug, description, image_url, parent_id')
        .order('name', { ascending: true })
        .limit(limit)
    
    if (error) {
        console.error('Error fetching categories:', error)
        return []
    }
    
    // Transform to match expected Category type
    return (data || []).map(cat => ({
        id: cat.id,
        name: cat.name,
        slug: cat.slug,
        description: cat.description || '',
        image: cat.image_url || '/placeholder.svg',
        parentId: cat.parent_id || null,
        count: 0 // We don't have product counts here
    }))
}

// Server-side search function
export async function searchProducts(query: string, limit: number = 5): Promise<Partial<Product>[]> {
    const supabase = await createClient()

    let searchQuery = supabase
        .from("products")
        .select("id, name, slug, image_url, price, category:categories!products_category_id_fkey(name, slug)")
        .eq("is_active", true)
        .is("deleted_at", null)
        .ilike("name", `%${query}%`)
        .order("created_at", { ascending: false })
        .limit(limit)

    const storeId = await getStoreIdBySlug(siteConfig.storeSlug)
    if (storeId) {
        searchQuery = searchQuery.eq('store_id', storeId)
    }

    const { data, error } = await searchQuery

    if (error) {
        console.error("Error searching products:", error)
        return []
    }

    return (data as any[]).map(p => ({
        id: p.id,
        name: p.name,
        slug: p.slug,
        image_url: p.image_url,
        price: p.price,
        category: p.category,
        brand: p.brand
    }))
}

// Deprecated: getSearchIndex (Keep for backward compatibility if needed, but we essentially replace usage)
export async function getSearchIndex(storeSlug: string = siteConfig.storeSlug): Promise<Partial<Product>[]> {
    return [] // Return empty to disable client-side index usage
}
