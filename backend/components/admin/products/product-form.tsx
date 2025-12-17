"use client"

import type React from "react"
import { useState, useMemo, useEffect } from "react"
import { useRouter } from "next/navigation"
import { createClient } from "@/lib/supabase/client"
import type { Product, Category, ProductVariant } from "@/lib/types"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Switch } from "@/components/ui/switch"
import { Collapsible, CollapsibleContent, CollapsibleTrigger } from "@/components/ui/collapsible"
import { ArrowLeft, Save, Plus, Trash2, GripVertical, ChevronDown, Search } from "lucide-react"
import { ImageUpload } from "@/components/ui/image-upload"
import { VariantEditor } from "@/components/admin/products/variant-editor"
import Link from "next/link"

interface ProductFormProps {
  product?: Product & { variants?: ProductVariant[] }
  categories: Category[]
  variants?: ProductVariant[]
}

const createEmptyVariant = (): ProductVariant => ({
  name: "",
  sku: "",
  price: null,
  stock_quantity: 0,
  options: {},
})

interface VariantOption {
  key: string
  value: string
  hex?: string
}



export function ProductForm({ product, categories, variants: initialVariants }: ProductFormProps) {
  const router = useRouter()
  const supabase = useMemo(() => createClient(), [])
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [seoOpen, setSeoOpen] = useState(false)
  const [skuPrefix, setSkuPrefix] = useState("PRD")
  const [brands, setBrands] = useState<{ id: string; name: string }[]>([])

  useEffect(() => {
    supabase.from("brands").select("id, name").eq("is_active", true).then(({ data }: { data: { id: string, name: string }[] | null }) => {
      if (data) setBrands(data)
    })
  }, [supabase])

  // Auto-generate next SKU
  const generateNextSku = async (prefix: string = "PRD"): Promise<string> => {
    // Find highest existing SKU number with this prefix
    const { data } = await supabase
      .from("products")
      .select("sku")
      .ilike("sku", `${prefix}-%`)
      .order("sku", { ascending: false })
      .limit(50)

    let maxNum = 0
    if (data) {
      for (const p of data) {
        const match = p.sku.match(new RegExp(`^${prefix}-(\\d+)$`, 'i'))
        if (match) {
          const num = parseInt(match[1])
          if (num > maxNum) maxNum = num
        }
      }
    }

    // Return next number, padded to 3 digits
    const nextNum = maxNum + 1
    return `${prefix}-${nextNum.toString().padStart(3, '0')}`
  }

  const [formData, setFormData] = useState({
    name: product?.name || "",
    sku: product?.sku || "",
    description: product?.description || "",
    short_description: product?.short_description || "",
    price: product?.price?.toString() || "",
    compare_price: product?.compare_price?.toString() || "",
    cost_price: product?.cost_price?.toString() || "",
    stock_quantity: product?.stock_quantity?.toString() || "0",
    low_stock_threshold: product?.low_stock_threshold?.toString() || "5",
    category_id: product?.category_id || "",
    brand_id: product?.brand_id || "",
    is_active: product?.is_active ?? true,
    is_featured: product?.is_featured ?? false,
    seo_title: (product as any)?.seo_title || "",
    seo_description: (product as any)?.seo_description || "",
  })

  // Auto-generate SKU for new products
  useEffect(() => {
    if (!product && !formData.sku) {
      generateNextSku(skuPrefix).then(sku => {
        setFormData(prev => ({ ...prev, sku }))
      })
    }
  }, [product, skuPrefix])

  // Image state - first image is main, rest are gallery
  const [images, setImages] = useState<string[]>(() => {
    const imgs: string[] = []
    if (product?.image_url) imgs.push(product.image_url)
    if (product?.gallery_urls) imgs.push(...product.gallery_urls)
    return imgs
  })

  const [variants, setVariants] = useState<ProductVariant[]>(
    product?.variants?.map(v => ({
      name: v.name,
      sku: v.sku,
      price: v.price,
      stock_quantity: v.stock_quantity || 0,
      options: typeof v.options === 'object' ? v.options : {}
    })) || initialVariants?.map(v => ({
      name: v.name,
      sku: v.sku,
      price: v.price,
      stock_quantity: v.stock_quantity || 0,
      options: typeof v.options === 'object' ? v.options : {}
    })) || []
  )

  // Legacy variantOptions no longer needed - options are in variants now

  const generateSlug = (name: string) => {
    return name
      .toLowerCase()
      .replace(/ğ/g, "g")
      .replace(/ü/g, "u")
      .replace(/ş/g, "s")
      .replace(/ı/g, "i")
      .replace(/ö/g, "o")
      .replace(/ç/g, "c")
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-+|-+$/g, "")
  }

  // Generate unique slug by checking for duplicates and adding suffix
  const generateUniqueSlug = async (name: string, currentProductId?: string): Promise<string> => {
    const baseSlug = generateSlug(name)

    // Check if slug exists
    let query = supabase
      .from("products")
      .select("slug")
      .eq("slug", baseSlug)

    // Exclude current product when editing
    if (currentProductId) {
      query = query.neq("id", currentProductId)
    }

    const { data: existing } = await query

    if (!existing || existing.length === 0) {
      return baseSlug
    }

    // Find available suffix
    let suffix = 1
    while (true) {
      const slugWithSuffix = `${baseSlug}-${suffix}`

      let checkQuery = supabase
        .from("products")
        .select("slug")
        .eq("slug", slugWithSuffix)

      if (currentProductId) {
        checkQuery = checkQuery.neq("id", currentProductId)
      }

      const { data: check } = await checkQuery

      if (!check || check.length === 0) {
        return slugWithSuffix
      }
      suffix++

      // Safety limit
      if (suffix > 100) {
        return `${baseSlug}-${Date.now()}`
      }
    }
  }

  const calculateStockStatus = (quantity: number, threshold: number) => {
    if (quantity <= 0) return "out_of_stock"
    if (quantity <= threshold) return "low_stock"
    return "in_stock"
  }

  const addVariant = () => {
    setVariants([...variants, createEmptyVariant()])
  }

  const removeVariant = (index: number) => {
    setVariants(variants.filter((_, i) => i !== index))
  }

  const updateVariant = (index: number, field: keyof ProductVariant, value: string | number | null) => {
    const updated = [...variants]
    updated[index] = { ...updated[index], [field]: value }
    setVariants(updated)
  }

  // Options are now stored directly in variant.options, no need for conversion

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setLoading(true)
    setError(null)

    const stockQuantity = Number.parseInt(formData.stock_quantity) || 0
    const lowStockThreshold = Number.parseInt(formData.low_stock_threshold) || 5

    // Generate unique slug
    const uniqueSlug = await generateUniqueSlug(formData.name, product?.id)

    const productData = {
      name: formData.name,
      slug: uniqueSlug,
      sku: formData.sku,
      description: formData.description || null,
      short_description: formData.short_description || null,
      price: Number.parseFloat(formData.price) || 0,
      compare_price: formData.compare_price ? Number.parseFloat(formData.compare_price) : null,
      cost_price: formData.cost_price ? Number.parseFloat(formData.cost_price) : null,
      stock_quantity: stockQuantity,
      low_stock_threshold: lowStockThreshold,
      stock_status: calculateStockStatus(stockQuantity, lowStockThreshold),
      category_id: formData.category_id || null,
      is_active: formData.is_active,
      is_featured: formData.is_featured,
      seo_title: formData.seo_title || null,
      seo_description: formData.seo_description || null,
      image_url: images[0] || null,
      gallery_urls: images.slice(1),
    }

    try {
      let productId = product?.id

      if (product) {
        const { error: updateError } = await supabase.from("products").update(productData).eq("id", product.id)
        if (updateError) throw updateError
        await supabase.from("product_variants").delete().eq("product_id", product.id)
      } else {
        const { data, error: insertError } = await supabase.from("products").insert(productData).select("id").single()
        if (insertError) throw insertError
        productId = data.id
      }

      if (variants.length > 0 && productId) {
        const variantsToInsert = variants
          .filter((v) => v.name && v.sku)
          .map((v, index) => {
            const stockQty = v.stock_quantity || 0
            return {
              product_id: productId,
              name: v.name,
              sku: v.sku,
              price: v.price || null,
              stock_quantity: stockQty,
              stock_status: stockQty <= 0 ? "out_of_stock" : stockQty <= 5 ? "low_stock" : "in_stock",
              options: v.options,
              is_active: true,
              sort_order: index,
            }
          })

        if (variantsToInsert.length > 0) {
          const { error: variantError } = await supabase.from("product_variants").insert(variantsToInsert)
          if (variantError) throw variantError
        }
      }

      router.push("/dashboard/products")
      router.refresh()
    } catch (err: any) {
      setError(err.message || "Bir hata oluştu")
      setLoading(false)
    }
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-6">
      {error && <div className="rounded-md bg-destructive/10 p-3 text-sm text-destructive">{error}</div>}

      <div className="grid gap-6 lg:grid-cols-3">
        {/* Main Content */}
        <div className="space-y-6 lg:col-span-2">
          <Card className="border-border bg-card">
            <CardHeader className="border-b border-border">
              <CardTitle className="text-sm font-semibold text-card-foreground">Genel Bilgiler</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4 pt-4">
              <div className="space-y-2">
                <Label htmlFor="name" className="text-sm text-muted-foreground">
                  Ürün Adı *
                </Label>
                <Input
                  id="name"
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                  className="border-border bg-secondary text-sm focus:bg-secondary"
                  required
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="sku" className="text-sm text-muted-foreground">
                  Stok Kodu (SKU) *
                </Label>
                <Input
                  id="sku"
                  value={formData.sku}
                  onChange={(e) => setFormData({ ...formData, sku: e.target.value })}
                  className="border-border bg-secondary text-sm focus:bg-secondary"
                  required
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="short_description" className="text-sm text-muted-foreground">
                  Kısa Açıklama
                </Label>
                <Input
                  id="short_description"
                  value={formData.short_description}
                  onChange={(e) => setFormData({ ...formData, short_description: e.target.value })}
                  className="border-border bg-secondary text-sm focus:bg-secondary"
                />
              </div>
              <div className="space-y-2">
                <Label htmlFor="description" className="text-sm text-muted-foreground">
                  Açıklama
                </Label>
                <Textarea
                  id="description"
                  value={formData.description}
                  onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                  rows={5}
                  className="border-border bg-secondary text-sm focus:bg-secondary"
                />
              </div>
            </CardContent>
          </Card>

          <Card className="border-border bg-card">
            <CardHeader className="border-b border-border">
              <CardTitle className="text-sm font-semibold text-card-foreground">Ürün Görselleri</CardTitle>
            </CardHeader>
            <CardContent className="pt-4">
              <ImageUpload
                value={images}
                onChange={setImages}
                maxFiles={5}
              />
              <p className="text-xs text-zinc-500 mt-2">
                İlk görsel ana ürün görseli olarak kullanılır.
              </p>
            </CardContent>
          </Card>

          <Card className="border-border bg-card">
            <CardHeader className="border-b border-border">
              <CardTitle className="text-sm font-semibold text-card-foreground">Fiyatlandırma</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4 pt-4">
              <div className="grid gap-4 sm:grid-cols-3">
                <div className="space-y-2">
                  <Label htmlFor="price" className="text-sm text-muted-foreground">
                    Satış Fiyatı (₺) *
                  </Label>
                  <Input
                    id="price"
                    type="number"
                    step="0.01"
                    min="0"
                    value={formData.price}
                    onChange={(e) => setFormData({ ...formData, price: e.target.value })}
                    className="border-border bg-secondary text-sm focus:bg-secondary"
                    required
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="compare_price" className="text-sm text-muted-foreground">
                    Üstü Çizili Fiyat (₺)
                  </Label>
                  <Input
                    id="compare_price"
                    type="number"
                    step="0.01"
                    min="0"
                    value={formData.compare_price}
                    onChange={(e) => setFormData({ ...formData, compare_price: e.target.value })}
                    placeholder="Örn: 299.99"
                    className="border-border bg-secondary text-sm focus:bg-secondary"
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="cost_price" className="text-sm text-muted-foreground">
                    Maliyet Fiyatı (₺)
                  </Label>
                  <Input
                    id="cost_price"
                    type="number"
                    step="0.01"
                    min="0"
                    value={formData.cost_price}
                    onChange={(e) => setFormData({ ...formData, cost_price: e.target.value })}
                    placeholder="Kâr hesabı için"
                    className="border-border bg-secondary text-sm focus:bg-secondary"
                  />
                </div>
              </div>
              {formData.price && formData.cost_price && (
                <div className="rounded-md bg-secondary p-3 text-sm">
                  <span className="text-muted-foreground">Tahmini Kâr Marjı: </span>
                  <span className="font-semibold text-card-foreground">
                    {(((Number(formData.price) - Number(formData.cost_price)) / Number(formData.price)) * 100).toFixed(
                      1,
                    )}
                    %
                  </span>
                  <span className="ml-2 text-muted-foreground">
                    ({(Number(formData.price) - Number(formData.cost_price)).toFixed(2)} ₺)
                  </span>
                </div>
              )}
            </CardContent>
          </Card>

          <Card className="border-border bg-card">
            <CardHeader className="border-b border-border">
              <CardTitle className="text-sm font-semibold text-card-foreground">Stok Bilgileri</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4 pt-4">
              <div className="grid gap-4 sm:grid-cols-2">
                <div className="space-y-2">
                  <Label htmlFor="stock_quantity" className="text-sm text-muted-foreground">
                    Stok Miktarı
                  </Label>
                  <Input
                    id="stock_quantity"
                    type="number"
                    min="0"
                    value={formData.stock_quantity}
                    onChange={(e) => setFormData({ ...formData, stock_quantity: e.target.value })}
                    className="border-border bg-secondary text-sm focus:bg-secondary"
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="low_stock_threshold" className="text-sm text-muted-foreground">
                    Düşük Stok Eşiği
                  </Label>
                  <Input
                    id="low_stock_threshold"
                    type="number"
                    min="0"
                    value={formData.low_stock_threshold}
                    onChange={(e) => setFormData({ ...formData, low_stock_threshold: e.target.value })}
                    className="border-border bg-secondary text-sm focus:bg-secondary"
                  />
                </div>
              </div>
            </CardContent>
          </Card>

          <Collapsible open={seoOpen} onOpenChange={setSeoOpen}>
            <Card className="border-border bg-card">
              <CollapsibleTrigger asChild>
                <CardHeader className="border-b border-border cursor-pointer hover:bg-secondary transition-colors">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-2">
                      <Search className="h-4 w-4 text-muted-foreground" />
                      <CardTitle className="text-sm font-semibold text-card-foreground">SEO Ayarları</CardTitle>
                    </div>
                    <ChevronDown
                      className={`h-4 w-4 text-muted-foreground transition-transform ${seoOpen ? "rotate-180" : ""}`}
                    />
                  </div>
                </CardHeader>
              </CollapsibleTrigger>
              <CollapsibleContent>
                <CardContent className="space-y-4 pt-4">
                  <div className="space-y-2">
                    <Label htmlFor="seo_title" className="text-sm text-muted-foreground">
                      Google Başlığı
                    </Label>
                    <Input
                      id="seo_title"
                      value={formData.seo_title}
                      onChange={(e) => setFormData({ ...formData, seo_title: e.target.value })}
                      placeholder={formData.name || "Ürün adı otomatik kullanılır"}
                      maxLength={60}
                      className="border-border bg-secondary text-sm focus:bg-secondary"
                    />
                    <p className="text-xs text-muted-foreground">{formData.seo_title.length}/60 karakter</p>
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="seo_description" className="text-sm text-muted-foreground">
                      Google Açıklaması
                    </Label>
                    <Textarea
                      id="seo_description"
                      value={formData.seo_description}
                      onChange={(e) => setFormData({ ...formData, seo_description: e.target.value })}
                      placeholder="Arama sonuçlarında görünecek açıklama"
                      rows={3}
                      maxLength={160}
                      className="border-border bg-secondary text-sm focus:bg-secondary"
                    />
                    <p className="text-xs text-muted-foreground">{formData.seo_description.length}/160 karakter</p>
                  </div>
                  {/* SEO Preview */}
                  <div className="rounded-md border border-border bg-secondary p-4">
                    <p className="text-xs text-muted-foreground mb-2">Önizleme</p>
                    <p className="text-cyan-400 text-sm font-medium truncate">
                      {formData.seo_title || formData.name || "Ürün Başlığı"}
                    </p>
                    <p className="text-green-500 text-xs">
                      example.com/urunler/{generateSlug(formData.name) || "urun-slug"}
                    </p>
                    <p className="text-muted-foreground text-xs mt-1 line-clamp-2">
                      {formData.seo_description || formData.short_description || "Ürün açıklaması buraya gelecek..."}
                    </p>
                  </div>
                </CardContent>
              </CollapsibleContent>
            </Card>
          </Collapsible>

          {/* Variants Section */}
          <Card className="border-border bg-card">
            <CardHeader className="border-b border-border">
              <CardTitle className="text-sm font-semibold text-card-foreground">Varyasyonlar</CardTitle>
            </CardHeader>
            <CardContent className="pt-4">
              <VariantEditor
                productSku={formData.sku}
                categoryId={formData.category_id}
                variants={variants}
                onChange={setVariants}
              />
            </CardContent>
          </Card>
        </div>

        {/* Sidebar */}
        <div className="space-y-6">
          <Card className="border-border bg-card">
            <CardHeader className="border-b border-border">
              <CardTitle className="text-sm font-semibold text-card-foreground">Organizasyon</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4 pt-4">
              <div className="space-y-2">
                <Label htmlFor="category">Kategori</Label>
                <Select
                  value={formData.category_id}
                  onValueChange={(value) => setFormData((prev) => ({ ...prev, category_id: value }))}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Kategori seçin" />
                  </SelectTrigger>
                  <SelectContent>
                    {categories.map((category) => (
                      <SelectItem key={category.id} value={category.id}>
                        {category.name}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>

              <div className="space-y-2">
                <Label htmlFor="brand">Marka</Label>
                <Select
                  value={formData.brand_id}
                  onValueChange={(value) => setFormData((prev) => ({ ...prev, brand_id: value }))}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Marka seçin (Opsiyonel)" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="none">Seçim Yok</SelectItem>
                    {brands.map((brand) => (
                      <SelectItem key={brand.id} value={brand.id}>
                        {brand.name}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
            </CardContent>
          </Card>

          <Card className="border-border bg-card">
            <CardHeader className="border-b border-border">
              <CardTitle className="text-sm font-semibold text-card-foreground">Durum</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4 pt-4">
              <div className="flex items-center justify-between">
                <Label htmlFor="is_active" className="text-sm text-muted-foreground">
                  Aktif
                </Label>
                <Switch
                  id="is_active"
                  checked={formData.is_active}
                  onCheckedChange={(checked) => setFormData({ ...formData, is_active: checked })}
                />
              </div>
              <div className="flex items-center justify-between">
                <Label htmlFor="is_featured" className="text-sm text-muted-foreground">
                  Öne Çıkan
                </Label>
                <Switch
                  id="is_featured"
                  checked={formData.is_featured}
                  onCheckedChange={(checked) => setFormData({ ...formData, is_featured: checked })}
                />
              </div>
            </CardContent>
          </Card>
        </div>
      </div>

      {/* Actions */}
      <div className="flex items-center gap-4">
        <Button asChild variant="outline" className="border-border text-muted-foreground bg-transparent hover:bg-secondary">
          <Link href="/dashboard/products">
            <ArrowLeft className="mr-2 h-4 w-4" />
            Geri
          </Link>
        </Button>
        <Button type="submit" disabled={loading} className="bg-primary text-primary-foreground hover:bg-primary/90">
          <Save className="mr-2 h-4 w-4" />
          {loading ? "Kaydediliyor..." : "Kaydet"}
        </Button>
      </div>
    </form>
  )
}
