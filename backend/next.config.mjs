/** @type {import('next').NextConfig} */
const nextConfig = {
  typescript: {
    ignoreBuildErrors: true,
  },
  images: {
    unoptimized: true,
  },
  // Cloudflare Pages için - production build'de aktif olacak
  // Development'ta standart Next.js kullan
}

export default nextConfig
