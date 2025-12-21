import { createRouteHandlerClient } from '@supabase/auth-helpers-nextjs'
import { cookies } from 'next/headers'
import { NextResponse } from 'next/server'

export const dynamic = 'force-dynamic'

export async function GET(request: Request) {
  try {
    const supabase = createRouteHandlerClient({ cookies })
    
    const { data: { session } } = await supabase.auth.getSession()
    if (!session) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    // Fetch favorites and join with products
    const { data: favorites, error } = await supabase
      .from('favorites')
      .select(`
        id,
        created_at,
        product:products (
            id,
            name,
            slug,
            price,
            sale_price,
            images
        )
      `)
      .eq('user_id', session.user.id)
      .order('created_at', { ascending: false })

    if (error) throw error

    return NextResponse.json({ favorites })
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }
}

export async function POST(request: Request) {
  try {
    const supabase = createRouteHandlerClient({ cookies })
    
    const { data: { session } } = await supabase.auth.getSession()
    if (!session) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const { productId } = await request.json()
    if (!productId) {
        return NextResponse.json({ error: 'Product ID required' }, { status: 400 })
    }

    // Check if exists
    const { data: existing } = await supabase
        .from('favorites')
        .select('id')
        .eq('user_id', session.user.id)
        .eq('product_id', productId)
        .single()

    if (existing) {
        // Remove (Unlike)
        await supabase.from('favorites').delete().eq('id', existing.id)
        return NextResponse.json({ status: 'removed' })
    } else {
        // Add (Like)
        const { error } = await supabase.from('favorites').insert({
            user_id: session.user.id,
            product_id: productId
        })
        if (error) throw error
        return NextResponse.json({ status: 'added' })
    }

  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }
}
