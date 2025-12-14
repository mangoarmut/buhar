import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { HeroSection } from "@/components/hero-section"
import { CategorySection } from "@/components/category-section"
import { FeaturedProducts } from "@/components/featured-products"
import { RecentlyViewed } from "@/components/recently-viewed"
import { CompareBar } from "@/components/compare-bar"
import { HomePageClient } from "@/components/home-page-client"
import { fetchFeaturedProducts, fetchCategories } from "@/lib/api"

// Enable ISR - revalidate every 60 seconds
export const revalidate = 60

export default async function HomePage() {
  // Fetch data from WooCommerce at build time / revalidation
  const [products, categories] = await Promise.all([
    fetchFeaturedProducts(8).catch(() => []),
    fetchCategories({ hide_empty: true, per_page: 5 }).catch(() => []),
  ])

  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1">
        <HeroSection />
        <CategorySection categories={categories} />
        <HomePageClient products={products} />
        <RecentlyViewed />
      </main>
      <Footer />
      <CompareBar />
    </div>
  )
}
