import { NextRequest, NextResponse } from 'next/server'
import { createClient } from '@supabase/supabase-js'

// GET: Fetch approved reviews for a product
export async function GET(request: NextRequest) {
    const supabase = createClient(
        process.env.NEXT_PUBLIC_SUPABASE_URL!,
        process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
    )
    try {
        const searchParams = request.nextUrl.searchParams
        const productId = searchParams.get('product_id')

        if (!productId) {
            return NextResponse.json({ error: 'product_id is required' }, { status: 400 })
        }

        const { data: reviews, error } = await supabase
            .from('product_reviews')
            .select('*')
            .eq('product_id', productId)
            .eq('is_approved', true)
            .order('created_at', { ascending: false })

        if (error) throw error

        // Calculate rating statistics
        const totalReviews = reviews?.length || 0
        const averageRating = totalReviews > 0
            ? reviews!.reduce((sum, r) => sum + r.rating, 0) / totalReviews
            : 0

        // Rating distribution (1-5 stars)
        const distribution = { 1: 0, 2: 0, 3: 0, 4: 0, 5: 0 }
        reviews?.forEach(r => {
            distribution[r.rating as keyof typeof distribution]++
        })

        return NextResponse.json({
            reviews: reviews || [],
            stats: {
                totalReviews,
                averageRating: Math.round(averageRating * 10) / 10,
                distribution
            }
        })
    } catch (error) {
        console.error('Error fetching reviews:', error)
        return NextResponse.json({ reviews: [], stats: { totalReviews: 0, averageRating: 0, distribution: { 1: 0, 2: 0, 3: 0, 4: 0, 5: 0 } } }, { status: 500 })
    }
}

// POST: Create a new review
export async function POST(request: NextRequest) {
    const supabase = createClient(
        process.env.NEXT_PUBLIC_SUPABASE_URL!,
        process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
    )
    try {
        const body = await request.json()
        const { product_id, customer_name, customer_email, rating, title, comment, user_id, store_id } = body

        // Validation
        if (!product_id || !customer_name || !rating || !comment) {
            return NextResponse.json({ error: 'Missing required fields' }, { status: 400 })
        }

        if (rating < 1 || rating > 5) {
            return NextResponse.json({ error: 'Rating must be between 1 and 5' }, { status: 400 })
        }

        // Use 'reviews' table instead of 'product_reviews'
        const { data, error } = await supabase
            .from('reviews')
            .insert({
                store_id: store_id || null, // Optional if global, but recommended
                product_id,
                customer_name,
                customer_email,
                rating,
                title: title || null,
                comment,
                user_id: user_id || null,
                status: 'pending', // Use status enum instead of is_approved
                is_featured: false
            })
            .select()
            .single()

        if (error) {
            console.error('Supabase insert error (reviews):', error)
            throw error
        }

        // Create notification
        try {
            await supabase.from('notifications').insert({
                store_id: store_id || null, // Store specific notification
                title: 'Yeni Yorum Bekliyor',
                message: `${customer_name} tarafından ${rating} yıldızlı yeni bir yorum gönderildi.`,
                type: 'review',
                is_read: false,
                user_id: null // null = admin notification
            })
        } catch (notifError) {
            console.error('Failed to create notification:', notifError)
        }

        return NextResponse.json({ success: true, review: data })
    } catch (error: any) {
        console.error('Error creating review:', error)
        return NextResponse.json({ error: error?.message || 'Failed to create review', details: error }, { status: 500 })
    }
}
