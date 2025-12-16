import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"

// GET - List all reviews with optional filters
export async function GET(request: NextRequest) {
    const supabase = await createClient()
    const searchParams = request.nextUrl.searchParams
    const productId = searchParams.get('product_id')
    const isApproved = searchParams.get('is_approved')

    let query = supabase
        .from("product_reviews")
        .select(`
            *,
            products:product_id (name, slug)
        `)
        .order("created_at", { ascending: false })

    if (productId) {
        query = query.eq('product_id', productId)
    }

    if (isApproved !== null && isApproved !== '') {
        query = query.eq('is_approved', isApproved === 'true')
    }

    const { data, error } = await query

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    return NextResponse.json(data)
}

// PUT - Update review (approve, reject, reply)
export async function PUT(request: NextRequest) {
    const supabase = await createClient()
    const body = await request.json()
    const { id, ...updates } = body

    if (!id) {
        return NextResponse.json({ error: 'Review ID is required' }, { status: 400 })
    }

    // Get the current review to check if it's being approved
    const { data: currentReview } = await supabase
        .from("product_reviews")
        .select("*, products:product_id (name)")
        .eq('id', id)
        .single()

    // If admin is replying, add replied_at timestamp
    if (updates.admin_reply !== undefined) {
        updates.replied_at = updates.admin_reply ? new Date().toISOString() : null
    }

    updates.updated_at = new Date().toISOString()

    const { data, error } = await supabase
        .from("product_reviews")
        .update(updates)
        .eq('id', id)
        .select()
        .single()

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    // If review is being approved, notify the user
    if (updates.is_approved === true && currentReview && currentReview.user_id) {
        try {
            const productName = currentReview.products?.name || 'Ürün'
            await supabase.from('notifications').insert({
                title: 'Yorumunuz Yayınlandı! 🎉',
                message: `"${productName}" ürününe yaptığınız değerlendirme onaylandı ve yayınlandı.`,
                type: 'review_approved',
                is_read: false,
                user_id: currentReview.user_id
            })
        } catch (notifError) {
            console.error('Failed to create user notification:', notifError)
        }
    }

    return NextResponse.json(data)
}

// DELETE - Delete a review
export async function DELETE(request: NextRequest) {
    const supabase = await createClient()
    const searchParams = request.nextUrl.searchParams
    const id = searchParams.get('id')

    if (!id) {
        return NextResponse.json({ error: 'Review ID is required' }, { status: 400 })
    }

    const { error } = await supabase
        .from("product_reviews")
        .delete()
        .eq('id', id)

    if (error) {
        return NextResponse.json({ error: error.message }, { status: 500 })
    }

    return NextResponse.json({ success: true })
}
