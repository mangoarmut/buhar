import { Metadata, ResolvingMetadata } from 'next'
import { createClient } from "@/lib/supabase/server"
import ProductListClient from "@/components/product-list-client"

// Helper to fetch Category for SEO
async function getCategory(slug: string) {
  const supabase = await createClient()
  const { data } = await supabase.from('categories').select('*').eq('slug', slug).single()
  return data
}

// Helper to fetch Brand for SEO
async function getBrand(slug: string) {
  const supabase = await createClient()
  const { data } = await supabase.from('brands').select('*').eq('slug', slug).single()
  return data
}

export async function generateMetadata(
  { searchParams }: { searchParams: Promise<{ kategori?: string; marka?: string }> },
  parent: ResolvingMetadata
): Promise<Metadata> {
  const resolvedSearchParams = await searchParams
  const kategori = resolvedSearchParams.kategori
  const marka = resolvedSearchParams.marka

  let title = "Tüm Ürünler"
  let description = "En kaliteli elektronik sigara, likit ve aksesuarlar."
  let image = "/placeholder.png"

  if (kategori && kategori !== 'all') {
    const cat = await getCategory(kategori)
    if (cat) {
      // Use SEO Title if available, else Pattern
      title = cat.seo_title || `${cat.name} Modelleri ve Fiyatları`
      description = cat.seo_description || `${cat.name} çeşitleri en uygun fiyatlarla HLW Likit'te.`
      if (cat.image) image = cat.image
    }
  } else if (marka) {
    const brand = await getBrand(marka)
    if (brand) {
      title = brand.seo_title || `${brand.name} Ürünleri`
      description = brand.seo_description || `${brand.name} marka premium elektronik sigara ürünleri.`
    }
  }

  return {
    title: `${title} | HLW Likit`,
    description: description,
    openGraph: {
      images: [image],
    },
  }
}

// Fetch helper (Server-Side)
async function fetchProducts(searchParams: any) {
  // Construct absolute URL basically to reuse API
  // Or reuse logic. For robustness and time, let's call the API endpoint internally if reachable
  // But strictly we should use DB access directly for performance.
  // Replicating filter logic here is good for consistency? 
  // API route `api/products` is complex. 
  // Let's assume we pass empty/loading to Client on first render OR 
  // we do a simple fetchUrl.

  // Since we are running in same container (dev), localhost:3000 should work
  const baseUrl = process.env.NEXT_PUBLIC_APP_URL || 'http://localhost:3000'
  const params = new URLSearchParams(searchParams as any)
  if (!params.get('page')) params.set('page', '1')
  if (!params.get('per_page')) params.set('per_page', '12')

  try {
    const res = await fetch(`${baseUrl}/api/products?${params.toString()}`, { cache: 'no-store' })
    if (!res.ok) return { products: [], hasMore: false }
    return await res.json()
  } catch (e) {
    console.error("SS Fetch Error", e)
    return { products: [], hasMore: false }
  }
}

async function fetchCategories() {
  const baseUrl = process.env.NEXT_PUBLIC_APP_URL || 'http://localhost:3000'
  const res = await fetch(`${baseUrl}/api/categories`, { cache: 'force-cache' }) // Cache categories
  if (!res.ok) return []
  return await res.json()
}

async function fetchBrands() {
  const baseUrl = process.env.NEXT_PUBLIC_APP_URL || 'http://localhost:3000'
  const res = await fetch(`${baseUrl}/api/brands`, { cache: 'force-cache' })
  if (!res.ok) return []
  return await res.json()
}

export default async function Page({ searchParams }: { searchParams: Promise<{ [key: string]: string | string[] | undefined }> }) {
  const resolvedSearchParams = await searchParams
  const [data, categories, brands] = await Promise.all([
    fetchProducts(resolvedSearchParams),
    fetchCategories(),
    fetchBrands()
  ])

  return (
    <ProductListClient
      initialProducts={data.products || []}
      initialHasMore={data.hasMore || false}
      initialCategories={categories}
      initialBrands={brands}
    />
  )
}
