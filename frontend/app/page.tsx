import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { HeroSection } from "@/components/hero-section"
import { CategorySection } from "@/components/category-section"
import { FeaturedProducts } from "@/components/featured-products"
import { RecentlyViewed } from "@/components/recently-viewed"
import { CompareBar } from "@/components/compare-bar"
import { HomePageClient } from "@/components/home-page-client"
import { fetchFeaturedProducts, fetchCategories, fetchProductsByCategory } from "@/lib/api"

import { headers } from "next/headers"
import { createClient } from "@/lib/supabase/server"
import { getStoreByDomain } from "@/lib/api/stores" // Keep for fallback or type usage if needed, but we will override logic

// Enable ISR - revalidate every 60 seconds
export const revalidate = 60

export default async function HomePage() {
  try {
    // 1. Fetch Store Config (Server-Side Correctness)
    const headersList = await headers()
    const domain = headersList.get("host")?.replace('www.', '').split(':')[0] || ""

    // Use Server Client for reliability
    const supabase = await createClient()
    const { data: store, error: storeError } = await supabase
      .from('stores')
      .select('*')
      .eq('domain', domain)
      .maybeSingle()

    if (storeError) console.error("Store fetch error:", storeError)

    const themeConfig = store?.theme_config || {}
    const homepageConfig = themeConfig.homepage || {}
    const showHero = homepageConfig.show_hero ?? true
    const heroConfig = homepageConfig.hero || {}
    const categoryConfig = homepageConfig.category_section || {}
    const categoryLimit = categoryConfig.limit || 8

    // Fetch data from DB
    const [featuredProducts, podProducts, liquidProducts, categories] = await Promise.all([
      fetchFeaturedProducts(8).catch(e => { console.error('Featured Error:', e); return [] }),
      fetchProductsByCategory('pod-sistemler', { limit: 4 }).catch(e => { console.error('Pod Error:', e); return [] }),
      fetchProductsByCategory('likitler', { limit: 4 }).catch(e => { console.error('Liquid Error:', e); return [] }),
      fetchCategories({ hide_empty: true, per_page: categoryLimit }).catch(e => { console.error('Cat Error:', e); return [] }),
    ])

    // Apply category limit (in case DB returns more)
    const limitedCategories = categories.slice(0, categoryLimit)

    return (
      <div className="flex min-h-screen flex-col">
        <Header />
        <main className="flex-1">
          {showHero && <HeroSection features={homepageConfig.features} heroConfig={heroConfig} />}

          <CategorySection
            title={categoryConfig.title || "Popüler Kategoriler"}
            mode={categoryConfig.mode || "grid"}
            categories={limitedCategories}
          />


          <HomePageClient
            featuredProducts={featuredProducts}
            podProducts={podProducts}
            liquidProducts={liquidProducts}
          />
          <RecentlyViewed />
        </main>
        <Footer />
        <CompareBar />
      </div>
    )
  } catch (error) {
    console.error("Critical HomePage Error:", error)
    return (
      <div className="flex min-h-screen flex-col items-center justify-center p-4 text-center">
        <h1 className="text-2xl font-bold mb-2">Bir hata oluştu</h1>
        <p className="text-muted-foreground">Mağazamız şu anda bakımda veya geçici bir sorun yaşıyoruz.</p>
        <p className="text-xs text-muted-foreground mt-4">{String(error)}</p>
      </div>
    )
  }
}
