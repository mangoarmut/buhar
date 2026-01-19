"use client"

import { Star } from "lucide-react"

interface RatingStats {
    totalReviews: number
    averageRating: number
    distribution: {
        1: number
        2: number
        3: number
        4: number
        5: number
    }
}

interface RatingSummaryProps {
    stats: RatingStats
}

export function RatingSummary({ stats }: RatingSummaryProps) {
    const { totalReviews, averageRating, distribution } = stats

    if (totalReviews === 0) {
        return null
    }

    return (
        <div className="flex flex-col sm:flex-row gap-6 mb-6">
            {/* Average Rating */}
            <div className="text-center sm:text-left">
                <div className="text-5xl font-bold text-foreground">{averageRating}</div>
                <div className="flex items-center justify-center sm:justify-start gap-1 mt-2">
                    {[1, 2, 3, 4, 5].map((star) => (
                        <Star
                            key={star}
                            className={`h-5 w-5 ${star <= Math.round(averageRating)
                                    ? "fill-yellow-500 text-yellow-500"
                                    : "fill-muted text-muted"
                                }`}
                        />
                    ))}
                </div>
                <p className="text-sm text-muted-foreground mt-1">{totalReviews} değerlendirme</p>
            </div>

            {/* Rating Distribution */}
            <div className="flex-1 space-y-2">
                {[5, 4, 3, 2, 1].map((rating) => {
                    const count = distribution[rating as keyof typeof distribution]
                    const percentage = totalReviews > 0 ? (count / totalReviews) * 100 : 0

                    return (
                        <div key={rating} className="flex items-center gap-2">
                            <div className="flex items-center gap-1 w-12">
                                <span className="text-sm font-medium text-foreground">{rating}</span>
                                <Star className="h-3.5 w-3.5 fill-yellow-500 text-yellow-500" />
                            </div>
                            <div className="flex-1 h-2 rounded-full bg-secondary overflow-hidden">
                                <div
                                    className="h-full bg-yellow-500 rounded-full transition-all duration-300"
                                    style={{ width: `${percentage}%` }}
                                />
                            </div>
                            <span className="text-xs text-muted-foreground w-8 text-right">{count}</span>
                        </div>
                    )
                })}
            </div>
        </div>
    )
}
