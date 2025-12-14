import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"

// GET - List all attributes
export async function GET() {
  const supabase = await createClient()
  
  const { data, error } = await supabase
    .from("product_attributes")
    .select("*")
    .order("sort_order")
  
  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }
  
  return NextResponse.json(data)
}

// POST - Create new attribute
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
    
    // Only include fields that definitely exist in the table
    const insertData: Record<string, any> = {
      name: body.name,
      slug,
      display_type: body.display_type || "dropdown",
      predefined_values: body.predefined_values || [],
    }
    
    const { data, error } = await supabase
      .from("product_attributes")
      .insert(insertData)
      .select()
      .single()
    
    if (error) {
      console.error("Insert attribute error:", error)
      return NextResponse.json({ error: error.message }, { status: 500 })
    }
    
    return NextResponse.json(data)
  } catch (err: any) {
    console.error("Unhandled POST error:", err)
    return NextResponse.json({ error: err.message }, { status: 500 })
  }
}
