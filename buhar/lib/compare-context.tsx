"use client"

import { createContext, useContext, useState, useCallback, useEffect, type ReactNode } from "react"
import type { Product } from "./data"

interface CompareContextType {
  compareList: Product[]
  addToCompare: (product: Product) => void
  removeFromCompare: (productId: string) => void
  isInCompare: (productId: string) => boolean
  toggleCompare: (product: Product) => void
  clearCompare: () => void
  canAddMore: boolean
}

const CompareContext = createContext<CompareContextType | undefined>(undefined)

const MAX_COMPARE_ITEMS = 4

export function CompareProvider({ children }: { children: ReactNode }) {
  const [compareList, setCompareList] = useState<Product[]>([])
  const [mounted, setMounted] = useState(false)

  useEffect(() => {
    setMounted(true)
    const savedCompare = localStorage.getItem("compare")
    if (savedCompare) {
      try {
        setCompareList(JSON.parse(savedCompare))
      } catch (e) {
        console.error("Failed to parse compare from localStorage")
      }
    }
  }, [])

  useEffect(() => {
    if (mounted) {
      localStorage.setItem("compare", JSON.stringify(compareList))
    }
  }, [compareList, mounted])

  const canAddMore = compareList.length < MAX_COMPARE_ITEMS

  const addToCompare = useCallback((product: Product) => {
    setCompareList((prev) => {
      if (prev.length >= MAX_COMPARE_ITEMS) return prev
      if (prev.find((p) => p.id === product.id)) return prev
      return [...prev, product]
    })
  }, [])

  const removeFromCompare = useCallback((productId: string) => {
    setCompareList((prev) => prev.filter((p) => p.id !== productId))
  }, [])

  const isInCompare = useCallback(
    (productId: string) => {
      return compareList.some((p) => p.id === productId)
    },
    [compareList],
  )

  const toggleCompare = useCallback((product: Product) => {
    setCompareList((prev) => {
      if (prev.find((p) => p.id === product.id)) {
        return prev.filter((p) => p.id !== product.id)
      }
      if (prev.length >= MAX_COMPARE_ITEMS) return prev
      return [...prev, product]
    })
  }, [])

  const clearCompare = useCallback(() => {
    setCompareList([])
  }, [])

  return (
    <CompareContext.Provider
      value={{
        compareList,
        addToCompare,
        removeFromCompare,
        isInCompare,
        toggleCompare,
        clearCompare,
        canAddMore,
      }}
    >
      {children}
    </CompareContext.Provider>
  )
}

export function useCompare() {
  const context = useContext(CompareContext)
  if (context === undefined) {
    throw new Error("useCompare must be used within a CompareProvider")
  }
  return context
}
