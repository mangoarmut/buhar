import { NextRequest, NextResponse } from 'next/server'
import { fetchProducts } from '@/lib/api'

export async function GET(request: NextRequest) {
    try {
        const searchParams = request.nextUrl.searchParams
        const page = parseInt(searchParams.get('page') || '1')
        const per_page = parseInt(searchParams.get('per_page') || '12')
        const categorySlug = searchParams.get('kategori') || undefined
        const brandSlug = searchParams.get('marka') || undefined
        const search = searchParams.get('q') || undefined
        const minPrice = searchParams.get('min') ? parseInt(searchParams.get('min')!) : undefined
        const maxPrice = searchParams.get('max') ? parseInt(searchParams.get('max')!) : undefined
        const inStock = searchParams.get('stok') === '1'
        const sort = (searchParams.get('sirala') || 'default') as 'price-asc' | 'price-desc' | 'name' | 'newest' | 'default'

        const { data: products } = await fetchProducts({
            page,
            per_page,
            categorySlug,
            brandSlug,
            search,
            minPrice,
            maxPrice,
            inStock,
            sort
        })

        return NextResponse.json({
            products,
            page,
            per_page,
            hasMore: products.length === per_page,
            filters: { categorySlug, brandSlug, search, minPrice, maxPrice, inStock, sort }
        })

    } catch (error: any) {
        console.error('Error fetching products:', error)
        return NextResponse.json({
            products: [],
            error: error.message || String(error),
            details: error
        }, { status: 500 })
    }
}
