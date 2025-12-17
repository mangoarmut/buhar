// API Functions - Unified exports for Supabase data
// These functions fetch from Supabase and return Hallowen types

// Re-export from Supabase API modules
export {
    getProducts as fetchProducts,
    getProductBySlug as fetchProduct,
    getFeaturedProducts as fetchFeaturedProducts,
    getProductsByCategory as fetchProductsByCategory,
    getRelatedProducts,
    getSearchIndex,
} from './api/products'

export {
    getCategories as fetchCategories,
    getCategoryBySlug as fetchCategory,
} from './api/categories'

export { getBrands } from './api/brands'

// Re-export types
export type { Product, Category, Order, Customer, Coupon } from './data'
