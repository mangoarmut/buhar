import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"

export async function POST(request: NextRequest) {
  try {
    const supabase = await createClient()
    const products = await request.json()

    if (!Array.isArray(products)) {
      return NextResponse.json({ error: "Invalid data format - expected array" }, { status: 400 })
    }

    let importedCount = 0

    for (const product of products) {
      // Remove system fields
      const { id, created_at, updated_at, category, variants, ...productData } = product

      // Insert product
      const { data: newProduct, error: productError } = await supabase
        .from("products")
        .insert({
          ...productData,
          sku: `${productData.sku}_import_${Date.now()}`, // Unique SKU
        })
        .select("id")
        .single()

      if (productError) {
        console.error("Product import error:", productError)
        continue
      }

      // Insert variants if exist
      if (variants && Array.isArray(variants) && variants.length > 0) {
        const variantsToInsert = variants.map((v: any) => ({
          product_id: newProduct.id,
          name: v.name,
          sku: `${v.sku}_import_${Date.now()}`,
          price: v.price,
          stock_quantity: v.stock_quantity || 0,
          options: v.options,
        }))

        await supabase.from("product_variants").insert(variantsToInsert)
      }

      importedCount++
    }

    return NextResponse.json({ 
      success: true, 
      count: importedCount,
      message: `${importedCount} ürün başarıyla içe aktarıldı`
    })
  } catch (error) {
    console.error("Import products error:", error)
    return NextResponse.json({ error: "Import failed" }, { status: 500 })
  }
}
