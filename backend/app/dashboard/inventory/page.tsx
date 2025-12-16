"use client"

import { useState, useEffect, useMemo } from "react"
import { createClient } from "@/lib/supabase/client"
import {
  Plus,
  Search,
  ChevronDown,
  ChevronUp,
  X,
  Check,
  Package,
  Trash2,
  ImageIcon,
  Save
} from "lucide-react"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Badge } from "@/components/ui/badge"
import { Switch } from "@/components/ui/switch"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import { toast } from "sonner"
import Image from "next/image"
import { cn } from "@/lib/utils"

interface Variant {
  id: string
  name: string
  sku: string
  price: number | null
  stock_quantity: number
  options: any
  is_active: boolean
}

interface Product {
  id: string
  name: string
  sku: string
  price: number
  cost_price: number | null
  stock_quantity: number
  is_active: boolean
  images: string[]
  category?: { id: string; name: string }
  variants: Variant[]
}

export default function InventoryPage() {
  const [products, setProducts] = useState<Product[]>([])
  const [loading, setLoading] = useState(true)
  const [expandedId, setExpandedId] = useState<string | null>(null)
  const [searchQuery, setSearchQuery] = useState("")
  const [editedVariants, setEditedVariants] = useState<Record<string, number>>({})
  const [saving, setSaving] = useState(false)

  const supabase = useMemo(() => createClient(), [])

  useEffect(() => {
    fetchData()
  }, [])

  const fetchData = async () => {
    try {
      const { data, error } = await supabase
        .from("products")
        .select(`
          *,
          category:categories(id, name),
          variants:product_variants(id, name, sku, price, stock_quantity, options, is_active)
        `)
        .order("created_at", { ascending: false })

      if (error) throw error
      setProducts(data || [])
    } catch (error) {
      console.error(error)
      toast.error("Veriler yüklenemedi")
    } finally {
      setLoading(false)
    }
  }

  const toggleExpand = (product: Product) => {
    if (expandedId === product.id) {
      setExpandedId(null)
      setEditedVariants({})
    } else {
      setExpandedId(product.id)
      // Initialize edited variants with current values
      const initial: Record<string, number> = {}
      product.variants.forEach(v => {
        initial[v.id] = v.stock_quantity
      })
      setEditedVariants(initial)
    }
  }

  const handleVariantStockChange = (variantId: string, value: number) => {
    setEditedVariants(prev => ({
      ...prev,
      [variantId]: value
    }))
  }

  const handleSaveVariants = async (product: Product) => {
    setSaving(true)

    try {
      // Update each variant
      const updates = Object.entries(editedVariants).map(([id, stock]) =>
        supabase
          .from("product_variants")
          .update({
            stock_quantity: stock,
            stock_status: stock <= 0 ? "out_of_stock" : stock <= 5 ? "low_stock" : "in_stock"
          })
          .eq("id", id)
      )

      await Promise.all(updates)

      // Calculate total stock for product
      const totalStock = Object.values(editedVariants).reduce((sum, val) => sum + val, 0)

      // Update product total stock
      await supabase
        .from("products")
        .update({
          stock_quantity: totalStock,
          stock_status: totalStock <= 0 ? "out_of_stock" : totalStock <= 5 ? "low_stock" : "in_stock"
        })
        .eq("id", product.id)

      toast.success("Stok güncellendi")
      fetchData()
    } catch (error) {
      toast.error("Güncelleme başarısız")
    } finally {
      setSaving(false)
    }
  }

  const toggleProductActive = async (id: string, currentState: boolean) => {
    try {
      await supabase
        .from("products")
        .update({ is_active: !currentState })
        .eq("id", id)

      setProducts(products.map(p =>
        p.id === id ? { ...p, is_active: !currentState } : p
      ))
    } catch (error) {
      toast.error("Güncelleme başarısız")
    }
  }

  const filteredProducts = products.filter(p =>
    p.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
    p.sku.toLowerCase().includes(searchQuery.toLowerCase())
  )

  const formatCurrency = (value: number) =>
    new Intl.NumberFormat("tr-TR", { style: "currency", currency: "TRY" }).format(value)

  const getTotalStock = (product: Product) => {
    if (product.variants.length > 0) {
      return product.variants.reduce((sum, v) => sum + v.stock_quantity, 0)
    }
    return product.stock_quantity
  }

  const getEditedTotalStock = () => {
    return Object.values(editedVariants).reduce((sum, val) => sum + val, 0)
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-xl sm:text-2xl font-semibold text-gray-900 dark:text-white">Stok Yönetimi</h1>
          <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
            Ürün ve varyasyon stoklarını yönetin
          </p>
        </div>
        <div className="relative w-full sm:w-auto">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-gray-400" />
          <Input
            placeholder="Ürün ara..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="pl-9 w-full sm:w-[200px] bg-gray-900 border-gray-700 text-white placeholder:text-gray-500"
          />
        </div>
      </div>

      {/* Mobile Cards View */}
      <div className="md:hidden space-y-3">
        {loading ? (
          <div className="bg-card border border-border rounded-lg px-6 py-12 text-center text-muted-foreground">
            Yükleniyor...
          </div>
        ) : filteredProducts.length === 0 ? (
          <div className="bg-card border border-border rounded-lg px-6 py-12 text-center text-muted-foreground">
            <Package className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Ürün bulunamadı</p>
          </div>
        ) : (
          filteredProducts.map((product) => {
            const totalStock = getTotalStock(product)
            const hasVariants = product.variants.length > 0

            return (
              <div key={product.id} className="bg-card border border-border rounded-lg p-4">
                <div className="flex items-start gap-3 mb-3">
                  {/* Image */}
                  <div className="w-12 h-12 rounded-lg bg-muted flex items-center justify-center overflow-hidden shrink-0">
                    {product.images?.[0] ? (
                      <Image
                        src={product.images[0]}
                        alt={product.name}
                        width={48}
                        height={48}
                        className="object-cover w-full h-full"
                      />
                    ) : (
                      <ImageIcon className="h-5 w-5 text-muted-foreground" />
                    )}
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="font-medium text-card-foreground truncate">{product.name}</p>
                    <p className="text-sm text-primary font-mono">{product.sku}</p>
                    {hasVariants && (
                      <Badge variant="outline" className="text-xs mt-1">
                        {product.variants.length} varyant
                      </Badge>
                    )}
                  </div>
                </div>

                <div className="flex justify-between items-center text-sm mb-3">
                  <div>
                    <span className="text-muted-foreground">Fiyat: </span>
                    <span className="font-medium text-card-foreground">{formatCurrency(product.price)}</span>
                  </div>
                  <div>
                    <span className="text-muted-foreground">Stok: </span>
                    <span className={cn(
                      "font-semibold",
                      totalStock <= 0 && "text-red-500",
                      totalStock > 0 && totalStock <= 5 && "text-amber-500",
                      totalStock > 5 && "text-card-foreground"
                    )}>
                      {totalStock}
                    </span>
                  </div>
                </div>

                <div className="flex items-center justify-between pt-3 border-t border-border">
                  <div className="flex items-center gap-2">
                    <span className="text-sm text-muted-foreground">Aktif:</span>
                    {product.is_active ? (
                      <Check className="h-5 w-5 text-green-500 cursor-pointer" onClick={() => toggleProductActive(product.id, product.is_active)} />
                    ) : (
                      <X className="h-5 w-5 text-muted-foreground cursor-pointer" onClick={() => toggleProductActive(product.id, product.is_active)} />
                    )}
                  </div>
                  <Button variant="outline" size="sm" onClick={() => toggleExpand(product)}>
                    {expandedId === product.id ? "Gizle" : "Stok Düzenle"}
                    {expandedId === product.id ? <ChevronUp className="h-4 w-4 ml-1" /> : <ChevronDown className="h-4 w-4 ml-1" />}
                  </Button>
                </div>

                {/* Expanded Content */}
                {expandedId === product.id && (
                  <div className="mt-4 pt-4 border-t border-border space-y-3">
                    {hasVariants ? (
                      <>
                        <div className="flex items-center justify-between">
                          <p className="text-xs font-medium text-muted-foreground uppercase">Varyasyonlar</p>
                          <Button
                            size="sm"
                            onClick={() => handleSaveVariants(product)}
                            disabled={saving}
                            className="bg-primary hover:bg-primary/90"
                          >
                            <Save className="mr-1 h-3 w-3" />
                            {saving ? "..." : "Kaydet"}
                          </Button>
                        </div>
                        <div className="space-y-2">
                          {product.variants.map((variant) => (
                            <div key={variant.id} className="flex items-center justify-between p-2 bg-muted rounded-lg">
                              <div>
                                <p className="text-sm font-medium">{variant.name}</p>
                                <p className="text-xs text-muted-foreground">{variant.sku}</p>
                              </div>
                              <Input
                                type="number"
                                value={editedVariants[variant.id] ?? variant.stock_quantity}
                                onChange={(e) => handleVariantStockChange(variant.id, parseInt(e.target.value) || 0)}
                                className={cn(
                                  "w-20 h-8 text-center",
                                  (editedVariants[variant.id] ?? variant.stock_quantity) <= 0 && "border-red-500",
                                  (editedVariants[variant.id] ?? variant.stock_quantity) > 0 && (editedVariants[variant.id] ?? variant.stock_quantity) <= 5 && "border-amber-500"
                                )}
                              />
                            </div>
                          ))}
                        </div>
                      </>
                    ) : (
                      <div className="flex items-center justify-between">
                        <span className="text-sm text-muted-foreground">Ana ürün stoğu:</span>
                        <Input
                          type="number"
                          value={product.stock_quantity}
                          className="w-24 h-8 text-center"
                          onChange={async (e) => {
                            const val = parseInt(e.target.value) || 0
                            await supabase
                              .from("products")
                              .update({
                                stock_quantity: val,
                                stock_status: val <= 0 ? "out_of_stock" : val <= 5 ? "low_stock" : "in_stock"
                              })
                              .eq("id", product.id)
                            fetchData()
                          }}
                        />
                      </div>
                    )}
                  </div>
                )}
              </div>
            )
          })
        )}
      </div>

      {/* Desktop Table */}
      <div className="hidden md:block bg-card rounded-lg border border-border overflow-hidden">
        {/* Horizontal scroll wrapper */}
        <div className="overflow-x-auto">
          {/* Table Header */}
          <div className="grid grid-cols-[60px_100px_1fr_100px_80px_80px_50px] gap-4 px-6 py-3 bg-muted/50 border-b border-border text-xs font-medium text-muted-foreground uppercase tracking-wider min-w-[700px]">
            <div></div>
            <div>SKU</div>
            <div>Ürün Adı</div>
            <div className="text-right">Fiyat</div>
            <div className="text-center">Stok</div>
            <div className="text-center">Aktif</div>
            <div></div>
          </div>

          {/* Table Body */}
          <div className="divide-y divide-border min-w-[700px]">
            {loading ? (
              <div className="px-6 py-12 text-center text-muted-foreground">
                Yükleniyor...
              </div>
            ) : filteredProducts.length === 0 ? (
              <div className="px-6 py-12 text-center text-muted-foreground">
                <Package className="h-12 w-12 mx-auto mb-4 opacity-50" />
                <p>Ürün bulunamadı</p>
              </div>
            ) : (
              filteredProducts.map((product) => {
                const totalStock = getTotalStock(product)
                const hasVariants = product.variants.length > 0

                return (
                  <div key={product.id}>
                    {/* Row */}
                    <div
                      className={cn(
                        "grid grid-cols-[60px_100px_1fr_100px_80px_80px_50px] gap-4 px-6 py-4 items-center cursor-pointer transition-colors",
                        expandedId === product.id
                          ? "bg-gray-50 dark:bg-gray-800/50"
                          : "hover:bg-gray-50 dark:hover:bg-gray-800/30"
                      )}
                      onClick={() => toggleExpand(product)}
                    >
                      {/* Image */}
                      <div className="w-10 h-10 rounded-lg bg-gray-100 dark:bg-gray-800 flex items-center justify-center overflow-hidden">
                        {product.images?.[0] ? (
                          <Image
                            src={product.images[0]}
                            alt={product.name}
                            width={40}
                            height={40}
                            className="object-cover w-full h-full"
                          />
                        ) : (
                          <ImageIcon className="h-4 w-4 text-gray-400" />
                        )}
                      </div>

                      {/* SKU */}
                      <div className="text-sm font-mono text-primary">
                        {product.sku}
                      </div>

                      {/* Name */}
                      <div className="flex items-center gap-2">
                        <span className="text-sm font-medium text-gray-900 dark:text-white truncate">
                          {product.name}
                        </span>
                        {hasVariants && (
                          <Badge variant="outline" className="text-[10px] border-gray-600 text-gray-400">
                            {product.variants.length} varyant
                          </Badge>
                        )}
                      </div>

                      {/* Price */}
                      <div className="text-sm font-medium text-gray-900 dark:text-white text-right">
                        {formatCurrency(product.price)}
                      </div>

                      {/* Stock */}
                      <div className="text-center">
                        <span className={cn(
                          "text-sm font-semibold",
                          totalStock <= 0 && "text-red-500",
                          totalStock > 0 && totalStock <= 5 && "text-amber-500",
                          totalStock > 5 && "text-gray-900 dark:text-white"
                        )}>
                          {totalStock}
                        </span>
                      </div>

                      {/* Active */}
                      <div className="flex justify-center" onClick={(e) => e.stopPropagation()}>
                        {product.is_active ? (
                          <Check
                            className="h-5 w-5 text-green-500 cursor-pointer hover:text-green-400"
                            onClick={() => toggleProductActive(product.id, product.is_active)}
                          />
                        ) : (
                          <X
                            className="h-5 w-5 text-gray-400 cursor-pointer hover:text-gray-500"
                            onClick={() => toggleProductActive(product.id, product.is_active)}
                          />
                        )}
                      </div>

                      {/* Expand */}
                      <div className="flex justify-center">
                        {expandedId === product.id ? (
                          <ChevronUp className="h-5 w-5 text-gray-400" />
                        ) : (
                          <ChevronDown className="h-5 w-5 text-gray-400" />
                        )}
                      </div>
                    </div>

                    {/* Expanded Content - Variants */}
                    {expandedId === product.id && (
                      <div className="px-6 py-4 bg-gray-50 dark:bg-gray-800/30 border-t border-gray-100 dark:border-gray-700">
                        {hasVariants ? (
                          <div className="space-y-4">
                            {/* Variants Header */}
                            <div className="flex items-center justify-between">
                              <h4 className="text-sm font-medium text-gray-900 dark:text-white">
                                Varyasyonlar
                              </h4>
                              <div className="flex items-center gap-4">
                                <span className="text-sm text-gray-500 dark:text-gray-400">
                                  Toplam Stok: <span className="font-semibold text-white">{getEditedTotalStock()}</span>
                                </span>
                                <Button
                                  size="sm"
                                  onClick={() => handleSaveVariants(product)}
                                  disabled={saving}
                                  className="bg-primary hover:bg-primary/90 text-primary-foreground"
                                >
                                  <Save className="mr-2 h-4 w-4" />
                                  {saving ? "Kaydediliyor..." : "Kaydet"}
                                </Button>
                              </div>
                            </div>

                            {/* Variants Table */}
                            <div className="bg-gray-900 rounded-lg border border-gray-700 overflow-hidden">
                              <div className="grid grid-cols-[1fr_120px_100px_100px] gap-4 px-4 py-2 bg-gray-800 text-xs font-medium text-gray-400 uppercase">
                                <div>Varyant</div>
                                <div>SKU</div>
                                <div className="text-right">Fiyat</div>
                                <div className="text-center">Stok</div>
                              </div>
                              <div className="divide-y divide-gray-700">
                                {product.variants.map((variant) => (
                                  <div key={variant.id} className="grid grid-cols-[1fr_120px_100px_100px] gap-4 px-4 py-3 items-center">
                                    <div className="flex items-center gap-2">
                                      <span className="text-sm text-white">{variant.name}</span>
                                      {variant.options && Object.entries(variant.options).map(([key, val]) => (
                                        <Badge key={key} variant="outline" className="text-[10px] border-gray-600">
                                          {String(val)}
                                        </Badge>
                                      ))}
                                    </div>
                                    <div className="text-sm font-mono text-gray-400">
                                      {variant.sku}
                                    </div>
                                    <div className="text-sm text-gray-300 text-right">
                                      {variant.price ? formatCurrency(variant.price) : "—"}
                                    </div>
                                    <div>
                                      <Input
                                        type="number"
                                        value={editedVariants[variant.id] ?? variant.stock_quantity}
                                        onChange={(e) => handleVariantStockChange(variant.id, parseInt(e.target.value) || 0)}
                                        className={cn(
                                          "h-8 w-full text-center bg-gray-800 border-gray-600 text-white",
                                          (editedVariants[variant.id] ?? variant.stock_quantity) <= 0 && "border-red-500 text-red-400",
                                          (editedVariants[variant.id] ?? variant.stock_quantity) > 0 && (editedVariants[variant.id] ?? variant.stock_quantity) <= 5 && "border-amber-500 text-amber-400"
                                        )}
                                      />
                                    </div>
                                  </div>
                                ))}
                              </div>
                            </div>
                          </div>
                        ) : (
                          <div className="flex items-center justify-between">
                            <div className="text-sm text-gray-500 dark:text-gray-400">
                              Bu ürünün varyasyonu bulunmuyor. Stok ana ürün üzerinden yönetiliyor.
                            </div>
                            <div className="flex items-center gap-3">
                              <Label className="text-sm text-gray-400">Stok:</Label>
                              <Input
                                type="number"
                                value={product.stock_quantity}
                                className="w-24 h-8 bg-gray-800 border-gray-600 text-white text-center"
                                onChange={async (e) => {
                                  const val = parseInt(e.target.value) || 0
                                  await supabase
                                    .from("products")
                                    .update({
                                      stock_quantity: val,
                                      stock_status: val <= 0 ? "out_of_stock" : val <= 5 ? "low_stock" : "in_stock"
                                    })
                                    .eq("id", product.id)
                                  fetchData()
                                }}
                              />
                            </div>
                          </div>
                        )}
                      </div>
                    )}
                  </div>
                )
              })
            )}
          </div>
        </div>
        {/* Footer */}
        <div className="px-6 py-3 border-t border-gray-200 dark:border-gray-700 flex items-center justify-between text-sm text-gray-500 dark:text-gray-400">
          <div className="flex items-center gap-2">
            <span>Sayfa başına:</span>
            <Select defaultValue="10">
              <SelectTrigger className="w-16 h-8 bg-transparent border-gray-700">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="10">10</SelectItem>
                <SelectItem value="25">25</SelectItem>
                <SelectItem value="50">50</SelectItem>
              </SelectContent>
            </Select>
          </div>
          <div>
            Toplam {filteredProducts.length} ürün
          </div>
        </div>
      </div>
    </div>
  )
}
