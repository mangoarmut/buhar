"use client"

import Image, { ImageProps } from "next/image"

/**
 * OptimizedImage - Smart Image wrapper for R2/Cloudflare images
 * 
 * R2'den gelen resimler zaten WebP optimize edilmiş durumda.
 * Bu component R2 URL'lerini tespit edip `unoptimized` prop uygular,
 * böylece Vercel Image Optimization kotası kullanılmaz.
 * 
 * Local resimler (/public, placeholder.svg vb.) normal Vercel optimizasyonu alır.
 */

interface OptimizedImageProps extends Omit<ImageProps, 'unoptimized'> {
    // If true, R2 images will skip Vercel optimization (recommended)
    skipR2Optimization?: boolean
}

// R2 URL patterns to detect
const R2_PATTERNS = [
    'r2.cloudflarestorage.com',
    'pub-',  // Cloudflare R2 public bucket prefix
    '.r2.dev',
]

function isR2Image(src: string | undefined): boolean {
    if (!src || typeof src !== 'string') return false
    return R2_PATTERNS.some(pattern => src.includes(pattern))
}

export function OptimizedImage({
    src,
    skipR2Optimization = true,
    ...props
}: OptimizedImageProps) {
    const srcString = typeof src === 'string' ? src : undefined
    const shouldSkipOptimization = isR2Image(srcString) && skipR2Optimization

    return (
        <Image
            {...props}
            src={src}
            unoptimized={shouldSkipOptimization}
        />
    )
}

export default OptimizedImage
