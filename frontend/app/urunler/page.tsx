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

// Helper to safely get domain
import { headers } from 'next/headers'

// Safe Direct DB Query for Products
async function getProductsFromDB(searchParams: any) {
  try {
    const supabase = await createClient()
    const { kategori, marka, q, sort, min_price, max_price, page = '1', per_page = '12' } = searchParams

    // Base Query
    let query = supabase.from('products').select(`
      id, name, slug, price, compare_price, image_url, stock_status, is_new, is_featured, created_at,
      category:categories(name, slug),
      brand:brands(name, slug)
    `, { count: 'exact' })

    // Filters
    if (kategori && kategori !== 'all') {
      const { data: cat } = await supabase.from('categories').select('id').eq('slug', kategori).single()
      if (cat) query = query.eq('category_id', cat.id)
    }

    if (marka) {
      const { data: br } = await supabase.from('brands').select('id').eq('slug', marka).single()
      if (br) query = query.eq('brand_id', br.id)
    }

    if (q) {
      query = query.or(`name.ilike.%${q}%,short_description.ilike.%${q}%`)
    }

    // Price
    if (min_price) query = query.gte('price', min_price)
    if (max_price) query = query.lte('price', max_price)

    // Sort
    if (sort === 'price-asc') query = query.order('price', { ascending: true })
    else if (sort === 'price-desc') query = query.order('price', { ascending: false })
    else if (sort === 'name-asc') query = query.order('name', { ascending: true })
    else query = query.order('created_at', { ascending: false }) // default newest

    // Pagination
    const pageNum = parseInt(page) || 1
    const limit = parseInt(per_page) || 12
    const from = (pageNum - 1) * limit
    const to = from + limit - 1

    query = query.range(from, to)

    const { data, count, error } = await query

    if (error) {
      console.error('Product Fetch Error:', error)
      return { products: [], hasMore: false, total: 0 }
    }

    // Transform to Client Model
    // Transform to Client Model
    const products = data?.map(p => {
      // Supabase join returns array or object depending on relation, ensure safe access
      const cat = Array.isArray(p.category) ? p.category[0] : p.category
      const br = Array.isArray(p.brand) ? p.brand[0] : p.brand

      return {
        id: p.id,
        name: p.name,
        slug: p.slug,
        price: p.price,
        originalPrice: p.compare_price,
        image: p.image_url,
        description: '', // Required by Product interface
        category: cat?.slug || 'genel',
        brand: br ? { name: br.name, slug: br.slug } : undefined, // Provide brand object or name as needed, ListClient might usually just need display 
        inStock: p.stock_status === 'in_stock',
        rating: 0,
        reviewCount: 0,
        isNew: p.is_new,
        isBestSeller: p.is_featured
      }
    }) || []

    return {
      products,
      hasMore: (count || 0) > (from + products.length),
      total: count || 0
    }
  } catch (e) {
    console.error('Critical Fetch Error:', e)
    return { products: [], hasMore: false, total: 0 }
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
  const resolvedSearchParams = await searchParams

  // Parallel Fetch
  const [data, categories, brands] = await Promise.all([
    getProductsFromDB(resolvedSearchParams),
    getCategoriesFromDB(),
    getBrandsFromDB()
  ])

  return (
    <ProductListClient
      initialProducts={data.products}
      initialHasMore={data.hasMore}
      initialCategories={categories}
      initialBrands={brands}
    />
  )
}
