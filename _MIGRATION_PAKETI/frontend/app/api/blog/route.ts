import { createClient } from '@supabase/supabase-js'
import { NextRequest, NextResponse } from 'next/server'

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

// GET: Fetch published blog posts or single post by slug
export async function GET(request: NextRequest) {
    const supabase = createClient(supabaseUrl, supabaseAnonKey)
    const searchParams = request.nextUrl.searchParams
    const slug = searchParams.get('slug')

    if (slug) {
        // Get single post and increment view count
        const { data, error } = await supabase
            .from('blog_posts')
            .select('*')
            .eq('slug', slug)
            .eq('status', 'published')
            .single()

        if (error || !data) {
            return NextResponse.json({ error: 'Post not found' }, { status: 404 })
        }

        // Increment view count (async, don't wait)
        supabase
            .from('blog_posts')
            .update({ view_count: (data.view_count || 0) + 1 })
            .eq('id', data.id)
            .then(() => { })

        // Get approved comments for this post
        const { data: comments } = await supabase
            .from('blog_comments')
            .select('*')
            .eq('post_id', data.id)
            .eq('is_approved', true)
            .order('created_at', { ascending: false })

        return NextResponse.json({ post: data, comments: comments || [] })
    }

    // Get all published posts
    const { data, error } = await supabase
        .from('blog_posts')
        .select('*')
        .eq('status', 'published')
        .order('published_at', { ascending: false })

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    return NextResponse.json(data || [])
}

// POST: Create a comment
export async function POST(request: NextRequest) {
    const supabase = createClient(supabaseUrl, supabaseAnonKey)
    const body = await request.json()
    const { post_id, customer_name, customer_email, comment, user_id } = body

    if (!post_id || !customer_name || !customer_email || !comment) {
        return NextResponse.json({ error: 'Missing required fields' }, { status: 400 })
    }

    const { data, error } = await supabase
        .from('blog_comments')
        .insert({
            post_id,
            customer_name,
            customer_email,
            comment,
            user_id: user_id || null,
            is_approved: false
        })
        .select()
        .single()

    if (error) {
        console.error('Blog comment insert error:', error)
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    // Notify admin
    try {
        await supabase.from('notifications').insert({
            title: 'Yeni Blog Yorumu',
            message: `${customer_name} tarafından yeni bir blog yorumu gönderildi.`,
            type: 'blog_comment',
            is_read: false,
            user_id: null
        })
    } catch (e) {
        console.error('Notification error:', e)
    }

    return NextResponse.json({ success: true, comment: data })
}
