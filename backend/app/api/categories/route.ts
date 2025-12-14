import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"

// GET - List all categories
export async function GET() {
  try {
    const supabase = await createClient()
    
    const { data, error } = await supabase
      .from("categories")
      .select("*")
      .order("sort_order")
      .order("name")
    
    if (error) {
      console.error("Categories fetch error:", error)
      return NextResponse.json({ error: error.message }, { status: 500 })
    }
    
    return NextResponse.json(data)
  } catch (err: any) {
    console.error("Unhandled error:", err)
    return NextResponse.json({ error: err.message }, { status: 500 })
  }
}

// POST - Create new category
export async function POST(request: NextRequest) {
  try {
    const supabase = await createClient()
    const body = await request.json()
    
    const slug = body.name
      .toLowerCase()
      .replace(/ğ/g, "g")
      .replace(/ü/g, "u")
      .replace(/ş/g, "s")
      .replace(/ı/g, "i")
      .replace(/ö/g, "o")
      .replace(/ç/g, "c")
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "")
    
    const { data, error } = await supabase
      .from("categories")
      .insert({
        name: body.name,
        slug,
        description: body.description || null,
        parent_id: body.parent_id || null,
        image_url: body.image_url || null,
        is_active: body.is_active ?? true,
        sort_order: body.sort_order || 0,
      })
      .select()
      .single()
    
    if (error) {
      console.error("Category insert error:", error)
      return NextResponse.json({ error: error.message }, { status: 500 })
    }
    
    return NextResponse.json(data)
  } catch (err: any) {
    console.error("Unhandled error:", err)
    return NextResponse.json({ error: err.message }, { status: 500 })
  }
}
