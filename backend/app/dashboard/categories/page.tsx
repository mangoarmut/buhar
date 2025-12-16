"use client"

import { useState, useEffect } from "react"
import { Plus, Trash2, Pencil, Folder, FolderOpen } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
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
import { SingleImageUpload } from "@/components/ui/single-image-upload"
import { toast } from "sonner"

interface Category {
  id: string
  name: string
  slug: string
  description: string | null
  parent_id: string | null
  image_url: string | null
  is_active: boolean
  sort_order: number
}

export default function CategoriesPage() {
  const [categories, setCategories] = useState<Category[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [editingCat, setEditingCat] = useState<Category | null>(null)

  const [formData, setFormData] = useState({
    name: "",
    description: "",
    parent_id: "",
    image_url: "" as string | null,
    is_active: true,
  })

  useEffect(() => {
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
      toast.error("Kategoriler yüklenemedi")
    } finally {
      setIsLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()

    try {
      const url = editingCat ? `/api/categories/${editingCat.id}` : "/api/categories"
      const method = editingCat ? "PUT" : "POST"

      const res = await fetch(url, {
        method,
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          ...formData,
          parent_id: formData.parent_id || null,
          image_url: formData.image_url || null,
        }),
      })

      if (!res.ok) {
        const errorData = await res.json().catch(() => ({}))
        throw new Error(errorData.error || "Beklenmeyen hata")
      }

      toast.success(editingCat ? "Kategori güncellendi" : "Kategori oluşturuldu")
      setIsDialogOpen(false)
      resetForm()
      fetchCategories()
    } catch (error: any) {
      toast.error(error.message || "İşlem başarısız")
    }
  }

  const handleDelete = async (id: string) => {
    if (!confirm("Bu kategoriyi silmek istediğinize emin misiniz?")) return

    try {
      const res = await fetch(`/api/categories/${id}`, { method: "DELETE" })
      if (!res.ok) throw new Error()

      setCategories(categories.filter(c => c.id !== id))
      toast.success("Kategori silindi")
    } catch (error) {
      toast.error("Silme başarısız")
    }
  }

  const openEdit = (cat: Category) => {
    setEditingCat(cat)
    setFormData({
      name: cat.name,
      description: cat.description || "",
      parent_id: cat.parent_id || "",
      image_url: cat.image_url || null,
      is_active: cat.is_active,
    })
    setIsDialogOpen(true)
  }

  const resetForm = () => {
    setEditingCat(null)
    setFormData({ name: "", description: "", parent_id: "", image_url: null, is_active: true })
  }

  // Organize categories into tree structure for display
  const rootCategories = categories.filter(c => !c.parent_id)
  const getChildren = (parentId: string) => categories.filter(c => c.parent_id === parentId)

  return (
    <div className="space-y-6" suppressHydrationWarning>
      {/* Header */}
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-xl sm:text-2xl font-semibold text-card-foreground">Kategoriler</h1>
          <p className="text-sm text-muted-foreground mt-1">
            Ürün kategorilerini yönetin
          </p>
        </div>
        <Dialog open={isDialogOpen} onOpenChange={(open) => { setIsDialogOpen(open); if (!open) resetForm(); }}>
          <DialogTrigger asChild>
            <Button className="bg-primary text-primary-foreground hover:bg-primary/90">
              <Plus className="mr-2 h-4 w-4" />
              Yeni Kategori
            </Button>
          </DialogTrigger>
          <DialogContent className="sm:max-w-[500px] bg-card border-border">
            <DialogHeader>
              <DialogTitle>{editingCat ? "Kategoriyi Düzenle" : "Yeni Kategori Oluştur"}</DialogTitle>
              <DialogDescription>
                Ürünlerinizi gruplandırmak için kategoriler tanımlayın
              </DialogDescription>
            </DialogHeader>
            <form onSubmit={handleSubmit} className="space-y-5 py-4">
              <div className="space-y-2">
                <Label className="text-muted-foreground">Kategori Adı</Label>
                <Input
                  placeholder="Örn: Pod Sistemler, Likitler..."
                  value={formData.name}
                  onChange={e => setFormData({ ...formData, name: e.target.value })}
                  className="bg-secondary border-border"
                  required
                />
              </div>

              <div className="space-y-2">
                <Label className="text-muted-foreground">Açıklama (Opsiyonel)</Label>
                <Textarea
                  placeholder="Kategori hakkında kısa açıklama..."
                  value={formData.description}
                  onChange={e => setFormData({ ...formData, description: e.target.value })}
                  className="bg-secondary border-border resize-none"
                  rows={3}
                />
              </div>

              <div className="space-y-2">
                <Label className="text-muted-foreground">Üst Kategori (Opsiyonel)</Label>
                <Select
                  value={formData.parent_id || "none"}
                  onValueChange={(v) => setFormData({ ...formData, parent_id: v === "none" ? "" : v })}
                >
                  <SelectTrigger className="bg-secondary border-border">
                    <SelectValue placeholder="Ana kategori olarak bırak" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="none">Ana Kategori</SelectItem>
                    {categories
                      .filter(c => c.id !== editingCat?.id)
                      .map(cat => (
                        <SelectItem key={cat.id} value={cat.id}>{cat.name}</SelectItem>
                      ))
                    }
                  </SelectContent>
                </Select>
              </div>

              <div className="space-y-2">
                <Label className="text-muted-foreground">Kategori Görseli (Opsiyonel)</Label>
                <SingleImageUpload
                  value={formData.image_url}
                  onChange={(url) => setFormData({ ...formData, image_url: url })}
                  aspectRatio="video"
                />
              </div>

              <div className="flex items-center justify-between">
                <Label className="text-muted-foreground">Aktif mi?</Label>
                <Switch
                  checked={formData.is_active}
                  onCheckedChange={(checked) => setFormData({ ...formData, is_active: checked })}
                />
              </div>

              <DialogFooter>
                <Button type="submit" className="bg-primary text-primary-foreground hover:bg-primary/90">
                  {editingCat ? "Güncelle" : "Oluştur"}
                </Button>
              </DialogFooter>
            </form>
          </DialogContent>
        </Dialog>
      </div>

      {/* Categories Grid */}
      {isLoading ? (
        <div className="text-center py-12 text-muted-foreground">Yükleniyor...</div>
      ) : categories.length === 0 ? (
        <Card className="border-border bg-card">
          <CardContent className="text-center py-12">
            <Folder className="h-12 w-12 text-muted-foreground mx-auto mb-4" />
            <p className="text-muted-foreground">Henüz kategori eklenmemiş</p>
          </CardContent>
        </Card>
      ) : (
        <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
          {rootCategories.map(cat => (
            <Card key={cat.id} className="border-border bg-card hover:border-primary/50 transition-colors">
              <CardHeader className="pb-3">
                <div className="flex items-start justify-between">
                  <div className="flex items-center gap-3">
                    <div className="p-2 rounded-lg bg-secondary">
                      <FolderOpen className="h-5 w-5 text-primary" />
                    </div>
                    <div>
                      <CardTitle className="text-base font-medium text-card-foreground">
                        {cat.name}
                      </CardTitle>
                      <p className="text-xs text-muted-foreground">/{cat.slug}</p>
                    </div>
                  </div>
                  <div className="flex gap-1">
                    <Button variant="ghost" size="icon" className="h-8 w-8" onClick={() => openEdit(cat)}>
                      <Pencil className="h-4 w-4" />
                    </Button>
                    <Button
                      variant="ghost"
                      size="icon"
                      className="h-8 w-8 text-destructive hover:text-destructive"
                      onClick={() => handleDelete(cat.id)}
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </div>
                </div>
              </CardHeader>
              <CardContent>
                {cat.description && (
                  <p className="text-sm text-muted-foreground mb-3 line-clamp-2">{cat.description}</p>
                )}
                {getChildren(cat.id).length > 0 && (
                  <div className="space-y-1">
                    <p className="text-xs text-muted-foreground font-medium">Alt kategoriler:</p>
                    <div className="flex flex-wrap gap-1">
                      {getChildren(cat.id).map(child => (
                        <span
                          key={child.id}
                          className="text-xs bg-secondary px-2 py-1 rounded-full cursor-pointer hover:bg-secondary/80"
                          onClick={() => openEdit(child)}
                        >
                          {child.name}
                        </span>
                      ))}
                    </div>
                  </div>
                )}
                <div className="mt-3 pt-3 border-t border-border flex items-center justify-between text-xs">
                  <span className={`px-2 py-0.5 rounded-full ${cat.is_active ? 'bg-green-500/20 text-green-400' : 'bg-red-500/20 text-red-400'}`}>
                    {cat.is_active ? 'Aktif' : 'Pasif'}
                  </span>
                  <span className="text-muted-foreground">
                    {categories.filter(c => c.parent_id === cat.id).length} alt kategori
                  </span>
                </div>
              </CardContent>
            </Card>
          ))}
        </div>
      )}
    </div>
  )
}
