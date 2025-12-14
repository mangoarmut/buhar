/**
 * Frontend cache revalidation utility
 * Admin panelden frontend cache'ini invalidate etmek için kullanılır
 */

const FRONTEND_URL = process.env.NEXT_PUBLIC_FRONTEND_URL || "http://localhost:3001"
const REVALIDATE_SECRET = process.env.REVALIDATE_SECRET

export type RevalidateTag = "products" | "categories" | "reviews" | "all"

interface RevalidateResult {
  success: boolean
  message: string
  timestamp?: string
}

/**
 * Frontend cache'ini belirtilen tag için revalidate eder
 */
export async function revalidateFrontendCache(tag: RevalidateTag): Promise<RevalidateResult> {
  if (!REVALIDATE_SECRET) {
    console.error("REVALIDATE_SECRET not configured in backend")
    return {
      success: false,
      message: "REVALIDATE_SECRET not configured",
    }
  }

  try {
    const url = `${FRONTEND_URL}/api/revalidate?secret=${REVALIDATE_SECRET}&tag=${tag}`
    
    const response = await fetch(url, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
    })

    const data = await response.json()

    if (!response.ok) {
      console.error("Revalidation failed:", data)
      return {
        success: false,
        message: data.error || "Revalidation failed",
      }
    }

    console.log(`Cache revalidated for tag: ${tag}`)
    return {
      success: true,
      message: `Cache revalidated for tag: ${tag}`,
      timestamp: data.timestamp,
    }
  } catch (error) {
    console.error("Revalidation request failed:", error)
    return {
      success: false,
      message: error instanceof Error ? error.message : "Request failed",
    }
  }
}

/**
 * Ürün ekleme/güncelleme sonrası çağrılacak
 */
export async function revalidateProducts(): Promise<RevalidateResult> {
  return revalidateFrontendCache("products")
}

/**
 * Kategori ekleme/güncelleme sonrası çağrılacak
 */
export async function revalidateCategories(): Promise<RevalidateResult> {
  return revalidateFrontendCache("categories")
}

/**
 * Yorum onaylama sonrası çağrılacak
 */
export async function revalidateReviews(): Promise<RevalidateResult> {
  return revalidateFrontendCache("reviews")
}

/**
 * Tüm cache'i temizle
 */
export async function revalidateAll(): Promise<RevalidateResult> {
  return revalidateFrontendCache("all")
}
