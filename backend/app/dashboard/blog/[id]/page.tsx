"use client"

import { useEffect, useState } from "react"
import { useRouter, useParams } from "next/navigation"
import Link from "next/link"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { ArrowLeft, Save, Eye, Loader2, Upload, X, Trash2 } from "lucide-react"
import { toast } from "sonner"
import {
    AlertDialog,
    AlertDialogAction,
    AlertDialogCancel,
    AlertDialogContent,
    AlertDialogDescription,
    AlertDialogFooter,
    AlertDialogHeader,
    AlertDialogTitle,
    AlertDialogTrigger,
} from "@/components/ui/alert-dialog"

interface BlogPost {
    id: string
    title: string
    slug: string
    excerpt: string | null
    content: string
    cover_image: string | null
    author_name: string
    status: 'draft' | 'published'
    tags: string[] | null
    seo_title: string | null
    seo_description: string | null
}

export default function EditBlogPostPage() {
    const router = useRouter()
    const params = useParams()
    const postId = params.id as string

    const [loading, setLoading] = useState(true)
    const [saving, setSaving] = useState(false)
    const [uploading, setUploading] = useState(false)
    const [formData, setFormData] = useState<BlogPost | null>(null)
    const [tagInput, setTagInput] = useState("")

    useEffect(() => {
        fetchPost()
    }, [postId])

    async function fetchPost() {
        try {
            const res = await fetch('/api/blog/posts')
            const posts = await res.json()
            const post = posts.find((p: BlogPost) => p.id === postId)
            if (post) {
                setFormData(post)
            } else {
                toast.error('Yazı bulunamadı')
                router.push('/dashboard/blog')
            }
        } catch (error) {
            toast.error('Yazı yüklenemedi')
        } finally {
            setLoading(false)
        }
    }

    const handleAddTag = () => {
        if (!formData) return
        if (tagInput.trim() && !(formData.tags || []).includes(tagInput.trim())) {
            setFormData(prev => prev ? {
                ...prev,
                tags: [...(prev.tags || []), tagInput.trim()]
            } : null)
            setTagInput("")
        }
    }

    const handleRemoveTag = (tag: string) => {
        if (!formData) return
        setFormData(prev => prev ? {
            ...prev,
            tags: (prev.tags || []).filter(t => t !== tag)
        } : null)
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
                setFormData(prev => prev ? { ...prev, cover_image: data.url } : null)
                toast.success('Görsel yüklendi')
            }
        } catch (error) {
            toast.error('Görsel yüklenirken hata oluştu')
        } finally {
            setUploading(false)
        }
    }

    const handleSubmit = async (status?: "draft" | "published") => {
        if (!formData) return
        if (!formData.title.trim()) {
            toast.error('Başlık gerekli')
            return
        }

        setSaving(true)
        try {
            const res = await fetch('/api/blog/posts', {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    id: postId,
                    ...formData,
                    status: status || formData.status
                })
            })

            if (res.ok) {
                toast.success('Değişiklikler kaydedildi')
                if (status) {
                    setFormData(prev => prev ? { ...prev, status } : null)
                }
            } else {
                toast.error('Kaydetme başarısız')
            }
        } catch (error) {
            toast.error('Bir hata oluştu')
        } finally {
            setSaving(false)
        }
    }

    const handleDelete = async () => {
        try {
            const res = await fetch(`/api/blog/posts?id=${postId}`, { method: 'DELETE' })
            if (res.ok) {
                toast.success('Yazı silindi')
                router.push('/dashboard/blog')
            }
        } catch (error) {
            toast.error('Silme başarısız')
        }
    }

    if (loading || !formData) {
        return (
            <div className="flex items-center justify-center py-20">
                <Loader2 className="h-8 w-8 animate-spin text-primary" />
            </div>
        )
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
                        <h1 className="text-3xl font-bold">Yazıyı Düzenle</h1>
                        <p className="text-muted-foreground">{formData.title}</p>
                    </div>
                </div>
                <div className="flex gap-2">
                    <AlertDialog>
                        <AlertDialogTrigger asChild>
                            <Button variant="outline" className="text-destructive">
                                <Trash2 className="h-4 w-4 mr-2" />
                                Sil
                            </Button>
                        </AlertDialogTrigger>
                        <AlertDialogContent>
                            <AlertDialogHeader>
                                <AlertDialogTitle>Yazıyı Sil</AlertDialogTitle>
                                <AlertDialogDescription>
                                    Bu yazıyı silmek istediğinizden emin misiniz?
                                </AlertDialogDescription>
                            </AlertDialogHeader>
                            <AlertDialogFooter>
                                <AlertDialogCancel>İptal</AlertDialogCancel>
                                <AlertDialogAction onClick={handleDelete} className="bg-destructive">
                                    Sil
                                </AlertDialogAction>
                            </AlertDialogFooter>
                        </AlertDialogContent>
                    </AlertDialog>
                    <Button variant="outline" onClick={() => handleSubmit()} disabled={saving}>
                        {saving ? <Loader2 className="h-4 w-4 mr-2 animate-spin" /> : <Save className="h-4 w-4 mr-2" />}
                        Kaydet
                    </Button>
                    {formData.status === 'draft' ? (
                        <Button onClick={() => handleSubmit('published')} disabled={saving}>
                            <Eye className="h-4 w-4 mr-2" />
                            Yayınla
                        </Button>
                    ) : (
                        <Button variant="secondary" onClick={() => handleSubmit('draft')} disabled={saving}>
                            Taslağa Al
                        </Button>
                    )}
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
                                    onChange={(e) => setFormData(prev => prev ? { ...prev, title: e.target.value } : null)}
                                />
                            </div>
                            <div className="space-y-2">
                                <Label htmlFor="slug">URL Slug</Label>
                                <div className="flex items-center gap-2">
                                    <span className="text-muted-foreground">/blog/</span>
                                    <Input
                                        id="slug"
                                        value={formData.slug}
                                        onChange={(e) => setFormData(prev => prev ? { ...prev, slug: e.target.value } : null)}
                                    />
                                </div>
                            </div>
                            <div className="space-y-2">
                                <Label htmlFor="excerpt">Özet</Label>
                                <Textarea
                                    id="excerpt"
                                    value={formData.excerpt || ""}
                                    onChange={(e) => setFormData(prev => prev ? { ...prev, excerpt: e.target.value } : null)}
                                    rows={2}
                                />
                            </div>
                            <div className="space-y-2">
                                <Label htmlFor="content">İçerik *</Label>
                                <Textarea
                                    id="content"
                                    value={formData.content}
                                    onChange={(e) => setFormData(prev => prev ? { ...prev, content: e.target.value } : null)}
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
                                        onClick={() => setFormData(prev => prev ? { ...prev, cover_image: null } : null)}
                                    >
                                        <X className="h-4 w-4" />
                                    </Button>
                                </div>
                            ) : (
                                <label className="flex flex-col items-center justify-center w-full aspect-video border-2 border-dashed rounded-lg cursor-pointer hover:bg-muted/50">
                                    <input type="file" accept="image/*" className="hidden" onChange={handleImageUpload} disabled={uploading} />
                                    {uploading ? <Loader2 className="h-8 w-8 animate-spin" /> : <Upload className="h-8 w-8 text-muted-foreground" />}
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
                                    onKeyDown={(e) => e.key === 'Enter' && (e.preventDefault(), handleAddTag())}
                                />
                                <Button onClick={handleAddTag} size="icon" variant="outline">+</Button>
                            </div>
                            <div className="flex flex-wrap gap-2">
                                {(formData.tags || []).map(tag => (
                                    <span key={tag} className="inline-flex items-center gap-1 px-2 py-1 bg-primary/10 text-primary rounded text-sm">
                                        {tag}
                                        <button onClick={() => handleRemoveTag(tag)}><X className="h-3 w-3" /></button>
                                    </span>
                                ))}
                            </div>
                        </CardContent>
                    </Card>

                    {/* SEO */}
                    <Card>
                        <CardHeader>
                            <CardTitle>SEO</CardTitle>
                        </CardHeader>
                        <CardContent className="space-y-4">
                            <div className="space-y-2">
                                <Label>SEO Başlık</Label>
                                <Input
                                    value={formData.seo_title || ""}
                                    onChange={(e) => setFormData(prev => prev ? { ...prev, seo_title: e.target.value } : null)}
                                />
                            </div>
                            <div className="space-y-2">
                                <Label>Meta Açıklama</Label>
                                <Textarea
                                    value={formData.seo_description || ""}
                                    onChange={(e) => setFormData(prev => prev ? { ...prev, seo_description: e.target.value } : null)}
                                    rows={3}
                                />
                            </div>
                        </CardContent>
                    </Card>
                </div>
            </div>
        </div>
    )
}
