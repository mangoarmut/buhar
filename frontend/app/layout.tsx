import type React from "react"
import type { Metadata } from "next"
import { Inter, Geist_Mono } from "next/font/google"
import { Analytics } from "@vercel/analytics/next"
import { Providers } from "@/lib/providers"
import { generateOrganizationSchema, generateWebsiteSchema } from "@/lib/schema"
import "./globals.css"

const inter = Inter({ subsets: ["latin"] })
const geistMono = Geist_Mono({ subsets: ["latin"] })

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL || "https://hlwlikit.com"

export const metadata: Metadata = {
  metadataBase: new URL(SITE_URL),
  title: {
    default: "Hallowen - Premium Elektronik Sigara Mağazası",
    template: "%s | Hallowen",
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
  authors: [{ name: "Hallowen" }],
  creator: "Hallowen",
  publisher: "Hallowen",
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
    siteName: "Hallowen",
    title: "Hallowen - Premium Elektronik Sigara Mağazası",
    description:
      "Türkiye'nin en kaliteli vape ve elektronik sigara ürünleri. Pod sistemler, likitler ve aksesuarlar.",
    images: [
      {
        url: "/placeholder-logo.png",
        width: 1200,
        height: 630,
        alt: "Hallowen",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "Hallowen - Premium Elektronik Sigara Mağazası",
    description: "Türkiye'nin en kaliteli vape ve elektronik sigara ürünleri.",
    images: ["/placeholder-logo.png"],
  },
  verification: {
    // google: "your-google-verification-code",
    // yandex: "your-yandex-verification-code",
  },
}

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode
}>) {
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
        <Providers>{children}</Providers>
        <Analytics />
      </body>
    </html>
  )
}
