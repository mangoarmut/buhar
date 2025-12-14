import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"

// PUT - Update attribute
export async function PUT(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  try {
    const supabase = await createClient()
    const { id } = await params
    const body = await request.json()
    
    console.log("=== UPDATE ATTRIBUTE ===")
    console.log("ID:", id)
    console.log("Body:", JSON.stringify(body, null, 2))
    
    // Get current attribute to compare
    const { data: current, error: fetchError } = await supabase
      .from("product_attributes")
      .select("slug, name")
      .eq("id", id)
      .single()
    
    if (fetchError) {
      console.error("Fetch error:", fetchError)
      return NextResponse.json({ error: fetchError.message }, { status: 500 })
    }
    
    console.log("Current:", current)
    
    // Build update object with only defined values
    const updateData: Record<string, any> = {}
    if (body.name !== undefined) updateData.name = body.name
    // Only update slug if name changed
    if (body.name && body.name !== current.name) {
      updateData.slug = body.slug || body.name
        .toLowerCase()
        .replace(/ğ/g, 'g')
        .replace(/ü/g, 'u')
        .replace(/ş/g, 's')
        .replace(/ı/g, 'i')
        .replace(/ö/g, 'o')
        .replace(/ç/g, 'c')
        .replace(/[^a-z0-9]+/g, '-')
        .replace(/(^-|-$)/g, '')
    }
    if (body.display_type !== undefined) updateData.display_type = body.display_type
    if (body.predefined_values !== undefined) updateData.predefined_values = body.predefined_values
    if (body.category_ids !== undefined) updateData.category_ids = body.category_ids
    // Note: sort_order and is_active require migration to be run first
    
    console.log("Update data:", JSON.stringify(updateData, null, 2))
    
    const { data, error } = await supabase
      .from("product_attributes")
      .update(updateData)
      .eq("id", id)
      .select()
      .single()
    
    if (error) {
      console.error("Attribute update error:", error)
      return NextResponse.json({ error: error.message }, { status: 500 })
    }
    
    console.log("Success:", data)
    return NextResponse.json(data)
  } catch (err: any) {
    console.error("=== UNHANDLED ERROR ===", err)
    return NextResponse.json({ error: err.message || "Internal server error" }, { status: 500 })
  }
}

// DELETE - Delete attribute
export async function DELETE(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const supabase = await createClient()
  const { id } = await params
  
  const { error } = await supabase
    .from("product_attributes")
    .delete()
    .eq("id", id)
  
  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }
  
  return NextResponse.json({ success: true })
}
