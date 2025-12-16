"use client"

import { useEffect, useState } from "react"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Textarea } from "@/components/ui/textarea"
import {
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeader,
    TableRow,
} from "@/components/ui/table"
import {
    Select,
    SelectContent,
    SelectItem,
    SelectTrigger,
    SelectValue,
} from "@/components/ui/select"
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
import {
    Dialog,
    DialogContent,
    DialogHeader,
    DialogTitle,
    DialogTrigger,
} from "@/components/ui/dialog"
import { Check, X, Trash2, MessageSquare, Loader2, Reply } from "lucide-react"
import { toast } from "sonner"

interface BlogComment {
    id: string
    post_id: string
    customer_name: string
    customer_email: string
    comment: string
    is_approved: boolean
    admin_reply: string | null
    created_at: string
    blog_posts: {
        title: string
        slug: string
    } | null
}

export default function BlogCommentsPage() {
    const [comments, setComments] = useState<BlogComment[]>([])
    const [loading, setLoading] = useState(true)
    const [filter, setFilter] = useState<"all" | "pending" | "approved">("all")
    const [replyText, setReplyText] = useState("")
    const [replyingTo, setReplyingTo] = useState<string | null>(null)

    useEffect(() => {
        fetchComments()
    }, [])

    async function fetchComments() {
        try {
            const res = await fetch('/api/blog/comments')
            const data = await res.json()
            setComments(Array.isArray(data) ? data : [])
        } catch (error) {
            toast.error('Yorumlar yüklenemedi')
        } finally {
            setLoading(false)
        }
    }

    async function updateComment(id: string, updates: Partial<BlogComment>) {
        try {
            const res = await fetch('/api/blog/comments', {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ id, ...updates })
            })
            if (res.ok) {
                setComments(comments.map(c => c.id === id ? { ...c, ...updates } : c))
                toast.success('Yorum güncellendi')
            }
        } catch (error) {
            toast.error('İşlem başarısız')
        }
    }

    async function deleteComment(id: string) {
        try {
            const res = await fetch(`/api/blog/comments?id=${id}`, { method: 'DELETE' })
            if (res.ok) {
                setComments(comments.filter(c => c.id !== id))
                toast.success('Yorum silindi')
            }
        } catch (error) {
            toast.error('Silme başarısız')
        }
    }

    async function handleReply(id: string) {
        if (!replyText.trim()) return
        await updateComment(id, { admin_reply: replyText })
        setReplyText("")
        setReplyingTo(null)
    }

    const filteredComments = comments.filter(comment => {
        if (filter === "pending") return !comment.is_approved
        if (filter === "approved") return comment.is_approved
        return true
    })

    const pendingCount = comments.filter(c => !c.is_approved).length

    return (
        <div className="space-y-6">
            <div className="flex items-center justify-between">
                <div>
                    <h1 className="text-3xl font-bold">Blog Yorumları</h1>
                    <p className="text-muted-foreground">
                        {pendingCount > 0 ? `${pendingCount} yorum onay bekliyor` : 'Tüm yorumlar onaylı'}
                    </p>
                </div>
            </div>

            {/* Stats */}
            <div className="grid gap-4 md:grid-cols-3">
                <Card>
                    <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                        <CardTitle className="text-sm font-medium">Toplam Yorum</CardTitle>
                        <MessageSquare className="h-4 w-4 text-muted-foreground" />
                    </CardHeader>
                    <CardContent>
                        <div className="text-2xl font-bold">{comments.length}</div>
                    </CardContent>
                </Card>
                <Card>
                    <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                        <CardTitle className="text-sm font-medium">Bekleyen</CardTitle>
                        <X className="h-4 w-4 text-yellow-500" />
                    </CardHeader>
                    <CardContent>
                        <div className="text-2xl font-bold text-yellow-500">{pendingCount}</div>
                    </CardContent>
                </Card>
                <Card>
                    <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                        <CardTitle className="text-sm font-medium">Onaylı</CardTitle>
                        <Check className="h-4 w-4 text-green-500" />
                    </CardHeader>
                    <CardContent>
                        <div className="text-2xl font-bold text-green-500">
                            {comments.filter(c => c.is_approved).length}
                        </div>
                    </CardContent>
                </Card>
            </div>

            {/* Filter */}
            <div className="flex items-center gap-4">
                <Select value={filter} onValueChange={(v: any) => setFilter(v)}>
                    <SelectTrigger className="w-40">
                        <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                        <SelectItem value="all">Tümü</SelectItem>
                        <SelectItem value="pending">Bekleyenler</SelectItem>
                        <SelectItem value="approved">Onaylananlar</SelectItem>
                    </SelectContent>
                </Select>
            </div>

            {/* Comments Table */}
            <Card>
                <CardContent className="p-0">
                    {loading ? (
                        <div className="flex items-center justify-center py-8">
                            <Loader2 className="h-8 w-8 animate-spin text-primary" />
                        </div>
                    ) : filteredComments.length === 0 ? (
                        <div className="flex flex-col items-center justify-center py-8">
                            <MessageSquare className="h-12 w-12 text-muted-foreground mb-4" />
                            <p className="text-muted-foreground">Henüz yorum yok</p>
                        </div>
                    ) : (
                        <Table>
                            <TableHeader>
                                <TableRow>
                                    <TableHead>Yorum</TableHead>
                                    <TableHead>Yazı</TableHead>
                                    <TableHead>Durum</TableHead>
                                    <TableHead>Tarih</TableHead>
                                    <TableHead className="text-right">İşlemler</TableHead>
                                </TableRow>
                            </TableHeader>
                            <TableBody>
                                {filteredComments.map((comment) => (
                                    <TableRow key={comment.id}>
                                        <TableCell>
                                            <div>
                                                <p className="font-medium">{comment.customer_name}</p>
                                                <p className="text-sm text-muted-foreground">{comment.customer_email}</p>
                                                <p className="mt-1 text-sm line-clamp-2">{comment.comment}</p>
                                                {comment.admin_reply && (
                                                    <div className="mt-2 p-2 bg-muted rounded text-sm">
                                                        <span className="font-medium">Yanıt: </span>
                                                        {comment.admin_reply}
                                                    </div>
                                                )}
                                            </div>
                                        </TableCell>
                                        <TableCell>
                                            <span className="text-sm">{comment.blog_posts?.title || '-'}</span>
                                        </TableCell>
                                        <TableCell>
                                            <Badge variant={comment.is_approved ? "default" : "secondary"}>
                                                {comment.is_approved ? "Onaylı" : "Bekliyor"}
                                            </Badge>
                                        </TableCell>
                                        <TableCell>
                                            {new Date(comment.created_at).toLocaleDateString('tr-TR')}
                                        </TableCell>
                                        <TableCell className="text-right">
                                            <div className="flex justify-end gap-1">
                                                {!comment.is_approved && (
                                                    <Button
                                                        size="icon"
                                                        variant="ghost"
                                                        className="text-green-500"
                                                        onClick={() => updateComment(comment.id, { is_approved: true })}
                                                    >
                                                        <Check className="h-4 w-4" />
                                                    </Button>
                                                )}
                                                {comment.is_approved && (
                                                    <Button
                                                        size="icon"
                                                        variant="ghost"
                                                        className="text-yellow-500"
                                                        onClick={() => updateComment(comment.id, { is_approved: false })}
                                                    >
                                                        <X className="h-4 w-4" />
                                                    </Button>
                                                )}
                                                <Dialog>
                                                    <DialogTrigger asChild>
                                                        <Button size="icon" variant="ghost" onClick={() => setReplyText(comment.admin_reply || "")}>
                                                            <Reply className="h-4 w-4" />
                                                        </Button>
                                                    </DialogTrigger>
                                                    <DialogContent>
                                                        <DialogHeader>
                                                            <DialogTitle>Yoruma Yanıt Ver</DialogTitle>
                                                        </DialogHeader>
                                                        <div className="space-y-4">
                                                            <div className="p-3 bg-muted rounded">
                                                                <p className="font-medium text-sm">{comment.customer_name}</p>
                                                                <p className="text-sm">{comment.comment}</p>
                                                            </div>
                                                            <Textarea
                                                                value={replyText}
                                                                onChange={(e) => setReplyText(e.target.value)}
                                                                placeholder="Yanıtınızı yazın..."
                                                                rows={4}
                                                            />
                                                            <Button onClick={() => handleReply(comment.id)} className="w-full">
                                                                Yanıt Gönder
                                                            </Button>
                                                        </div>
                                                    </DialogContent>
                                                </Dialog>
                                                <AlertDialog>
                                                    <AlertDialogTrigger asChild>
                                                        <Button size="icon" variant="ghost" className="text-destructive">
                                                            <Trash2 className="h-4 w-4" />
                                                        </Button>
                                                    </AlertDialogTrigger>
                                                    <AlertDialogContent>
                                                        <AlertDialogHeader>
                                                            <AlertDialogTitle>Yorumu Sil</AlertDialogTitle>
                                                            <AlertDialogDescription>
                                                                Bu yorumu silmek istediğinizden emin misiniz?
                                                            </AlertDialogDescription>
                                                        </AlertDialogHeader>
                                                        <AlertDialogFooter>
                                                            <AlertDialogCancel>İptal</AlertDialogCancel>
                                                            <AlertDialogAction
                                                                onClick={() => deleteComment(comment.id)}
                                                                className="bg-destructive"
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
