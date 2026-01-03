"use client"

import { useState, useEffect } from "react"
import { OptimizedImage } from "@/components/optimized-image"
import Link from "next/link"
import { useRouter } from "next/navigation"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { ProductCard } from "@/components/product-card"
import { RecentlyViewed } from "@/components/recently-viewed"
import { CompareBar } from "@/components/compare-bar"
import { ReviewForm } from "@/components/review-form"
import { ReviewList } from "@/components/review-list"
import { RatingSummary } from "@/components/rating-summary"
import { useCart } from "@/lib/cart-context"
import { useFavorites } from "@/lib/favorites-context"
import { useCompare } from "@/lib/compare-context"
import { useRecentlyViewed } from "@/lib/recently-viewed-context"
import { useToast } from "@/lib/toast-context"
import type { Product, Category } from "@/lib/data"
import { generateProductReviewSchema } from "@/lib/schema"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs"
import {
    ShoppingCart,
    Heart,
    Share2,
    Star,
    Minus,
    Plus,
    Truck,
    Shield,
    RotateCcw,
    ChevronRight,
    Zap,
    BarChart3,
    User,
    Home,
} from "lucide-react"

import { useStoreSettings } from "@/hooks/use-store-settings"
import { createClient } from "@/lib/supabase/client"

interface ProductDetailClientProps {
    product: Product
    relatedProducts: Product[]
    category: Category | null
    reviews: any[]
    reviewStats: any
}

export default function ProductDetailClient({
    product,
    relatedProducts,
    category,
    reviews: initialReviews,
    reviewStats: initialReviewStats
}: ProductDetailClientProps) {
    const { addItem } = useCart()
    const { isFavorite, toggleFavorite } = useFavorites()
    const { isInCompare, toggleCompare, canAddMore } = useCompare()
    const { addToRecentlyViewed } = useRecentlyViewed()
    const { addToast } = useToast()
    const router = useRouter()
    const { settings } = useStoreSettings()
    const [user, setUser] = useState<any>(null)

    useEffect(() => {
        const supabase = createClient()
        supabase.auth.getUser().then(({ data }: { data: { user: any } }) => {
            setUser(data.user)
        })
    }, [])

    const [quantity, setQuantity] = useState(1)
    // We use props for initial data, but can update reviews client-side
    const [reviews, setReviews] = useState<any[]>(initialReviews)
    const [reviewStats, setReviewStats] = useState<any>(initialReviewStats)

    // Variant Selection State
    const [selectedOptions, setSelectedOptions] = useState<Record<string, string>>({})
    const [currentVariant, setCurrentVariant] = useState<any>(null)
    const [displayPrice, setDisplayPrice] = useState(product.price)

    // Initialize Variants
    useEffect(() => {
        if (product && product.variants && product.variants.length > 0) {
            // Default to first variant's options
            const defaultVariant = product.variants[0];
            setSelectedOptions(defaultVariant.options);
            setCurrentVariant(defaultVariant);
            if (defaultVariant.price) setDisplayPrice(defaultVariant.price);
        } else {
            setDisplayPrice(product.price);
        }
    }, [product]);

    // Update Variant when Options Change
    useEffect(() => {
        if (!product.variants || product.variants.length === 0) return;

        const found = product.variants.find(v => {
            return Object.entries(selectedOptions).every(([key, val]) => v.options[key] === val);
        });

        if (found) {
            setCurrentVariant(found);
            if (found.price) setDisplayPrice(found.price);
        } else {
            // Variant combination not found (maybe disabled combination)
            setCurrentVariant(null);
            // Keep price or fallback? Keep previous or base?
        }
    }, [selectedOptions, product]);

    // Add to recently viewed on mount
    useEffect(() => {
        if (product) {
            addToRecentlyViewed(product)
        }
    }, [product, addToRecentlyViewed])

    const handleAddToCart = () => {
        if (!product) return

        // Validate Variant Selection
        if (product.variants && product.variants.length > 0 && !currentVariant) {
            addToast({ type: "error", title: "Seçim Yapın", description: "Lütfen tüm seçenekleri belirleyin." })
            return
        }

        for (let i = 0; i < quantity; i++) {
            addItem(product, currentVariant)
        }
        addToast({
            type: "success",
            title: "Sepete Eklendi",
            description: `${quantity} adet ${product.name} sepetinize eklendi.`,
        })
    }

    const handleBuyNow = () => {
        if (!product) return

        // Validate Variant Selection
        if (product.variants && product.variants.length > 0 && !currentVariant) {
            addToast({ type: "error", title: "Seçim Yapın", description: "Lütfen tüm seçenekleri belirleyin." })
            return
        }

        for (let i = 0; i < quantity; i++) {
            addItem(product, currentVariant)
        }
        router.push("/odeme")
    }

    const handleToggleFavorite = () => {
        if (!product) return
        toggleFavorite(product)
        addToast({
            type: isFavorite(product.id) ? "info" : "success",
            title: isFavorite(product.id) ? "Favorilerden çıkarıldı" : "Favorilere eklendi",
        })
    }

    const handleToggleCompare = () => {
        if (!product) return
        if (!isInCompare(product.id) && !canAddMore) {
            addToast({
                type: "warning",
                title: "Karşılaştırma listesi dolu",
                description: "En fazla 4 ürün karşılaştırabilirsiniz.",
            })
            return
        }
        toggleCompare(product)
        addToast({
            type: isInCompare(product.id) ? "info" : "success",
            title: isInCompare(product.id) ? "Karşılaştırmadan çıkarıldı" : "Karşılaştırmaya eklendi",
        })
    }

    return (
        <div className="flex min-h-screen flex-col bg-background">
            {/* Review Schema JSON-LD for SEO */}
            {reviewStats && reviewStats.totalReviews > 0 && (
                <script
                    type="application/ld+json"
                    dangerouslySetInnerHTML={{
                        __html: JSON.stringify(generateProductReviewSchema(product, reviews, reviewStats)),
                    }}
                />
            )}
            <Header />
            <main className="flex-1">
                <div className="container mx-auto px-4 py-8">
                    {/* Breadcrumb */}
                    <nav className="mb-6 flex items-center gap-2 text-sm text-muted-foreground">
                        <Link href="/" className="hover:text-foreground transition-colors" aria-label="Ana Sayfa">
                            <Home className="h-4 w-4" />
                        </Link>
                        {category && (
                            <>
                                <ChevronRight className="h-4 w-4" />
                                <Link href={`/urunler?kategori=${category.slug}`} className="hover:text-foreground transition-colors">
                                    {category.name}
                                </Link>
                            </>
                        )}
                        <ChevronRight className="h-4 w-4" />
                        <span className="text-foreground font-medium line-clamp-1">{product.name}</span>
                    </nav>

                    {/* Product Details */}
                    <div className="grid gap-8 lg:grid-cols-2">
                        {/* Product Image */}
                        <div className="relative aspect-square overflow-hidden rounded-2xl bg-secondary">
                            <OptimizedImage
                                src={product.image || "/placeholder.svg?height=600&width=600&query=vape product"}
                                alt={product.name}
                                fill
                                sizes="(max-width: 768px) 100vw, (max-width: 1200px) 50vw, 600px"
                                className="object-cover"
                                priority
                            />
                            {product.isNew && (
                                <Badge className="absolute left-4 top-4 bg-primary text-primary-foreground">Yeni</Badge>
                            )}
                            {product.isBestSeller && (
                                <Badge className="absolute left-4 top-4 bg-accent text-accent-foreground">Çok Satan</Badge>
                            )}
                            {product.originalPrice && (
                                <Badge className="absolute right-4 top-4 bg-destructive text-destructive-foreground">
                                    %{Math.round((1 - product.price / product.originalPrice) * 100)} İndirim
                                </Badge>
                            )}
                        </div>

                        {/* Product Info */}
                        <div className="space-y-6">
                            <div>
                                <p className="text-sm text-primary font-medium">
                                    {product.brand && (product.brand as any).name ? (
                                        <Link href={`/urunler?marka=${(product.brand as any).slug}`} className="hover:underline">
                                            {(product.brand as any).name}
                                        </Link>
                                    ) : (typeof product.brand === 'string' ? product.brand : '')}
                                </p>
                                <h1 className="mt-1 text-3xl font-bold text-foreground">{product.name}</h1>
                            </div>

                            <div className="flex items-center gap-2">
                                <div className="flex items-center gap-1">
                                    {[...Array(5)].map((_, i) => (
                                        <Star
                                            key={i}
                                            className={`h-5 w-5 ${i < Math.floor(product.rating) ? "fill-yellow-500 text-yellow-500" : "fill-muted text-muted"
                                                }`}
                                        />
                                    ))}
                                </div>
                                <span className="font-medium text-foreground">{product.rating}</span>
                                <span className="text-muted-foreground">({product.reviewCount} değerlendirme)</span>
                            </div>

                            <div className="flex items-baseline gap-3">
                                <span className="text-4xl font-bold text-primary">₺{displayPrice}</span>
                                {product.originalPrice && (
                                    <span className="text-xl text-muted-foreground line-through">₺{product.originalPrice}</span>
                                )}
                            </div>

                            {/* Salt Warning */}
                            {product.productType === 'salt' && (
                                <div className="rounded-lg border border-purple-200 bg-purple-50 p-4 text-purple-900">
                                    <div className="flex items-center gap-2 font-medium">
                                        <Zap className="h-5 w-5 text-purple-600" />
                                        <span>Dikkat: Salt Likit</span>
                                    </div>
                                    <p className="mt-1 text-sm text-purple-800">
                                        Bu ürün yüksek nikotin içerir ve sadece Pod Mod cihazlar ile kullanılmalıdır. Sub-Ohm cihazlar için uygun değildir.
                                    </p>
                                </div>
                            )}

                            <p className="text-muted-foreground line-clamp-3">{product.description}</p>

                            {/* Product Attributes */}
                            {/* Dynamic Variant Selector */}
                            {product.variants && product.variants.length > 0 ? (() => {
                                const optionKeys = Array.from(new Set(
                                    product.variants.flatMap(v => Object.keys(v.options))
                                ));

                                return (
                                    <div className="space-y-4">
                                        {optionKeys.map(key => {
                                            // Extract unique values for this key from ALL variants
                                            const values = Array.from(new Set(product.variants!.map(v => v.options[key]))).filter(Boolean);

                                            return (
                                                <div key={key}>
                                                    <span className="text-sm font-medium text-muted-foreground block mb-2">{key}</span>
                                                    <div className="flex flex-wrap gap-2">
                                                        {values.map(val => {
                                                            // Check availability based on other selections
                                                            const isAvailable = product.variants!.some(v => {
                                                                // Must match this value for this key
                                                                if (v.options[key] !== val) return false;

                                                                // Must match ALL other currently selected options (ignoring this key)
                                                                return Object.entries(selectedOptions).every(([k, vVal]) => {
                                                                    if (k === key) return true; // Ignore self
                                                                    return v.options[k] === vVal;
                                                                });
                                                            });

                                                            const isSelected = selectedOptions[key] === val;

                                                            return (
                                                                <Button
                                                                    key={val}
                                                                    variant={isSelected ? "default" : "outline"}
                                                                    disabled={!isAvailable}
                                                                    className={`min-w-[3rem] ${isSelected ? "bg-primary text-primary-foreground" : ""} ${!isAvailable ? "opacity-50 cursor-not-allowed border-dashed" : ""}`}
                                                                    onClick={() => setSelectedOptions(prev => {
                                                                        const next = { ...prev, [key]: val };

                                                                        // Auto-select valid options for OTHER keys if current selection becomes invalid?
                                                                        // For now, keep simple: just select. 
                                                                        // If user picks something that makes others invalid, those buttons will look disabled, causing "invalid state".
                                                                        // Better: If selection leads to invalid state, we might want to clear others? 
                                                                        // Let's stick to basic disable logic first.
                                                                        return next;
                                                                    })}
                                                                >
                                                                    {val}
                                                                </Button>
                                                            );
                                                        })}
                                                    </div>
                                                </div>
                                            );
                                        })}
                                        {/* Show Stock Status of Selection */}
                                        {/* Checks if current selected combination is valid */}
                                        {!currentVariant && (
                                            <div className="rounded-md bg-destructive/10 p-3 text-sm text-destructive font-medium flex items-center gap-2">
                                                <Shield className="h-4 w-4" />
                                                <span>Bu kombinasyon mevcut değil. Lütfen farklı seçenekler deneyin.</span>
                                            </div>
                                        )}
                                    </div>
                                );
                            })() : (
                                // Fallback: Static Legacy Display
                                (product.nicotine || product.flavor) && (
                                    <div className="flex flex-wrap gap-4">
                                        {product.nicotine && (
                                            <div className="rounded-lg bg-secondary px-4 py-2">
                                                <span className="text-xs text-muted-foreground">Nikotin</span>
                                                <p className="font-medium text-foreground">{product.nicotine}</p>
                                            </div>
                                        )}
                                        {product.flavor && (
                                            <div className="rounded-lg bg-secondary px-4 py-2">
                                                <span className="text-xs text-muted-foreground">Aroma</span>
                                                <p className="font-medium text-foreground">{product.flavor}</p>
                                            </div>
                                        )}
                                    </div>
                                )
                            )}

                            {/* Quantity and Add to Cart Section */}
                            <div className="flex flex-col gap-4 sm:flex-row sm:items-center">
                                {/* Top Row on Mobile: Quantity + Actions */}
                                <div className="flex items-center justify-between gap-4 w-full sm:w-auto">
                                    <div className="flex items-center rounded-lg border border-border">
                                        <Button
                                            variant="ghost"
                                            size="icon"
                                            onClick={() => setQuantity(Math.max(1, quantity - 1))}
                                            disabled={quantity <= 1}
                                        >
                                            <Minus className="h-4 w-4" />
                                        </Button>
                                        <span className="w-12 text-center font-medium text-foreground">{quantity}</span>
                                        <Button variant="ghost" size="icon" onClick={() => setQuantity(quantity + 1)}>
                                            <Plus className="h-4 w-4" />
                                        </Button>
                                    </div>

                                    {/* Mobile Actions (Visible only on mobile) */}
                                    <div className="flex items-center gap-2 sm:hidden">
                                        <Button
                                            variant="outline"
                                            size="icon"
                                            onClick={handleToggleFavorite}
                                            className={`${isFavorite(product.id) ? "border-red-500 text-red-500" : ""} hover:bg-secondary`}
                                        >
                                            <Heart className={`h-5 w-5 ${isFavorite(product.id) ? "fill-current" : ""}`} />
                                        </Button>
                                        <Button
                                            variant="outline"
                                            size="icon"
                                            onClick={handleToggleCompare}
                                            className={`${isInCompare(product.id) ? "border-primary text-primary" : ""} hover:bg-secondary`}
                                        >
                                            <BarChart3 className="h-5 w-5" />
                                        </Button>
                                        <Button variant="outline" size="icon" className="hover:bg-secondary">
                                            <Share2 className="h-5 w-5" />
                                        </Button>
                                    </div>
                                </div>

                                {/* Main Action: Add to Cart (Full width on mobile, flexible on desktop) */}
                                {settings.member_only_cart && !user ? (
                                    <Button
                                        size="lg"
                                        asChild
                                        className="w-full sm:flex-1 bg-secondary text-foreground hover:bg-secondary/80"
                                    >
                                        <Link href="/giris?redirect=/urunler">
                                            <User className="mr-2 h-5 w-5" />
                                            Giriş Yapmalısınız
                                        </Link>
                                    </Button>
                                ) : (
                                    <Button
                                        size="lg"
                                        onClick={handleAddToCart}
                                        disabled={!product.inStock}
                                        className="w-full sm:flex-1 bg-primary text-primary-foreground hover:bg-primary/90"
                                    >
                                        <ShoppingCart className="mr-2 h-5 w-5" />
                                        {product.inStock ? "Sepete Ekle" : "Stokta Yok"}
                                    </Button>
                                )}

                                {/* Desktop Actions (Visible only on desktop) */}
                                <div className="hidden sm:flex items-center gap-2">
                                    <Button
                                        variant="outline"
                                        size="icon"
                                        onClick={handleToggleFavorite}
                                        className={`${isFavorite(product.id) ? "border-red-500 text-red-500" : ""} hover:bg-secondary`}
                                    >
                                        <Heart className={`h-5 w-5 ${isFavorite(product.id) ? "fill-current" : ""}`} />
                                    </Button>
                                    <Button
                                        variant="outline"
                                        size="icon"
                                        onClick={handleToggleCompare}
                                        className={`${isInCompare(product.id) ? "border-primary text-primary" : ""} hover:bg-secondary`}
                                    >
                                        <BarChart3 className="h-5 w-5" />
                                    </Button>
                                    <Button variant="outline" size="icon" className="hover:bg-secondary">
                                        <Share2 className="h-5 w-5" />
                                    </Button>
                                </div>
                            </div>

                            <Button
                                size="lg"
                                onClick={handleBuyNow}
                                disabled={!product.inStock}
                                variant="outline"
                                className="w-full border-accent text-accent hover:bg-accent hover:text-accent-foreground bg-transparent"
                            >
                                <Zap className="mr-2 h-5 w-5" />
                                Hemen Satın Al
                            </Button>

                            {/* Stock Status */}
                            <div
                                className={`inline-flex items-center gap-2 rounded-full px-3 py-1 text-sm ${product.inStock ? "bg-green-500/10 text-green-500" : "bg-destructive/10 text-destructive"
                                    }`}
                            >
                                <span className={`h-2 w-2 rounded-full ${product.inStock ? "bg-green-500" : "bg-destructive"}`} />
                                {product.inStock ? "Stokta Mevcut" : "Stokta Yok"}
                            </div>

                            {/* Features */}
                            <div className="grid gap-4 sm:grid-cols-3">
                                <div className="flex items-center gap-3 rounded-lg bg-secondary p-4">
                                    <Truck className="h-6 w-6 text-primary" />
                                    <div>
                                        <p className="font-medium text-foreground text-sm">Hızlı Kargo</p>
                                        <p className="text-xs text-muted-foreground">1-3 iş günü</p>
                                    </div>
                                </div>
                                <div className="flex items-center gap-3 rounded-lg bg-secondary p-4">
                                    <Shield className="h-6 w-6 text-primary" />
                                    <div>
                                        <p className="font-medium text-foreground text-sm">Orijinal Ürün</p>
                                        <p className="text-xs text-muted-foreground">Garanti kapsamında</p>
                                    </div>
                                </div>
                                <div className="flex items-center gap-3 rounded-lg bg-secondary p-4">
                                    <RotateCcw className="h-6 w-6 text-primary" />
                                    <div>
                                        <p className="font-medium text-foreground text-sm">Kolay İade</p>
                                        <p className="text-xs text-muted-foreground">14 gün içinde</p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    {/* Product Tabs */}
                    <div className="mt-12">
                        <Tabs defaultValue="description" className="w-full">
                            <TabsList className="w-full justify-start bg-secondary">
                                <TabsTrigger value="description">Açıklama</TabsTrigger>
                                <TabsTrigger value="specs">Özellikler</TabsTrigger>
                                <TabsTrigger value="reviews">Değerlendirmeler</TabsTrigger>
                            </TabsList>
                            <TabsContent value="description" className="mt-6">
                                <div className="rounded-lg bg-card border border-border p-6">
                                    <h3 className="text-lg font-semibold text-foreground mb-4">Ürün Açıklaması</h3>
                                    {product.fullDescription ? (
                                        <div
                                            className="prose prose-sm max-w-none text-muted-foreground
                        prose-headings:text-foreground prose-strong:text-foreground
                        prose-img:rounded-lg prose-img:max-w-full"
                                            dangerouslySetInnerHTML={{ __html: product.fullDescription }}
                                        />
                                    ) : (
                                        <p className="text-muted-foreground leading-relaxed">
                                            {product.description || 'Bu ürün için açıklama bulunmamaktadır.'}
                                        </p>
                                    )}
                                </div>
                            </TabsContent>
                            <TabsContent value="specs" className="mt-6">
                                <div className="rounded-lg bg-card border border-border p-6">
                                    <h3 className="text-lg font-semibold text-foreground mb-4">Teknik Özellikler</h3>
                                    <div className="grid gap-4 sm:grid-cols-2">
                                        <div className="flex justify-between border-b border-border py-2">
                                            <span className="text-muted-foreground">Marka</span>
                                            <span className="font-medium text-foreground">
                                                {typeof product.brand === 'string' ? product.brand : ((product.brand as any)?.name || '-')}
                                            </span>
                                        </div>
                                        <div className="flex justify-between border-b border-border py-2">
                                            <span className="text-muted-foreground">Kategori</span>
                                            <span className="font-medium text-foreground">{category?.name}</span>
                                        </div>

                                        {/* Dynamic Specifications */}
                                        {product.specifications?.map((spec, index) => (
                                            <div key={index} className="flex justify-between border-b border-border py-2">
                                                <span className="text-muted-foreground">{spec.name}</span>
                                                <span className="font-medium text-foreground">{spec.value}</span>
                                            </div>
                                        ))}

                                        {/* Legacy Fields Fallback */}
                                        {product.nicotine && !product.specifications?.some(s => s.code === 'nicotine') && (
                                            <div className="flex justify-between border-b border-border py-2">
                                                <span className="text-muted-foreground">Nikotin</span>
                                                <span className="font-medium text-foreground">{product.nicotine}</span>
                                            </div>
                                        )}
                                        {product.flavor && !product.specifications?.some(s => s.code === 'flavor') && (
                                            <div className="flex justify-between border-b border-border py-2">
                                                <span className="text-muted-foreground">Aroma</span>
                                                <span className="font-medium text-foreground">{product.flavor}</span>
                                            </div>
                                        )}    </div>
                                </div>
                            </TabsContent>
                            <TabsContent value="reviews" className="mt-6">
                                <div className="grid gap-6 lg:grid-cols-2">
                                    {/* Reviews List */}
                                    <div className="rounded-lg bg-card border border-border p-6">
                                        <h3 className="text-lg font-semibold text-foreground mb-4">
                                            Müşteri Değerlendirmeleri ({reviewStats?.totalReviews || 0})
                                        </h3>
                                        {reviewStats && <RatingSummary stats={reviewStats} />}
                                        <ReviewList reviews={reviews} />
                                    </div>

                                    {/* Review Form */}
                                    <div className="rounded-lg bg-card border border-border p-6">
                                        <h3 className="text-lg font-semibold text-foreground mb-4">
                                            Yorum Yaz
                                        </h3>
                                        <ReviewForm
                                            productId={product.id}
                                            onSuccess={async () => {
                                                // Refresh reviews after submission
                                                const res = await fetch(`/api/reviews?product_id=${product.id}`)
                                                const data = await res.json()
                                                setReviews(data.reviews || [])
                                                setReviewStats(data.stats || null)
                                            }}
                                        />
                                    </div>
                                </div>
                            </TabsContent>
                        </Tabs>
                    </div>

                    {/* Related Products */}
                    {relatedProducts.length > 0 && (
                        <section className="mt-16">
                            <h2 className="text-2xl font-bold text-foreground mb-6">Benzer Ürünler</h2>
                            <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
                                {relatedProducts.map((p) => (
                                    <ProductCard key={p.id} product={p} />
                                ))}
                            </div>
                        </section>
                    )}
                </div>

                <RecentlyViewed />
            </main >
            <Footer />
            <CompareBar />
        </div >
    )
}
