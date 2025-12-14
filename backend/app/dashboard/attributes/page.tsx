"use client"

import { useState, useEffect } from "react"
import { Plus, Trash2, Palette, ChevronDown, GripVertical, Pencil, X, Check } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Badge } from "@/components/ui/badge"
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
  DialogFooter,
} from "@/components/ui/dialog"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import { Switch } from "@/components/ui/switch"
import { toast } from "sonner"

interface AttributeValue {
  value: string
  hex?: string
  price_modifier?: {
    type: "fixed" | "percent"
    amount: number // positive = add, negative = subtract
  }
}

interface Attribute {
  id: string
  name: string
  slug: string
  display_type: "dropdown" | "color" | "button"
  predefined_values: AttributeValue[]
  category_ids?: string[] | null
  sort_order?: number
  is_active?: boolean
}

interface Category {
  id: string
  name: string
}

const displayTypeLabels = {
  dropdown: "Açılır Liste",
  color: "Renk Kartelası",
  button: "Buton / Etiket",
}

export default function AttributesPage() {
  const [attributes, setAttributes] = useState<Attribute[]>([])
  const [categories, setCategories] = useState<Category[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [editingAttr, setEditingAttr] = useState<Attribute | null>(null)
  
  const [formData, setFormData] = useState({
    name: "",
    display_type: "dropdown" as "dropdown" | "color" | "button",
    predefined_values: [] as AttributeValue[],
    category_ids: [] as string[],
  })
  
  const [newValue, setNewValue] = useState("")
  const [newValueHex, setNewValueHex] = useState("#000000")
  const [newValuePriceType, setNewValuePriceType] = useState<"none" | "fixed" | "percent">("none")
  const [newValuePriceAmount, setNewValuePriceAmount] = useState("")

  useEffect(() => {
    fetchAttributes()
    fetchCategories()
  }, [])

  const fetchCategories = async () => {
    try {
      const res = await fetch("/api/categories")
      if (res.ok) {
        const data = await res.json()
        setCategories(data)
      }
    } catch (error) {
      console.error("Failed to fetch categories")
    }
  }

  const fetchAttributes = async () => {
    try {
      const res = await fetch("/api/attributes")
      if (res.ok) {
        const data = await res.json()
        setAttributes(data)
      }
    } catch (error) {
      toast.error("Özellikler yüklenemedi")
    } finally {
      setIsLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    
    // Generate slug from name
    const slug = formData.name
      .toLowerCase()
      .replace(/ğ/g, 'g')
      .replace(/ü/g, 'u')
      .replace(/ş/g, 's')
      .replace(/ı/g, 'i')
      .replace(/ö/g, 'o')
      .replace(/ç/g, 'c')
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/(^-|-$)/g, '')
    
    try {
      const url = editingAttr ? `/api/attributes/${editingAttr.id}` : "/api/attributes"
      const method = editingAttr ? "PUT" : "POST"
      
      const res = await fetch(url, {
        method,
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ ...formData, slug }),
      })

      if (!res.ok) {
        const errorData = await res.json().catch(() => ({}))
        console.error("Attribute update failed:", res.status, errorData)
        throw new Error(errorData.error || "Unknown error")
      }

      toast.success(editingAttr ? "Özellik güncellendi" : "Özellik oluşturuldu")
      setIsDialogOpen(false)
      resetForm()
      fetchAttributes()
    } catch (error: any) {
      console.error("Submit error:", error)
      toast.error(error.message || "İşlem başarısız")
    }
  }

  const handleDelete = async (id: string) => {
    if (!confirm("Bu özelliği silmek istediğinize emin misiniz?")) return

    try {
      const res = await fetch(`/api/attributes/${id}`, { method: "DELETE" })
      if (!res.ok) throw new Error()
      
      setAttributes(attributes.filter(a => a.id !== id))
      toast.success("Özellik silindi")
    } catch (error) {
      toast.error("Silme başarısız")
    }
  }

  const openEdit = (attr: Attribute) => {
    setEditingAttr(attr)
    setFormData({
      name: attr.name,
      display_type: attr.display_type,
      predefined_values: attr.predefined_values || [],
      category_ids: attr.category_ids || [],
    })
    setIsDialogOpen(true)
  }

  const resetForm = () => {
    setEditingAttr(null)
    setFormData({ name: "", display_type: "dropdown", predefined_values: [], category_ids: [] })
    setNewValue("")
    setNewValueHex("#000000")
    setNewValuePriceType("none")
    setNewValuePriceAmount("")
  }

  const addValue = () => {
    if (!newValue.trim()) return
    const val: AttributeValue = { value: newValue.trim() }
    if (formData.display_type === "color") {
      val.hex = newValueHex
    }
    // Add price modifier if specified
    if (newValuePriceType !== "none" && newValuePriceAmount) {
      val.price_modifier = {
        type: newValuePriceType,
        amount: Number(newValuePriceAmount)
      }
    }
    const newValues = [...formData.predefined_values, val]
    setFormData({
      ...formData,
      predefined_values: newValues,
    })
    setNewValue("")
    setNewValueHex("#000000")
    setNewValuePriceType("none")
    setNewValuePriceAmount("")
  }

  const removeValue = (index: number) => {
    setFormData({
      ...formData,
      predefined_values: formData.predefined_values.filter((_, i) => i !== index),
    })
  }

  return (
    <div className="space-y-6" suppressHydrationWarning>
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-semibold text-gray-900 dark:text-white">Ürün Özellikleri</h1>
          <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
            Renk, nikotin, aroma gibi ürün özelliklerini yönetin
          </p>
        </div>
        <Dialog open={isDialogOpen} onOpenChange={(open) => { setIsDialogOpen(open); if (!open) resetForm(); }}>
          <DialogTrigger asChild>
            <Button className="bg-white dark:bg-gray-800 hover:bg-gray-100 dark:hover:bg-gray-700 text-gray-900 dark:text-white border border-gray-200 dark:border-gray-700">
              <Plus className="mr-2 h-4 w-4" />
              Yeni Özellik
            </Button>
          </DialogTrigger>
          <DialogContent className="sm:max-w-[500px] bg-card border-border">
            <DialogHeader>
              <DialogTitle>{editingAttr ? "Özelliği Düzenle" : "Yeni Özellik Oluştur"}</DialogTitle>
              <DialogDescription>
                Ürünlerinize atayabileceğiniz özellikler tanımlayın
              </DialogDescription>
            </DialogHeader>
            <form onSubmit={handleSubmit} className="space-y-5 py-4">
              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <Label className="text-muted-foreground">Özellik Adı</Label>
                  <Input 
                    placeholder="Renk, Nikotin, Aroma..." 
                    value={formData.name} 
                    onChange={e => setFormData({...formData, name: e.target.value})}
                    className="bg-secondary border-border"
                    required 
                  />
                </div>
                <div className="space-y-2">
                  <Label className="text-muted-foreground">Görünüm Tipi</Label>
                  <Select 
                    value={formData.display_type} 
                    onValueChange={(v: any) => setFormData({...formData, display_type: v})}
                  >
                    <SelectTrigger className="bg-secondary border-border">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="dropdown">Açılır Liste</SelectItem>
                      <SelectItem value="color">Renk Kartelası</SelectItem>
                      <SelectItem value="button">Buton / Etiket</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
              </div>
              
              <div className="space-y-3">
                <Label className="text-muted-foreground">Ön Tanımlı Değerler</Label>
                <div className="flex flex-wrap gap-2">
                  <Input 
                    placeholder="Değer adı..." 
                    value={newValue}
                    onChange={e => setNewValue(e.target.value)}
                    onKeyDown={e => e.key === "Enter" && (e.preventDefault(), addValue())}
                    className="bg-secondary border-border flex-1 min-w-[120px]"
                  />
                  {formData.display_type === "color" && (
                    <input
                      type="color"
                      value={newValueHex}
                      onChange={e => setNewValueHex(e.target.value)}
                      className="w-10 h-10 rounded cursor-pointer border-0"
                    />
                  )}
                  {/* Price Modifier */}
                  <Select 
                    value={newValuePriceType} 
                    onValueChange={(v: "none" | "fixed" | "percent") => setNewValuePriceType(v)}
                  >
                    <SelectTrigger className="w-24 bg-secondary border-border text-xs">
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="none">Fiyat yok</SelectItem>
                      <SelectItem value="fixed">₺</SelectItem>
                      <SelectItem value="percent">%</SelectItem>
                    </SelectContent>
                  </Select>
                  {newValuePriceType !== "none" && (
                    <Input
                      type="number"
                      placeholder={newValuePriceType === "fixed" ? "+100 veya -50" : "+10 veya -5"}
                      value={newValuePriceAmount}
                      onChange={e => setNewValuePriceAmount(e.target.value)}
                      className="w-24 bg-secondary border-border text-sm"
                    />
                  )}
                  <Button type="button" variant="outline" onClick={addValue}>
                    <Plus className="h-4 w-4" />
                  </Button>
                </div>
                
                {formData.predefined_values.length > 0 && (
                  <div className="flex flex-wrap gap-2 p-3 bg-secondary rounded-lg">
                    {formData.predefined_values.map((val, i) => (
                      <div
                        key={i}
                        className="flex items-center gap-2 bg-card border border-border rounded-full px-3 py-1 text-sm"
                      >
                        {val.hex && (
                          <span
                            className="w-4 h-4 rounded-full border"
                            style={{ background: val.hex }}
                          />
                        )}
                        <span>{val.value}</span>
                        {val.price_modifier && (
                          <span className={`text-xs font-medium ${val.price_modifier.amount >= 0 ? 'text-green-500' : 'text-red-500'}`}>
                            {val.price_modifier.amount >= 0 ? '+' : ''}
                            {val.price_modifier.amount}
                            {val.price_modifier.type === 'percent' ? '%' : '₺'}
                          </span>
                        )}
                        <button
                          type="button"
                          onClick={() => removeValue(i)}
                          className="text-gray-400 hover:text-red-500"
                        >
                          <X className="h-3 w-3" />
                        </button>
                      </div>
                    ))}
                  </div>
                )}
              </div>
              
              {/* Category Filter */}
              <div className="space-y-3">
                <Label className="text-muted-foreground">Geçerli Kategoriler</Label>
                <p className="text-xs text-muted-foreground">
                  Boş bırakılırsa tüm kategorilerde görünür
                </p>
                <div className="flex flex-wrap gap-2 p-3 bg-secondary rounded-lg max-h-32 overflow-y-auto">
                  {categories.map((cat) => (
                    <label
                      key={cat.id}
                      className={`flex items-center gap-2 px-3 py-1.5 rounded-full text-sm cursor-pointer border transition-colors ${
                        formData.category_ids.includes(cat.id)
                          ? "bg-primary text-primary-foreground border-primary"
                          : "bg-card border-border hover:border-primary/50"
                      }`}
                    >
                      <input
                        type="checkbox"
                        className="sr-only"
                        checked={formData.category_ids.includes(cat.id)}
                        onChange={(e) => {
                          if (e.target.checked) {
                            setFormData({
                              ...formData,
                              category_ids: [...formData.category_ids, cat.id],
                            })
                          } else {
                            setFormData({
                              ...formData,
                              category_ids: formData.category_ids.filter(id => id !== cat.id),
                            })
                          }
                        }}
                      />
                      {cat.name}
                    </label>
                  ))}
                </div>
              </div>
              
              <DialogFooter>
                <Button type="submit" className="bg-white dark:bg-gray-800 hover:bg-gray-100 dark:hover:bg-gray-700 text-gray-900 dark:text-white border border-gray-200 dark:border-gray-700">
                  {editingAttr ? "Güncelle" : "Oluştur"}
                </Button>
              </DialogFooter>
            </form>
          </DialogContent>
        </Dialog>
      </div>

      {/* Attributes List */}
      <div className="grid gap-4">
        {isLoading ? (
          <Card className="p-8 text-center text-gray-500">Yükleniyor...</Card>
        ) : attributes.length === 0 ? (
          <Card className="p-12 text-center">
            <Palette className="h-12 w-12 mx-auto text-gray-300 mb-4" />
            <h3 className="text-lg font-medium text-gray-900">Henüz özellik yok</h3>
            <p className="text-sm text-gray-500 mt-1">Ürünleriniz için renk, beden gibi özellikler ekleyin</p>
          </Card>
        ) : (
          attributes.map((attr) => (
            <Card key={attr.id} className="group hover:shadow-md transition-shadow bg-white dark:bg-gray-900 border-gray-200 dark:border-gray-800">
              <CardContent className="p-5">
                <div className="flex items-start justify-between">
                  <div className="flex items-start gap-4">
                    <div className="p-2 bg-gray-100 dark:bg-gray-800 rounded-lg">
                      <Palette className="h-5 w-5 text-gray-600 dark:text-gray-300" />
                    </div>
                    <div>
                      <div className="flex items-center gap-2">
                        <h3 className="font-medium text-gray-900 dark:text-white">{attr.name}</h3>
                        <Badge variant="outline" className="text-xs border-gray-300 dark:border-gray-600">
                          {displayTypeLabels[attr.display_type]}
                        </Badge>
                      </div>
                      <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
                        {attr.predefined_values.length} değer tanımlı
                      </p>
                      {attr.predefined_values.length > 0 && (
                        <div className="flex flex-wrap gap-1.5 mt-3">
                          {attr.predefined_values.slice(0, 8).map((val, i) => (
                            <span
                              key={i}
                              className="inline-flex items-center gap-1.5 px-2 py-0.5 bg-gray-100 dark:bg-gray-800 rounded text-xs text-gray-700 dark:text-gray-300"
                            >
                              {val.hex && (
                                <span
                                  className="w-3 h-3 rounded-full border border-gray-300 dark:border-gray-600"
                                  style={{ background: val.hex }}
                                />
                              )}
                              {val.value}
                            </span>
                          ))}
                          {attr.predefined_values.length > 8 && (
                            <span className="text-xs text-gray-400">
                              +{attr.predefined_values.length - 8} daha
                            </span>
                          )}
                        </div>
                      )}
                    </div>
                  </div>
                  <div className="flex items-center gap-2 opacity-0 group-hover:opacity-100 transition-opacity">
                    <Button variant="ghost" size="icon" onClick={() => openEdit(attr)}>
                      <Pencil className="h-4 w-4 text-gray-500" />
                    </Button>
                    <Button variant="ghost" size="icon" onClick={() => handleDelete(attr.id)}>
                      <Trash2 className="h-4 w-4 text-red-500" />
                    </Button>
                  </div>
                </div>
              </CardContent>
            </Card>
          ))
        )}
      </div>
    </div>
  )
}
