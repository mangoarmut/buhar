"use client"

import Link from "next/link"
import { Facebook, Instagram, Twitter, Mail, Phone, MapPin } from "lucide-react"
import { useSiteConfig } from "@/lib/site-config-context"

export function Footer() {
  const siteConfig = useSiteConfig()
  return (
    <footer className="border-t border-border bg-card">
      <div className="container mx-auto px-4 py-12">
        <div className="grid gap-8 md:grid-cols-2 lg:grid-cols-4">
          {/* Brand */}
          <div>
            <Link href="/" className="flex items-center gap-3 mb-4">
              <img src={siteConfig.logo || "/android-chrome-192x192.png"} alt={siteConfig.name} className="w-12 h-12 object-contain rounded-lg" />
              <span className="text-xl font-bold text-foreground">{siteConfig.name}</span>
            </Link>
            <p className="text-sm text-muted-foreground mb-4">
              {siteConfig.description}
            </p>
            <div className="flex gap-3">
              {siteConfig.socialMedia?.facebook && (
                <a href={siteConfig.socialMedia.facebook} target="_blank" rel="noopener noreferrer" className="text-muted-foreground hover:text-primary transition-colors">
                  <Facebook className="h-5 w-5" />
                </a>
              )}
              {siteConfig.socialMedia?.instagram && (
                <a href={siteConfig.socialMedia.instagram} target="_blank" rel="noopener noreferrer" className="text-muted-foreground hover:text-primary transition-colors">
                  <Instagram className="h-5 w-5" />
                </a>
              )}
              {siteConfig.socialMedia?.twitter && (
                <a href={siteConfig.socialMedia.twitter} target="_blank" rel="noopener noreferrer" className="text-muted-foreground hover:text-primary transition-colors">
                  <Twitter className="h-5 w-5" />
                </a>
              )}
            </div>
          </div>


          {/* Quick Links */}
          <div>
            <h4 className="font-semibold text-foreground mb-4">Hızlı Linkler</h4>
            <ul className="space-y-2">
              <li>
                <Link href="/urunler" className="text-sm text-muted-foreground hover:text-primary transition-colors">
                  Tüm Ürünler
                </Link>
              </li>
              <li>
                <Link
                  href="/urunler?kategori=pod-sistemler"
                  className="text-sm text-muted-foreground hover:text-primary transition-colors"
                >
                  Pod Sistemler
                </Link>
              </li>
              <li>
                <Link
                  href="/urunler?kategori=likitler"
                  className="text-sm text-muted-foreground hover:text-primary transition-colors"
                >
                  Likitler
                </Link>
              </li>
              <li>
                <Link
                  href="/urunler?kategori=mod-kitler"
                  className="text-sm text-muted-foreground hover:text-primary transition-colors"
                >
                  Mod Kitler
                </Link>
              </li>
            </ul>
          </div>

          {/* Support */}
          <div>
            <h4 className="font-semibold text-foreground mb-4">Destek</h4>
            <ul className="space-y-2">
              <li>
                <Link href="/hakkimizda" className="text-sm text-muted-foreground hover:text-primary transition-colors">
                  Hakkımızda
                </Link>
              </li>
              <li>
                <Link href="/iletisim" className="text-sm text-muted-foreground hover:text-primary transition-colors">
                  İletişim
                </Link>
              </li>
              <li>
                <Link href="/sss" className="text-sm text-muted-foreground hover:text-primary transition-colors">
                  Sıkça Sorulan Sorular
                </Link>
              </li>
              <li>
                <Link href="/iptal-iade" className="text-sm text-muted-foreground hover:text-primary transition-colors">
                  Kargo ve İade (İptal Koşulları)
                </Link>
              </li>
            </ul>
          </div>

          {/* Contact */}
          <div>
            <h4 className="font-semibold text-foreground mb-4">İletişim</h4>
            <ul className="space-y-3">
              <li className="flex items-center gap-2 text-sm text-muted-foreground">
                <Phone className="h-4 w-4 text-primary" />
                {siteConfig.phone}
              </li>
              <li className="flex items-center gap-2 text-sm text-muted-foreground">
                <Mail className="h-4 w-4 text-primary" />
                {siteConfig.email}
              </li>
              <li className="flex items-start gap-2 text-sm text-muted-foreground">
                <MapPin className="h-4 w-4 text-primary mt-0.5" />
                {siteConfig.address}
              </li>
            </ul>
          </div>
        </div>

        <div className="mt-8 border-t border-border pt-8 text-center">
          <p className="text-sm text-muted-foreground">
            © {new Date().getFullYear()} {siteConfig.name}. Tüm hakları saklıdır. 18 yaş altına satış yapılmamaktadır.
          </p>
        </div>
      </div>
    </footer>
  )
}
