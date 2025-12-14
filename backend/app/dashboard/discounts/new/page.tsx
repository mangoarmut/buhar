import { CouponForm } from "@/components/admin/discounts/coupon-form"

export default async function NewCouponPage() {
  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl font-bold tracking-tight text-zinc-900 lg:text-2xl">Yeni Kupon Oluştur</h2>
        <p className="text-sm text-zinc-500">Müşterileriniz için indirim kuponu oluşturun</p>
      </div>
      <CouponForm />
    </div>
  )
}
