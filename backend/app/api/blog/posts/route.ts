import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"

// GET - List all blog posts (with optional filters)
export async function GET(request: NextRequest) {
    const supabase = await createClient()
    const searchParams = request.nextUrl.searchParams
    const status = searchParams.get('status')
    const slug = searchParams.get('slug')

    let query = supabase
        .from("blog_posts")
        .select("*")
        .order("created_at", { ascending: false })

    if (status) {
        query = query.eq('status', status)
    }

    if (slug) {
        query = query.eq('slug', slug).single()
        const { data, error } = await query
        if (error) {
            return NextResponse.json({ error: error.message }, { status: 500 })
        }
        return NextResponse.json(data)
    }

    const { data, error } = await query

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    return NextResponse.json(data)
}

// POST - Create new blog post
export async function POST(request: NextRequest) {
    const supabase = await createClient()
    const body = await request.json()

    // Generate slug from title if not provided
    if (!body.slug && body.title) {
        body.slug = body.title
            .toLowerCase()
            .replace(/[^a-z0-9\s-ğüşıöç]/g, '')
            .replace(/ğ/g, 'g')
            .replace(/ü/g, 'u')
            .replace(/ş/g, 's')
            .replace(/ı/g, 'i')
            .replace(/ö/g, 'o')
            .replace(/ç/g, 'c')
            .replace(/\s+/g, '-')
            .replace(/-+/g, '-')
            .trim()
    }

    // Set published_at if publishing
    if (body.status === 'published' && !body.published_at) {
        body.published_at = new Date().toISOString()
    }

    const { data, error } = await supabase
        .from("blog_posts")
        .insert(body)
        .select()
        .single()

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    return NextResponse.json(data)
}

// PUT - Update blog post
export async function PUT(request: NextRequest) {
    const supabase = await createClient()
    const body = await request.json()
    const { id, ...updates } = body

    if (!id) {
        return NextResponse.json({ error: 'Post ID is required' }, { status: 400 })
    }

    // Set published_at when first publishing
    if (updates.status === 'published') {
        const { data: existing } = await supabase
            .from("blog_posts")
            .select("published_at")
            .eq('id', id)
            .single()

        if (!existing?.published_at) {
            updates.published_at = new Date().toISOString()
        }
    }

    updates.updated_at = new Date().toISOString()

    const { data, error } = await supabase
        .from("blog_posts")
        .update(updates)
        .eq('id', id)
        .select()
        .single()

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    return NextResponse.json(data)
}

// DELETE - Delete blog post
export async function DELETE(request: NextRequest) {
    const supabase = await createClient()
    const searchParams = request.nextUrl.searchParams
    const id = searchParams.get('id')

    if (!id) {
        return NextResponse.json({ error: 'Post ID is required' }, { status: 400 })
    }

    const { error } = await supabase
        .from("blog_posts")
        .delete()
        .eq('id', id)

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    return NextResponse.json({ success: true })
}
