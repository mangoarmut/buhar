import type React from "react"
import type { Metadata } from "next"
import { Inter, Geist_Mono } from "next/font/google"
import { Analytics } from "@vercel/analytics/next"
import { Providers } from "@/lib/providers"
import { InstallPrompt } from "@/components/pwa/install-prompt"
import { generateOrganizationSchema, generateWebsiteSchema } from "@/lib/schema"
import "./globals.css"

const inter = Inter({ subsets: ["latin"] })
const geistMono = Geist_Mono({ subsets: ["latin"] })

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL || "https://hlwlikit.com"

export const metadata: Metadata = {
  metadataBase: new URL(SITE_URL),
  alternates: {
    canonical: SITE_URL,
    languages: {
      'tr-TR': SITE_URL,
    },
  },
  title: {
    default: "HLW Likit - Premium Elektronik Sigara Mağazası",
    template: "%s | HLW Likit",
  },
  description:
    "Türkiye'nin en kaliteli vape ve elektronik sigara ürünleri. Pod sistemler, likitler, mod kitler ve aksesuarlar. Güvenli alışveriş, hızlı kargo.",
  keywords: [
    "elektronik sigara",
    "vape",
    "pod sistem",
    "likit",
    "e-sigara",
    "mod kit",
    "vape shop",
    "türkiye",
  ],
  authors: [{ name: "HLW Likit" }],
  creator: "HLW Likit",
  publisher: "HLW Likit",
  robots: {
    index: true,
    follow: true,
    googleBot: {
      index: true,
      follow: true,
      "max-video-preview": -1,
      "max-image-preview": "large",
      "max-snippet": -1,
    },
  },
  openGraph: {
    type: "website",
    locale: "tr_TR",
    url: SITE_URL,
    siteName: "HLW Likit",
    title: "HLW Likit - Premium Elektronik Sigara Mağazası",
    description:
      "Türkiye'nin en kaliteli vape ve elektronik sigara ürünleri. Pod sistemler, likitler ve aksesuarlar.",
    images: [
      {
        url: "/android-chrome-512x512.png",
        width: 1200,
        height: 630,
        alt: "HLW Likit",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "HLW Likit - Premium Elektronik Sigara Mağazası",
    description: "Türkiye'nin en kaliteli vape ve elektronik sigara ürünleri.",
    images: ["/android-chrome-512x512.png"],
  },
  icons: {
    icon: [
      { url: "/favicon-16x16.png", sizes: "16x16", type: "image/png" },
      { url: "/favicon-32x32.png", sizes: "32x32", type: "image/png" },
    ],
    apple: [
      { url: "/apple-touch-icon.png", sizes: "180x180", type: "image/png" },
    ],
    other: [
      { rel: "mask-icon", url: "/android-chrome-512x512.png" },
    ],
  },
  manifest: "/manifest.json",
  appleWebApp: {
    capable: true,
    statusBarStyle: "black-translucent",
    title: "HLW Likit",
  },
  verification: {
    // google: "your-google-verification-code",
    // yandex: "your-yandex-verification-code",
  },
}

import { headers } from "next/headers"
import { getStoreByDomain } from "@/lib/api/stores"

export default async function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode
}>) {
  // 1. Detect Domain
  const headersList = await headers()
  const domain = headersList.get("host") || ""

  // 2. Fetch Store Config
  const store = await getStoreByDomain(domain)

  // 3. Fallback / Default Metadata logic could go here if needed
  // For now, we trust Providers to handle null store by falling back to env config.

  return (
    <html lang="tr" suppressHydrationWarning>
      <head>
        {/* Schema.org JSON-LD */}
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify(generateOrganizationSchema()),
          }}
        />
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify(generateWebsiteSchema()),
          }}
        />
      </head>
      <body className={`font-sans antialiased`}>
        <Providers store={store}>
          <div className="relative flex min-h-screen flex-col">
            <InstallPrompt />
            {children}
          </div>
        </Providers>
        <Analytics />
      </body>
    </html>
  )
}
