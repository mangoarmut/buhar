"use client"

import * as React from "react"
import Link from "next/link"
import Image from "next/image"
import useEmblaCarousel from "embla-carousel-react"
import Autoplay from "embla-carousel-autoplay"
import { ChevronLeft, ChevronRight } from "lucide-react"
import { Button } from "@/components/ui/button"
import type { Category } from "@/lib/data"

interface CategorySectionProps {
  title: string
  mode: 'grid' | 'carousel'
  categories: Category[]
}

export function CategorySection({ title, mode, categories }: CategorySectionProps) {
  const [emblaRef, emblaApi] = useEmblaCarousel({
    align: "start",
    loop: true
  }, [Autoplay({ delay: 4000 })])

  const scrollPrev = React.useCallback(() => {
    if (emblaApi) emblaApi.scrollPrev()
  }, [emblaApi])

  const scrollNext = React.useCallback(() => {
    if (emblaApi) emblaApi.scrollNext()
  }, [emblaApi])

  if (categories.length === 0) return null

  return (
    <section className="py-12 bg-secondary/30">
      <div className="container mx-auto px-4">
        <h2 className="text-2xl font-bold mb-8 text-center">{title}</h2>

        {mode === 'carousel' ? (
          <div className="relative group">
            <div className="overflow-hidden" ref={emblaRef}>
              <div className="flex -ml-4">
                {categories.map((category) => (
                  <div key={category.id} className="flex-[0_0_50%] sm:flex-[0_0_33.33%] lg:flex-[0_0_20%] pl-4 min-w-0">
                    <CategoryCard category={category} />
                  </div>
                ))}
              </div>
            </div>
            <Button
              variant="outline"
              size="icon"
              className="absolute left-2 top-1/2 -translate-y-1/2 hidden group-hover:flex bg-background/80 backdrop-blur-sm"
              onClick={scrollPrev}
            >
              <ChevronLeft className="h-4 w-4" />
            </Button>
            <Button
              variant="outline"
              size="icon"
              className="absolute right-2 top-1/2 -translate-y-1/2 hidden group-hover:flex bg-background/80 backdrop-blur-sm"
              onClick={scrollNext}
            >
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
        ) : (
          <div className="grid grid-cols-2 md:grid-cols-4 lg:grid-cols-5 gap-6">
            {categories.map((category) => (
              <CategoryCard key={category.id} category={category} />
            ))}
          </div>
        )}
      </div>
    </section>
  )
}

function CategoryCard({ category }: { category: Category }) {
  return (
    <Link href={`/urunler?kategori=${category.slug}`} className="group block">
      <div className="relative aspect-square overflow-hidden rounded-full border-2 border-border bg-white shadow-sm transition-transform group-hover:scale-105">
        <Image
          src={category.image || "/placeholder.jpg"}
          alt={category.name}
          fill
          sizes="(max-width: 640px) 50vw, (max-width: 1024px) 25vw, 20vw"
          className="object-cover object-center"
        />
      </div>
      <h3 className="mt-4 text-center font-medium text-foreground group-hover:text-primary transition-colors">
        {category.name}
      </h3>
      <p className="text-center text-xs text-muted-foreground">{category.productCount || 0} Ürün</p>
    </Link>
  )
}
