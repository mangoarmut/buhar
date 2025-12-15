/** @type {import('next').NextConfig} */
const nextConfig = {
  typescript: {
    ignoreBuildErrors: true,
  },
  images: {
    remotePatterns: [
      {
        protocol: 'https',
        hostname: 'wgmmrksaijtzyyvlhryh.supabase.co',
      },
      {
        protocol: 'https',
        hostname: '*.supabase.co',
      },
      {
        protocol: 'https',
        hostname: 'cdn.hlwlikit.com',
      },
      {
        protocol: 'https',
        hostname: 'cdn.buhar.co',
      },
    ],
  },
}

export default nextConfig
