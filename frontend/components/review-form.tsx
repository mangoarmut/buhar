"use client"

import { useState, useEffect } from "react"
import { Star, Loader2, LogIn } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Textarea } from "@/components/ui/textarea"
import { Label } from "@/components/ui/label"
import { useToast } from "@/lib/toast-context"
import { createClient } from "@/lib/supabase/client"
import Link from "next/link"
import { useSiteConfig } from "@/lib/site-config-context"

interface ReviewFormProps {
    productId: string
    onSuccess?: () => void
}

interface User {
    id: string
    email?: string
    user_metadata?: {
        full_name?: string
        name?: string
    }
}

export function ReviewForm({ productId, onSuccess }: ReviewFormProps) {
    const { addToast } = useToast()
    const config = useSiteConfig()
    const [user, setUser] = useState<User | null>(null)
    const [authLoading, setAuthLoading] = useState(true)
    const [rating, setRating] = useState(0)
    const [hoveredRating, setHoveredRating] = useState(0)
    const [name, setName] = useState("")
    const [title, setTitle] = useState("")
    const [comment, setComment] = useState("")
    const [loading, setLoading] = useState(false)
    const [submitted, setSubmitted] = useState(false)

    useEffect(() => {
        const checkAuth = async () => {
            const supabase = createClient()
            const { data: { user } } = await supabase.auth.getUser()
            setUser(user)

            // Auto-fill name from Google profile
            if (user) {
                const displayName = user.user_metadata?.full_name || user.user_metadata?.name || ""
                setName(displayName)
            }
            setAuthLoading(false)
        }
        checkAuth()
    }, [])

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault()

        if (!user) {
            addToast({ type: "warning", title: "Lütfen giriş yapın" })
            return
        }

        if (rating === 0) {
            addToast({ type: "warning", title: "Lütfen bir puan seçin" })
            return
        }

        if (!name.trim() || !comment.trim()) {
            addToast({ type: "warning", title: "Lütfen tüm zorunlu alanları doldurun" })
            return
        }

        setLoading(true)
        try {
            const res = await fetch("/api/reviews", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                    store_id: config?.id, // Send Store ID
                    product_id: productId,
                    customer_name: name,
                    customer_email: user.email,
                    user_id: user.id,
                    rating,
                    title: title || null,
                    comment
                })
            })

            if (!res.ok) throw new Error("Failed to submit review")

            setSubmitted(true)
            addToast({
                type: "success",
                title: "Yorumunuz Alındı",
                description: "Yorumunuz incelendikten sonra yayınlanacaktır."
            })
            onSuccess?.()
        } catch (error) {
            addToast({
                type: "error",
                title: "Hata",
                description: "Yorum gönderilirken bir hata oluştu."
            })
        } finally {
            setLoading(false)
        }
    }

    // Loading state
    if (authLoading) {
        return (
            <div className="flex items-center justify-center py-8">
                <Loader2 className="h-6 w-6 animate-spin text-muted-foreground" />
            </div>
        )
    }

    // Not logged in - show login prompt
    if (!user) {
        return (
            <div className="rounded-lg bg-muted/50 border border-border p-6 text-center">
                <LogIn className="h-10 w-10 mx-auto text-muted-foreground mb-3" />
                <h3 className="font-semibold mb-2">Yorum Yapmak İçin Giriş Yapın</h3>
                <p className="text-sm text-muted-foreground mb-4">
                    Bu ürünü değerlendirmek için hesabınıza giriş yapmanız gerekmektedir.
                </p>
                <Button asChild>
                    <Link href="/giris">Giriş Yap</Link>
                </Button>
            </div>
        )
    }

    // Submitted state
    if (submitted) {
        return (
            <div className="rounded-lg bg-green-500/10 border border-green-500/30 p-6 text-center">
                <div className="text-4xl mb-3">✓</div>
                <h3 className="font-semibold text-green-500 mb-2">Teşekkürler!</h3>
                <p className="text-sm text-muted-foreground">
                    Yorumunuz başarıyla gönderildi ve inceleme bekliyor.
                </p>
            </div>
        )
    }

    return (
        <form onSubmit={handleSubmit} className="space-y-4">
            {/* User info badge */}
            <div className="flex items-center gap-2 text-sm text-muted-foreground bg-muted/30 rounded-lg px-3 py-2">
                <span>Giriş yapıldı:</span>
                <span className="font-medium text-foreground">{user.email}</span>
            </div>

            <div>
                <Label className="text-sm font-medium">Puanınız *</Label>
                <div className="flex gap-1 mt-2">
                    {[1, 2, 3, 4, 5].map((star) => (
                        <button
                            key={star}
                            type="button"
                            onClick={() => setRating(star)}
                            onMouseEnter={() => setHoveredRating(star)}
                            onMouseLeave={() => setHoveredRating(0)}
                            className="p-1 transition-transform hover:scale-110"
                        >
                            <Star
                                className={`h-8 w-8 transition-colors ${star <= (hoveredRating || rating)
                                    ? "fill-yellow-500 text-yellow-500"
                                    : "fill-muted text-muted-foreground"
                                    }`}
                            />
                        </button>
                    ))}
                </div>
            </div>

            <div>
                <Label htmlFor="name" className="text-sm font-medium">Görünen Ad *</Label>
                <Input
                    id="name"
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                    placeholder="Yorumda görünecek isminiz"
                    className="mt-1.5"
                    required
                />
                <p className="text-xs text-muted-foreground mt-1">
                    Bu isim yorumunuzla birlikte görüntülenecektir.
                </p>
            </div>

            <div>
                <Label htmlFor="title" className="text-sm font-medium">Başlık (Opsiyonel)</Label>
                <Input
                    id="title"
                    value={title}
                    onChange={(e) => setTitle(e.target.value)}
                    placeholder="Yorumunuz için kısa bir başlık"
                    className="mt-1.5"
                />
            </div>

            <div>
                <Label htmlFor="comment" className="text-sm font-medium">Yorumunuz *</Label>
                <Textarea
                    id="comment"
                    value={comment}
                    onChange={(e) => setComment(e.target.value)}
                    placeholder="Bu ürün hakkında ne düşünüyorsunuz?"
                    className="mt-1.5 min-h-[100px]"
                    required
                />
            </div>

            <Button type="submit" disabled={loading} className="w-full">
                {loading ? (
                    <>
                        <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                        Gönderiliyor...
                    </>
                ) : (
                    "Yorum Gönder"
                )}
            </Button>

            <p className="text-xs text-muted-foreground text-center">
                Yorumunuz yayınlanmadan önce incelenecektir.
            </p>
        </form>
    )
}
