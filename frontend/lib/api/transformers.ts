// Supabase → Hallowen Product/Category Dönüşümleri
import type { DbProduct, DbCategory } from "./db-types"
import type { Product, Category } from "../data"

/**
 * Check if product is new (created within last 30 days)
 */
function isNewProduct(dateCreated: string): boolean {
    const createdDate = new Date(dateCreated)
    const thirtyDaysAgo = new Date()
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30)
    return createdDate > thirtyDaysAgo
}

/**
 * Supabase ürününü Hallowen Product tipine dönüştürür
 */
export function transformProduct(dbProduct: DbProduct): Product {
    return {
        id: dbProduct.id,
        slug: dbProduct.slug || dbProduct.id,
        name: dbProduct.name,
        description: dbProduct.short_description || "",
        fullDescription: dbProduct.description || "",
        price: dbProduct.price,
        originalPrice: dbProduct.compare_price || undefined,
        category: dbProduct.category?.slug || "uncategorized",
        image: dbProduct.image_url || "/placeholder.jpg",
        brand: dbProduct.brand ? {
            name: dbProduct.brand.name || '',
            slug: dbProduct.brand.slug || ''
        } : undefined,
        inStock: (dbProduct.stock_quantity || 0) > 0,
        rating: 0,
        reviewCount: 0,
        isNew: isNewProduct(dbProduct.created_at),
        isBestSeller: dbProduct.is_featured,
        specifications: dbProduct.product_attributes?.map((pa: any) => ({
            name: pa.attribute_values?.attributes?.name,
            value: pa.attribute_values?.value,
            code: pa.attribute_values?.attributes?.code
        })).filter((s: any) => s.name && s.value) || [],
        variants: dbProduct.variants?.map(v => ({
            id: v.id,
            name: v.name,
            sku: v.sku,
            price: v.price || undefined,
            stock: v.stock_quantity,
            options: v.options
        })),
        productType: dbProduct.product_type || 'standard'
    }
}

/**
 * Supabase kategorisini Hallowen Category tipine dönüştürür
 */
export function transformCategory(dbCategory: DbCategory, productCount?: number): Category {
    return {
        id: dbCategory.id,
        name: dbCategory.name,
        slug: dbCategory.slug,
        description: dbCategory.description || "",
        image: dbCategory.image_url || "/placeholder-category.jpg",
        productCount: productCount || 0,
        parentId: dbCategory.parent_id,
    }
}

/**
 * Birden fazla ürünü dönüştür
 */
export function transformProducts(dbProducts: DbProduct[]): Product[] {
    return dbProducts.map(transformProduct)
}

/**
 * Birden fazla kategoriyi dönüştür
 */
export function transformCategories(dbCategories: DbCategory[], productCounts?: Record<string, number>): Category[] {
    return dbCategories.map(cat => transformCategory(cat, productCounts?.[cat.id] || 0))
}
