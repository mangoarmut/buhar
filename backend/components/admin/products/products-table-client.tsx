"use client"

import { useState, useEffect, useCallback, useMemo, useTransition } from "react"
import { useRouter, useSearchParams, usePathname } from "next/navigation"
import type { Product, Category } from "@/lib/types"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Switch } from "@/components/ui/switch"
import { Skeleton } from "@/components/ui/skeleton"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import {
  Search,
  Package,
  ChevronLeft,
  ChevronRight,
  ChevronDown,
  ChevronUp,
  Pencil,
  Trash2,
  X,
  Check,
  ImageIcon,
  Plus,
  CheckSquare,
  Square,
  Loader2
} from "lucide-react"
import Link from "next/link"
import Image from "next/image"
import { createClient } from "@/lib/supabase/client"
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog"
import { cn } from "@/lib/utils"
import { toast } from "sonner"

interface ProductWithCategory extends Product {
  category?: Category | null
}

interface ProductsTableClientProps {
  products: ProductWithCategory[]
  totalCount: number
  currentPage: number
  totalPages: number
  limit: number
  currentQuery: string
  currentStatus: string
  currentSort: string
  currentOrder: string
  currentCategory: string
  currentFeatured: string
  categories: { id: string; name: string }[]
}

const stockStatusLabels: Record<string, { label: string; className: string }> = {
  in_stock: { label: "Stokta", className: "text-green-400" },
  out_of_stock: { label: "Tükendi", className: "text-red-400" },
  low_stock: { label: "Az Kaldı", className: "text-amber-400" },
}

export function ProductsTableClient({
  products,
  totalCount,
  currentPage,
  totalPages,
  limit,
  currentQuery,
  currentStatus,
  currentSort,
  currentOrder,
  currentCategory,
  currentFeatured,
  categories,
}: ProductsTableClientProps) {
  const router = useRouter()
  const pathname = usePathname()
  const searchParams = useSearchParams()
  const [isPending, startTransition] = useTransition()
  const supabase = useMemo(() => createClient(), [])

  const [searchInput, setSearchInput] = useState(currentQuery)
  const [expandedId, setExpandedId] = useState<string | null>(null)
  const [editForm, setEditForm] = useState<Partial<Product>>({})
  const [deleteId, setDeleteId] = useState<string | null>(null)
  const [isDeleting, setIsDeleting] = useState(false)
  const [isSaving, setIsSaving] = useState(false)

  // Bulk edit state
  const [selectedIds, setSelectedIds] = useState<Set<string>>(new Set())
  const [bulkAction, setBulkAction] = useState("")
  const [bulkValue, setBulkValue] = useState("")
  const [isBulkProcessing, setIsBulkProcessing] = useState(false)

  // Debounce search
  useEffect(() => {
    const timer = setTimeout(() => {
      if (searchInput !== currentQuery) {
        updateURL({ q: searchInput, page: "1" })
      }
    }, 300)
    return () => clearTimeout(timer)
  }, [searchInput])

  const updateURL = useCallback(
    (updates: Record<string, string>) => {
      const params = new URLSearchParams(searchParams.toString())

      Object.entries(updates).forEach(([key, value]) => {
        if (value && value !== "all" && value !== "") {
          params.set(key, value)
        } else {
          params.delete(key)
        }
      })

      startTransition(() => {
        router.push(`${pathname}?${params.toString()}`)
      })
    },
    [searchParams, pathname, router],
  )

  const handleStatusFilter = (status: string) => {
    updateURL({ status, page: "1" })
  }

  const handleCategoryFilter = (category: string) => {
    updateURL({ category, page: "1" })
  }

  const handleFeaturedFilter = (featured: string) => {
    updateURL({ featured, page: "1" })
  }

  const handleLimitChange = (newLimit: string) => {
    updateURL({ limit: newLimit, page: "1" })
  }

  const handleSort = (column: string) => {
    let newOrder = "asc"
    if (currentSort === column && currentOrder === "asc") {
      newOrder = "desc"
    }
    updateURL({ sort: column, order: newOrder, page: "1" })
  }

  // Sortable column header component
  const SortHeader = ({ column, label, className = "" }: { column: string; label: string; className?: string }) => (
    <div
      className={cn("flex items-center gap-1 cursor-pointer hover:text-primary transition-colors", className)}
      onClick={() => handleSort(column)}
    >
      <span>{label}</span>
      {currentSort === column && (
        currentOrder === "asc"
          ? <ChevronUp className="h-3 w-3 text-primary" />
          : <ChevronDown className="h-3 w-3 text-primary" />
      )}
    </div>
  )

  const handlePageChange = (newPage: number) => {
    updateURL({ page: newPage.toString() })
  }

  const toggleExpand = (product: ProductWithCategory) => {
    if (expandedId === product.id) {
      setExpandedId(null)
      setEditForm({})
    } else {
      setExpandedId(product.id)
      setEditForm({
        name: product.name,
        sku: product.sku,
        price: product.price,
        compare_price: product.compare_price,
        stock_quantity: product.stock_quantity,
        is_active: product.is_active,
        is_featured: product.is_featured,
      })
    }
  }

  const handleSave = async () => {
    if (!expandedId) return
    setIsSaving(true)

    try {
      const { error } = await supabase
        .from("products")
        .update({
          name: editForm.name,
          sku: editForm.sku,
          price: editForm.price,
          compare_price: editForm.compare_price,
          stock_quantity: editForm.stock_quantity,
          is_active: editForm.is_active,
          is_featured: editForm.is_featured,
          stock_status: (editForm.stock_quantity || 0) <= 0
            ? "out_of_stock"
            : (editForm.stock_quantity || 0) <= 5
              ? "low_stock"
              : "in_stock"
        })
        .eq("id", expandedId)

      if (error) throw error

      toast.success("Ürün güncellendi")
      router.refresh()
      setExpandedId(null)
    } catch (error) {
      toast.error("Güncelleme başarısız")
    } finally {
      setIsSaving(false)
    }
  }

  const toggleActive = async (id: string, currentState: boolean) => {
    try {
      await supabase
        .from("products")
        .update({ is_active: !currentState })
        .eq("id", id)

      router.refresh()
    } catch (error) {
      toast.error("Güncelleme başarısız")
    }
  }

  const handleDelete = async () => {
    if (!deleteId) return
    setIsDeleting(true)

    const { error } = await supabase.from("products").delete().eq("id", deleteId)

    if (!error) {
      router.refresh()
      toast.success("Ürün silindi")
    }

    setIsDeleting(false)
    setDeleteId(null)
  }

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat("tr-TR", {
      style: "currency",
      currency: "TRY",
    }).format(amount)
  }

  // Bulk selection helpers
  const toggleSelectAll = () => {
    if (selectedIds.size === products.length) {
      setSelectedIds(new Set())
    } else {
      setSelectedIds(new Set(products.map(p => p.id)))
    }
  }

  const toggleSelectOne = (id: string) => {
    const newSet = new Set(selectedIds)
    if (newSet.has(id)) {
      newSet.delete(id)
    } else {
      newSet.add(id)
    }
    setSelectedIds(newSet)
  }

  const handleBulkAction = async () => {
    if (!bulkAction || selectedIds.size === 0) return

    setIsBulkProcessing(true)
    const ids = Array.from(selectedIds)

    try {
      if (bulkAction === "delete") {
        const { error } = await supabase.from("products").delete().in("id", ids)
        if (error) throw error
        toast.success(`${ids.length} ürün silindi`)
      } else if (bulkAction === "activate") {
        const { error } = await supabase.from("products").update({ is_active: true }).in("id", ids)
        if (error) throw error
        toast.success(`${ids.length} ürün aktif yapıldı`)
      } else if (bulkAction === "deactivate") {
        const { error } = await supabase.from("products").update({ is_active: false }).in("id", ids)
        if (error) throw error
        toast.success(`${ids.length} ürün pasif yapıldı`)
      } else if (bulkAction === "stock_in") {
        const { error } = await supabase.from("products").update({ stock_status: "in_stock" }).in("id", ids)
        if (error) throw error
        toast.success(`${ids.length} ürün stokta olarak işaretlendi`)
      } else if (bulkAction === "stock_out") {
        const { error } = await supabase.from("products").update({ stock_status: "out_of_stock" }).in("id", ids)
        if (error) throw error
        toast.success(`${ids.length} ürün tükendi olarak işaretlendi`)
      } else if (bulkAction === "price_fixed_add" && bulkValue) {
        const amount = Number(bulkValue)
        for (const id of ids) {
          const product = products.find(p => p.id === id)
          if (product) {
            await supabase.from("products").update({ price: product.price + amount }).eq("id", id)
          }
        }
        toast.success(`${ids.length} ürüne +${amount}₺ eklendi`)
      } else if (bulkAction === "price_fixed_sub" && bulkValue) {
        const amount = Number(bulkValue)
        for (const id of ids) {
          const product = products.find(p => p.id === id)
          if (product) {
            await supabase.from("products").update({ price: Math.max(0, product.price - amount) }).eq("id", id)
          }
        }
        toast.success(`${ids.length} üründen -${amount}₺ çıkarıldı`)
      } else if (bulkAction === "price_percent_add" && bulkValue) {
        const percent = Number(bulkValue) / 100
        for (const id of ids) {
          const product = products.find(p => p.id === id)
          if (product) {
            await supabase.from("products").update({ price: Math.round(product.price * (1 + percent)) }).eq("id", id)
          }
        }
        toast.success(`${ids.length} ürüne +%${bulkValue} zam yapıldı`)
      } else if (bulkAction === "price_percent_sub" && bulkValue) {
        const percent = Number(bulkValue) / 100
        for (const id of ids) {
          const product = products.find(p => p.id === id)
          if (product) {
            await supabase.from("products").update({ price: Math.round(product.price * (1 - percent)) }).eq("id", id)
          }
        }
        toast.success(`${ids.length} üründen -%${bulkValue} indirim yapıldı`)
      }

      setSelectedIds(new Set())
      setBulkAction("")
      setBulkValue("")
      router.refresh()
    } catch (err) {
      console.error("Bulk action error:", err)
      toast.error("İşlem başarısız")
    } finally {
      setIsBulkProcessing(false)
    }
  }

  return (
    <>
      {/* Filters */}
      <div className="bg-card border border-border rounded-lg p-4 mb-4">
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div className="flex flex-col gap-4 sm:flex-row sm:items-center flex-1">
            <div className="relative flex-1 w-full sm:max-w-sm">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input
                placeholder="Ürün adı veya SKU ile ara..."
                value={searchInput}
                onChange={(e) => setSearchInput(e.target.value)}
                className="pl-9 bg-secondary border-border"
              />
            </div>
            <Select value={currentStatus} onValueChange={handleStatusFilter}>
              <SelectTrigger className="w-full sm:w-[140px] bg-secondary border-border">
                <SelectValue placeholder="Stok Durumu" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">Tüm Stok</SelectItem>
                <SelectItem value="in_stock">Stokta</SelectItem>
                <SelectItem value="low_stock">Az Kaldı</SelectItem>
                <SelectItem value="out_of_stock">Tükendi</SelectItem>
              </SelectContent>
            </Select>
            <Select value={currentCategory} onValueChange={handleCategoryFilter}>
              <SelectTrigger className="w-full sm:w-[140px] bg-secondary border-border">
                <SelectValue placeholder="Kategori" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">Tüm Kategoriler</SelectItem>
                {categories.map((cat) => (
                  <SelectItem key={cat.id} value={cat.id}>{cat.name}</SelectItem>
                ))}
              </SelectContent>
            </Select>
            <Select value={currentFeatured} onValueChange={handleFeaturedFilter}>
              <SelectTrigger className="w-full sm:w-[130px] bg-secondary border-border">
                <SelectValue placeholder="Öne Çıkan" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">Tümü</SelectItem>
                <SelectItem value="yes">Öne Çıkan</SelectItem>
                <SelectItem value="no">Normal</SelectItem>
              </SelectContent>
            </Select>
          </div>

          <div className="flex items-center gap-2">
            <Select value={limit.toString()} onValueChange={handleLimitChange}>
              <SelectTrigger className="w-[100px] bg-secondary border-border">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="10">10</SelectItem>
                <SelectItem value="25">25</SelectItem>
                <SelectItem value="50">50</SelectItem>
              </SelectContent>
            </Select>
            <Button asChild className="bg-primary text-primary-foreground hover:bg-primary/90">
              <Link href="/dashboard/products/new">
                <Plus className="mr-2 h-4 w-4" />
                Yeni
              </Link>
            </Button>
          </div>
        </div>
      </div>

      {/* Bulk Actions Toolbar */}
      {selectedIds.size > 0 && (
        <div className="bg-primary/10 border border-primary/30 rounded-lg p-3 mb-4 flex flex-wrap items-center gap-3">
          <span className="text-sm font-medium text-primary">
            {selectedIds.size} ürün seçili
          </span>
          <div className="h-4 w-px bg-primary/30" />
          <Select value={bulkAction} onValueChange={setBulkAction}>
            <SelectTrigger className="w-[180px] bg-secondary border-border text-sm">
              <SelectValue placeholder="Toplu işlem seç..." />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="activate">Aktif Yap</SelectItem>
              <SelectItem value="deactivate">Pasif Yap</SelectItem>
              <SelectItem value="stock_in">Stokta İşaretle</SelectItem>
              <SelectItem value="stock_out">Tükendi İşaretle</SelectItem>
              <SelectItem value="price_fixed_add">Fiyata Ekle (+₺)</SelectItem>
              <SelectItem value="price_fixed_sub">Fiyattan Çıkar (-₺)</SelectItem>
              <SelectItem value="price_percent_add">Zam Yap (+%)</SelectItem>
              <SelectItem value="price_percent_sub">İndirim Yap (-%)</SelectItem>
              <SelectItem value="delete">Sil</SelectItem>
            </SelectContent>
          </Select>
          {(bulkAction.startsWith("price_")) && (
            <Input
              type="number"
              placeholder={bulkAction.includes("percent") ? "Yüzde (örn: 10)" : "Tutar (₺)"}
              value={bulkValue}
              onChange={(e) => setBulkValue(e.target.value)}
              className="w-[120px] bg-secondary border-border text-sm"
            />
          )}
          <Button
            size="sm"
            onClick={handleBulkAction}
            disabled={!bulkAction || isBulkProcessing || (bulkAction.startsWith("price_") && !bulkValue)}
            className="bg-primary text-primary-foreground hover:bg-primary/90"
          >
            {isBulkProcessing ? (
              <>
                <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                İşleniyor...
              </>
            ) : (
              "Uygula"
            )}
          </Button>
          <Button
            size="sm"
            variant="ghost"
            onClick={() => { setSelectedIds(new Set()); setBulkAction(""); setBulkValue("") }}
            className="text-muted-foreground hover:text-card-foreground"
          >
            İptal
          </Button>
        </div>
      )}

      {/* Mobile Cards View */}
      <div className="md:hidden space-y-3">
        {isPending ? (
          <div className="bg-card border border-border rounded-lg px-6 py-12 text-center text-muted-foreground">
            Yükleniyor...
          </div>
        ) : products.length === 0 ? (
          <div className="bg-card border border-border rounded-lg px-6 py-12 text-center text-muted-foreground">
            <Package className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Ürün bulunamadı</p>
          </div>
        ) : (
          <>
            {products.map((product) => {
              const stockStatus = stockStatusLabels[product.stock_status] || stockStatusLabels.in_stock

              return (
                <div key={product.id} className="bg-card border border-border rounded-lg p-4">
                  <div className="flex gap-3">
                    {/* Image */}
                    <div className="w-16 h-16 rounded-lg bg-secondary flex items-center justify-center overflow-hidden shrink-0">
                      {product.image_url ? (
                        <Image
                          src={product.image_url}
                          alt={product.name}
                          width={64}
                          height={64}
                          className="object-cover w-full h-full"
                        />
                      ) : (
                        <ImageIcon className="h-6 w-6 text-muted-foreground" />
                      )}
                    </div>

                    {/* Info */}
                    <div className="flex-1 min-w-0">
                      <div className="flex items-start justify-between gap-2">
                        <div className="min-w-0">
                          <p className="font-medium text-card-foreground truncate">{product.name}</p>
                          <p className="text-xs text-primary font-mono">{product.sku}</p>
                        </div>
                        <div
                          className="cursor-pointer"
                          onClick={(e) => { e.stopPropagation(); toggleSelectOne(product.id) }}
                        >
                          {selectedIds.has(product.id) ? (
                            <CheckSquare className="h-5 w-5 text-primary" />
                          ) : (
                            <Square className="h-5 w-5 text-muted-foreground" />
                          )}
                        </div>
                      </div>

                      <div className="flex items-center gap-3 mt-2 text-sm">
                        <span className="font-semibold text-card-foreground">{formatCurrency(product.price)}</span>
                        <span className={cn("text-xs", stockStatus.className)}>
                          Stok: {product.stock_quantity}
                        </span>
                        {product.is_active ? (
                          <Check className="h-4 w-4 text-green-500" />
                        ) : (
                          <X className="h-4 w-4 text-muted-foreground" />
                        )}
                      </div>

                      {product.category && (
                        <Badge variant="outline" className="mt-2 text-[10px] border-border">
                          {product.category.name}
                        </Badge>
                      )}
                    </div>
                  </div>

                  <div className="flex gap-2 mt-3 pt-3 border-t border-border">
                    <Button
                      variant="outline"
                      size="sm"
                      className="flex-1"
                      onClick={() => toggleExpand(product)}
                    >
                      {expandedId === product.id ? "Gizle" : "Düzenle"}
                    </Button>
                    <Button variant="outline" size="sm" asChild className="flex-1">
                      <Link href={`/dashboard/products/${product.id}/edit`}>
                        <Pencil className="h-4 w-4 mr-1" />
                        Detay
                      </Link>
                    </Button>
                  </div>

                  {/* Expanded Edit Form */}
                  {expandedId === product.id && (
                    <div className="mt-4 pt-4 border-t border-border space-y-3">
                      <div className="grid grid-cols-2 gap-3">
                        <div>
                          <Label className="text-muted-foreground text-xs">Fiyat (₺)</Label>
                          <Input
                            type="number"
                            step="0.01"
                            value={editForm.price || 0}
                            onChange={(e) => setEditForm({ ...editForm, price: parseFloat(e.target.value) || 0 })}
                            className="mt-1 bg-secondary border-border"
                          />
                        </div>
                        <div>
                          <Label className="text-muted-foreground text-xs">Stok</Label>
                          <Input
                            type="number"
                            value={editForm.stock_quantity || 0}
                            onChange={(e) => setEditForm({ ...editForm, stock_quantity: parseInt(e.target.value) || 0 })}
                            className="mt-1 bg-secondary border-border"
                          />
                        </div>
                      </div>
                      <div className="flex items-center justify-between">
                        <div className="flex items-center gap-4">
                          <div className="flex items-center gap-2">
                            <Label className="text-muted-foreground text-xs">Aktif</Label>
                            <Switch
                              checked={editForm.is_active}
                              onCheckedChange={(checked) => setEditForm({ ...editForm, is_active: checked })}
                            />
                          </div>
                          <div className="flex items-center gap-2">
                            <Label className="text-muted-foreground text-xs">Öne Çıkan</Label>
                            <Switch
                              checked={editForm.is_featured}
                              onCheckedChange={(checked) => setEditForm({ ...editForm, is_featured: checked })}
                            />
                          </div>
                        </div>
                      </div>
                      <div className="flex gap-2">
                        <Button
                          variant="ghost"
                          size="sm"
                          className="text-destructive"
                          onClick={() => setDeleteId(product.id)}
                        >
                          <Trash2 className="h-4 w-4" />
                        </Button>
                        <Button
                          size="sm"
                          onClick={handleSave}
                          disabled={isSaving}
                          className="flex-1 bg-primary text-primary-foreground"
                        >
                          {isSaving ? "..." : "Kaydet"}
                        </Button>
                      </div>
                    </div>
                  )}
                </div>
              )
            })}

            {/* Mobile Pagination */}
            <div className="bg-card border border-border rounded-lg px-4 py-3 flex items-center justify-between text-sm text-muted-foreground">
              <div>Toplam {totalCount}</div>
              <div className="flex items-center gap-2">
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={() => handlePageChange(currentPage - 1)}
                  disabled={currentPage <= 1 || isPending}
                >
                  <ChevronLeft className="h-4 w-4" />
                </Button>
                <span className="px-2">{currentPage} / {totalPages || 1}</span>
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={() => handlePageChange(currentPage + 1)}
                  disabled={currentPage >= totalPages || isPending}
                >
                  <ChevronRight className="h-4 w-4" />
                </Button>
              </div>
            </div>
          </>
        )}
      </div>

      {/* Desktop Products Table */}
      <div className="hidden md:block bg-card border border-border rounded-lg overflow-hidden">
        {/* Horizontal scroll wrapper for mobile */}
        <div className="overflow-x-auto">
          {/* Header */}
          <div className="grid grid-cols-[40px_60px_100px_1fr_100px_80px_80px_50px] gap-4 px-6 py-3 bg-secondary/50 border-b border-border text-xs font-medium text-muted-foreground uppercase tracking-wider min-w-[750px]">
            <div
              className="flex items-center cursor-pointer"
              onClick={toggleSelectAll}
            >
              {selectedIds.size === products.length && products.length > 0 ? (
                <CheckSquare className="h-4 w-4 text-primary" />
              ) : (
                <Square className="h-4 w-4" />
              )}
            </div>
            <div></div>
            <SortHeader column="sku" label="SKU" />
            <SortHeader column="name" label="Ürün Adı" />
            <SortHeader column="price" label="Fiyat" className="justify-end" />
            <SortHeader column="stock" label="Stok" className="justify-center" />
            <div className="text-center">Aktif</div>
            <div></div>
          </div>

          {/* Body */}
          <div className="divide-y divide-border min-w-[750px]">
            {isPending ? (
              <div className="px-6 py-12 text-center text-muted-foreground">Yükleniyor...</div>
            ) : products.length === 0 ? (
              <div className="px-6 py-12 text-center text-muted-foreground">
                <Package className="h-12 w-12 mx-auto mb-4 opacity-50" />
                <p>Ürün bulunamadı</p>
              </div>
            ) : (
              products.map((product) => (
                <div key={product.id}>
                  {/* Row */}
                  <div
                    className={cn(
                      "grid grid-cols-[40px_60px_100px_1fr_100px_80px_80px_50px] gap-4 px-6 py-4 items-center transition-colors",
                      expandedId === product.id
                        ? "bg-secondary/50"
                        : "hover:bg-secondary/30",
                      selectedIds.has(product.id) && "bg-primary/5"
                    )}
                  >
                    {/* Checkbox */}
                    <div
                      className="flex items-center cursor-pointer"
                      onClick={(e) => { e.stopPropagation(); toggleSelectOne(product.id) }}
                    >
                      {selectedIds.has(product.id) ? (
                        <CheckSquare className="h-4 w-4 text-primary" />
                      ) : (
                        <Square className="h-4 w-4 text-muted-foreground hover:text-primary" />
                      )}
                    </div>

                    {/* Image */}
                    <div
                      className="w-10 h-10 rounded-lg bg-secondary flex items-center justify-center overflow-hidden cursor-pointer"
                      onClick={() => toggleExpand(product)}
                    >
                      {product.image_url ? (
                        <Image
                          src={product.image_url}
                          alt={product.name}
                          width={40}
                          height={40}
                          className="object-cover w-full h-full"
                        />
                      ) : (
                        <ImageIcon className="h-4 w-4 text-muted-foreground" />
                      )}
                    </div>

                    {/* SKU */}
                    <div
                      className="text-sm font-mono text-primary cursor-pointer"
                      onClick={() => toggleExpand(product)}
                    >
                      {product.sku}
                    </div>

                    {/* Name */}
                    <div
                      className="flex items-center gap-2 cursor-pointer"
                      onClick={() => toggleExpand(product)}
                    >
                      <span className="text-sm font-medium text-card-foreground truncate">
                        {product.name}
                      </span>
                      {product.is_featured && (
                        <Badge variant="outline" className="text-[10px] border-primary/50 text-primary">
                          Öne Çıkan
                        </Badge>
                      )}
                      {product.category && (
                        <Badge variant="outline" className="text-[10px] border-border">
                          {product.category.name}
                        </Badge>
                      )}
                    </div>

                    {/* Price */}
                    <div
                      className="text-sm text-right cursor-pointer"
                      onClick={() => toggleExpand(product)}
                    >
                      <span className="font-medium text-card-foreground">
                        {formatCurrency(product.price)}
                      </span>
                      {product.compare_price && (
                        <span className="block text-xs text-muted-foreground line-through">
                          {formatCurrency(product.compare_price)}
                        </span>
                      )}
                    </div>

                    {/* Stock */}
                    <div
                      className="text-center cursor-pointer"
                      onClick={() => toggleExpand(product)}
                    >
                      <span className={cn(
                        "text-sm font-semibold",
                        stockStatusLabels[product.stock_status]?.className || ""
                      )}>
                        {product.stock_quantity}
                      </span>
                    </div>

                    {/* Active */}
                    <div className="flex justify-center" onClick={(e) => e.stopPropagation()}>
                      {product.is_active ? (
                        <Check
                          className="h-5 w-5 text-green-500 cursor-pointer hover:text-green-400"
                          onClick={() => toggleActive(product.id, product.is_active)}
                        />
                      ) : (
                        <X
                          className="h-5 w-5 text-muted-foreground cursor-pointer hover:text-card-foreground"
                          onClick={() => toggleActive(product.id, product.is_active)}
                        />
                      )}
                    </div>

                    {/* Expand */}
                    <div
                      className="flex justify-center cursor-pointer"
                      onClick={() => toggleExpand(product)}
                    >
                      {expandedId === product.id ? (
                        <ChevronUp className="h-5 w-5 text-primary" />
                      ) : (
                        <ChevronDown className="h-5 w-5 text-muted-foreground hover:text-primary" />
                      )}
                    </div>
                  </div>

                  {/* Expanded Content */}
                  {expandedId === product.id && (
                    <div className="px-6 py-6 bg-secondary/30 border-t border-border">
                      <div className="grid grid-cols-12 gap-6">
                        {/* Image Section */}
                        <div className="col-span-2">
                          <div className="aspect-square rounded-lg bg-secondary flex items-center justify-center overflow-hidden">
                            {product.image_url ? (
                              <Image
                                src={product.image_url}
                                alt={product.name}
                                width={200}
                                height={200}
                                className="object-cover w-full h-full"
                              />
                            ) : (
                              <ImageIcon className="h-12 w-12 text-muted-foreground" />
                            )}
                          </div>
                        </div>

                        {/* Form Fields */}
                        <div className="col-span-7 grid grid-cols-2 gap-4">
                          <div className="col-span-2">
                            <Label className="text-muted-foreground text-xs">Ürün Adı *</Label>
                            <Input
                              value={editForm.name || ""}
                              onChange={(e) => setEditForm({ ...editForm, name: e.target.value })}
                              className="mt-1 bg-secondary border-border"
                            />
                          </div>
                          <div>
                            <Label className="text-muted-foreground text-xs">SKU *</Label>
                            <Input
                              value={editForm.sku || ""}
                              onChange={(e) => setEditForm({ ...editForm, sku: e.target.value })}
                              className="mt-1 bg-secondary border-border font-mono"
                            />
                          </div>
                          <div>
                            <Label className="text-muted-foreground text-xs">Stok Adedi</Label>
                            <Input
                              type="number"
                              value={editForm.stock_quantity || 0}
                              onChange={(e) => setEditForm({ ...editForm, stock_quantity: parseInt(e.target.value) || 0 })}
                              className="mt-1 bg-secondary border-border"
                            />
                          </div>
                          <div>
                            <Label className="text-muted-foreground text-xs">Satış Fiyatı (₺)</Label>
                            <Input
                              type="number"
                              step="0.01"
                              value={editForm.price || 0}
                              onChange={(e) => setEditForm({ ...editForm, price: parseFloat(e.target.value) || 0 })}
                              className="mt-1 bg-secondary border-border"
                            />
                          </div>
                          <div>
                            <Label className="text-muted-foreground text-xs">Karşılaştırma Fiyatı (₺)</Label>
                            <Input
                              type="number"
                              step="0.01"
                              value={editForm.compare_price || ""}
                              onChange={(e) => setEditForm({ ...editForm, compare_price: parseFloat(e.target.value) || undefined })}
                              className="mt-1 bg-secondary border-border"
                            />
                          </div>
                        </div>

                        {/* Right Side - Status */}
                        <div className="col-span-3 space-y-4">
                          <div className="flex items-center justify-between">
                            <Label className="text-muted-foreground text-xs">Aktif</Label>
                            <Switch
                              checked={editForm.is_active}
                              onCheckedChange={(checked) => setEditForm({ ...editForm, is_active: checked })}
                            />
                          </div>
                          <div className="flex items-center justify-between">
                            <Label className="text-muted-foreground text-xs">Öne Çıkan</Label>
                            <Switch
                              checked={editForm.is_featured}
                              onCheckedChange={(checked) => setEditForm({ ...editForm, is_featured: checked })}
                            />
                          </div>
                          {product.category && (
                            <div>
                              <Label className="text-muted-foreground text-xs">Kategori</Label>
                              <Badge variant="outline" className="mt-1 border-border">
                                {product.category.name}
                              </Badge>
                            </div>
                          )}
                        </div>
                      </div>

                      {/* Actions */}
                      <div className="flex items-center justify-between mt-6 pt-4 border-t border-border">
                        <div className="flex gap-2">
                          <Button
                            variant="ghost"
                            className="text-destructive hover:text-destructive hover:bg-destructive/10"
                            onClick={() => setDeleteId(product.id)}
                          >
                            <Trash2 className="mr-2 h-4 w-4" />
                            Sil
                          </Button>
                          <Button
                            variant="outline"
                            asChild
                            className="border-border"
                          >
                            <Link href={`/dashboard/products/${product.id}/edit`}>
                              <Pencil className="mr-2 h-4 w-4" />
                              Tam Düzenleme
                            </Link>
                          </Button>
                        </div>
                        <Button
                          onClick={handleSave}
                          disabled={isSaving}
                          className="bg-primary text-primary-foreground hover:bg-primary/90"
                        >
                          {isSaving ? "Kaydediliyor..." : "Kaydet"}
                        </Button>
                      </div>
                    </div>
                  )}
                </div>
              ))
            )}
          </div>
        </div>

        {/* Footer / Pagination */}
        <div className="px-6 py-3 border-t border-border flex items-center justify-between text-sm text-muted-foreground">
          <div>
            Toplam {totalCount} üründen {Math.min((currentPage - 1) * limit + 1, totalCount)}-
            {Math.min(currentPage * limit, totalCount)} arası
          </div>
          <div className="flex items-center gap-2">
            <Button
              variant="ghost"
              size="sm"
              onClick={() => handlePageChange(currentPage - 1)}
              disabled={currentPage <= 1 || isPending}
            >
              <ChevronLeft className="h-4 w-4" />
            </Button>
            <span className="px-2">
              {currentPage} / {totalPages || 1}
            </span>
            <Button
              variant="ghost"
              size="sm"
              onClick={() => handlePageChange(currentPage + 1)}
              disabled={currentPage >= totalPages || isPending}
            >
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
        </div>
      </div>

      {/* Delete Dialog */}
      <AlertDialog open={!!deleteId} onOpenChange={() => setDeleteId(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Ürünü silmek istediğinize emin misiniz?</AlertDialogTitle>
            <AlertDialogDescription>Bu işlem geri alınamaz. Ürün kalıcı olarak silinecektir.</AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>İptal</AlertDialogCancel>
            <AlertDialogAction
              onClick={handleDelete}
              disabled={isDeleting}
              className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
            >
              {isDeleting ? "Siliniyor..." : "Sil"}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  )
}
