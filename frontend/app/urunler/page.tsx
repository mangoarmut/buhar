"use client"

import { useState, useMemo, useEffect, Suspense } from "react"
import { useSearchParams } from "next/navigation"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { ProductCard } from "@/components/product-card"
import { QuickViewModal } from "@/components/quick-view-modal"
import { CompareBar } from "@/components/compare-bar"
import type { Product, Category } from "@/lib/data"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Checkbox } from "@/components/ui/checkbox"
import { Search, SlidersHorizontal, X, Loader2 } from "lucide-react"
import { Sheet, SheetContent, SheetHeader, SheetTitle, SheetTrigger } from "@/components/ui/sheet"

// Fetch products and categories from API
async function fetchProductsFromAPI(page = 1, per_page = 12): Promise<{
  products: Product[]
  page: number
  per_page: number
  hasMore: boolean
}> {
  try {
    const res = await fetch(`/api/products?page=${page}&per_page=${per_page}`)
    if (!res.ok) throw new Error('Failed to fetch products')
    return res.json()
  } catch (error) {
    console.error('Error fetching products:', error)
    return { products: [], page: 1, per_page: 12, hasMore: false }
  }
}

async function fetchCategoriesFromAPI(): Promise<Category[]> {
  try {
    const res = await fetch('/api/categories')
    if (!res.ok) throw new Error('Failed to fetch categories')
    return res.json()
  } catch (error) {
    console.error('Error fetching categories:', error)
    return []
  }
}

function ProductsContent() {
  const searchParams = useSearchParams()
  const categoryParam = searchParams.get("kategori")

  const [products, setProducts] = useState<Product[]>([])
  const [categories, setCategories] = useState<Category[]>([])
  const [loading, setLoading] = useState(true)
  const [loadingMore, setLoadingMore] = useState(false)
  const [currentPage, setCurrentPage] = useState(1)
  const [hasMore, setHasMore] = useState(true)
  const [searchQuery, setSearchQuery] = useState("")
  const [selectedCategory, setSelectedCategory] = useState(categoryParam || "all")
  const [sortBy, setSortBy] = useState("default")
  const [inStockOnly, setInStockOnly] = useState(false)
  const [priceRange, setPriceRange] = useState<[number, number]>([0, 5000])
  const [quickViewProduct, setQuickViewProduct] = useState<Product | null>(null)

  // Fetch data on mount
  useEffect(() => {
    async function loadData() {
      setLoading(true)
      const [productsData, categoriesData] = await Promise.all([
        fetchProductsFromAPI(1, 12),
        fetchCategoriesFromAPI()
      ])
      setProducts(productsData.products)
      setHasMore(productsData.hasMore)
      setCurrentPage(1)
      setCategories(categoriesData)
      setLoading(false)
    }
    loadData()
  }, [])

  // Load more products
  const loadMoreProducts = async () => {
    if (loadingMore || !hasMore) return
    setLoadingMore(true)
    const nextPage = currentPage + 1
    const data = await fetchProductsFromAPI(nextPage, 12)
    setProducts(prev => [...prev, ...data.products])
    setHasMore(data.hasMore)
    setCurrentPage(nextPage)
    setLoadingMore(false)
  }

  // Update category when URL param changes
  useEffect(() => {
    if (categoryParam) {
      setSelectedCategory(categoryParam)
    }
  }, [categoryParam])

  const filteredProducts = useMemo(() => {
    let result = [...products]

    if (searchQuery) {
      result = result.filter(
        (p) =>
          p.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
          p.brand.toLowerCase().includes(searchQuery.toLowerCase()) ||
          p.description.toLowerCase().includes(searchQuery.toLowerCase()),
      )
    }

    if (selectedCategory && selectedCategory !== "all") {
      result = result.filter((p) => p.category === selectedCategory)
    }

    if (inStockOnly) {
      result = result.filter((p) => p.inStock)
    }

    result = result.filter((p) => p.price >= priceRange[0] && p.price <= priceRange[1])

    switch (sortBy) {
      case "price-asc":
        result.sort((a, b) => a.price - b.price)
        break
      case "price-desc":
        result.sort((a, b) => b.price - a.price)
        break
      case "rating":
        result.sort((a, b) => b.rating - a.rating)
        break
      case "name":
        result.sort((a, b) => a.name.localeCompare(b.name))
        break
    }

    return result
  }, [products, searchQuery, selectedCategory, sortBy, inStockOnly, priceRange])

  const FilterContent = () => (
    <div className="space-y-6">
      <div>
        <Label className="text-foreground font-semibold mb-3 block">Kategori</Label>
        <div className="space-y-2">
          <div className="flex items-center gap-2">
            <Checkbox
              id="all"
              checked={selectedCategory === "all"}
              onCheckedChange={() => setSelectedCategory("all")}
            />
            <label htmlFor="all" className="text-sm text-foreground cursor-pointer">
              Tüm Kategoriler
            </label>
          </div>
          {categories.map((category) => (
            <div key={category.id} className="flex items-center gap-2">
              <Checkbox
                id={category.slug}
                checked={selectedCategory === category.slug}
                onCheckedChange={() => setSelectedCategory(category.slug)}
              />
              <label htmlFor={category.slug} className="text-sm text-foreground cursor-pointer">
                {category.name} ({category.productCount})
              </label>
            </div>
          ))}
        </div>
      </div>

      <div>
        <Label className="text-foreground font-semibold mb-3 block">Fiyat Aralığı</Label>
        <div className="flex items-center gap-2">
          <Input
            type="number"
            placeholder="Min"
            value={priceRange[0]}
            onChange={(e) => setPriceRange([Number(e.target.value), priceRange[1]])}
            className="w-24 bg-secondary border-border"
          />
          <span className="text-muted-foreground">-</span>
          <Input
            type="number"
            placeholder="Max"
            value={priceRange[1]}
            onChange={(e) => setPriceRange([priceRange[0], Number(e.target.value)])}
            className="w-24 bg-secondary border-border"
          />
        </div>
      </div>

      <div className="flex items-center gap-2">
        <Checkbox
          id="inStock"
          checked={inStockOnly}
          onCheckedChange={(checked) => setInStockOnly(checked as boolean)}
        />
        <label htmlFor="inStock" className="text-sm text-foreground cursor-pointer">
          Sadece Stoktakiler
        </label>
      </div>

      <Button
        variant="outline"
        className="w-full bg-transparent"
        onClick={() => {
          setSelectedCategory("all")
          setPriceRange([0, 5000])
          setInStockOnly(false)
        }}
      >
        <X className="h-4 w-4 mr-2" />
        Filtreleri Temizle
      </Button>
    </div>
  )

  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1">
        <div className="container mx-auto px-4 py-8">
          <div className="mb-8">
            <h1 className="text-3xl font-bold text-foreground">Ürünler</h1>
            <p className="mt-2 text-muted-foreground">
              {loading ? "🎃 Yükleniyor..." : `${filteredProducts.length} ürün bulundu`}
            </p>
          </div>

          <div className="flex gap-8">
            <aside className="hidden w-64 shrink-0 lg:block">
              <div className="sticky top-24 rounded-lg border border-border bg-card p-6">
                <h3 className="font-semibold text-foreground mb-4">Filtreler</h3>
                <FilterContent />
              </div>
            </aside>

            <div className="flex-1">
              <div className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
                <div className="relative flex-1 max-w-md">
                  <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
                  <Input
                    placeholder="Ürün ara..."
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                    className="pl-9 bg-secondary border-border"
                  />
                </div>
                <div className="flex items-center gap-3">
                  <Sheet>
                    <SheetTrigger asChild>
                      <Button variant="outline" className="lg:hidden bg-transparent">
                        <SlidersHorizontal className="h-4 w-4 mr-2" />
                        Filtreler
                      </Button>
                    </SheetTrigger>
                    <SheetContent side="left" className="w-80">
                      <SheetHeader>
                        <SheetTitle>Filtreler</SheetTitle>
                      </SheetHeader>
                      <div className="mt-6">
                        <FilterContent />
                      </div>
                    </SheetContent>
                  </Sheet>

                  <Select value={sortBy} onValueChange={setSortBy}>
                    <SelectTrigger className="w-44 bg-secondary border-border">
                      <SelectValue placeholder="Sırala" />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="default">Varsayılan</SelectItem>
                      <SelectItem value="price-asc">Fiyat: Artan</SelectItem>
                      <SelectItem value="price-desc">Fiyat: Azalan</SelectItem>
                      <SelectItem value="rating">En Yüksek Puan</SelectItem>
                      <SelectItem value="name">İsme Göre</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
              </div>

              {loading ? (
                <div className="flex flex-col items-center justify-center py-16 text-center">
                  <Loader2 className="h-8 w-8 animate-spin text-primary mb-4" />
                  <p className="text-muted-foreground">🎃 Ürünler yükleniyor...</p>
                </div>
              ) : filteredProducts.length > 0 ? (
                <>
                  <div className="grid gap-6 sm:grid-cols-2 xl:grid-cols-3">
                    {filteredProducts.map((product) => (
                      <ProductCard key={product.id} product={product} onQuickView={setQuickViewProduct} />
                    ))}
                  </div>
                  {/* Load More Button - only show when no filters applied */}
                  {hasMore && !searchQuery && selectedCategory === "all" && !inStockOnly && (
                    <div className="flex justify-center mt-8">
                      <Button
                        onClick={loadMoreProducts}
                        disabled={loadingMore}
                        className="px-8"
                      >
                        {loadingMore ? (
                          <>
                            <Loader2 className="h-4 w-4 animate-spin mr-2" />
                            Yükleniyor...
                          </>
                        ) : (
                          "Daha Fazla Yükle"
                        )}
                      </Button>
                    </div>
                  )}
                </>
              ) : (
                <div className="flex flex-col items-center justify-center py-16 text-center">
                  <div className="rounded-full bg-muted p-4 mb-4">
                    <Search className="h-8 w-8 text-muted-foreground" />
                  </div>
                  <h3 className="text-lg font-semibold text-foreground">Ürün Bulunamadı</h3>
                  <p className="text-muted-foreground mt-1">
                    Arama kriterlerinize uygun ürün bulunamadı. Filtreleri değiştirmeyi deneyin.
                  </p>
                </div>
              )}
            </div>
          </div>
        </div>
      </main>
      <Footer />
      <QuickViewModal product={quickViewProduct} onClose={() => setQuickViewProduct(null)} />
      <CompareBar />
    </div>
  )
}

export default function ProductsPage() {
  return (
    <Suspense fallback={<div className="flex min-h-screen items-center justify-center">🎃 Yükleniyor...</div>}>
      <ProductsContent />
    </Suspense>
  )
}
