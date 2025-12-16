import Link from "next/link"
import Image from "next/image"
import { ArrowRight } from "lucide-react"
import { Card } from "@/components/ui/card"
import type { Category } from "@/lib/data"

interface CategorySectionProps {
  categories?: Category[]
}

export function CategorySection({ categories = [] }: CategorySectionProps) {
  return (
    <section className="bg-background py-16">
      <div className="container mx-auto px-4">
        <div className="mb-10 flex items-end justify-between">
          <div>
            <h2 className="text-3xl font-bold text-foreground">Kategoriler</h2>
            <p className="mt-2 text-muted-foreground">İhtiyacınıza uygun ürünleri keşfedin</p>
          </div>
          <Link
            href="/urunler"
            className="hidden items-center gap-1 text-sm font-medium text-primary hover:underline md:flex"
          >
            Tümünü Gör <ArrowRight className="h-4 w-4" />
          </Link>
        </div>
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-5">
          {categories.map((category) => (
            <Link key={category.id} href={`/urunler?kategori=${category.slug}`}>
              <Card className="group overflow-hidden bg-card border-border hover:border-primary/50 transition-all duration-300 h-full">
                <div className="relative aspect-square overflow-hidden bg-secondary">
                  <Image
                    src={category.image || "/placeholder.svg"}
                    alt={category.name}
                    fill
                    sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 20vw"
                    className="object-cover transition-transform duration-300 group-hover:scale-105"
                  />
                  <div className="absolute inset-0 bg-gradient-to-t from-background/90 to-transparent" />
                  <div className="absolute bottom-0 left-0 right-0 p-4">
                    <h3 className="font-semibold text-foreground">{category.name}</h3>
                    <p className="text-sm text-muted-foreground">{category.productCount} ürün</p>
                  </div>
                </div>
              </Card>
            </Link>
          ))}
        </div>
      </div>
    </section>
  )
}
