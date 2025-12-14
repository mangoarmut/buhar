import { NextRequest, NextResponse } from 'next/server'
import { fetchProducts } from '@/lib/api'

export async function GET(request: NextRequest) {
    try {
        const searchParams = request.nextUrl.searchParams
        const page = parseInt(searchParams.get('page') || '1')
        const per_page = parseInt(searchParams.get('per_page') || '12')

        const products = await fetchProducts({ page, per_page })

        return NextResponse.json({
            products,
            page,
            per_page,
            hasMore: products.length === per_page
        })
    } catch (error) {
        console.error('Error fetching products:', error)
        return NextResponse.json({ products: [], page: 1, per_page: 12, hasMore: false }, { status: 500 })
    }
}
