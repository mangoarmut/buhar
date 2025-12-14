import { createClient } from "@/lib/supabase/server"
import { NextResponse } from "next/server"

export async function GET() {
  try {
    const supabase = await createClient()
    
    const { data: products, error } = await supabase
      .from("products")
      .select(`
        *,
        category:categories(id, name, slug),
        variants:product_variants(*)
      `)
      .order("created_at", { ascending: false })

    if (error) throw error

    return new NextResponse(JSON.stringify(products, null, 2), {
      headers: {
        "Content-Type": "application/json",
        "Content-Disposition": `attachment; filename="products_${new Date().toISOString().split('T')[0]}.json"`,
      },
    })
  } catch (error) {
    console.error("Export products error:", error)
    return NextResponse.json({ error: "Export failed" }, { status: 500 })
  }
}
