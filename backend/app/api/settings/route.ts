import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"

// GET - Tüm ayarları getir
export async function GET() {
  const supabase = await createClient()

  const { data, error } = await supabase
    .from("settings")
    .select("*")
    .order("category", { ascending: true })

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }

  // Key-value map olarak dönüştür
  const settingsMap = data.reduce((acc, setting) => {
    // Array değerleri (bank_accounts gibi) olduğu gibi bırak
    if (Array.isArray(setting.value)) {
      acc[setting.key] = setting.value
    } else {
      acc[setting.key] = setting.value
    }
    return acc
  }, {} as Record<string, any>)

  return NextResponse.json(settingsMap)
}

// PUT - Ayar güncelle
export async function PUT(request: NextRequest) {
  const supabase = await createClient()
  const body = await request.json()

  const { key, value } = body

  if (!key || value === undefined) {
    return NextResponse.json(
      { error: "Key ve value gerekli" },
      { status: 400 }
    )
  }

  const { data, error } = await supabase
    .from("settings")
    .update({ value, updated_at: new Date().toISOString() })
    .eq("key", key)
    .select()
    .single()

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }

  return NextResponse.json(data)
}
