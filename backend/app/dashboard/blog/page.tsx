"use client"

import { useEffect, useState } from "react"
import Link from "next/link"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Input } from "@/components/ui/input"
import {
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeader,
    TableRow,
} from "@/components/ui/table"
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
import { Plus, Search, Edit, Trash2, Eye, FileText, Loader2 } from "lucide-react"
import { toast } from "sonner"

interface BlogPost {
    id: string
    title: string
    slug: string
    excerpt: string | null
    cover_image: string | null
    status: 'draft' | 'published'
    view_count: number
    created_at: string
    published_at: string | null
}

export default function BlogPostsPage() {
    const [posts, setPosts] = useState<BlogPost[]>([])
    const [loading, setLoading] = useState(true)
    const [searchQuery, setSearchQuery] = useState("")

    useEffect(() => {
        fetchPosts()
    }, [])

    async function fetchPosts() {
        try {
            const res = await fetch('/api/blog/posts')
            const data = await res.json()
            setPosts(Array.isArray(data) ? data : [])
        } catch (error) {
            console.error('Error fetching posts:', error)
            toast.error('Blog yazıları yüklenemedi')
        } finally {
            setLoading(false)
        }
    }

    async function deletePost(id: string) {
        try {
            const res = await fetch(`/api/blog/posts?id=${id}`, { method: 'DELETE' })
            if (res.ok) {
                setPosts(posts.filter(p => p.id !== id))
                toast.success('Blog yazısı silindi')
            } else {
                toast.error('Silme işlemi başarısız')
            }
        } catch (error) {
            toast.error('Bir hata oluştu')
        }
    }

    async function toggleStatus(post: BlogPost) {
        const newStatus = post.status === 'published' ? 'draft' : 'published'
        try {
            const res = await fetch('/api/blog/posts', {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ id: post.id, status: newStatus })
            })
            if (res.ok) {
                setPosts(posts.map(p => p.id === post.id ? { ...p, status: newStatus } : p))
                toast.success(newStatus === 'published' ? 'Yazı yayınlandı' : 'Yazı taslağa alındı')
            }
        } catch (error) {
            toast.error('İşlem başarısız')
        }
    }

    const filteredPosts = posts.filter(post =>
        post.title.toLowerCase().includes(searchQuery.toLowerCase())
    )

    const publishedCount = posts.filter(p => p.status === 'published').length
    const draftCount = posts.filter(p => p.status === 'draft').length

    return (
        <div className="space-y-6">
            <div className="flex items-center justify-between">
                <div>
                    <h1 className="text-3xl font-bold">Blog Yazıları</h1>
                    <p className="text-muted-foreground">
                        {publishedCount} yayında, {draftCount} taslak
                    </p>
                </div>
                <Button asChild>
                    <Link href="/dashboard/blog/new">
                        <Plus className="h-4 w-4 mr-2" />
                        Yeni Yazı
                    </Link>
                </Button>
            </div>

            {/* Stats Cards */}
            <div className="grid gap-4 md:grid-cols-3">
                <Card>
                    <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                        <CardTitle className="text-sm font-medium">Toplam Yazı</CardTitle>
                        <FileText className="h-4 w-4 text-muted-foreground" />
                    </CardHeader>
                    <CardContent>
                        <div className="text-2xl font-bold">{posts.length}</div>
                    </CardContent>
                </Card>
                <Card>
                    <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                        <CardTitle className="text-sm font-medium">Yayında</CardTitle>
                        <Eye className="h-4 w-4 text-green-500" />
                    </CardHeader>
                    <CardContent>
                        <div className="text-2xl font-bold text-green-500">{publishedCount}</div>
                    </CardContent>
                </Card>
                <Card>
                    <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                        <CardTitle className="text-sm font-medium">Toplam Görüntüleme</CardTitle>
                        <Eye className="h-4 w-4 text-muted-foreground" />
                    </CardHeader>
                    <CardContent>
                        <div className="text-2xl font-bold">
                            {posts.reduce((sum, p) => sum + (p.view_count || 0), 0)}
                        </div>
                    </CardContent>
                </Card>
            </div>

            {/* Search */}
            <div className="relative max-w-sm">
                <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
                <Input
                    placeholder="Yazı ara..."
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                    className="pl-10"
                />
            </div>

            {/* Posts Table */}
            <Card>
                <CardContent className="p-0">
                    {loading ? (
                        <div className="flex items-center justify-center py-8">
                            <Loader2 className="h-8 w-8 animate-spin text-primary" />
                        </div>
                    ) : filteredPosts.length === 0 ? (
                        <div className="flex flex-col items-center justify-center py-8 text-center">
                            <FileText className="h-12 w-12 text-muted-foreground mb-4" />
                            <p className="text-muted-foreground">Henüz blog yazısı yok</p>
                            <Button asChild className="mt-4">
                                <Link href="/dashboard/blog/new">İlk Yazıyı Oluştur</Link>
                            </Button>
                        </div>
                    ) : (
                        <Table>
                            <TableHeader>
                                <TableRow>
                                    <TableHead>Başlık</TableHead>
                                    <TableHead>Durum</TableHead>
                                    <TableHead>Görüntüleme</TableHead>
                                    <TableHead>Tarih</TableHead>
                                    <TableHead className="text-right">İşlemler</TableHead>
                                </TableRow>
                            </TableHeader>
                            <TableBody>
                                {filteredPosts.map((post) => (
                                    <TableRow key={post.id}>
                                        <TableCell>
                                            <div className="flex items-center gap-3">
                                                {post.cover_image && (
                                                    <img
                                                        src={post.cover_image}
                                                        alt=""
                                                        className="h-10 w-16 rounded object-cover"
                                                    />
                                                )}
                                                <div>
                                                    <p className="font-medium">{post.title}</p>
                                                    <p className="text-sm text-muted-foreground">/{post.slug}</p>
                                                </div>
                                            </div>
                                        </TableCell>
                                        <TableCell>
                                            <Badge
                                                variant={post.status === 'published' ? 'default' : 'secondary'}
                                                className="cursor-pointer"
                                                onClick={() => toggleStatus(post)}
                                            >
                                                {post.status === 'published' ? 'Yayında' : 'Taslak'}
                                            </Badge>
                                        </TableCell>
                                        <TableCell>{post.view_count || 0}</TableCell>
                                        <TableCell>
                                            {new Date(post.created_at).toLocaleDateString('tr-TR')}
                                        </TableCell>
                                        <TableCell className="text-right">
                                            <div className="flex justify-end gap-2">
                                                <Button size="icon" variant="ghost" asChild>
                                                    <Link href={`/dashboard/blog/${post.id}`}>
                                                        <Edit className="h-4 w-4" />
                                                    </Link>
                                                </Button>
                                                <AlertDialog>
                                                    <AlertDialogTrigger asChild>
                                                        <Button size="icon" variant="ghost" className="text-destructive">
                                                            <Trash2 className="h-4 w-4" />
                                                        </Button>
                                                    </AlertDialogTrigger>
                                                    <AlertDialogContent>
                                                        <AlertDialogHeader>
                                                            <AlertDialogTitle>Yazıyı Sil</AlertDialogTitle>
                                                            <AlertDialogDescription>
                                                                "{post.title}" yazısını silmek istediğinizden emin misiniz?
                                                            </AlertDialogDescription>
                                                        </AlertDialogHeader>
                                                        <AlertDialogFooter>
                                                            <AlertDialogCancel>İptal</AlertDialogCancel>
                                                            <AlertDialogAction
                                                                onClick={() => deletePost(post.id)}
                                                                className="bg-destructive text-destructive-foreground"
                                                            >
                                                                Sil
                                                            </AlertDialogAction>
                                                        </AlertDialogFooter>
                                                    </AlertDialogContent>
                                                </AlertDialog>
                                            </div>
                                        </TableCell>
                                    </TableRow>
                                ))}
                            </TableBody>
                        </Table>
                    )}
                </CardContent>
            </Card>
        </div>
    )
}
