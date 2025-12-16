import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"

// GET - List all blog comments (with optional filters)
export async function GET(request: NextRequest) {
    const supabase = await createClient()
    const searchParams = request.nextUrl.searchParams
    const postId = searchParams.get('post_id')
    const isApproved = searchParams.get('is_approved')

    let query = supabase
        .from("blog_comments")
        .select(`
            *,
            blog_posts:post_id (title, slug)
        `)
        .order("created_at", { ascending: false })

    if (postId) {
        query = query.eq('post_id', postId)
    }

    if (isApproved !== null && isApproved !== '') {
        query = query.eq('is_approved', isApproved === 'true')
    }

    const { data, error } = await query

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    return NextResponse.json(Array.isArray(data) ? data : [])
}

// PUT - Update comment (approve, reject, reply)
export async function PUT(request: NextRequest) {
    const supabase = await createClient()
    const body = await request.json()
    const { id, ...updates } = body

    if (!id) {
        return NextResponse.json({ error: 'Comment ID is required' }, { status: 400 })
    }

    // Get current comment to check for user notification
    const { data: currentComment } = await supabase
        .from("blog_comments")
        .select("*, blog_posts:post_id (title)")
        .eq('id', id)
        .single()

    // If admin is replying, add replied_at timestamp
    if (updates.admin_reply !== undefined) {
        updates.replied_at = updates.admin_reply ? new Date().toISOString() : null
    }

    const { data, error } = await supabase
        .from("blog_comments")
        .update(updates)
        .eq('id', id)
        .select()
        .single()

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    // If comment is being approved, notify the user
    if (updates.is_approved === true && currentComment && currentComment.user_id) {
        try {
            const postTitle = currentComment.blog_posts?.title || 'Blog yazısı'
            await supabase.from('notifications').insert({
                title: 'Yorumunuz Yayınlandı! 🎉',
                message: `"${postTitle}" yazısına yaptığınız yorum onaylandı ve yayınlandı.`,
                type: 'blog_comment_approved',
                is_read: false,
                user_id: currentComment.user_id
            })
        } catch (notifError) {
            console.error('Failed to create user notification:', notifError)
        }
    }

    return NextResponse.json(data)
}

// DELETE - Delete comment
export async function DELETE(request: NextRequest) {
    const supabase = await createClient()
    const searchParams = request.nextUrl.searchParams
    const id = searchParams.get('id')

    if (!id) {
        return NextResponse.json({ error: 'Comment ID is required' }, { status: 400 })
    }

    const { error } = await supabase
        .from("blog_comments")
        .delete()
        .eq('id', id)

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    return NextResponse.json({ success: true })
}
