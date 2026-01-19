import { NextResponse } from 'next/server'
import { getSearchIndex } from '@/lib/api/products'

export const dynamic = 'force-dynamic'

export async function GET() {
    try {
        const index = await getSearchIndex()
        return NextResponse.json(index)
    } catch (error) {
        console.error('Error fetching search index:', error)
        return NextResponse.json([], { status: 500 })
    }
}
