"use client"

import { Star, MessageSquare } from "lucide-react"

interface Review {
    id: string
    customer_name: string
    rating: number
    title?: string
    comment: string
    admin_reply?: string
    created_at: string
}

interface ReviewListProps {
    reviews: Review[]
}

function formatDate(dateString: string) {
    return new Date(dateString).toLocaleDateString("tr-TR", {
        year: "numeric",
        month: "long",
        day: "numeric"
    })
}

export function ReviewList({ reviews }: ReviewListProps) {
    if (reviews.length === 0) {
        return (
            <div className="text-center py-8 text-muted-foreground">
                <MessageSquare className="h-12 w-12 mx-auto mb-3 opacity-50" />
                <p>Henüz onaylı yorum bulunmuyor.</p>
                <p className="text-sm mt-1">Bu ürün için ilk yorumu siz yapın!</p>
            </div>
        )
    }

    return (
        <div className="space-y-4">
            {reviews.map((review) => (
                <div key={review.id} className="rounded-lg border border-border bg-secondary/30 p-4">
                    <div className="flex items-start justify-between gap-4">
                        <div className="flex-1">
                            <div className="flex items-center gap-2 mb-1">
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
                                <span className="font-medium text-foreground">{review.customer_name}</span>
                            </div>
                            <span className="text-xs text-muted-foreground">{formatDate(review.created_at)}</span>
                        </div>
                    </div>

                    {review.title && (
                        <h4 className="font-semibold text-foreground mt-3">{review.title}</h4>
                    )}
                    <p className="text-muted-foreground mt-2 text-sm leading-relaxed">{review.comment}</p>

                    {review.admin_reply && (
                        <div className="mt-4 rounded-lg bg-primary/10 border border-primary/20 p-3">
                            <div className="flex items-center gap-2 mb-1">
                                <div className="h-5 w-5 rounded-full bg-primary flex items-center justify-center">
                                    <MessageSquare className="h-3 w-3 text-primary-foreground" />
                                </div>
                                <span className="font-medium text-sm text-primary">Satıcı Yanıtı</span>
                            </div>
                            <p className="text-sm text-muted-foreground">{review.admin_reply}</p>
                        </div>
                    )}
                </div>
            ))}
        </div>
    )
}
