import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { HeroSection } from "@/components/hero-section"
import { CategorySection } from "@/components/category-section"
import { FeaturedProducts } from "@/components/featured-products"
import { RecentlyViewed } from "@/components/recently-viewed"
import { CompareBar } from "@/components/compare-bar"
import { HomePageClient } from "@/components/home-page-client"
import { fetchFeaturedProducts, fetchCategories, fetchProductsByCategory } from "@/lib/api"

// Enable ISR - revalidate every 60 seconds
export const revalidate = 60

export default async function HomePage() {
  // Fetch data from DB at build time / revalidation
  const [featuredProducts, podProducts, liquidProducts, categories] = await Promise.all([
    fetchFeaturedProducts(8).catch(() => []),
    fetchProductsByCategory('pod-sistemler', { limit: 4 }).catch(() => []),
    fetchProductsByCategory('likitler', { limit: 4 }).catch(() => []),
    fetchCategories({ hide_empty: true, per_page: 5 }).catch(() => []),
  ])

  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1">
        <HeroSection />
        <CategorySection categories={categories} />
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
