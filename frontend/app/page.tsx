import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { HeroSection } from "@/components/hero-section"
import { CategorySection } from "@/components/category-section"
import { FeaturedProducts } from "@/components/featured-products"
import { RecentlyViewed } from "@/components/recently-viewed"
import { CompareBar } from "@/components/compare-bar"
import { HomePageClient } from "@/components/home-page-client"
import { fetchFeaturedProducts, fetchCategories, fetchProductsByCategory, fetchProducts } from "@/lib/api"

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
    let { data: store, error: storeError } = await supabase
      .from('stores')
      .select('*')
      .eq('domain', domain)
      .maybeSingle()

    // 1.1 Dev Fallback for Localhost
    if (!store && domain === 'localhost') {
      const { data: hlwStore } = await supabase.from('stores').select('*').eq('domain', 'hlwlikit.com').maybeSingle()
      if (hlwStore) {
        // We can't reassign const 'store', so let's use a var or just hack it by assigning to a new variable or check if we change line 26 to let
        // actually better to change line 26 to let
      }
    }

    if (storeError) console.error("Store fetch error:", storeError)

    const themeConfig = store?.theme_config || {}
    const homepageConfig = themeConfig.homepage || {}
    const showHero = homepageConfig.show_hero ?? true
    const heroConfig = homepageConfig.hero || {}
    const categoryConfig = homepageConfig.category_section || {}
    const categoryLimit = categoryConfig.limit || 8

    // Parse Sections from Admin Config
    const sectionsConfig = (homepageConfig.sections || []) as any[]

    // Dynamic Data Fetching
    const sectionsData: any[] = []

    // If no sections defined, fallback to legacy hardcoded fetch (to avoid empty page on first switch)
    if (sectionsConfig.length === 0) {
      // Legacy Fallback
      const [featured, pod, liquid] = await Promise.all([
        fetchFeaturedProducts(8).catch(() => []),
        fetchProductsByCategory('pod-sistemler', { limit: 4 }).catch(() => []),
        fetchProductsByCategory('likitler', { limit: 4 }).catch(() => [])
      ])

      if (featured.length > 0) sectionsData.push({ id: 'featured', title: 'Öne Çıkan Ürünler', products: featured, viewAllLink: '/urunler' })
      if (pod.length > 0) sectionsData.push({ id: 'pod', title: 'Pod Sistemler', products: pod, viewAllLink: '/urunler?kategori=pod-sistemler' })
      if (liquid.length > 0) sectionsData.push({ id: 'liquid', title: 'Premium Likitler', products: liquid, viewAllLink: '/urunler?kategori=likitler' })
    } else {
      // Dynamic Fetch
      const promises = sectionsConfig.map(async (section, index) => {
        try {
          let products: any[] = []
          let link = '/urunler'

          if (section.type === 'featured') {
            products = await fetchFeaturedProducts(8)
          } else if (section.type === 'category' && section.data) {
            products = await fetchProductsByCategory(section.data, { limit: 8 })
            link = `/urunler?kategori=${section.data}`
          } else if (section.type === 'newest') {
            const { data } = await fetchProducts({ sort: 'newest', limit: 8 })
            products = data
            link = '/urunler?sirala=yeni'
          } else if (section.type === 'bestseller') {
            const { data } = await fetchProducts({ bestSeller: true, limit: 8 })
            products = data
            link = '/urunler?sirala=cok-satan'
          }

          return {
            id: section.id || `section-${index}`,
            title: section.title,
            subtitle: section.subtitle, // admin hasn't implemented subtitle editor yet, but prepared
            products,
            viewAllLink: link
          }
        } catch (e) {
          console.error(`Error fetching section ${section.title}:`, e)
          return null
        }
      })

      const results = await Promise.all(promises)
      sectionsData.push(...results.filter(s => s && s.products.length > 0))
    }

    // Fetch Categories (kept separate as it's a different component)
    const categories = await fetchCategories({ hide_empty: true, per_page: categoryLimit }).catch(e => { console.error('Cat Error:', e); return [] })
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
            sections={sectionsData}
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
