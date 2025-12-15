"use client"

import { useState, useEffect } from "react"
import { Plus, Trash, Check, X, Tag } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
  DialogFooter,
} from "@/components/ui/dialog"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table"
import { Badge } from "@/components/ui/badge"
import { toast } from "sonner"

interface Coupon {
  id: string
  code: string
  description: string
  discount_type: "percentage" | "fixed_amount" | "free_shipping"
  discount_value: number
  min_purchase_amount: number | null
  start_date: string
  end_date: string | null
  usage_limit: number | null
  used_count: number
  is_active: boolean
}

export default function CouponsPage() {
  const [coupons, setCoupons] = useState<Coupon[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)

  // New Coupon Form State
  const [formData, setFormData] = useState({
    code: "",
    description: "",
    discount_type: "percentage",
    discount_value: "",
    min_purchase_amount: "",
    usage_limit: "",
    end_date: "",
  })

  useEffect(() => {
    fetchCoupons()
  }, [])

  const fetchCoupons = async () => {
    try {
      const res = await fetch("/api/coupons")
      if (res.ok) {
        const data = await res.json()
        setCoupons(data)
      }
    } catch (error) {
      toast.error("Kuponlar yüklenirken hata oluştu")
    } finally {
      setIsLoading(false)
    }
  }

  const handleDelete = async (id: string) => {
    if (!confirm("Bu kuponu silmek istediğinize emin misiniz?")) return

    try {
      const res = await fetch(`/api/coupons/${id}`, { method: "DELETE" })
      if (!res.ok) throw new Error()

      setCoupons(coupons.filter(c => c.id !== id))
      toast.success("Kupon silindi")
    } catch (error) {
      toast.error("Silme işlemi başarısız")
    }
  }

  const handleToggleActive = async (coupon: Coupon) => {
    try {
      const res = await fetch(`/api/coupons/${coupon.id}`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ is_active: !coupon.is_active }),
      })

      if (!res.ok) throw new Error()

      setCoupons(coupons.map(c => c.id === coupon.id ? { ...c, is_active: !c.is_active } : c))
      toast.success("Durum güncellendi")
    } catch (error) {
      toast.error("Güncelleme başarısız")
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()

    try {
      const payload = {
        code: formData.code.toUpperCase(),
        description: formData.description,
        discount_type: formData.discount_type,
        discount_value: Number(formData.discount_value),
        min_purchase_amount: formData.min_purchase_amount ? Number(formData.min_purchase_amount) : null,
        usage_limit: formData.usage_limit ? Number(formData.usage_limit) : null,
        end_date: formData.end_date || null,
      }

      const res = await fetch("/api/coupons", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      })

      if (!res.ok) {
        const err = await res.json()
        throw new Error(err.error || "Hata")
      }

      const newCoupon = await res.json()
      setCoupons([newCoupon, ...coupons])
      setIsDialogOpen(false)
      setFormData({
        code: "",
        description: "",
        discount_type: "percentage",
        discount_value: "",
        min_purchase_amount: "",
        usage_limit: "",
        end_date: "",
      })
      toast.success("Kupon oluşturuldu")
    } catch (error: any) {
      toast.error(error.message || "Kupon oluşturulamadı")
    }
  }

  const formatCurrency = (val: number) => new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY" }).format(val)

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h2 className="text-xl sm:text-2xl font-bold tracking-tight">Kupon Yönetimi</h2>
          <p className="text-sm text-muted-foreground">İndirim kuponları oluşturun ve yönetin.</p>
        </div>
        <Dialog open={isDialogOpen} onOpenChange={setIsDialogOpen}>
          <DialogTrigger asChild>
            <Button className="w-full sm:w-auto">
              <Plus className="mr-2 h-4 w-4" />
              Yeni Kupon
            </Button>
          </DialogTrigger>
          <DialogContent className="sm:max-w-[500px]">
            <DialogHeader>
              <DialogTitle>Yeni Kupon Oluştur</DialogTitle>
              <DialogDescription>
                Müşterileriniz için indirim kuponu tanımlayın. Kodlar otomatik büyük harfe çevrilir.
              </DialogDescription>
            </DialogHeader>
            <form onSubmit={handleSubmit} className="space-y-4 py-4">
              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label htmlFor="code">Kupon Kodu *</Label>
                  <Input
                    id="code"
                    placeholder="YAZ2024"
                    value={formData.code}
                    onChange={e => setFormData({ ...formData, code: e.target.value })}
                    required
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="type">İndirim Tipi</Label>
                  <Select
                    value={formData.discount_type}
                    onValueChange={v => setFormData({ ...formData, discount_type: v })}
                  >
                    <SelectTrigger>
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="percentage">Yüzde İndirim (%)</SelectItem>
                      <SelectItem value="fixed_amount">Sabit Tutar (TL)</SelectItem>
                      <SelectItem value="free_shipping">Ücretsiz Kargo</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
              </div>

              <div className="space-y-2">
                <Label htmlFor="description">Açıklama</Label>
                <Input
                  id="description"
                  placeholder="Yaz sezonu indirimi..."
                  value={formData.description}
                  onChange={e => setFormData({ ...formData, description: e.target.value })}
                />
              </div>

              {formData.discount_type !== 'free_shipping' && (
                <div className="space-y-2">
                  <Label htmlFor="value">İndirim Değeri {formData.discount_type === 'percentage' ? '(%)' : '(TL)'} *</Label>
                  <Input
                    id="value"
                    type="number"
                    min="0"
                    placeholder="10"
                    value={formData.discount_value}
                    onChange={e => setFormData({ ...formData, discount_value: e.target.value })}
                    required
                  />
                </div>
              )}

              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label htmlFor="min">Alt Limit (Opsiyonel)</Label>
                  <Input
                    id="min"
                    type="number"
                    min="0"
                    placeholder="300"
                    value={formData.min_purchase_amount}
                    onChange={e => setFormData({ ...formData, min_purchase_amount: e.target.value })}
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="limit">Kullanım Limiti</Label>
                  <Input
                    id="limit"
                    type="number"
                    min="1"
                    placeholder="100"
                    value={formData.usage_limit}
                    onChange={e => setFormData({ ...formData, usage_limit: e.target.value })}
                  />
                </div>
              </div>

              <div className="space-y-2">
                <Label htmlFor="end_date">Son Kullanma Tarihi</Label>
                <Input
                  id="end_date"
                  type="datetime-local"
                  value={formData.end_date}
                  onChange={e => setFormData({ ...formData, end_date: e.target.value })}
                />
              </div>

              <DialogFooter>
                <Button type="submit">Oluştur</Button>
              </DialogFooter>
            </form>
          </DialogContent>
        </Dialog>
      </div>

      {/* Mobile Cards View */}
      <div className="md:hidden space-y-3">
        {isLoading ? (
          <div className="text-center py-8 text-muted-foreground">Yükleniyor...</div>
        ) : coupons.length === 0 ? (
          <Card>
            <CardContent className="text-center py-8 text-muted-foreground">
              <Tag className="h-12 w-12 mx-auto mb-4 opacity-50" />
              <p>Henüz kupon oluşturulmamış.</p>
            </CardContent>
          </Card>
        ) : (
          coupons.map((coupon) => (
            <Card key={coupon.id}>
              <CardContent className="p-4">
                <div className="flex items-start justify-between mb-3">
                  <div>
                    <span className="font-mono font-bold text-primary">{coupon.code}</span>
                    <p className="text-xs text-muted-foreground mt-0.5">{coupon.description}</p>
                  </div>
                  <Badge
                    variant={coupon.is_active ? "default" : "secondary"}
                    className="cursor-pointer"
                    onClick={() => handleToggleActive(coupon)}
                  >
                    {coupon.is_active ? "Aktif" : "Pasif"}
                  </Badge>
                </div>
                <div className="flex items-center justify-between text-sm">
                  <div className="space-y-1">
                    <p className="text-muted-foreground">
                      {coupon.discount_type === 'percentage' && `%${coupon.discount_value}`}
                      {coupon.discount_type === 'fixed_amount' && formatCurrency(coupon.discount_value)}
                      {coupon.discount_type === 'free_shipping' && 'Ücretsiz Kargo'}
                    </p>
                    <p className="text-xs text-muted-foreground">
                      Kullanım: {coupon.used_count} / {coupon.usage_limit || '∞'}
                    </p>
                  </div>
                  <Button variant="ghost" size="icon" onClick={() => handleDelete(coupon.id)}>
                    <Trash className="h-4 w-4 text-red-500" />
                  </Button>
                </div>
              </CardContent>
            </Card>
          ))
        )}
      </div>

      {/* Desktop Table */}
      <Card className="hidden md:block">
        <CardContent className="p-0">
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Kod</TableHead>
                <TableHead>Tip</TableHead>
                <TableHead>Değer</TableHead>
                <TableHead>Kullanım</TableHead>
                <TableHead>Durum</TableHead>
                <TableHead className="text-right">İşlemler</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {coupons.length === 0 ? (
                <TableRow>
                  <TableCell colSpan={6} className="text-center py-8 text-muted-foreground">
                    Henüz kupon oluşturulmamış.
                  </TableCell>
                </TableRow>
              ) : (
                coupons.map((coupon) => (
                  <TableRow key={coupon.id}>
                    <TableCell className="font-mono font-bold">
                      <div className="flex flex-col">
                        <span>{coupon.code}</span>
                        <span className="text-xs text-muted-foreground font-sans">{coupon.description}</span>
                      </div>
                    </TableCell>
                    <TableCell>
                      {coupon.discount_type === 'percentage' && 'Yüzde'}
                      {coupon.discount_type === 'fixed_amount' && 'Sabit Tutar'}
                      {coupon.discount_type === 'free_shipping' && 'Ücretsiz Kargo'}
                    </TableCell>
                    <TableCell>
                      {coupon.discount_type === 'percentage' && `%${coupon.discount_value}`}
                      {coupon.discount_type === 'fixed_amount' && formatCurrency(coupon.discount_value)}
                      {coupon.discount_type === 'free_shipping' && '-'}
                    </TableCell>
                    <TableCell>
                      {coupon.used_count} / {coupon.usage_limit || '∞'}
                    </TableCell>
                    <TableCell>
                      <Badge variant={coupon.is_active ? "default" : "secondary"} className="cursor-pointer" onClick={() => handleToggleActive(coupon)}>
                        {coupon.is_active ? "Aktif" : "Pasif"}
                      </Badge>
                    </TableCell>
                    <TableCell className="text-right">
                      <Button variant="ghost" size="icon" onClick={() => handleDelete(coupon.id)}>
                        <Trash className="h-4 w-4 text-red-500" />
                      </Button>
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
        </CardContent>
      </Card>
    </div>
  )
}
