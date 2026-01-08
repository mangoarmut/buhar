import { Metadata } from "next"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { Award, Users, ShieldCheck, Truck, Clock, HeartHandshake } from "lucide-react"

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL || "https://hlwlikit.com"

export const metadata: Metadata = {
  title: "Hakkımızda",
  description: "HLW Likit - 2018'den beri Türkiye'nin en güvenilir vape ve elektronik sigara mağazası. 10.000+ mutlu müşteri, 500+ ürün çeşidi.",
  alternates: {
    canonical: `${SITE_URL}/hakkimizda`,
  },
  openGraph: {
    title: "Hakkımızda | HLW Likit",
    description: "2018'den beri Türkiye'nin en güvenilir vape mağazası.",
    url: `${SITE_URL}/hakkimizda`,
  },
}

export default function AboutPage() {
  return (
    <div className="flex min-h-screen flex-col">
      <Header />
      <main className="flex-1">
        {/* Hero Section */}
        <section className="relative py-20 bg-gradient-to-b from-primary/10 to-background">
          <div className="container mx-auto px-4 text-center">
            <h1 className="text-4xl md:text-5xl font-bold text-foreground mb-4">Hakkımızda</h1>
            <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
              2018'den beri Türkiye'nin en güvenilir vape ve elektronik sigara mağazası olarak hizmet veriyoruz.
            </p>
          </div>
        </section>

        {/* Story Section */}
        <section className="py-16">
          <div className="container mx-auto px-4">
            <div className="grid gap-12 lg:grid-cols-2 items-center">
              <div>
                <h2 className="text-3xl font-bold text-foreground mb-6">Hikayemiz</h2>
                <div className="space-y-4 text-muted-foreground">
                  <p>
                    Hallowen, 2018 yılında İstanbul'da küçük bir dükkan olarak yola çıktı. Amacımız, kaliteli vape
                    ürünlerini uygun fiyatlarla Türkiye'deki kullanıcılara ulaştırmaktı.
                  </p>
                  <p>
                    Bugün, binlerce mutlu müşteriyle Türkiye'nin dört bir yanına hizmet veriyoruz. Ürün yelpazemizi
                    sürekli genişletiyor, en yeni ve en kaliteli markaları sizlerle buluşturuyoruz.
                  </p>
                  <p>
                    Müşteri memnuniyeti bizim için her şeyden önemli. Her ürünümüz orijinal ve garanti kapsamındadır.
                    Profesyonel ekibimiz size en iyi hizmeti sunmak için burada.
                  </p>
                </div>
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="bg-card border border-border rounded-lg p-6 text-center">
                  <div className="text-4xl font-bold text-primary mb-2">5+</div>
                  <p className="text-muted-foreground">Yıllık Deneyim</p>
                </div>
                <div className="bg-card border border-border rounded-lg p-6 text-center">
                  <div className="text-4xl font-bold text-primary mb-2">10K+</div>
                  <p className="text-muted-foreground">Mutlu Müşteri</p>
                </div>
                <div className="bg-card border border-border rounded-lg p-6 text-center">
                  <div className="text-4xl font-bold text-primary mb-2">500+</div>
                  <p className="text-muted-foreground">Ürün Çeşidi</p>
                </div>
                <div className="bg-card border border-border rounded-lg p-6 text-center">
                  <div className="text-4xl font-bold text-primary mb-2">81</div>
                  <p className="text-muted-foreground">İl'e Teslimat</p>
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* Values Section */}
        <section className="py-16 bg-secondary/50">
          <div className="container mx-auto px-4">
            <h2 className="text-3xl font-bold text-foreground text-center mb-12">Değerlerimiz</h2>
            <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
              <div className="bg-card border border-border rounded-lg p-6">
                <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center mb-4">
                  <ShieldCheck className="h-6 w-6 text-primary" />
                </div>
                <h3 className="text-lg font-semibold text-foreground mb-2">Orijinal Ürünler</h3>
                <p className="text-muted-foreground">
                  Tüm ürünlerimiz %100 orijinal ve yetkili distribütörlerden temin edilmektedir.
                </p>
              </div>
              <div className="bg-card border border-border rounded-lg p-6">
                <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center mb-4">
                  <Truck className="h-6 w-6 text-primary" />
                </div>
                <h3 className="text-lg font-semibold text-foreground mb-2">Hızlı Teslimat</h3>
                <p className="text-muted-foreground">
                  Siparişleriniz aynı gün kargoya verilir, 1-3 iş günü içinde elinizde.
                </p>
              </div>
              <div className="bg-card border border-border rounded-lg p-6">
                <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center mb-4">
                  <HeartHandshake className="h-6 w-6 text-primary" />
                </div>
                <h3 className="text-lg font-semibold text-foreground mb-2">Müşteri Odaklı</h3>
                <p className="text-muted-foreground">
                  7/24 müşteri desteği ile her zaman yanınızdayız. Sorularınız için bize ulaşın.
                </p>
              </div>
              <div className="bg-card border border-border rounded-lg p-6">
                <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center mb-4">
                  <Award className="h-6 w-6 text-primary" />
                </div>
                <h3 className="text-lg font-semibold text-foreground mb-2">Kalite Garantisi</h3>
                <p className="text-muted-foreground">
                  Ürünlerimiz garanti kapsamındadır. Memnun kalmadığınız ürünleri iade edebilirsiniz.
                </p>
              </div>
              <div className="bg-card border border-border rounded-lg p-6">
                <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center mb-4">
                  <Users className="h-6 w-6 text-primary" />
                </div>
                <h3 className="text-lg font-semibold text-foreground mb-2">Uzman Ekip</h3>
                <p className="text-muted-foreground">
                  Deneyimli ekibimiz size en uygun ürünü seçmenizde yardımcı olur.
                </p>
              </div>
              <div className="bg-card border border-border rounded-lg p-6">
                <div className="w-12 h-12 rounded-lg bg-primary/10 flex items-center justify-center mb-4">
                  <Clock className="h-6 w-6 text-primary" />
                </div>
                <h3 className="text-lg font-semibold text-foreground mb-2">7/24 Destek</h3>
                <p className="text-muted-foreground">WhatsApp, telefon veya e-posta ile her an bize ulaşabilirsiniz.</p>
              </div>
            </div>
          </div>
        </section>
      </main>
      <Footer />
    </div>
  )
}
