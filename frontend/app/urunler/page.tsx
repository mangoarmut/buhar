import { Metadata, ResolvingMetadata } from 'next'
import { createClient } from "@/lib/supabase/server"
import ProductListClient from "@/components/product-list-client"
import { headers } from 'next/headers'

export const revalidate = 300 // Cache for 5 minutes (ISR)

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

// Safe Direct DB Query for Products - FETCH ALL active products for Client Side Filtering
async function getAllProductsFromDB() {
  try {
    const supabase = await createClient()

    // Fetch with V2 Multi-Category Support
    // We fetch BOTH legacy category (for fallback) and new pivot table (if exists)
    // Note: If product_categories table doesn't exist yet, this query might fail.
    // Ideally user runs migration first. 
    // To be safe, we might strictly rely on legacy if migration not done?
    // But implementation plan says we switch. I assume migration WILL run.

    const { data, error } = await supabase.from('products')
      .select(`
        id, name, slug, price, compare_price, image_url, stock_status, is_new, is_featured, created_at,
        category:categories!products_category_id_fkey(id, name, slug), 
        categories:product_categories(
          category:categories(id, name, slug)
        ),
        brand:brands(name, slug),
        product_attributes (
          attribute_values (
            value,
            attributes (
              name,
              code
            )
          )
        )
      `)
      .eq('is_active', true)
      .order('created_at', { ascending: false })
      .limit(300)

    console.log('🔍 PRODUCTS QUERY DEBUG:')
    console.log('  - Error:', error)
    console.log('  - Data count:', data?.length || 0)
    console.log('  - First product:', data?.[0]?.name || 'NONE')

    if (error) {
      console.error('Product Fetch Error:', error)
      // Fallback request if pivot table unrelated error (e.g. table missing)
      // But for now return empty or simple log.
      return []
    }

    // Transform to Client Model
    return data?.map(p => {
      // Legacy Fallback
      const legacyCat = Array.isArray(p.category) ? p.category[0] : p.category

      // V2 Multi-Categories
      // p.categories is array of { category: { ... } }
      const multiCats = p.categories?.map((pc: any) => pc.category).filter(Boolean) || []

      // Determine Primary Category (for display/slug)
      const primaryCat = multiCats.length > 0 ? multiCats[0] : legacyCat

      // Collect all slugs for filtering
      const allCategorySlugs = multiCats.map((c: any) => c.slug)
      if (legacyCat?.slug && !allCategorySlugs.includes(legacyCat.slug)) {
        allCategorySlugs.push(legacyCat.slug)
      }

      const br = Array.isArray(p.brand) ? p.brand[0] : p.brand

      return {
        id: p.id,
        name: p.name,
        slug: p.slug,
        price: p.price,
        originalPrice: p.compare_price,
        image: p.image_url,
        description: '',
        category: primaryCat?.slug || 'genel', // Display Slug
        categoryList: allCategorySlugs, // For Multi-Filtering
        brand: br?.slug,
        brandName: br?.name,
        inStock: p.stock_status === 'in_stock',
        rating: 0,
        reviewCount: 0,
        isNew: p.is_new,
        isBestSeller: p.is_featured,
        createdAt: p.created_at,
        specifications: p.product_attributes?.map((pa: any) => ({
          name: pa.attribute_values?.attributes?.name,
          value: pa.attribute_values?.value,
          code: pa.attribute_values?.attributes?.code
        })).filter((s: any) => s.name && s.value) || []
      }
    }) || []

  } catch (e) {
    console.error('Critical Fetch Error:', e)
    return []
  }
}

async function getCategoriesFromDB() {
  try {
    const supabase = await createClient()
    const { data } = await supabase.from('categories').select('*').order('name')
    return data?.map(c => ({
      id: c.id,
      name: c.name,
      slug: c.slug,
      image: c.image_url,
      description: c.description || '',
      parent_id: c.parent_id, // New Field
      productCount: 0
    })) || []
  } catch (e) { return [] }
}

async function getBrandsFromDB() {
  try {
    const supabase = await createClient()
    const { data } = await supabase.from('brands').select('*').order('name')
    return data?.map(b => ({
      id: b.id,
      name: b.name,
      slug: b.slug,
      image: b.image_url,
      logo_url: b.image_url || '',
      description: ''
    })) || []
  } catch (e) { return [] }
}

export default async function Page({ searchParams }: { searchParams: Promise<{ [key: string]: string | string[] | undefined }> }) {
  // Parallel Fetch - Get ALL data
  const [products, categories, brands] = await Promise.all([
    getAllProductsFromDB(),
    getCategoriesFromDB(),
    getBrandsFromDB()
  ])

  return (
    <ProductListClient
      allProducts={products as any[]}
      initialCategories={categories}
      initialBrands={brands}
    />
  )
}
