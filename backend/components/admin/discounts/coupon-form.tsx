"use client"

import type React from "react"
import { useState, useMemo } from "react"
import { useRouter } from "next/navigation"
import { createClient } from "@/lib/supabase/client"
import type { Coupon } from "@/lib/types"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Switch } from "@/components/ui/switch"
import { ArrowLeft, Save } from "lucide-react"
import Link from "next/link"

interface CouponFormProps {
  coupon?: Coupon
}

export function CouponForm({ coupon }: CouponFormProps) {
  const router = useRouter()
  const supabase = useMemo(() => createClient(), [])
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const [formData, setFormData] = useState({
    code: coupon?.code || "",
    type: coupon?.type || "percentage",
    amount: coupon?.amount?.toString() || "",
    min_order_amount: coupon?.min_order_amount?.toString() || "0",
    max_uses: coupon?.max_uses?.toString() || "",
    expires_at: coupon?.expires_at ? new Date(coupon.expires_at).toISOString().split("T")[0] : "",
    is_active: coupon?.is_active ?? true,
  })

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setLoading(true)
    setError(null)

    const couponData = {
      code: formData.code.toUpperCase().replace(/\s/g, ""),
      type: formData.type,
      amount: Number.parseFloat(formData.amount) || 0,
      min_order_amount: Number.parseFloat(formData.min_order_amount) || 0,
      max_uses: formData.max_uses ? Number.parseInt(formData.max_uses) : null,
      expires_at: formData.expires_at ? new Date(formData.expires_at).toISOString() : null,
      is_active: formData.is_active,
    }

    try {
      if (coupon) {
        const { error: updateError } = await supabase.from("coupons").update(couponData).eq("id", coupon.id)
        if (updateError) throw updateError
      } else {
        const { error: insertError } = await supabase.from("coupons").insert(couponData)
        if (insertError) throw insertError
      }

      router.push("/dashboard/discounts")
      router.refresh()
    } catch (err: any) {
      setError(err.message || "Bir hata oluştu")
      setLoading(false)
    }
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-6 max-w-2xl">
      {error && <div className="rounded-md bg-red-50 p-3 text-sm text-red-600 border border-red-200">{error}</div>}

      <Card className="border-zinc-200 bg-white">
        <CardHeader className="border-b border-zinc-100">
          <CardTitle className="text-sm font-semibold text-zinc-900">Kupon Bilgileri</CardTitle>
        </CardHeader>
        <CardContent className="space-y-4 pt-4">
          <div className="space-y-2">
            <Label htmlFor="code" className="text-sm text-zinc-700">
              Kupon Kodu *
            </Label>
            <Input
              id="code"
              value={formData.code}
              onChange={(e) => setFormData({ ...formData, code: e.target.value.toUpperCase() })}
              placeholder="Örn: YAZ50"
              className="border-zinc-200 bg-zinc-50 text-sm focus:bg-white font-mono uppercase"
              required
            />
            <p className="text-xs text-zinc-500">Müşterilerin sepette kullanacağı kod</p>
          </div>

          <div className="grid gap-4 sm:grid-cols-2">
            <div className="space-y-2">
              <Label className="text-sm text-zinc-700">İndirim Türü *</Label>
              <Select
                value={formData.type}
                onValueChange={(value) => setFormData({ ...formData, type: value as "percentage" | "fixed" })}
              >
                <SelectTrigger className="border-zinc-200 bg-zinc-50">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="percentage">Yüzde (%)</SelectItem>
                  <SelectItem value="fixed">Sabit Tutar (₺)</SelectItem>
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-2">
              <Label htmlFor="amount" className="text-sm text-zinc-700">
                İndirim Miktarı *
              </Label>
              <Input
                id="amount"
                type="number"
                step="0.01"
                min="0"
                value={formData.amount}
                onChange={(e) => setFormData({ ...formData, amount: e.target.value })}
                placeholder={formData.type === "percentage" ? "Örn: 10" : "Örn: 50"}
                className="border-zinc-200 bg-zinc-50 text-sm focus:bg-white"
                required
              />
            </div>
          </div>

          <div className="grid gap-4 sm:grid-cols-2">
            <div className="space-y-2">
              <Label htmlFor="min_order_amount" className="text-sm text-zinc-700">
                Minimum Sipariş Tutarı (₺)
              </Label>
              <Input
                id="min_order_amount"
                type="number"
                step="0.01"
                min="0"
                value={formData.min_order_amount}
                onChange={(e) => setFormData({ ...formData, min_order_amount: e.target.value })}
                placeholder="0"
                className="border-zinc-200 bg-zinc-50 text-sm focus:bg-white"
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="max_uses" className="text-sm text-zinc-700">
                Maksimum Kullanım
              </Label>
              <Input
                id="max_uses"
                type="number"
                min="1"
                value={formData.max_uses}
                onChange={(e) => setFormData({ ...formData, max_uses: e.target.value })}
                placeholder="Sınırsız"
                className="border-zinc-200 bg-zinc-50 text-sm focus:bg-white"
              />
            </div>
          </div>

          <div className="space-y-2">
            <Label htmlFor="expires_at" className="text-sm text-zinc-700">
              Son Kullanma Tarihi
            </Label>
            <Input
              id="expires_at"
              type="date"
              value={formData.expires_at}
              onChange={(e) => setFormData({ ...formData, expires_at: e.target.value })}
              className="border-zinc-200 bg-zinc-50 text-sm focus:bg-white"
            />
            <p className="text-xs text-zinc-500">Boş bırakılırsa süresiz geçerli olur</p>
          </div>

          <div className="flex items-center justify-between rounded-md border border-zinc-200 bg-zinc-50 p-3">
            <div>
              <Label htmlFor="is_active" className="text-sm text-zinc-700">
                Aktif
              </Label>
              <p className="text-xs text-zinc-500">Kupon hemen kullanılabilir olsun</p>
            </div>
            <Switch
              id="is_active"
              checked={formData.is_active}
              onCheckedChange={(checked) => setFormData({ ...formData, is_active: checked })}
            />
          </div>
        </CardContent>
      </Card>

      {/* Preview */}
      {formData.code && formData.amount && (
        <Card className="border-zinc-200 bg-zinc-50">
          <CardContent className="pt-4">
            <p className="text-xs text-zinc-500 mb-2">Önizleme</p>
            <div className="flex items-center justify-between">
              <code className="rounded bg-white border border-zinc-200 px-3 py-2 text-sm font-mono font-semibold text-zinc-900">
                {formData.code || "KUPONKODU"}
              </code>
              <span className="text-lg font-bold text-zinc-900">
                {formData.type === "percentage" ? `%${formData.amount}` : `${formData.amount} ₺`} İndirim
              </span>
            </div>
            {Number(formData.min_order_amount) > 0 && (
              <p className="text-xs text-zinc-500 mt-2">Minimum {formData.min_order_amount} ₺ sipariş tutarı gerekli</p>
            )}
          </CardContent>
        </Card>
      )}

      {/* Actions */}
      <div className="flex items-center gap-4">
        <Button asChild variant="outline" className="border-zinc-300 text-zinc-700 bg-transparent">
          <Link href="/dashboard/discounts">
            <ArrowLeft className="mr-2 h-4 w-4" />
            Geri
          </Link>
        </Button>
        <Button type="submit" disabled={loading} className="bg-zinc-900 text-white hover:bg-zinc-800">
          <Save className="mr-2 h-4 w-4" />
          {loading ? "Kaydediliyor..." : "Kaydet"}
        </Button>
      </div>
    </form>
  )
}
