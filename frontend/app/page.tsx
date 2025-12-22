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
import { getStoreByDomain } from "@/lib/api/stores"

// Enable ISR - revalidate every 60 seconds
export const revalidate = 60

export default async function HomePage() {
  // 1. Fetch Store Config
  const headersList = await headers()
  const domain = headersList.get("host") || ""
  const store = await getStoreByDomain(domain)

  const themeConfig = store?.theme_config || {}
  const homepageConfig = themeConfig.homepage || {}
  const showHero = homepageConfig.show_hero ?? true
  const categoryConfig = homepageConfig.category_section || {}

  // Fetch data from DB at build time / revalidation
  const [featuredProducts, podProducts, liquidProducts, categories] = await Promise.all([
    fetchFeaturedProducts(8).catch(() => []),
    fetchProductsByCategory('pod-sistemler', { limit: 4 }).catch(() => []),
    fetchProductsByCategory('likitler', { limit: 4 }).catch(() => []),
    fetchCategories({ hide_empty: true, per_page: 8 }).catch(() => []),
  ])

  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1">
        {showHero && <HeroSection features={homepageConfig.features} />}

        <CategorySection
          title={categoryConfig.title || "Popüler Kategoriler"}
          mode={categoryConfig.mode || "grid"}
          categories={categories}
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
}
