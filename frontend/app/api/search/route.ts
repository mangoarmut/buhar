import { NextResponse } from 'next/server'
import { searchProducts } from '@/lib/api/products'

export const dynamic = 'force-dynamic'

export async function GET(request: Request) {
    const { searchParams } = new URL(request.url)
    const query = searchParams.get('q')

    if (!query || query.length < 2) {
        return NextResponse.json([])
    }

    try {
        const results = await searchProducts(query)
        return NextResponse.json(results)
    } catch (error) {
        console.error('Search API Error:', error)
        return NextResponse.json([], { status: 500 })
    }
}
