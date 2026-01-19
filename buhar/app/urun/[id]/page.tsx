import { Metadata, ResolvingMetadata } from 'next'
import { createClient } from "@/lib/supabase/server"
import ProductDetailClient from '@/components/product-detail-client'
import type { Product, Category } from "@/lib/data"
import { notFound } from 'next/navigation'

// Helper to fetch product by ID or Slug
async function getProduct(idOrSlug: string): Promise<Product | null> {
  const supabase = await createClient()

  // Try to find by ID first (UUID format)
  const isUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(idOrSlug)

  let query = supabase.from('products').select(`
    *,
    category:categories!products_category_id_fkey(*),
    brand:brands(*),
    product_attributes (
      attribute_values (
        value,
        attributes (
          name,
          code
        )
      )
    ),
    variants:product_variants(*)
  `)

  if (isUuid) {
    query = query.eq('id', idOrSlug)
  } else {
    query = query.eq('slug', idOrSlug)
  }

  const { data: productData, error } = await query.single()

  if (error || !productData) return null

  // Map to frontend Product type
  return {
    id: productData.id,
    slug: productData.slug,
    name: productData.name,
    description: productData.description,
    fullDescription: productData.description, // fallback or separate column
    price: productData.price,
    originalPrice: productData.compare_price,
    category: productData.category?.slug || 'genel', // store slug
    image: productData.image_url,
    brand: productData.brand ? {
      name: productData.brand.name,
      slug: productData.brand.slug
    } : undefined,
    brand_id: productData.brand_id,
    inStock: productData.stock_status === 'in_stock',
    rating: 0, // Todo: calculate actual rating
    reviewCount: 0,
    nicotine: productData.nicotine, // JSONB or separate columns?
    flavor: productData.flavor,
    isNew: productData.is_new,
    isBestSeller: productData.is_bestseller,
    productType: productData.product_type,
    // SEO Fields
    // seoTitle: productData.seo_title,
    // seoDescription: productData.seo_description
    specifications: [
      // 1. Relational Attributes (Existing)
      ...(productData.product_attributes?.map((pa: any) => ({
        name: pa.attribute_values?.attributes?.name,
        value: pa.attribute_values?.value,
        code: pa.attribute_values?.attributes?.code
      })).filter((s: any) => s.name && s.value) || []),

      // 2. JSONB Specifications (Universal Import)
      ...(productData.specifications ? Object.entries(productData.specifications).map(([key, val]) => ({
        name: key,
        value: String(val), // Ensure string
        code: key.toLowerCase().replace(/\s+/g, '_') // Generate code from key
      })) : [])
    ],
    variants: productData.variants?.map((v: any) => ({
      id: v.id,
      name: v.name,
      sku: v.sku,
      price: v.price,
      stock: v.stock_quantity,
      options: v.options
    })) || []
  } as any // Cast to any to include extra SEO props if needed
}

// Fetch helper for related
async function getRelatedProducts(categoryId: string, currentId: string) {
  const supabase = await createClient()
  const { data } = await supabase
    .from('products')
    .select('*')
    .eq('category_id', categoryId)
    .neq('id', currentId)
    .limit(4)

  return (data || []).map((p: any) => ({
    id: p.id,
    name: p.name,
    price: p.price,
    originalPrice: p.compare_price,
    image: p.image_url,
    slug: p.slug,
    category: 'genel', // simplified
    inStock: p.stock_status === 'in_stock',
    rating: 0,
    reviewCount: 0
  }))
}

// SEO Metadata Generator
export async function generateMetadata(
  { params }: { params: Promise<{ id: string }> },
  parent: ResolvingMetadata
): Promise<Metadata> {
  // fetch data
  const supabase = await createClient()
  const resolvedParams = await params

  // Reuse same logic (or optimize not to fetch twice? Next.js dedupes fetch if using native fetch, but here strictly supabase)
  // For now simple double query or optimized separate simple query
  const isUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(resolvedParams.id)

  let query = supabase.from('products').select('slug, name, description, short_description, seo_title, seo_description, image_url')

  if (isUuid) {
    query = query.eq('id', resolvedParams.id)
  } else {
    query = query.eq('slug', resolvedParams.id)
  }

  const { data } = await query.single()

  if (!data) {
    return {
      title: 'Ürün Bulunamadı',
    }
  }

  // LOGIC: SEO Title > Name
  const title = data.seo_title || data.name
  // LOGIC: SEO Desc > Short Desc > Desc
  const description = data.seo_description || data.short_description || data.description

  return {
    title: `${title} | HLW Likit`,
    description: description,
    openGraph: {
      title: title,
      description: description,
      // url: ... (Next.js auto-resolves canonical if using metadataBase, or we can leave empty to auto-fill)
      images: [
        {
          url: data.image_url || '/placeholder.png',
          width: 800,
          height: 800,
          alt: title,
        },
      ],
      type: 'website', // or 'product' but 'website' is often safer for general parsers
    },
    twitter: {
      card: 'summary_large_image',
      title: title,
      description: description,
      images: [data.image_url || '/placeholder.png'],
    },
    alternates: {
      canonical: isUuid ? `/urun/${data.slug || resolvedParams.id}` : `/urun/${resolvedParams.id}`,
    },
  }
}

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const resolvedParams = await params
  const product = await getProduct(resolvedParams.id)

  if (!product) {
    notFound()
  }

  // Fetch related
  // We need actual category ID from fetching product to get related
  // But our mapped Product type uses slug.
  // Re-fetching or just passing data better.
  // For now, let's fetch category separately
  const supabase = await createClient()
  const { data: catData } = await supabase.from('categories').select('*').eq('slug', product.category).single()

  const related = catData ? await getRelatedProducts(catData.id, product.id) : []

  // Review stats (mock or real)
  const reviews = [] as any[]
  const reviewStats = { totalReviews: 0, averageRating: 0 }

  return (
    <ProductDetailClient
      product={product}
      relatedProducts={related as any[]}
      category={catData as any}
      reviews={reviews}
      reviewStats={reviewStats}
    />
  )
}
