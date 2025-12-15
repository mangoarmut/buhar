"use client"

import { useEffect, useState } from "react"
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Button } from "@/components/ui/button"
import { Textarea } from "@/components/ui/textarea"
import { Switch } from "@/components/ui/switch"
import { Label } from "@/components/ui/label"
import { Separator } from "@/components/ui/separator"
import { Save, Loader2, Truck, CreditCard, Store, Plus, Trash2, Shield, Download, Upload } from "lucide-react"
import { toast } from "sonner"

interface BankAccount {
  bank: string
  iban: string
  name: string
}

interface SettingsData {
  shipping_free_limit: { amount: number }
  shipping_default_fee: { amount: number }
  cod_extra_fee: { amount: number }
  delivery_options: {
    courier: { enabled: boolean; label: string }
    store_pickup: { enabled: boolean; label: string }
  }
  bank_accounts: BankAccount[]
  payment_methods: {
    transfer: { enabled: boolean; label: string }
    door: { enabled: boolean; label: string }
  }
  store_info: {
    name: string
    email: string
    phone: string
    address: string
    city: string
    working_hours: string
  }
  store_policies: {
    members_only_order: boolean
    members_only_cart: boolean
    age_verification: boolean
    guest_checkout: boolean
    min_order_amount: number
    max_cart_items: number
    low_stock_threshold: number
  }
}

export default function SettingsPage() {
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [settings, setSettings] = useState<Partial<SettingsData>>({})

  useEffect(() => {
    fetchSettings()
  }, [])

  const fetchSettings = async () => {
    try {
      const res = await fetch("/api/settings")
      const data = await res.json()
      setSettings(data)
    } catch (error) {
      toast.error("Ayarlar yüklenemedi")
    } finally {
      setLoading(false)
    }
  }

  const saveSetting = async (key: string, value: any) => {
    setSaving(true)
    try {
      const res = await fetch("/api/settings", {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ key, value }),
      })
      if (!res.ok) throw new Error()
      toast.success("Ayar kaydedildi")
    } catch {
      toast.error("Kaydetme hatası")
    } finally {
      setSaving(false)
    }
  }

  const updateSetting = (key: keyof SettingsData, value: any) => {
    setSettings((prev) => ({ ...prev, [key]: value }))
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <Loader2 className="h-8 w-8 animate-spin text-muted-foreground" />
      </div>
    )
  }

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-xl sm:text-2xl font-bold tracking-tight">Mağaza Ayarları</h2>
        <p className="text-sm text-muted-foreground">Kargo, ödeme ve mağaza bilgilerini yönetin</p>
      </div>

      {/* Kargo Ayarları */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Truck className="h-5 w-5" />
            Kargo Ayarları
          </CardTitle>
          <CardDescription>Kargo ücretleri ve teslimat seçeneklerini yapılandırın</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="grid gap-4 sm:grid-cols-2">
            <div className="space-y-2">
              <Label>Ücretsiz Kargo Limiti (TL)</Label>
              <Input
                type="number"
                value={settings.shipping_free_limit?.amount || 500}
                onChange={(e) =>
                  updateSetting("shipping_free_limit", { amount: Number(e.target.value) })
                }
              />
              <p className="text-xs text-muted-foreground">Bu tutarın üzerindeki siparişlerde kargo ücretsiz</p>
            </div>
            <div className="space-y-2">
              <Label>Varsayılan Kargo Ücreti (TL)</Label>
              <Input
                type="number"
                value={settings.shipping_default_fee?.amount || 49.9}
                onChange={(e) =>
                  updateSetting("shipping_default_fee", { amount: Number(e.target.value) })
                }
              />
            </div>
          </div>

          <Separator />

          <div className="space-y-3">
            <Label>Teslimat Seçenekleri</Label>
            <div className="flex items-center justify-between">
              <div>
                <p className="font-medium">Kargo ile Gönderim</p>
                <p className="text-sm text-muted-foreground">Anlaşmalı kargo firması ile</p>
              </div>
              <Switch
                checked={settings.delivery_options?.courier?.enabled ?? true}
                onCheckedChange={(checked) =>
                  updateSetting("delivery_options", {
                    ...settings.delivery_options,
                    courier: { ...settings.delivery_options?.courier, enabled: checked },
                  })
                }
              />
            </div>
            <div className="flex items-center justify-between">
              <div>
                <p className="font-medium">Mağazadan Teslim</p>
                <p className="text-sm text-muted-foreground">Müşteri mağazadan alabilir</p>
              </div>
              <Switch
                checked={settings.delivery_options?.store_pickup?.enabled ?? true}
                onCheckedChange={(checked) =>
                  updateSetting("delivery_options", {
                    ...settings.delivery_options,
                    store_pickup: { ...settings.delivery_options?.store_pickup, enabled: checked },
                  })
                }
              />
            </div>
          </div>

          <Button
            onClick={() => {
              saveSetting("shipping_free_limit", settings.shipping_free_limit)
              saveSetting("shipping_default_fee", settings.shipping_default_fee)
              saveSetting("delivery_options", settings.delivery_options)
            }}
            disabled={saving}
          >
            {saving ? <Loader2 className="h-4 w-4 animate-spin mr-2" /> : <Save className="h-4 w-4 mr-2" />}
            Kargo Ayarlarını Kaydet
          </Button>
        </CardContent>
      </Card>

      {/* Ödeme Ayarları */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <CreditCard className="h-5 w-5" />
            Ödeme Ayarları
          </CardTitle>
          <CardDescription>Ödeme yöntemleri ve banka hesap bilgileri</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="space-y-2">
            <Label>Kapıda Ödeme Ek Ücreti (TL)</Label>
            <Input
              type="number"
              value={settings.cod_extra_fee?.amount || 10}
              onChange={(e) => updateSetting("cod_extra_fee", { amount: Number(e.target.value) })}
              className="max-w-xs"
            />
          </div>

          <Separator />

          <div className="space-y-3">
            <Label>Ödeme Yöntemleri</Label>
            <div className="flex items-center justify-between">
              <div>
                <p className="font-medium">Havale/EFT</p>
              </div>
              <Switch
                checked={settings.payment_methods?.transfer?.enabled ?? true}
                onCheckedChange={(checked) =>
                  updateSetting("payment_methods", {
                    ...settings.payment_methods,
                    transfer: { ...settings.payment_methods?.transfer, enabled: checked },
                  })
                }
              />
            </div>
            <div className="flex items-center justify-between">
              <div>
                <p className="font-medium">Kapıda Ödeme</p>
              </div>
              <Switch
                checked={settings.payment_methods?.door?.enabled ?? true}
                onCheckedChange={(checked) =>
                  updateSetting("payment_methods", {
                    ...settings.payment_methods,
                    door: { ...settings.payment_methods?.door, enabled: checked },
                  })
                }
              />
            </div>
          </div>

          <Separator />

          <div className="space-y-3">
            <Label>Banka Hesap Bilgileri</Label>
            {(settings.bank_accounts || []).map((account, index) => (
              <div key={index} className="grid gap-2 sm:grid-cols-3 p-3 border rounded-lg">
                <Input
                  placeholder="Banka Adı"
                  value={account.bank}
                  onChange={(e) => {
                    const newAccounts = [...(settings.bank_accounts || [])]
                    newAccounts[index] = { ...account, bank: e.target.value }
                    updateSetting("bank_accounts", newAccounts)
                  }}
                />
                <Input
                  placeholder="IBAN"
                  value={account.iban}
                  onChange={(e) => {
                    const newAccounts = [...(settings.bank_accounts || [])]
                    newAccounts[index] = { ...account, iban: e.target.value }
                    updateSetting("bank_accounts", newAccounts)
                  }}
                />
                <div className="flex gap-2">
                  <Input
                    placeholder="Hesap Adı"
                    value={account.name}
                    onChange={(e) => {
                      const newAccounts = [...(settings.bank_accounts || [])]
                      newAccounts[index] = { ...account, name: e.target.value }
                      updateSetting("bank_accounts", newAccounts)
                    }}
                  />
                  <Button
                    variant="ghost"
                    size="icon"
                    onClick={() => {
                      const newAccounts = (settings.bank_accounts || []).filter((_, i) => i !== index)
                      updateSetting("bank_accounts", newAccounts)
                    }}
                  >
                    <Trash2 className="h-4 w-4 text-destructive" />
                  </Button>
                </div>
              </div>
            ))}
            <Button
              variant="outline"
              size="sm"
              onClick={() => {
                updateSetting("bank_accounts", [
                  ...(settings.bank_accounts || []),
                  { bank: "", iban: "", name: "" },
                ])
              }}
            >
              <Plus className="h-4 w-4 mr-2" />
              Hesap Ekle
            </Button>
          </div>

          <Button
            onClick={() => {
              saveSetting("cod_extra_fee", settings.cod_extra_fee)
              saveSetting("payment_methods", settings.payment_methods)
              saveSetting("bank_accounts", settings.bank_accounts)
            }}
            disabled={saving}
          >
            {saving ? <Loader2 className="h-4 w-4 animate-spin mr-2" /> : <Save className="h-4 w-4 mr-2" />}
            Ödeme Ayarlarını Kaydet
          </Button>
        </CardContent>
      </Card>

      {/* Mağaza Bilgileri */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Store className="h-5 w-5" />
            Mağaza Bilgileri
          </CardTitle>
          <CardDescription>İletişim ve adres bilgileri</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="grid gap-4 sm:grid-cols-2">
            <div className="space-y-2">
              <Label>Mağaza Adı</Label>
              <Input
                value={settings.store_info?.name || ""}
                onChange={(e) =>
                  updateSetting("store_info", { ...settings.store_info, name: e.target.value })
                }
              />
            </div>
            <div className="space-y-2">
              <Label>E-posta</Label>
              <Input
                type="email"
                value={settings.store_info?.email || ""}
                onChange={(e) =>
                  updateSetting("store_info", { ...settings.store_info, email: e.target.value })
                }
              />
            </div>
            <div className="space-y-2">
              <Label>Telefon</Label>
              <Input
                value={settings.store_info?.phone || ""}
                onChange={(e) =>
                  updateSetting("store_info", { ...settings.store_info, phone: e.target.value })
                }
              />
            </div>
            <div className="space-y-2">
              <Label>Şehir</Label>
              <Input
                value={settings.store_info?.city || ""}
                onChange={(e) =>
                  updateSetting("store_info", { ...settings.store_info, city: e.target.value })
                }
              />
            </div>
            <div className="space-y-2 sm:col-span-2">
              <Label>Adres</Label>
              <Textarea
                value={settings.store_info?.address || ""}
                onChange={(e) =>
                  updateSetting("store_info", { ...settings.store_info, address: e.target.value })
                }
              />
            </div>
            <div className="space-y-2 sm:col-span-2">
              <Label>Çalışma Saatleri</Label>
              <Input
                value={settings.store_info?.working_hours || ""}
                onChange={(e) =>
                  updateSetting("store_info", { ...settings.store_info, working_hours: e.target.value })
                }
                placeholder="Pazartesi-Cumartesi: 09:00-19:00"
              />
            </div>
          </div>

          <Button onClick={() => saveSetting("store_info", settings.store_info)} disabled={saving}>
            {saving ? <Loader2 className="h-4 w-4 animate-spin mr-2" /> : <Save className="h-4 w-4 mr-2" />}
            Mağaza Bilgilerini Kaydet
          </Button>
        </CardContent>
      </Card>

      {/* Mağaza Politikaları */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Shield className="h-5 w-5" />
            Mağaza Politikaları
          </CardTitle>
          <CardDescription>Üyelik gereksinimleri ve sipariş kurallarını yönetin</CardDescription>
        </CardHeader>
        <CardContent className="space-y-6">
          {/* Üyelik Gereksinimleri */}
          <div className="space-y-4">
            <Label className="text-base font-semibold">Üyelik Gereksinimleri</Label>

            <div className="flex items-center justify-between">
              <div>
                <p className="font-medium">Sadece Üyeler Sipariş Verebilir</p>
                <p className="text-sm text-muted-foreground">Sipariş için giriş zorunlu olur</p>
              </div>
              <Switch
                checked={settings.store_policies?.members_only_order ?? false}
                onCheckedChange={(checked) =>
                  updateSetting("store_policies", {
                    ...settings.store_policies,
                    members_only_order: checked,
                  })
                }
              />
            </div>

            <div className="flex items-center justify-between">
              <div>
                <p className="font-medium">Sadece Üyeler Sepete Ekleyebilir</p>
                <p className="text-sm text-muted-foreground">Sepete ekleme için giriş zorunlu olur</p>
              </div>
              <Switch
                checked={settings.store_policies?.members_only_cart ?? false}
                onCheckedChange={(checked) =>
                  updateSetting("store_policies", {
                    ...settings.store_policies,
                    members_only_cart: checked,
                  })
                }
              />
            </div>

            <div className="flex items-center justify-between">
              <div>
                <p className="font-medium">Misafir Siparişe İzin Ver</p>
                <p className="text-sm text-muted-foreground">Üye olmadan sipariş verilebilir</p>
              </div>
              <Switch
                checked={settings.store_policies?.guest_checkout ?? true}
                onCheckedChange={(checked) =>
                  updateSetting("store_policies", {
                    ...settings.store_policies,
                    guest_checkout: checked,
                  })
                }
              />
            </div>

            <div className="flex items-center justify-between">
              <div>
                <p className="font-medium">Yaş Doğrulama (18+)</p>
                <p className="text-sm text-muted-foreground">Siteye girişte yaş onayı istenir</p>
              </div>
              <Switch
                checked={settings.store_policies?.age_verification ?? true}
                onCheckedChange={(checked) =>
                  updateSetting("store_policies", {
                    ...settings.store_policies,
                    age_verification: checked,
                  })
                }
              />
            </div>
          </div>

          <Separator />

          {/* Sipariş Limitleri */}
          <div className="space-y-4">
            <Label className="text-base font-semibold">Sipariş Limitleri</Label>
            <div className="grid gap-4 sm:grid-cols-3">
              <div className="space-y-2">
                <Label>Minimum Sipariş Tutarı (TL)</Label>
                <Input
                  type="number"
                  value={settings.store_policies?.min_order_amount || 0}
                  onChange={(e) =>
                    updateSetting("store_policies", {
                      ...settings.store_policies,
                      min_order_amount: Number(e.target.value),
                    })
                  }
                />
                <p className="text-xs text-muted-foreground">0 = limit yok</p>
              </div>
              <div className="space-y-2">
                <Label>Max Sepet Ürün Sayısı</Label>
                <Input
                  type="number"
                  value={settings.store_policies?.max_cart_items || 99}
                  onChange={(e) =>
                    updateSetting("store_policies", {
                      ...settings.store_policies,
                      max_cart_items: Number(e.target.value),
                    })
                  }
                />
              </div>
              <div className="space-y-2">
                <Label>Düşük Stok Uyarı Eşiği</Label>
                <Input
                  type="number"
                  value={settings.store_policies?.low_stock_threshold || 5}
                  onChange={(e) =>
                    updateSetting("store_policies", {
                      ...settings.store_policies,
                      low_stock_threshold: Number(e.target.value),
                    })
                  }
                />
                <p className="text-xs text-muted-foreground">Bu sayının altında uyarı gösterilir</p>
              </div>
            </div>
          </div>

          <Button onClick={() => saveSetting("store_policies", settings.store_policies)} disabled={saving}>
            {saving ? <Loader2 className="h-4 w-4 animate-spin mr-2" /> : <Save className="h-4 w-4 mr-2" />}
            Politikaları Kaydet
          </Button>
        </CardContent>
      </Card>

      {/* Import/Export */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Download className="h-5 w-5" />
            Veri Yönetimi
          </CardTitle>
          <CardDescription>Ürün ve sipariş verilerini dışa/içe aktarın</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="grid gap-4 sm:grid-cols-2">
            <div className="p-4 border rounded-lg space-y-3">
              <div className="flex items-center gap-2">
                <Download className="h-5 w-5 text-green-500" />
                <span className="font-medium">Dışa Aktar (Export)</span>
              </div>
              <p className="text-sm text-muted-foreground">Ürün ve sipariş verilerini JSON olarak indirin</p>
              <div className="flex gap-2">
                <Button
                  size="sm"
                  variant="outline"
                  onClick={async () => {
                    try {
                      const res = await fetch("/api/export/products")
                      const blob = await res.blob()
                      const url = URL.createObjectURL(blob)
                      const a = document.createElement("a")
                      a.href = url
                      a.download = `products_${new Date().toISOString().split('T')[0]}.json`
                      a.click()
                      toast.success("Ürünler indirildi")
                    } catch { toast.error("Hata") }
                  }}
                >
                  Ürünleri İndir
                </Button>
                <Button
                  size="sm"
                  variant="outline"
                  onClick={async () => {
                    try {
                      const res = await fetch("/api/export/orders")
                      const blob = await res.blob()
                      const url = URL.createObjectURL(blob)
                      const a = document.createElement("a")
                      a.href = url
                      a.download = `orders_${new Date().toISOString().split('T')[0]}.json`
                      a.click()
                      toast.success("Siparişler indirildi")
                    } catch { toast.error("Hata") }
                  }}
                >
                  Siparişleri İndir
                </Button>
              </div>
            </div>

            <div className="p-4 border rounded-lg space-y-3">
              <div className="flex items-center gap-2">
                <Upload className="h-5 w-5 text-blue-500" />
                <span className="font-medium">İçe Aktar (Import)</span>
              </div>
              <p className="text-sm text-muted-foreground">JSON dosyasından ürün verisi yükleyin</p>
              <Input
                type="file"
                accept=".json"
                className="max-w-xs"
                onChange={async (e) => {
                  const file = e.target.files?.[0]
                  if (!file) return
                  try {
                    const text = await file.text()
                    const data = JSON.parse(text)
                    const res = await fetch("/api/import/products", {
                      method: "POST",
                      headers: { "Content-Type": "application/json" },
                      body: JSON.stringify(data),
                    })
                    if (res.ok) {
                      const result = await res.json()
                      toast.success(`${result.count} ürün içe aktarıldı`)
                    } else {
                      throw new Error()
                    }
                  } catch {
                    toast.error("İçe aktarma hatası")
                  }
                }}
              />
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
