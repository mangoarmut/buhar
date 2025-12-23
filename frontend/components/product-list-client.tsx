"use client"

import { useState, useEffect, useCallback, useMemo } from "react"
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
import Fuse from "fuse.js"

// Client Data Fetching Helpers (Fallback if initial Props missing)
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
    allProducts: Product[] // Full dataset from Server
    initialCategories: Category[]
    initialBrands: Brand[]
    // initialHasMore not needed for full client side pagination
}

export default function ProductListClient({
    allProducts = [],
    initialCategories = [],
    initialBrands = []
}: ProductListClientProps) {
    const searchParams = useSearchParams()
    const router = useRouter()
    const pathname = usePathname()

    // Read filters from URL
    const kategoriParam = searchParams.get("kategori") || "all"
    const markaParam = searchParams.get("marka") || null
    const qParam = searchParams.get("q") || ""
    const minParam = parseInt(searchParams.get("min") || "0")
    const maxParam = parseInt(searchParams.get("max") || "10000") // Increased default max
    const stokParam = searchParams.get("stok") === "1"
    const siralaParam = searchParams.get("sirala") || "default"
    const pageParam = parseInt(searchParams.get("page") || "1")

    const [categories, setCategories] = useState<Category[]>(initialCategories)
    const [brands, setBrands] = useState<Brand[]>(initialBrands)

    // Local state for inputs (synced with URL via useEffect)
    const [searchQuery, setSearchQuery] = useState(qParam)
    const [priceMin, setPriceMin] = useState(minParam)
    const [priceMax, setPriceMax] = useState(maxParam)

    const [quickViewProduct, setQuickViewProduct] = useState<Product | null>(null)
    const [selectedAttributes, setSelectedAttributes] = useState<Record<string, string[]>>({})

    // Extract available attributes from products
    const availableAttributes = useMemo(() => {
        const attrs: Record<string, { name: string, values: Set<string> }> = {}
        allProducts.forEach(p => {
            p.specifications?.forEach(spec => {
                if (!attrs[spec.code]) {
                    attrs[spec.code] = { name: spec.name, values: new Set() }
                }
                attrs[spec.code].values.add(spec.value)
            })
        })
        return Object.entries(attrs).map(([code, { name, values }]) => ({
            code,
            name,
            values: Array.from(values).sort()
        }))
    }, [allProducts])

    // Initialize Fuse
    // Memoize Fuse instance
    const fuse = useMemo(() => new Fuse(allProducts, {
        keys: ['name', 'category', 'brand', 'brandName'], // 'brand' is slug, 'brandName' is display
        threshold: 0.3,
        includeScore: true
    }), [allProducts])

    // --- CLIENT SIDE FILTERING LOGIC ---
    const filteredProducts = useMemo(() => {
        let result = allProducts

        // 1. Text Search (Fuse)
        if (qParam) {
            const fuseResult = fuse.search(qParam)
            result = fuseResult.map(r => r.item)
        }

        // 2. Category Filter
        if (kategoriParam && kategoriParam !== 'all') {
            result = result.filter(p => {
                // p.category is slug string
                return typeof p.category === 'string'
                    ? p.category === kategoriParam
                    : (p.category as any)?.slug === kategoriParam
            })
        }

        // 3. Brand Filter
        if (markaParam) {
            result = result.filter(p => {
                // p.brand is slug string (from our page.tsx map)
                return (p.brand as any) === markaParam || (p as any).brandName === markaParam
            })
        }

        // 4. Price Filter
        if (minParam > 0) {
            result = result.filter(p => p.price >= minParam)
        }
        if (maxParam < 10000) {
            result = result.filter(p => p.price <= maxParam)
        }

        // 5. Stock Filter
        if (stokParam) {
            result = result.filter(p => p.inStock)
        }

        // 6. Attribute Filter
        Object.entries(selectedAttributes).forEach(([code, selectedValues]) => {
            if (selectedValues.length > 0) {
                result = result.filter(p =>
                    p.specifications?.some(spec => spec.code === code && selectedValues.includes(spec.value))
                )
            }
        })

        // 7. Sorting
        // Create a copy to sort
        result = [...result]
        if (siralaParam === 'price-asc') {
            result.sort((a, b) => a.price - b.price)
        } else if (siralaParam === 'price-desc') {
            result.sort((a, b) => b.price - a.price)
        } else if (siralaParam === 'name-asc') {
            result.sort((a, b) => a.name.localeCompare(b.name))
        } else if (siralaParam === 'newest') {
            // Assuming isNew or created_at logic. 
            // If we have createdAt in product:
            result.sort((a, b) => {
                const dateA = new Date((a as any).createdAt || 0).getTime()
                const dateB = new Date((b as any).createdAt || 0).getTime()
                return dateB - dateA
            })
        }

        return result
    }, [allProducts, fuse, qParam, kategoriParam, markaParam, minParam, maxParam, stokParam, siralaParam, selectedAttributes])


    // --- CLIENT SIDE PAGINATION ---
    const ITEMS_PER_PAGE = 12
    const totalPages = Math.ceil(filteredProducts.length / ITEMS_PER_PAGE)

    // Ensure current page is valid
    const currentPage = Math.min(Math.max(1, pageParam), Math.max(1, totalPages))

    // Slice data for current page visualization
    // However, the existing UI uses "Load More" style.
    // For Load More with Client Data, we just slice from 0 to CurrentPage * Limit
    const visibleProducts = useMemo(() => {
        return filteredProducts.slice(0, currentPage * ITEMS_PER_PAGE)
    }, [filteredProducts, currentPage])

    const hasMore = visibleProducts.length < filteredProducts.length


    // Update URL with new params
    const updateURL = useCallback((updates: Record<string, string | null>) => {
        const params = new URLSearchParams(searchParams.toString())

        Object.entries(updates).forEach(([key, value]) => {
            if (value && value !== 'all' && value !== '0' && value !== '10000' && value !== 'default') {
                params.set(key, value)
            } else {
                params.delete(key)
            }
        })

        if (!updates.page) {
            params.delete('page')
        }

        router.push(`${pathname}?${params.toString()}`, { scroll: false })
    }, [searchParams, pathname, router])


    // Sync Input State
    useEffect(() => {
        setSearchQuery(qParam)
        setPriceMin(minParam)
        setPriceMax(maxParam)
    }, [qParam, minParam, maxParam])

    // Load Fallback Data if needed
    useEffect(() => {
        if (categories.length === 0) fetchCategoriesFromAPI().then(setCategories)
        if (brands.length === 0) fetchBrandsFromAPI().then(setBrands)
    }, [])

    // Event Handlers
    const handleSearch = () => {
        updateURL({ q: searchQuery || null, page: null })
    }

    const handleSearchKeyDown = (e: React.KeyboardEvent) => {
        if (e.key === 'Enter') handleSearch()
    }

    const loadMoreProducts = () => {
        const nextPage = (pageParam || 1) + 1
        updateURL({ page: String(nextPage) })
    }

    const hasActiveFilters = kategoriParam !== 'all' || markaParam || qParam || minParam > 0 || maxParam < 10000 || stokParam || Object.values(selectedAttributes).some(v => v.length > 0)

    const FilterContent = () => (
        <div className="space-y-6">
            {/* Category Filter */}
            <div>
                <Label className="text-foreground font-semibold mb-3 block">Kategori</Label>
                <div className="space-y-2 max-h-60 overflow-y-auto">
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
                                {category.name}
                            </label>
                        </div>
                    ))}
                </div>
            </div>

            {/* Brand Filter */}
            <div>
                <Label className="text-foreground font-semibold mb-3 block">Marka</Label>
                <div className="space-y-2 max-h-60 overflow-y-auto">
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
                                {brand.name}
                            </label>
                        </div>
                    ))}
                </div>
            </div>

            {/* Price Filter */}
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
                        onBlur={() => updateURL({ max: priceMax < 10000 ? String(priceMax) : null, page: null })}
                        className="w-24 bg-secondary border-border"
                    />
                </div>
            </div>

            {/* Stock Filter */}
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

            {/* Dynamic Attribute Filters */}
            {availableAttributes.map((attr) => (
                <div key={attr.code}>
                    <Label className="text-foreground font-semibold mb-3 block">{attr.name}</Label>
                    <div className="space-y-2 max-h-60 overflow-y-auto">
                        {attr.values.map((value) => {
                            const isChecked = selectedAttributes[attr.code]?.includes(value)
                            return (
                                <div key={value} className="flex items-center gap-2">
                                    <Checkbox
                                        id={`attr-${attr.code}-${value}`}
                                        checked={isChecked}
                                        onCheckedChange={(checked) => {
                                            setSelectedAttributes(prev => {
                                                const current = prev[attr.code] || []
                                                if (checked) {
                                                    return { ...prev, [attr.code]: [...current, value] }
                                                } else {
                                                    const updated = current.filter(v => v !== value)
                                                    if (updated.length === 0) {
                                                        const { [attr.code]: _, ...rest } = prev
                                                        return rest
                                                    }
                                                    return { ...prev, [attr.code]: updated }
                                                }
                                            })
                                        }}
                                    />
                                    <label htmlFor={`attr-${attr.code}-${value}`} className="text-sm text-foreground cursor-pointer">
                                        {value}
                                    </label>
                                </div>
                            )
                        })}
                    </div>
                </div>
            ))}

            {/* Dynamic Attribute Filters */}
            {availableAttributes.map((attr) => (
                <div key={attr.code}>
                    <Label className="text-foreground font-semibold mb-3 block">{attr.name}</Label>
                    <div className="space-y-2 max-h-60 overflow-y-auto">
                        {attr.values.map((value) => {
                            const isChecked = selectedAttributes[attr.code]?.includes(value)
                            return (
                                <div key={value} className="flex items-center gap-2">
                                    <Checkbox
                                        id={`attr-${attr.code}-${value}`}
                                        checked={isChecked}
                                        onCheckedChange={(checked) => {
                                            setSelectedAttributes(prev => {
                                                const current = prev[attr.code] || []
                                                if (checked) {
                                                    return { ...prev, [attr.code]: [...current, value] }
                                                } else {
                                                    const updated = current.filter(v => v !== value)
                                                    if (updated.length === 0) {
                                                        const { [attr.code]: _, ...rest } = prev
                                                        return rest
                                                    }
                                                    return { ...prev, [attr.code]: updated }
                                                }
                                            })
                                        }}
                                    />
                                    <label htmlFor={`attr-${attr.code}-${value}`} className="text-sm text-foreground cursor-pointer">
                                        {value}
                                    </label>
                                </div>
                            )
                        })}
                    </div>
                </div>
            ))}

            {/* Clear Filters */}
            {hasActiveFilters && (
                <Button variant="outline" className="w-full bg-transparent" onClick={() => {
                    setPriceMin(0)
                    setPriceMax(10000)
                    setSearchQuery("")
                    setSelectedAttributes({})
                    router.push(pathname)
                }}>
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
                            {filteredProducts.length} ürün bulundu
                        </p>
                    </div>

                    <div className="flex gap-8">
                        {/* Sidebar Desktop */}
                        <aside className="hidden w-64 shrink-0 lg:block">
                            <div className="sticky top-24 rounded-lg border border-border bg-card p-6">
                                <h3 className="font-semibold text-foreground mb-4">Filtreler</h3>
                                <FilterContent />
                            </div>
                        </aside>

                        {/* Main Grid */}
                        <div className="flex-1">
                            {/* Toolbar */}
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
                                            <SheetHeader><SheetTitle>Filtreler</SheetTitle></SheetHeader>
                                            <div className="mt-6"><FilterContent /></div>
                                        </SheetContent>
                                    </Sheet>

                                    <Select value={siralaParam} onValueChange={(value) => updateURL({ sirala: value, page: null })}>
                                        <SelectTrigger className="w-44 bg-secondary border-border">
                                            <SelectValue placeholder="Sırala" />
                                        </SelectTrigger>
                                        <SelectContent>
                                            <SelectItem value="default">Varsayılan</SelectItem>
                                            <SelectItem value="price-asc">Fiyat: Artan</SelectItem>
                                            <SelectItem value="price-desc">Fiyat: Azalan</SelectItem>
                                            <SelectItem value="name-asc">İsme Göre</SelectItem>
                                            <SelectItem value="newest">En Yeni</SelectItem>
                                        </SelectContent>
                                    </Select>
                                </div>
                            </div>

                            {/* Sub-Category Navigation (Dynamic Parent-Child) */}
                            {(() => {
                                // 1. Find Current Active Category
                                const currentCategory = categories.find(c => c.slug === kategoriParam);

                                // 2. Find Children of Current Category
                                const subCategories = currentCategory
                                    ? categories.filter(c => c.parent_id === currentCategory.id)
                                    : []; // If 'all', show nothing or top-level? Usually nothing or specific featured.

                                if (subCategories.length === 0) return null;

                                return (
                                    <div className="mb-8">
                                        <h3 className="text-lg font-semibold mb-4">{currentCategory?.name} Kategorileri</h3>
                                        <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4">
                                            {subCategories.map(sub => (
                                                <button
                                                    key={sub.id}
                                                    onClick={() => updateURL({ kategori: sub.slug, page: null })}
                                                    className="flex flex-col items-center justify-center p-4 rounded-xl border border-border bg-card hover:bg-accent/50 transition-all group text-center h-full"
                                                >
                                                    {sub.image ? (
                                                        <div className="w-12 h-12 mb-2 rounded-full overflow-hidden bg-muted">
                                                            <img src={sub.image} alt={sub.name} className="w-full h-full object-cover group-hover:scale-110 transition-transform" />
                                                        </div>
                                                    ) : (
                                                        <div className="w-12 h-12 mb-2 rounded-full bg-primary/10 flex items-center justify-center text-primary group-hover:bg-primary/20 transition-colors">
                                                            <SlidersHorizontal className="w-5 h-5" />
                                                        </div>
                                                    )}
                                                    <span className="text-sm font-medium text-foreground group-hover:text-primary transition-colors line-clamp-2">
                                                        {sub.name}
                                                    </span>
                                                    {/* Optional count if available */}
                                                </button>
                                            ))}
                                        </div>
                                    </div>
                                );
                            })()}

                            {/* Product Grid */}
                            {visibleProducts.length > 0 ? (
                                <>
                                    <div className="grid gap-6 sm:grid-cols-2 xl:grid-cols-3">
                                        {visibleProducts.map((product) => (
                                            <ProductCard key={product.id} product={product} onQuickView={setQuickViewProduct} />
                                        ))}
                                    </div>
                                    {/* Load More */}
                                    {hasMore && (
                                        <div className="flex justify-center mt-8">
                                            <Button onClick={loadMoreProducts} className="px-8">
                                                Daha Fazla Göster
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
                                        Filtrelerinizi değiştirerek tekrar deneyin.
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
