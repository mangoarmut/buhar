"use client"

import { useState, useEffect } from "react"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Button } from "@/components/ui/button"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Switch } from "@/components/ui/switch"
import { Badge } from "@/components/ui/badge"
import { Checkbox } from "@/components/ui/checkbox"
import { Plus, Trash2, ChevronDown, ChevronRight, Palette, Package } from "lucide-react"
import { createClient } from "@/lib/supabase/client"
import { cn } from "@/lib/utils"

interface ProductVariant {
  name: string
  sku: string
  price: number | null
  stock_quantity: number
  options: Record<string, { value: string; hex?: string }>
}

interface ProductAttribute {
  id: string
  name: string
  slug: string
  display_type: "dropdown" | "color" | "button"
  predefined_values: Array<{ value: string; hex?: string }>
  category_ids?: string[] | null
}

interface VariantEditorProps {
  productSku: string
  categoryId?: string | null
  variants: ProductVariant[]
  onChange: (variants: ProductVariant[]) => void
}

export function VariantEditor({ productSku, categoryId, variants, onChange }: VariantEditorProps) {
  const [allAttributes, setAllAttributes] = useState<ProductAttribute[]>([])
  const [selectedAttributeSlugs, setSelectedAttributeSlugs] = useState<string[]>([])
  const [expandedIndex, setExpandedIndex] = useState<number | null>(null)
  const [autoSku, setAutoSku] = useState(true)

  useEffect(() => {
    const fetchAttributes = async () => {
      const supabase = createClient()
      const { data } = await supabase
        .from("product_attributes")
        .select("*")
        .order("sort_order")
      if (data) setAllAttributes(data)
    }
    fetchAttributes()
  }, [])

  // Auto-populate selected attributes from existing variants
  useEffect(() => {
    if (variants.length > 0 && allAttributes.length > 0 && selectedAttributeSlugs.length === 0) {
      const usedSlugs = new Set<string>()
      variants.forEach(v => {
        Object.keys(v.options).forEach(slug => usedSlugs.add(slug))
      })
      if (usedSlugs.size > 0) {
        setSelectedAttributeSlugs(Array.from(usedSlugs))
      }
    }
  }, [variants, allAttributes])

  // Filter by category
  const availableAttributes = allAttributes.filter(attr => {
    if (!attr.category_ids || attr.category_ids.length === 0) return true
    if (!categoryId) return true
    return attr.category_ids.includes(categoryId)
  })

  // Selected attributes objects
  const selectedAttributes = availableAttributes.filter(a => selectedAttributeSlugs.includes(a.slug))

  const generateSku = (options: Record<string, { value: string }>) => {
    const parts = Object.values(options)
      .map(opt => opt.value)
      .filter(Boolean)
      .map(v => v.toUpperCase().replace(/[^A-Z0-9]/g, "").slice(0, 4))
    return productSku ? `${productSku}-${parts.join("-")}` : parts.join("-")
  }

  const generateName = (options: Record<string, { value: string }>) => {
    return Object.values(options).map(opt => opt.value).filter(Boolean).join(" - ")
  }

  const addVariant = () => {
    const newVariant: ProductVariant = {
      name: "",
      sku: "",
      price: null,
      stock_quantity: 0,
      options: {}
    }
    onChange([...variants, newVariant])
    setExpandedIndex(variants.length) // Auto-expand new variant
  }

  const removeVariant = (index: number) => {
    onChange(variants.filter((_, i) => i !== index))
    if (expandedIndex === index) setExpandedIndex(null)
  }

  const updateVariant = (index: number, field: keyof ProductVariant, value: any) => {
    const updated = [...variants]
    updated[index] = { ...updated[index], [field]: value }
    
    if (field === "options" && autoSku) {
      updated[index].name = generateName(value)
      updated[index].sku = generateSku(value)
    }
    
    onChange(updated)
  }

  const updateOption = (variantIndex: number, attrSlug: string, value: string, hex?: string) => {
    const variant = variants[variantIndex]
    const newOptions = {
      ...variant.options,
      [attrSlug]: { value, ...(hex && { hex }) }
    }
    updateVariant(variantIndex, "options", newOptions)
  }

  const toggleAttribute = (slug: string) => {
    setSelectedAttributeSlugs(prev => 
      prev.includes(slug) ? prev.filter(s => s !== slug) : [...prev, slug]
    )
  }

  const getVariantSummary = (variant: ProductVariant) => {
    const optionValues = Object.values(variant.options).map(o => o.value).filter(Boolean)
    if (optionValues.length === 0) return "Seçim yapılmadı"
    return optionValues.join(" / ")
  }

  // Group variants by their primary attribute (first selected attribute)
  const groupVariantsByAttribute = () => {
    if (selectedAttributeSlugs.length === 0) return {}
    
    const groups: Record<string, { attrName: string; variants: Array<{ variant: ProductVariant; index: number }> }> = {}
    
    // Initialize groups for each selected attribute
    selectedAttributes.forEach(attr => {
      groups[attr.slug] = { attrName: attr.name, variants: [] }
    })
    
    // Also add "other" for variants without matching attributes
    groups["__ungrouped__"] = { attrName: "Diğer", variants: [] }
    
    // Group variants by their first defined option that matches a selected attribute
    variants.forEach((variant, index) => {
      let grouped = false
      for (const slug of selectedAttributeSlugs) {
        if (variant.options[slug]?.value) {
          groups[slug].variants.push({ variant, index })
          grouped = true
          break
        }
      }
      if (!grouped) {
        groups["__ungrouped__"].variants.push({ variant, index })
      }
    })
    
    return groups
  }

  const groupedVariants = groupVariantsByAttribute()

  return (
    <div className="space-y-4">
      {/* Phase 1: Attribute Selection */}
      <div className="bg-secondary/50 border border-border rounded-lg p-4">
        <Label className="text-sm font-medium text-card-foreground mb-3 block">
          Bu ürün hangi özellikleri kullanacak?
        </Label>
        <div className="flex flex-wrap gap-2">
          {availableAttributes.map(attr => (
            <label
              key={attr.slug}
              className={cn(
                "flex items-center gap-2 px-3 py-2 rounded-lg border cursor-pointer transition-all",
                selectedAttributeSlugs.includes(attr.slug)
                  ? "bg-primary/10 border-primary text-primary"
                  : "bg-card border-border text-muted-foreground hover:border-primary/50"
              )}
            >
              <Checkbox 
                checked={selectedAttributeSlugs.includes(attr.slug)}
                onCheckedChange={() => toggleAttribute(attr.slug)}
              />
              {attr.display_type === "color" && <Palette className="h-4 w-4" />}
              <span className="text-sm font-medium">{attr.name}</span>
              <Badge variant="secondary" className="text-xs">
                {attr.predefined_values.length}
              </Badge>
            </label>
          ))}
          {availableAttributes.length === 0 && (
            <p className="text-sm text-muted-foreground">Özellik bulunamadı. Önce Özellikler sayfasından ekleyin.</p>
          )}
        </div>
      </div>

      {/* Header with Add Button */}
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-3">
          <Label className="text-sm font-medium text-card-foreground">Otomatik SKU</Label>
          <Switch checked={autoSku} onCheckedChange={setAutoSku} />
        </div>
        <Button 
          type="button" 
          variant="outline" 
          size="sm" 
          onClick={addVariant} 
          disabled={selectedAttributeSlugs.length === 0}
          className="border-border text-card-foreground hover:bg-secondary"
        >
          <Plus className="mr-2 h-4 w-4" />
          Varyasyon Ekle
        </Button>
      </div>

      {/* Empty State */}
      {variants.length === 0 && (
        <div className="text-center py-8 text-muted-foreground border-2 border-dashed border-border rounded-lg">
          <Package className="h-8 w-8 mx-auto mb-2 opacity-50" />
          <p className="text-sm">Henüz varyasyon eklenmedi.</p>
          <p className="text-xs mt-1">
            {selectedAttributeSlugs.length === 0 
              ? "Önce yukarıdan kullanılacak özellikleri seçin."
              : "Varyasyon Ekle butonuna tıklayın."}
          </p>
        </div>
      )}

      {/* Phase 2: Grouped Accordion Variants */}
      <div className="space-y-4">
        {Object.entries(groupedVariants).map(([slug, group]) => {
          if (group.variants.length === 0) return null
          
          return (
            <div key={slug} className="space-y-2">
              {/* Group Header */}
              <div className="flex items-center gap-2 px-2">
                <span className="text-sm font-medium text-primary">{group.attrName}</span>
                <Badge variant="secondary" className="text-xs">
                  {group.variants.length}
                </Badge>
              </div>
              
              {/* Variants in this group */}
              <div className="space-y-1 pl-2 border-l-2 border-primary/30">
                {group.variants.map(({ variant, index: vIndex }) => {
                  const isExpanded = expandedIndex === vIndex
                  
                  return (
                    <div 
                      key={vIndex} 
                      className={cn(
                        "border rounded-lg overflow-hidden transition-all",
                        isExpanded ? "border-primary bg-secondary/50" : "border-border bg-card"
                      )}
                    >
                      {/* Collapsed Header */}
                      <div 
                        className="flex items-center justify-between p-2.5 cursor-pointer hover:bg-secondary/50"
                        onClick={() => setExpandedIndex(isExpanded ? null : vIndex)}
                      >
                        <div className="flex items-center gap-2">
                          {isExpanded ? (
                            <ChevronDown className="h-4 w-4 text-primary" />
                          ) : (
                            <ChevronRight className="h-4 w-4 text-muted-foreground" />
                          )}
                          <span className="font-medium text-sm text-card-foreground">
                            {variant.name || `Varyasyon ${vIndex + 1}`}
                          </span>
                          {variant.sku && (
                            <Badge variant="outline" className="text-xs font-mono border-border">
                              {variant.sku}
                            </Badge>
                          )}
                        </div>
                        <div className="flex items-center gap-2">
                          {!isExpanded && (
                            <span className="text-xs text-muted-foreground hidden sm:block">
                              Stok: {variant.stock_quantity}
                              {variant.price && ` | +${variant.price}₺`}
                            </span>
                          )}
                          <Button
                            type="button"
                            variant="ghost"
                            size="sm"
                            onClick={(e) => { e.stopPropagation(); removeVariant(vIndex); }}
                            className="text-destructive hover:text-destructive hover:bg-destructive/10 h-6 w-6 p-0"
                          >
                            <Trash2 className="h-3.5 w-3.5" />
                          </Button>
                        </div>
                      </div>

                      {/* Expanded Content */}
                      {isExpanded && (
                        <div className="p-4 pt-0 space-y-4 border-t border-border">
                          {/* Selected Attributes Only */}
                          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                            {selectedAttributes.map((attr) => (
                              <div key={attr.slug} className="space-y-2">
                                <Label className="text-xs font-medium text-muted-foreground flex items-center gap-1">
                                  {attr.display_type === "color" && <Palette className="h-3 w-3" />}
                                  {attr.name}
                                </Label>
                                
                                {attr.display_type === "dropdown" && (
                                  <Select
                                    value={variant.options[attr.slug]?.value || ""}
                                    onValueChange={(val) => updateOption(vIndex, attr.slug, val)}
                                  >
                                    <SelectTrigger className="border-border bg-secondary text-sm">
                                      <SelectValue placeholder={`${attr.name} seçin`} />
                                    </SelectTrigger>
                                    <SelectContent>
                                      {attr.predefined_values.map((pv) => (
                                        <SelectItem key={pv.value} value={pv.value}>
                                          {pv.value}
                                        </SelectItem>
                                      ))}
                                    </SelectContent>
                                  </Select>
                                )}

                                {attr.display_type === "button" && (
                                  <div className="flex flex-wrap gap-1">
                                    {attr.predefined_values.map((pv) => (
                                      <button
                                        key={pv.value}
                                        type="button"
                                        onClick={() => updateOption(vIndex, attr.slug, pv.value)}
                                        className={cn(
                                          "px-3 py-1 text-xs rounded-md border transition-colors",
                                          variant.options[attr.slug]?.value === pv.value
                                            ? "bg-primary text-primary-foreground border-primary"
                                            : "bg-secondary text-muted-foreground border-border hover:border-primary/50"
                                        )}
                                      >
                                        {pv.value}
                                      </button>
                                    ))}
                                  </div>
                                )}

                                {attr.display_type === "color" && (
                                  <div className="space-y-2">
                                    <div className="flex flex-wrap gap-1">
                                      {attr.predefined_values.map((pv) => (
                                        <button
                                          key={pv.value}
                                          type="button"
                                          title={pv.value}
                                          onClick={() => updateOption(vIndex, attr.slug, pv.value, pv.hex)}
                                          className={cn(
                                            "w-7 h-7 rounded-full border-2 transition-all",
                                            variant.options[attr.slug]?.value === pv.value
                                              ? "ring-2 ring-offset-1 ring-offset-background ring-primary scale-110"
                                              : "border-border hover:scale-105"
                                          )}
                                          style={{
                                            background: pv.hex?.startsWith("linear") ? pv.hex : pv.hex || "#ccc"
                                          }}
                                        />
                                      ))}
                                    </div>
                                    <div className="flex gap-2 items-center">
                                      <Input
                                        type="text"
                                        placeholder="Özel renk adı"
                                        value={variant.options[attr.slug]?.value || ""}
                                        onChange={(e) => updateOption(vIndex, attr.slug, e.target.value, variant.options[attr.slug]?.hex)}
                                        className="flex-1 text-sm h-8 bg-secondary border-border"
                                      />
                                      <input
                                        type="color"
                                        value={variant.options[attr.slug]?.hex || "#000000"}
                                        onChange={(e) => updateOption(vIndex, attr.slug, variant.options[attr.slug]?.value || "Özel", e.target.value)}
                                        className="w-8 h-8 rounded cursor-pointer border-0"
                                      />
                                    </div>
                                  </div>
                                )}
                              </div>
                            ))}
                          </div>

                          {/* Manual Name/SKU when auto-sku is off */}
                          {!autoSku && (
                            <div className="grid gap-4 sm:grid-cols-2 pt-2 border-t border-border">
                              <div className="space-y-2">
                                <Label className="text-xs text-muted-foreground">Varyasyon Adı</Label>
                                <Input
                                  value={variant.name}
                                  onChange={(e) => updateVariant(vIndex, "name", e.target.value)}
                                  placeholder="Örn: Kırmızı - 18mg"
                                  className="text-sm bg-secondary border-border"
                                />
                              </div>
                              <div className="space-y-2">
                                <Label className="text-xs text-muted-foreground">SKU</Label>
                                <Input
                                  value={variant.sku}
                                  onChange={(e) => updateVariant(vIndex, "sku", e.target.value)}
                                  placeholder="Örn: ELFBAR-RED-18MG"
                                  className="text-sm font-mono bg-secondary border-border"
                                />
                              </div>
                            </div>
                          )}

                          {/* Stock & Price */}
                          <div className="grid gap-4 sm:grid-cols-2 pt-2 border-t border-border">
                            <div className="space-y-2">
                              <Label className="text-xs text-muted-foreground">Stok Miktarı</Label>
                              <Input
                                type="number"
                                min="0"
                                value={variant.stock_quantity}
                                onChange={(e) => updateVariant(vIndex, "stock_quantity", Number(e.target.value) || 0)}
                                className="text-sm bg-secondary border-border"
                              />
                            </div>
                            <div className="space-y-2">
                              <Label className="text-xs text-muted-foreground">
                                Fiyat (₺) <span className="text-muted-foreground/50">(boş = ana fiyat)</span>
                              </Label>
                              <Input
                                type="number"
                                step="0.01"
                                min="0"
                                value={variant.price ?? ""}
                                onChange={(e) => updateVariant(vIndex, "price", e.target.value ? Number(e.target.value) : null)}
                                placeholder="Ana fiyat geçerli"
                                className="text-sm bg-secondary border-border"
                              />
                            </div>
                          </div>
                        </div>
                      )}
                    </div>
                  )
                })}
              </div>
            </div>
          )
        })}
      </div>
    </div>
  )
}
