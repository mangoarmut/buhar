"use client"

import { OptimizedImage } from "@/components/optimized-image"
import Link from "next/link"
import { X, BarChart3 } from "lucide-react"
import { Button } from "@/components/ui/button"
import { useCompare } from "@/lib/compare-context"

export function CompareBar() {
  const { compareList, removeFromCompare, clearCompare } = useCompare()

  if (compareList.length === 0) return null

  return (
    <div className="fixed bottom-0 left-0 right-0 z-40 bg-card border-t border-border shadow-lg">
      <div className="container mx-auto px-4 py-3">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-4">
            <div className="flex items-center gap-2 text-sm font-medium text-foreground">
              <BarChart3 className="h-5 w-5 text-primary" />
              <span>Karşılaştırma ({compareList.length}/4)</span>
            </div>
            <div className="flex items-center gap-2">
              {compareList.map((product) => (
                <div key={product.id} className="relative group">
                  <div className="h-12 w-12 rounded-lg overflow-hidden bg-secondary border border-border">
                    <OptimizedImage
                      src={product.image || "/placeholder.svg"}
                      alt={product.name}
                      width={48}
                      height={48}
                      className="object-cover"
                    />
                  </div>
                  <button
                    className="absolute -top-1 -right-1 h-5 w-5 rounded-full bg-destructive text-destructive-foreground flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity"
                    onClick={() => removeFromCompare(product.id)}
                  >
                    <X className="h-3 w-3" />
                  </button>
                </div>
              ))}
            </div>
          </div>
          <div className="flex items-center gap-2">
            <Button variant="ghost" size="sm" onClick={clearCompare}>
              Temizle
            </Button>
            <Button size="sm" asChild disabled={compareList.length < 2}>
              <Link href="/karsilastir">Karşılaştır</Link>
            </Button>
          </div>
        </div>
      </div>
    </div>
  )
}
