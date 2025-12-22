"use client"

import { useState, useEffect, useCallback, Suspense } from "react"
import { useSearchParams, useRouter, usePathname } from "next/navigation"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { ProductCard } from "@/components/product-card"
import { QuickViewModal } from "@/components/quick-view-modal"
import { CompareBar } from "@/components/compare-bar"
import type { Product, Category } from "@/lib/data"
import type { Brand } from "@/lib/api/brands"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Checkbox } from "@/components/ui/checkbox"
import { Search, SlidersHorizontal, X, Loader2 } from "lucide-react"
import { Sheet, SheetContent, SheetHeader, SheetTitle, SheetTrigger } from "@/components/ui/sheet"

// Build API URL with filters
function buildApiUrl(params: {
    page?: number
    kategori?: string
    q?: string
    min?: number
    max?: number
    stok?: boolean
    sirala?: string
    marka?: string
}): string {
    const searchParams = new URLSearchParams()
    searchParams.set('page', String(params.page || 1))
    searchParams.set('per_page', '12')

    if (params.kategori && params.kategori !== 'all') {
        searchParams.set('kategori', params.kategori)
    }
    if (params.marka) {
        searchParams.set('marka', params.marka)
    }
    if (params.q) {
        searchParams.set('q', params.q)
    }
    if (params.min && params.min > 0) {
        searchParams.set('min', String(params.min))
    }
    if (params.max && params.max < 5000) {
        searchParams.set('max', String(params.max))
    }
    if (params.stok) {
        searchParams.set('stok', '1')
    }
    if (params.sirala && params.sirala !== 'default') {
        searchParams.set('sirala', params.sirala)
    }

    return `/api/products?${searchParams.toString()}`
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

async function fetchBrandsFromAPI(): Promise<Brand[]> {
    try {
        const res = await fetch('/api/brands')
        if (!res.ok) throw new Error('Failed to fetch brands')
        return res.json()
    } catch (error) {
        console.error('Error fetching brands:', error)
        return []
    }
}

interface ProductListClientProps {
    initialProducts: Product[]
    initialCategories: Category[]
    initialBrands: Brand[]
    initialHasMore: boolean
}

export default function ProductListClient({
    initialProducts,
    initialCategories,
    initialBrands,
    initialHasMore
}: ProductListClientProps) {
    const searchParams = useSearchParams()
    const router = useRouter()
    const pathname = usePathname()

    // Read filters from URL
    const kategoriParam = searchParams.get("kategori") || "all"
    const markaParam = searchParams.get("marka") || null
    const qParam = searchParams.get("q") || ""
    const minParam = parseInt(searchParams.get("min") || "0")
    const maxParam = parseInt(searchParams.get("max") || "5000")
    const stokParam = searchParams.get("stok") === "1"
    const siralaParam = searchParams.get("sirala") || "default"
    const pageParam = parseInt(searchParams.get("page") || "1")

    const [products, setProducts] = useState<Product[]>(initialProducts)
    const [categories, setCategories] = useState<Category[]>(initialCategories)
    const [brands, setBrands] = useState<Brand[]>(initialBrands)
    const [loading, setLoading] = useState(false) // Initially false as we have data
    const [loadingMore, setLoadingMore] = useState(false)
    const [hasMore, setHasMore] = useState(initialHasMore)

    // Local state for inputs (before submitting)
    const [searchQuery, setSearchQuery] = useState(qParam)
    const [priceMin, setPriceMin] = useState(minParam)
    const [priceMax, setPriceMax] = useState(maxParam)

    const [quickViewProduct, setQuickViewProduct] = useState<Product | null>(null)

    // Update URL with new params
    const updateURL = useCallback((updates: Record<string, string | null>) => {
        const params = new URLSearchParams(searchParams.toString())

        Object.entries(updates).forEach(([key, value]) => {
            if (value && value !== 'all' && value !== '0' && value !== '5000' && value !== 'default') {
                params.set(key, value)
            } else {
                params.delete(key)
            }
        })

        // Reset page when filters change
        if (!updates.page) {
            params.delete('page')
        }

        router.push(`${pathname}?${params.toString()}`, { scroll: false })
    }, [searchParams, pathname, router])

    // Fetch products when URL params change - BUT SKIP INITIAL if props provided
    // We need to track if it's the first render or a subsequent change
    const [isFirstRender, setIsFirstRender] = useState(true)

    useEffect(() => {
        if (isFirstRender) {
            setIsFirstRender(false)
            // Since we pass initial data base on URL, we might not need to fetch immediately.
            // However, if the user navigated client-side, the props might be stale if we don't update key.
            // But Next.js re-renders server component on navigation? No, mostly soft nav.
            // Wait, if we use <Link>, Next.js does soft navigation. The props from Server Component WON'T update unless we use `router.refresh()` or similar.
            // Actually standard Next.js App Router behavior: changing SearchParams DOES trigger Server Component re-render if `page.tsx` depends on `searchParams`.
            // So new props WILL come in.
            // So we should sync state with props when props change!
            return
        }

        // Fallback: If we assume Server Component updates props, then we just need to update state from props.
        // BUT, doing full roundtrip to server for every filter change (checkbox) is slow.
        // Hybrid approach: Client-side fetch for filters, Server-side for initial load.

        // Let's stick to client-side fetching for interactions effectively, 
        // BUT we need to avoid double fetching on mount.

        async function loadProducts() {
            setLoading(true)
            try {
                const url = buildApiUrl({
                    page: pageParam,
                    kategori: kategoriParam,
                    marka: markaParam || undefined,
                    q: qParam,
                    min: minParam,
                    max: maxParam,
                    stok: stokParam,
                    sirala: siralaParam
                })

                const res = await fetch(url)
                const data = await res.json()

                if (pageParam === 1) {
                    setProducts(data.products)
                } else {
                    setProducts(prev => [...prev, ...data.products])
                }
                setHasMore(data.hasMore)
            } catch (error) {
                console.error('Error loading products:', error)
            }
            setLoading(false)
        }

        loadProducts()
    }, [kategoriParam, markaParam, qParam, minParam, maxParam, stokParam, siralaParam, pageParam])

    // React to prop updates (Deep comparison or simple check?)
    // If the parent Server Component re-renders with new initialProducts (e.g. strict navigation), we should respect it.
    // But our client-side effect handles the updates. 
    // We just need to ensure `initialProducts` is used correctly on hydration.
    // We did `useState(initialProducts)`. 

    // Fetch categories/brands if empty
    useEffect(() => {
        if (categories.length === 0) fetchCategoriesFromAPI().then(setCategories)
        if (brands.length === 0) fetchBrandsFromAPI().then(setBrands)
    }, [])

    // Sync local search state with URL
    useEffect(() => {
        setSearchQuery(qParam)
    }, [qParam])

    // Handle search submit
    const handleSearch = () => {
        updateURL({ q: searchQuery || null, page: null })
    }

    // Handle search on Enter
    const handleSearchKeyDown = (e: React.KeyboardEvent) => {
        if (e.key === 'Enter') {
            handleSearch()
        }
    }

    // Load more products
    const loadMoreProducts = () => {
        const nextPage = pageParam + 1
        updateURL({ page: String(nextPage) })
    }

    // Check if any filters are active
    const hasActiveFilters = kategoriParam !== 'all' || markaParam || qParam || minParam > 0 || maxParam < 5000 || stokParam

    const FilterContent = () => (
        <div className="space-y-6">
            <div>
                <Label className="text-foreground font-semibold mb-3 block">Kategori</Label>
                <div className="space-y-2">
                    <div className="flex items-center gap-2">
                        <Checkbox
                            id="all"
                            checked={kategoriParam === "all"}
                            onCheckedChange={() => updateURL({ kategori: null, page: null })}
                        />
                        <label htmlFor="all" className="text-sm text-foreground cursor-pointer">
                            Tüm Kategoriler
                        </label>
                    </div>
                    {categories.map((category) => (
                        <div key={category.id} className="flex items-center gap-2">
                            <Checkbox
                                id={category.slug}
                                checked={kategoriParam === category.slug}
                                onCheckedChange={() => updateURL({ kategori: category.slug, page: null })}
                            />
                            <label htmlFor={category.slug} className="text-sm text-foreground cursor-pointer">
                                {category.name} ({category.productCount})
                            </label>
                        </div>
                    ))}
                </div>
            </div>

            <div>
                <Label className="text-foreground font-semibold mb-3 block">Marka</Label>
                <div className="space-y-2">
                    <div className="flex items-center gap-2">
                        <Checkbox
                            id="brand-all"
                            checked={!markaParam}
                            onCheckedChange={() => updateURL({ marka: null, page: null })}
                        />
                        <label htmlFor="brand-all" className="text-sm text-foreground cursor-pointer">
                            Tüm Markalar
                        </label>
                    </div>
                    {brands.map((brand) => (
                        <div key={brand.id} className="flex items-center gap-2">
                            <Checkbox
                                id={`brand-${brand.id}`}
                                checked={markaParam === brand.slug}
                                onCheckedChange={() => updateURL({ marka: brand.slug, page: null })}
                            />
                            <label htmlFor={`brand-${brand.id}`} className="text-sm text-foreground cursor-pointer">
                                {brand.name} {brand.productCount ? `(${brand.productCount})` : ''}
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
                        value={priceMin}
                        onChange={(e) => setPriceMin(Number(e.target.value))}
                        onBlur={() => updateURL({ min: priceMin > 0 ? String(priceMin) : null, page: null })}
                        className="w-24 bg-secondary border-border"
                    />
                    <span className="text-muted-foreground">-</span>
                    <Input
                        type="number"
                        placeholder="Max"
                        value={priceMax}
                        onChange={(e) => setPriceMax(Number(e.target.value))}
                        onBlur={() => updateURL({ max: priceMax < 5000 ? String(priceMax) : null, page: null })}
                        className="w-24 bg-secondary border-border"
                    />
                </div>
            </div>

            <div className="flex items-center gap-2">
                <Checkbox
                    id="inStock"
                    checked={stokParam}
                    onCheckedChange={(checked) => updateURL({ stok: checked ? '1' : null, page: null })}
                />
                <label htmlFor="inStock" className="text-sm text-foreground cursor-pointer">
                    Sadece Stoktakiler
                </label>
            </div>

            {hasActiveFilters && (
                <Button
                    variant="outline"
                    className="w-full bg-transparent"
                    onClick={() => {
                        setPriceMin(0)
                        setPriceMax(5000)
                        setSearchQuery("")
                        router.push(pathname)
                    }}
                >
                    <X className="h-4 w-4 mr-2" />
                    Filtreleri Temizle
                </Button>
            )}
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
                            {loading ? "Yükleniyor..." : `${products.length} ürün bulundu`}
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
                                <div className="relative flex-1 max-w-md flex gap-2">
                                    <div className="relative flex-1">
                                        <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
                                        <Input
                                            placeholder="Ürün ara..."
                                            value={searchQuery}
                                            onChange={(e) => setSearchQuery(e.target.value)}
                                            onKeyDown={handleSearchKeyDown}
                                            className="pl-9 bg-secondary border-border"
                                        />
                                    </div>
                                    <Button onClick={handleSearch} size="icon" variant="secondary">
                                        <Search className="h-4 w-4" />
                                    </Button>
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

                                    <Select
                                        value={siralaParam}
                                        onValueChange={(value) => updateURL({ sirala: value, page: null })}
                                    >
                                        <SelectTrigger className="w-44 bg-secondary border-border">
                                            <SelectValue placeholder="Sırala" />
                                        </SelectTrigger>
                                        <SelectContent>
                                            <SelectItem value="default">Varsayılan</SelectItem>
                                            <SelectItem value="price-asc">Fiyat: Artan</SelectItem>
                                            <SelectItem value="price-desc">Fiyat: Azalan</SelectItem>
                                            <SelectItem value="name">İsme Göre</SelectItem>
                                            <SelectItem value="newest">En Yeni</SelectItem>
                                        </SelectContent>
                                    </Select>
                                </div>
                            </div>

                            {loading && pageParam === 1 ? (
                                <div className="flex flex-col items-center justify-center py-16 text-center">
                                    <Loader2 className="h-8 w-8 animate-spin text-primary mb-4" />
                                    <p className="text-muted-foreground">Ürünler yükleniyor...</p>
                                </div>
                            ) : products.length > 0 ? (
                                <>
                                    <div className="grid gap-6 sm:grid-cols-2 xl:grid-cols-3">
                                        {products.map((product) => (
                                            <ProductCard key={product.id} product={product} onQuickView={setQuickViewProduct} />
                                        ))}
                                    </div>
                                    {/* Load More Button */}
                                    {hasMore && (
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
