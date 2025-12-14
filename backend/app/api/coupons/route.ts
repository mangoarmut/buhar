import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"

// GET - List all coupons
export async function GET(request: NextRequest) {
  const supabase = await createClient()

  const { data, error } = await supabase
    .from("coupons")
    .select("*")
    .order("created_at", { ascending: false })

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }

  return NextResponse.json(data)
}

// POST - Create new coupon
export async function POST(request: NextRequest) {
  const supabase = await createClient()
  const body = await request.json()

  // Basic validation could be done here, but DB constraints handle most
  // Ensure code is uppercase
  if (body.code) {
    body.code = body.code.toUpperCase()
  }

  const { data, error } = await supabase
    .from("coupons")
    .insert(body)
    .select()
    .single()

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }

  return NextResponse.json(data)
}
