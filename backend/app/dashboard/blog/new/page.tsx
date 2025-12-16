"use client"

import { useState } from "react"
import { useRouter } from "next/navigation"
import Link from "next/link"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { Switch } from "@/components/ui/switch"
import { ArrowLeft, Save, Eye, Loader2, Upload, X } from "lucide-react"
import { toast } from "sonner"

export default function NewBlogPostPage() {
    const router = useRouter()
    const [saving, setSaving] = useState(false)
    const [uploading, setUploading] = useState(false)
    const [formData, setFormData] = useState({
        title: "",
        slug: "",
        excerpt: "",
        content: "",
        cover_image: "",
        author_name: "Admin",
        status: "draft" as "draft" | "published",
        tags: [] as string[],
        seo_title: "",
        seo_description: "",
    })
    const [tagInput, setTagInput] = useState("")

    // Auto-generate slug from title
    const generateSlug = (title: string) => {
        return title
            .toLowerCase()
            .replace(/[^a-z0-9\s-ğüşıöç]/g, '')
            .replace(/ğ/g, 'g')
            .replace(/ü/g, 'u')
            .replace(/ş/g, 's')
            .replace(/ı/g, 'i')
            .replace(/ö/g, 'o')
            .replace(/ç/g, 'c')
            .replace(/\s+/g, '-')
            .replace(/-+/g, '-')
            .trim()
    }

    const handleTitleChange = (title: string) => {
        setFormData(prev => ({
            ...prev,
            title,
            slug: generateSlug(title),
            seo_title: title
        }))
    }

    const handleAddTag = () => {
        if (tagInput.trim() && !formData.tags.includes(tagInput.trim())) {
            setFormData(prev => ({
                ...prev,
                tags: [...prev.tags, tagInput.trim()]
            }))
            setTagInput("")
        }
    }

    const handleRemoveTag = (tag: string) => {
        setFormData(prev => ({
            ...prev,
            tags: prev.tags.filter(t => t !== tag)
        }))
    }

    const handleImageUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
        const file = e.target.files?.[0]
        if (!file) return

        setUploading(true)
        try {
            const form = new FormData()
            form.append('file', file)

            const res = await fetch('/api/upload', {
                method: 'POST',
                body: form
            })

            const data = await res.json()
            if (data.url) {
                setFormData(prev => ({ ...prev, cover_image: data.url }))
                toast.success('Görsel yüklendi')
            } else {
                toast.error('Yükleme başarısız')
            }
        } catch (error) {
            toast.error('Görsel yüklenirken hata oluştu')
        } finally {
            setUploading(false)
        }
    }

    const handleSubmit = async (status: "draft" | "published") => {
        if (!formData.title.trim()) {
            toast.error('Başlık gerekli')
            return
        }
        if (!formData.content.trim()) {
            toast.error('İçerik gerekli')
            return
        }

        setSaving(true)
        try {
            const res = await fetch('/api/blog/posts', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ ...formData, status })
            })

            const data = await res.json()
            if (res.ok) {
                toast.success(status === 'published' ? 'Yazı yayınlandı!' : 'Taslak kaydedildi')
                router.push('/dashboard/blog')
            } else {
                toast.error(data.error || 'Kaydetme başarısız')
            }
        } catch (error) {
            toast.error('Bir hata oluştu')
        } finally {
            setSaving(false)
        }
    }

    return (
        <div className="space-y-6">
            <div className="flex items-center justify-between">
                <div className="flex items-center gap-4">
                    <Button variant="ghost" size="icon" asChild>
                        <Link href="/dashboard/blog">
                            <ArrowLeft className="h-5 w-5" />
                        </Link>
                    </Button>
                    <div>
                        <h1 className="text-3xl font-bold">Yeni Blog Yazısı</h1>
                        <p className="text-muted-foreground">İçerik oluştur ve paylaş</p>
                    </div>
                </div>
                <div className="flex gap-2">
                    <Button variant="outline" onClick={() => handleSubmit('draft')} disabled={saving}>
                        {saving ? <Loader2 className="h-4 w-4 mr-2 animate-spin" /> : <Save className="h-4 w-4 mr-2" />}
                        Taslak Kaydet
                    </Button>
                    <Button onClick={() => handleSubmit('published')} disabled={saving}>
                        {saving ? <Loader2 className="h-4 w-4 mr-2 animate-spin" /> : <Eye className="h-4 w-4 mr-2" />}
                        Yayınla
                    </Button>
                </div>
            </div>

            <div className="grid gap-6 lg:grid-cols-3">
                {/* Main Content */}
                <div className="lg:col-span-2 space-y-6">
                    <Card>
                        <CardHeader>
                            <CardTitle>İçerik</CardTitle>
                        </CardHeader>
                        <CardContent className="space-y-4">
                            <div className="space-y-2">
                                <Label htmlFor="title">Başlık *</Label>
                                <Input
                                    id="title"
                                    value={formData.title}
                                    onChange={(e) => handleTitleChange(e.target.value)}
                                    placeholder="Blog yazısı başlığı..."
                                />
                            </div>
                            <div className="space-y-2">
                                <Label htmlFor="slug">URL Slug</Label>
                                <div className="flex items-center gap-2">
                                    <span className="text-muted-foreground">/blog/</span>
                                    <Input
                                        id="slug"
                                        value={formData.slug}
                                        onChange={(e) => setFormData(prev => ({ ...prev, slug: e.target.value }))}
                                        placeholder="yaziyi-slug"
                                    />
                                </div>
                            </div>
                            <div className="space-y-2">
                                <Label htmlFor="excerpt">Özet</Label>
                                <Textarea
                                    id="excerpt"
                                    value={formData.excerpt}
                                    onChange={(e) => setFormData(prev => ({ ...prev, excerpt: e.target.value }))}
                                    placeholder="Kısa açıklama (listede görünür)..."
                                    rows={2}
                                />
                            </div>
                            <div className="space-y-2">
                                <Label htmlFor="content">İçerik *</Label>
                                <Textarea
                                    id="content"
                                    value={formData.content}
                                    onChange={(e) => setFormData(prev => ({ ...prev, content: e.target.value }))}
                                    placeholder="Blog yazısı içeriği... (Markdown desteklenir)"
                                    rows={15}
                                    className="font-mono text-sm"
                                />
                            </div>
                        </CardContent>
                    </Card>
                </div>

                {/* Sidebar */}
                <div className="space-y-6">
                    {/* Cover Image */}
                    <Card>
                        <CardHeader>
                            <CardTitle>Kapak Görseli</CardTitle>
                        </CardHeader>
                        <CardContent>
                            {formData.cover_image ? (
                                <div className="relative">
                                    <img
                                        src={formData.cover_image}
                                        alt="Kapak"
                                        className="w-full aspect-video object-cover rounded-lg"
                                    />
                                    <Button
                                        size="icon"
                                        variant="destructive"
                                        className="absolute top-2 right-2 h-8 w-8"
                                        onClick={() => setFormData(prev => ({ ...prev, cover_image: "" }))}
                                    >
                                        <X className="h-4 w-4" />
                                    </Button>
                                </div>
                            ) : (
                                <label className="flex flex-col items-center justify-center w-full aspect-video border-2 border-dashed rounded-lg cursor-pointer hover:bg-muted/50 transition-colors">
                                    <input
                                        type="file"
                                        accept="image/*"
                                        className="hidden"
                                        onChange={handleImageUpload}
                                        disabled={uploading}
                                    />
                                    {uploading ? (
                                        <Loader2 className="h-8 w-8 animate-spin text-muted-foreground" />
                                    ) : (
                                        <>
                                            <Upload className="h-8 w-8 text-muted-foreground mb-2" />
                                            <span className="text-sm text-muted-foreground">Görsel Yükle</span>
                                        </>
                                    )}
                                </label>
                            )}
                        </CardContent>
                    </Card>

                    {/* Tags */}
                    <Card>
                        <CardHeader>
                            <CardTitle>Etiketler</CardTitle>
                        </CardHeader>
                        <CardContent>
                            <div className="flex gap-2 mb-3">
                                <Input
                                    value={tagInput}
                                    onChange={(e) => setTagInput(e.target.value)}
                                    placeholder="Etiket ekle..."
                                    onKeyDown={(e) => e.key === 'Enter' && (e.preventDefault(), handleAddTag())}
                                />
                                <Button onClick={handleAddTag} size="icon" variant="outline">
                                    +
                                </Button>
                            </div>
                            <div className="flex flex-wrap gap-2">
                                {formData.tags.map(tag => (
                                    <span
                                        key={tag}
                                        className="inline-flex items-center gap-1 px-2 py-1 bg-primary/10 text-primary rounded text-sm"
                                    >
                                        {tag}
                                        <button onClick={() => handleRemoveTag(tag)} className="hover:text-destructive">
                                            <X className="h-3 w-3" />
                                        </button>
                                    </span>
                                ))}
                            </div>
                        </CardContent>
                    </Card>

                    {/* SEO */}
                    <Card>
                        <CardHeader>
                            <CardTitle>SEO Ayarları</CardTitle>
                        </CardHeader>
                        <CardContent className="space-y-4">
                            <div className="space-y-2">
                                <Label htmlFor="seo_title">SEO Başlık</Label>
                                <Input
                                    id="seo_title"
                                    value={formData.seo_title}
                                    onChange={(e) => setFormData(prev => ({ ...prev, seo_title: e.target.value }))}
                                    placeholder="Arama sonuçlarında görünecek başlık"
                                />
                            </div>
                            <div className="space-y-2">
                                <Label htmlFor="seo_description">Meta Açıklama</Label>
                                <Textarea
                                    id="seo_description"
                                    value={formData.seo_description}
                                    onChange={(e) => setFormData(prev => ({ ...prev, seo_description: e.target.value }))}
                                    placeholder="Arama sonuçlarında görünecek açıklama"
                                    rows={3}
                                />
                            </div>
                        </CardContent>
                    </Card>

                    {/* Author */}
                    <Card>
                        <CardHeader>
                            <CardTitle>Yazar</CardTitle>
                        </CardHeader>
                        <CardContent>
                            <Input
                                value={formData.author_name}
                                onChange={(e) => setFormData(prev => ({ ...prev, author_name: e.target.value }))}
                                placeholder="Yazar adı"
                            />
                        </CardContent>
                    </Card>
                </div>
            </div>
        </div>
    )
}
