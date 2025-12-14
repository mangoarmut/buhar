import { createClient } from "@/lib/supabase/server"
import { CouponForm } from "@/components/admin/discounts/coupon-form"
import { notFound } from "next/navigation"

interface EditCouponPageProps {
  params: Promise<{ id: string }>
}

export default async function EditCouponPage({ params }: EditCouponPageProps) {
  const { id } = await params
  const supabase = await createClient()

  const { data: coupon } = await supabase.from("coupons").select("*").eq("id", id).single()

  if (!coupon) {
    notFound()
  }

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl font-bold tracking-tight text-zinc-900 lg:text-2xl">Kuponu Düzenle</h2>
        <p className="text-sm text-zinc-500">Kupon bilgilerini güncelleyin</p>
      </div>
      <CouponForm coupon={coupon} />
    </div>
  )
}
