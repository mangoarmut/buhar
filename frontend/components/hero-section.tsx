import Link from "next/link"
import Image from "next/image"
import { ArrowRight, Zap, Shield, Truck, Headset, Star, Package, CreditCard } from "lucide-react"
import { Button } from "@/components/ui/button"

const ICON_MAP: Record<string, any> = {
  'zap': Zap,
  'shield': Shield,
  'shield-check': Shield,
  'truck': Truck,
  'headset': Headset,
  'star': Star,
  'package': Package,
  'credit-card': CreditCard
}

interface HeroSectionProps {
  features?: Array<{
    icon: string
    title: string
    desc: string
  }>
  heroConfig?: {
    title?: string
    subtitle?: string
    badge?: string
    image?: string
  }
}

export function HeroSection({ features, heroConfig }: HeroSectionProps) {
  // Default features if none provided
  const displayFeatures = features && features.length > 0 ? features : [
    { icon: 'shield', title: 'Orijinal Ürünler', desc: 'Garantili' },
    { icon: 'truck', title: 'Hızlı Kargo', desc: '81 İle' },
    { icon: 'zap', title: 'Güvenli Ödeme', desc: '256-bit SSL' },
  ]

  // Use heroConfig values or defaults
  const title = heroConfig?.title || 'Kaliteli Vape Ürünleri İçin Doğru Adres'
  const subtitle = heroConfig?.subtitle || 'En popüler markalar, premium likitler ve güvenilir hizmet. Türkiye genelinde hızlı kargo ile kapınıza kadar.'
  const badge = heroConfig?.badge || 'Premium Vaping Deneyimi'
  const imageUrl = heroConfig?.image || '/premium-vape-devices-collection-modern-style.jpg'

  return (
    <section className="relative overflow-hidden bg-background">
      <div className="absolute inset-0 pointer-events-none bg-[radial-gradient(ellipse_at_top_right,_var(--tw-gradient-stops))] from-primary/20 via-transparent to-transparent" />
      <div className="container mx-auto px-4 py-8 md:py-16 lg:py-24">
        <div className="grid gap-6 lg:grid-cols-2 lg:gap-12 items-center">
          {/* Text Content - First on mobile */}
          <div className="space-y-4 md:space-y-6 order-2 lg:order-1">
            <div className="inline-flex items-center gap-2 rounded-full bg-primary/10 px-3 py-1.5 md:px-4 md:py-2 text-xs md:text-sm text-primary">
              <Zap className="h-3 w-3 md:h-4 md:w-4" />
              {badge}
            </div>
            <h1 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl xl:text-6xl font-bold tracking-tight text-foreground text-balance">
              {title.includes('Doğru Adres')
                ? <>Kaliteli Vape Ürünleri İçin <span className="text-primary">Doğru Adres</span></>
                : title
              }
            </h1>
            <p className="text-sm md:text-base lg:text-lg text-muted-foreground max-w-xl text-pretty">
              {subtitle}
            </p>
            <div className="flex flex-wrap gap-3 md:gap-4">
              <Button size="default" asChild className="bg-primary text-primary-foreground hover:bg-primary/90 text-sm md:text-base">
                <Link href="/urunler">
                  Ürünleri İncele <ArrowRight className="ml-2 h-4 w-4" />
                </Link>
              </Button>
              <Button size="default" variant="outline" asChild className="text-sm md:text-base">
                <Link href="/hakkimizda">Hakkımızda</Link>
              </Button>
            </div>
            <div className="flex flex-wrap gap-4 md:gap-6 pt-2 md:pt-4">
              {displayFeatures.map((feature, idx) => {
                const IconComponent = ICON_MAP[feature.icon] || Star
                return (
                  <div key={idx} className="flex items-center gap-1.5 md:gap-2 text-xs md:text-sm text-muted-foreground">
                    <IconComponent className="h-4 w-4 md:h-5 md:w-5 text-primary" />
                    {feature.title}
                  </div>
                )
              })}
            </div>
          </div>
          {/* Hero Image - Proper aspect ratio to show full image */}
          <div className="relative order-1 lg:order-2">
            <div className="relative w-full overflow-hidden rounded-xl lg:rounded-2xl bg-secondary shadow-lg">
              {/* Use natural aspect ratio container - responsive height */}
              <div className="relative aspect-[16/10]">
                <Image
                  src={imageUrl}
                  alt="Premium Vape Koleksiyonu"
                  fill
                  sizes="(max-width: 768px) 100vw, 50vw"
                  className="object-contain"
                  priority
                />
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  )
}
