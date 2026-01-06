import { Metadata, ResolvingMetadata } from 'next'
import { createClient } from "@/lib/supabase/server"
import ProductListClient from "@/components/product-list-client"
import { headers } from 'next/headers'
import { fetchProducts, fetchCategories } from "@/lib/api"

export const revalidate = 300 // Cache for 5 minutes (ISR)

// Helper to fetch Category for SEO and Initial State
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
      title: title,
      description: description,
      images: [
        {
          url: image,
          width: 800,
          height: 800,
          alt: title,
        },
      ],
      type: 'website',
    },
    twitter: {
      card: 'summary_large_image',
      title: title,
      description: description,
      images: [image],
    },
    alternates: {
      canonical: `/urunler${resolvedSearchParams.kategori ? `?kategori=${resolvedSearchParams.kategori}` : ''}`,
    },
  }
}

// New unified fetch using lib/api/products
// This uses URL params to filter ON SERVER efficiently,
// but returns a large enough set (limit 1000) for client-side Fuse.js / detailed filtering to work smoothly.
async function getFilteredProducts(params: { kategori?: string; marka?: string; q?: string; min?: string; max?: string; stok?: string; sirala?: string }) {
  // Note: fetchProducts handles pivot table logic for categories automatically!
  const { data } = await fetchProducts({
    categorySlug: params.kategori,
    brandSlug: params.marka,
    search: params.q,
    minPrice: params.min ? Number(params.min) : undefined,
    maxPrice: params.max ? Number(params.max) : undefined,
    inStock: params.stok === '1',
    sort: params.sirala as any,
    limit: 1000 // High limit to allow client side refining
  })
  return data
}

export default async function Page({ searchParams }: { searchParams: Promise<{ [key: string]: string | string[] | undefined }> }) {
  const resolvedParams = await searchParams

  // Extract simple string params
  const params = {
    kategori: resolvedParams.kategori as string,
    marka: resolvedParams.marka as string,
    q: resolvedParams.q as string,
    min: resolvedParams.min as string,
    max: resolvedParams.max as string,
    stok: resolvedParams.stok as string,
    sirala: resolvedParams.sirala as string,
  }

  // Parallel Fetch
  const [products, categories, brands] = await Promise.all([
    getFilteredProducts(params),
    fetchCategories({ hide_empty: true }), // Reuse API
    fetchBrandsFromAPI() // Reuse API or local
  ])

  return (
    <ProductListClient
      allProducts={products}
      initialCategories={categories}
      initialBrands={brands}
    />
  )
}

// Helpers for initial props
async function fetchBrandsFromAPI() {
  // Server-side direct DB fetch is better than API route import if possible, 
  // but sticking to pattern. Let's use direct DB for speed in RSC.
  const supabase = await createClient()
  const { data } = await supabase.from('brands').select('*').order('name')
  return (data || []).map((b: any) => ({
    id: b.id, name: b.name, slug: b.slug, image: b.image_url, logo_url: b.image_url || '', description: ''
  }))
}
