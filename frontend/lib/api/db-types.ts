// Supabase veritabanı tipleri
export interface DbCategory {
    id: string
    name: string
    slug: string
    description: string | null
    parent_id: string | null
    image_url: string | null
    is_active: boolean
    sort_order: number
    created_at: string
    updated_at: string
}

export interface DbProduct {
    id: string
    name: string
    slug: string
    sku: string
    description: string | null
    short_description: string | null
    price: number
    compare_price: number | null
    cost_price: number | null
    stock_quantity: number
    stock_status: "in_stock" | "out_of_stock" | "low_stock"
    low_stock_threshold: number
    category_id: string | null
    image_url: string | null
    gallery_urls: string[] | null
    weight: number | null
    dimensions: { length?: number; width?: number; height?: number } | null
    is_active: boolean
    is_featured: boolean
    meta_title: string | null
    meta_description: string | null
    created_at: string
    updated_at: string
}

export interface DbBrand {
    id: string
    name: string
    slug: string
    logo_url: string | null
    description: string | null
    is_active: boolean
    created_at: string
    updated_at: string
}

export interface DbProduct {
    id: string
    name: string
    slug: string
    sku: string
    description: string | null
    short_description: string | null
    price: number
    compare_price: number | null
    cost_price: number | null
    stock_quantity: number
    stock_status: "in_stock" | "out_of_stock" | "low_stock"
    low_stock_threshold: number
    category_id: string | null
    brand_id: string | null
    image_url: string | null
    gallery_urls: string[] | null
    weight: number | null
    dimensions: { length?: number; width?: number; height?: number } | null
    is_active: boolean
    is_featured: boolean
    meta_title: string | null
    meta_description: string | null
    created_at: string
    updated_at: string
    category?: DbCategory
    brand?: DbBrand
}

export interface DbProductVariant {
    id: string
    product_id: string
    name: string
    sku: string
    price: number | null
    stock_quantity: number
    stock_status: "in_stock" | "out_of_stock" | "low_stock"
    options: Record<string, string>
    image_url: string | null
    is_active: boolean
    sort_order: number
    created_at: string
    updated_at: string
}
