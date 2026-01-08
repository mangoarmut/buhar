import { NextResponse } from 'next/server'
import { fetchCategories } from '@/lib/api'

export async function GET() {
    try {
        const categories = await fetchCategories({ per_page: 100 })
        return NextResponse.json(categories)
    } catch (error) {
        console.error('Error fetching categories:', error)
        return NextResponse.json([], { status: 500 })
    }
}
