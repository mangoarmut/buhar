import { createClient } from "@/lib/supabase/server"
import { NextRequest, NextResponse } from "next/server"
import { OrderShippedEmail } from "@/components/emails/order-shipped"

// Lazy Resend initialization to avoid build errors
function getResendClient() {
  if (!process.env.RESEND_API_KEY) {
    return null
  }
  // Dynamic import at runtime only
  const { Resend } = require("resend")
  return new Resend(process.env.RESEND_API_KEY)
}

export async function PUT(
  request: NextRequest,
  { params }: { params: Promise<{ id: string }> } // params is now a Promise in Next.js 15+
) {
  try {
    const { id } = await params
    const body = await request.json()
    const { status } = body

    if (!status) {
      return NextResponse.json({ error: "Status required" }, { status: 400 })
    }

    const supabase = await createClient()

    // 1. Siparişi güncelle
    const { data: order, error } = await supabase
      .from("orders")
      .update({ status })
      .eq("id", id)
      .select()
      .single()

    if (error) {
      return NextResponse.json({ error: error.message }, { status: 500 })
    }

    // 2. Kargoya verildiyse e-posta gönder
    if (status === "shipped" && order.customer_email) {
      const resend = getResendClient()
      if (resend) {
        try {
          await resend.emails.send({
            from: 'HLWLikit <noreply@hlwlikit.com>',
            to: [order.customer_email],
            subject: `Siparişiniz Kargoya Verildi! 🚚`,
            react: OrderShippedEmail({
              customerName: order.customer_name || "Müşteri",
              orderNumber: order.order_number,
              trackingNumber: "", // Takip numarası entegrasyonu yapılınca burası güncellenecek
              carrier: "Yurtiçi Kargo" // Varsayılan veya dinamik
            }),
          })
        } catch (emailError) {
          console.error("Order shipped email error:", emailError)
        }
      }
    }

    return NextResponse.json(order)
  } catch (error) {
    return NextResponse.json({ error: "Internal Server Error" }, { status: 500 })
  }
}
