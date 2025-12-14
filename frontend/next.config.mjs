/** @type {import('next').NextConfig} */
const nextConfig = {
  typescript: {
    ignoreBuildErrors: true,
  },
  images: {
    remotePatterns: [
      {
        protocol: 'https',
        hostname: 'rmwkbosynvvyjucixsbl.supabase.co',
      },
      {
        protocol: 'https',
        hostname: '*.supabase.co',
      },
      {
        protocol: 'https',
        hostname: 'cdn.buhar.co',
      },
      {
        protocol: 'https',
        hostname: 'www.hlwlikit.com',
      },
    ],
  },
}

export default nextConfig
