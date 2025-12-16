"use client"

import { useState, useEffect } from "react"
import { createClient } from "@/lib/supabase/client"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Textarea } from "@/components/ui/textarea"
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog"
import { Loader2, Star, Calendar, MessageSquare, Reply, Check, X, Trash2, ExternalLink } from "lucide-react"
import { toast } from "sonner"
import Link from "next/link"

interface ProductReview {
    id: string
    product_id: string
    customer_name: string
    customer_email: string
    rating: number
    title: string | null
    comment: string
    is_approved: boolean
    is_featured: boolean
    admin_reply: string | null
    replied_at: string | null
    created_at: string
    products: {
        name: string
        slug: string
    } | null
}

export default function ReviewsPage() {
    const [reviews, setReviews] = useState<ProductReview[]>([])
    const [loading, setLoading] = useState(true)
    const [filter, setFilter] = useState<"all" | "pending" | "approved">("all")
    const [selectedReview, setSelectedReview] = useState<ProductReview | null>(null)
    const [replyText, setReplyText] = useState("")
    const [replying, setReplying] = useState(false)
    const supabase = createClient()

    useEffect(() => {
        fetchReviews()
    }, [])

    const fetchReviews = async () => {
        setLoading(true)
        try {
            const res = await fetch('/api/reviews')
            const data = await res.json()
            // Ensure data is always an array
            setReviews(Array.isArray(data) ? data : [])
        } catch (error) {
            toast.error("Yorumlar yüklenemedi")
            console.error(error)
            setReviews([])
        }
        setLoading(false)
    }

    const updateReview = async (id: string, updates: Partial<ProductReview>) => {
        try {
            const res = await fetch('/api/reviews', {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ id, ...updates })
            })
            if (!res.ok) throw new Error('Failed to update')
            toast.success("Yorum güncellendi")
            fetchReviews()
        } catch (error) {
            toast.error("Güncelleme başarısız")
        }
    }

    const deleteReview = async (id: string) => {
        if (!confirm("Bu yorumu silmek istediğinize emin misiniz?")) return

        try {
            const res = await fetch(`/api/reviews?id=${id}`, { method: 'DELETE' })
            if (!res.ok) throw new Error('Failed to delete')
            toast.success("Yorum silindi")
            fetchReviews()
        } catch (error) {
            toast.error("Silme başarısız")
        }
    }

    const sendReply = async () => {
        if (!selectedReview) return

        setReplying(true)
        await updateReview(selectedReview.id, { admin_reply: replyText || null })
        setReplyText("")
        setSelectedReview(null)
        setReplying(false)
    }

    const formatDate = (dateString: string) => {
        return new Date(dateString).toLocaleDateString("tr-TR", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit",
        })
    }

    const filteredReviews = reviews.filter(r => {
        if (filter === "pending") return !r.is_approved
        if (filter === "approved") return r.is_approved
        return true
    })

    const pendingCount = reviews.filter(r => !r.is_approved).length

    if (loading) {
        return (
            <div className="flex items-center justify-center h-64">
                <Loader2 className="h-8 w-8 animate-spin text-muted-foreground" />
            </div>
        )
    }

    return (
        <div className="space-y-6">
            <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
                <div>
                    <h2 className="text-xl sm:text-2xl font-bold tracking-tight">Ürün Yorumları</h2>
                    <p className="text-sm text-muted-foreground">Müşteri yorumlarını yönetin</p>
                </div>
                <div className="flex gap-2 flex-wrap">
                    <Button
                        variant={filter === "all" ? "default" : "outline"}
                        size="sm"
                        onClick={() => setFilter("all")}
                    >
                        Tümü ({reviews.length})
                    </Button>
                    <Button
                        variant={filter === "pending" ? "default" : "outline"}
                        size="sm"
                        onClick={() => setFilter("pending")}
                        className={pendingCount > 0 ? "border-orange-400" : ""}
                    >
                        Bekleyen ({pendingCount})
                    </Button>
                    <Button
                        variant={filter === "approved" ? "default" : "outline"}
                        size="sm"
                        onClick={() => setFilter("approved")}
                    >
                        Onaylı ({reviews.filter(r => r.is_approved).length})
                    </Button>
                </div>
            </div>

            {filteredReviews.length === 0 ? (
                <Card>
                    <CardContent className="flex flex-col items-center justify-center py-12">
                        <Star className="h-12 w-12 text-muted-foreground mb-4" />
                        <p className="text-muted-foreground">
                            {filter === "pending" ? "Bekleyen yorum yok" :
                                filter === "approved" ? "Onaylı yorum yok" : "Henüz yorum yok"}
                        </p>
                    </CardContent>
                </Card>
            ) : (
                <div className="grid gap-4">
                    {filteredReviews.map((review) => (
                        <Card key={review.id} className={!review.is_approved ? "border-orange-300 bg-orange-50/50 dark:bg-orange-950/20" : ""}>
                            <CardHeader className="pb-2">
                                <div className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
                                    <div className="flex items-center gap-2 flex-wrap">
                                        {/* Star Rating */}
                                        <div className="flex">
                                            {[1, 2, 3, 4, 5].map((star) => (
                                                <Star
                                                    key={star}
                                                    className={`h-4 w-4 ${star <= review.rating
                                                        ? "fill-yellow-500 text-yellow-500"
                                                        : "fill-muted text-muted"
                                                        }`}
                                                />
                                            ))}
                                        </div>
                                        <CardTitle className="text-base">{review.customer_name}</CardTitle>
                                        <Badge className={review.is_approved ? "bg-green-100 text-green-800" : "bg-orange-100 text-orange-800"}>
                                            {review.is_approved ? "Onaylı" : "Bekliyor"}
                                        </Badge>
                                        {review.is_featured && (
                                            <Badge className="bg-purple-100 text-purple-800">Öne Çıkan</Badge>
                                        )}
                                    </div>
                                    <span className="text-sm text-muted-foreground">
                                        <Calendar className="h-4 w-4 inline mr-1" />
                                        {formatDate(review.created_at)}
                                    </span>
                                </div>
                            </CardHeader>
                            <CardContent className="space-y-4">
                                {/* Product Info */}
                                {review.products && (
                                    <div className="flex items-center gap-2 text-sm">
                                        <span className="text-muted-foreground">Ürün:</span>
                                        <Link
                                            href={`/dashboard/products/${review.product_id}`}
                                            className="text-primary hover:underline flex items-center gap-1"
                                        >
                                            {review.products.name}
                                            <ExternalLink className="h-3 w-3" />
                                        </Link>
                                    </div>
                                )}

                                {/* Review Content */}
                                <div className="bg-muted/50 rounded-lg p-4">
                                    {review.title && (
                                        <p className="font-semibold mb-2">{review.title}</p>
                                    )}
                                    <p className="text-sm whitespace-pre-wrap">{review.comment}</p>
                                </div>

                                {/* Admin Reply */}
                                {review.admin_reply && (
                                    <div className="bg-green-50 dark:bg-green-950/30 rounded-lg p-4 border border-green-200 dark:border-green-800">
                                        <p className="text-xs text-green-600 dark:text-green-400 mb-1 font-medium">Satıcı Yanıtı:</p>
                                        <p className="text-sm whitespace-pre-wrap">{review.admin_reply}</p>
                                        {review.replied_at && (
                                            <p className="text-xs text-muted-foreground mt-2">
                                                {formatDate(review.replied_at)}
                                            </p>
                                        )}
                                    </div>
                                )}

                                {/* Actions */}
                                <div className="flex flex-wrap gap-2">
                                    {!review.is_approved ? (
                                        <Button
                                            size="sm"
                                            variant="default"
                                            className="bg-green-600 hover:bg-green-700"
                                            onClick={() => updateReview(review.id, { is_approved: true })}
                                        >
                                            <Check className="h-4 w-4 mr-1" />
                                            Onayla
                                        </Button>
                                    ) : (
                                        <Button
                                            size="sm"
                                            variant="outline"
                                            onClick={() => updateReview(review.id, { is_approved: false })}
                                        >
                                            <X className="h-4 w-4 mr-1" />
                                            Onayı Kaldır
                                        </Button>
                                    )}

                                    <Dialog>
                                        <DialogTrigger asChild>
                                            <Button
                                                size="sm"
                                                variant="outline"
                                                onClick={() => {
                                                    setSelectedReview(review)
                                                    setReplyText(review.admin_reply || "")
                                                }}
                                            >
                                                <Reply className="h-4 w-4 mr-1" />
                                                {review.admin_reply ? "Yanıtı Düzenle" : "Yanıtla"}
                                            </Button>
                                        </DialogTrigger>
                                        <DialogContent>
                                            <DialogHeader>
                                                <DialogTitle>Yorumu Yanıtla</DialogTitle>
                                            </DialogHeader>
                                            <div className="space-y-4">
                                                <div className="bg-muted rounded-lg p-3">
                                                    <div className="flex mb-1">
                                                        {[1, 2, 3, 4, 5].map((star) => (
                                                            <Star
                                                                key={star}
                                                                className={`h-3 w-3 ${star <= review.rating
                                                                    ? "fill-yellow-500 text-yellow-500"
                                                                    : "fill-muted text-muted"
                                                                    }`}
                                                            />
                                                        ))}
                                                    </div>
                                                    <p className="text-sm">{review.comment}</p>
                                                    <p className="text-xs text-muted-foreground mt-1">— {review.customer_name}</p>
                                                </div>
                                                <Textarea
                                                    placeholder="Yanıtınızı yazın..."
                                                    value={replyText}
                                                    onChange={(e) => setReplyText(e.target.value)}
                                                    rows={4}
                                                />
                                                <div className="flex gap-2 justify-end">
                                                    <Button variant="outline" onClick={() => setSelectedReview(null)}>
                                                        İptal
                                                    </Button>
                                                    <Button onClick={sendReply} disabled={replying}>
                                                        {replying ? <Loader2 className="h-4 w-4 animate-spin mr-1" /> : null}
                                                        Kaydet
                                                    </Button>
                                                </div>
                                            </div>
                                        </DialogContent>
                                    </Dialog>

                                    <Button
                                        size="sm"
                                        variant={review.is_featured ? "default" : "outline"}
                                        onClick={() => updateReview(review.id, { is_featured: !review.is_featured })}
                                    >
                                        <Star className={`h-4 w-4 mr-1 ${review.is_featured ? "fill-current" : ""}`} />
                                        {review.is_featured ? "Öne Çıkan" : "Öne Çıkar"}
                                    </Button>

                                    <Button
                                        size="sm"
                                        variant="ghost"
                                        className="text-destructive hover:text-destructive"
                                        onClick={() => deleteReview(review.id)}
                                    >
                                        <Trash2 className="h-4 w-4 mr-1" />
                                        Sil
                                    </Button>
                                </div>
                            </CardContent>
                        </Card>
                    ))}
                </div>
            )}
        </div>
    )
}
