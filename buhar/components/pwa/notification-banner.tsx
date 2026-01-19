"use client"

import { useState, useEffect } from "react"
import { Bell, X } from "lucide-react"
import { Button } from "@/components/ui/button"
import {
    isPushSupported,
    isPushSubscribed,
    subscribeToPush,
    getPermissionStatus
} from "@/lib/push-subscription"

interface NotificationBannerProps {
    storeId?: string
    variant?: 'order' | 'account' | 'compact'
    onDismiss?: () => void
}

export function NotificationBanner({ storeId, variant = 'account', onDismiss }: NotificationBannerProps) {
    const [isSupported, setIsSupported] = useState(false)
    const [hasPermission, setHasPermission] = useState(true) // Default true to hide initially
    const [isLoading, setIsLoading] = useState(false)
    const [isDismissed, setIsDismissed] = useState(false)

    useEffect(() => {
        const checkStatus = async () => {
            const supported = isPushSupported()
            setIsSupported(supported)

            if (supported) {
                const subscribed = await isPushSubscribed()
                const permission = getPermissionStatus()
                // Show banner if not subscribed and not blocked
                setHasPermission(subscribed || permission === 'denied')
            }
        }

        // Check if dismissed recently
        const dismissedKey = `notification_banner_dismissed_${variant}`
        const dismissedAt = localStorage.getItem(dismissedKey)
        if (dismissedAt) {
            const diff = Date.now() - parseInt(dismissedAt)
            const cooldown = 24 * 60 * 60 * 1000 // 1 day
            if (diff < cooldown) {
                setIsDismissed(true)
                return
            }
        }

        checkStatus()
    }, [variant])

    const handleEnable = async () => {
        setIsLoading(true)
        try {
            const subscription = await subscribeToPush(storeId)
            if (subscription) {
                setHasPermission(true)
            }
        } catch (error) {
            console.error('Notification enable error:', error)
        } finally {
            setIsLoading(false)
        }
    }

    const handleDismiss = () => {
        const dismissedKey = `notification_banner_dismissed_${variant}`
        localStorage.setItem(dismissedKey, Date.now().toString())
        setIsDismissed(true)
        onDismiss?.()
    }

    // Don't show if not supported, already has permission, or dismissed
    if (!isSupported || hasPermission || isDismissed) {
        return null
    }

    // Order confirmation variant - more prominent
    if (variant === 'order') {
        return (
            <div className="bg-gradient-to-r from-primary/10 to-primary/5 border border-primary/20 rounded-xl p-4 mb-6">
                <div className="flex items-start gap-4">
                    <div className="flex-shrink-0 w-12 h-12 bg-primary/20 rounded-full flex items-center justify-center">
                        <Bell className="w-6 h-6 text-primary" />
                    </div>
                    <div className="flex-1">
                        <h3 className="font-semibold text-foreground mb-1">
                            📦 Siparişinizi Takip Edin
                        </h3>
                        <p className="text-sm text-muted-foreground mb-3">
                            Kargo durumu değiştiğinde anında bildirim alın. Asla kaçırmayın!
                        </p>
                        <div className="flex gap-2">
                            <Button
                                onClick={handleEnable}
                                disabled={isLoading}
                                size="sm"
                            >
                                <Bell className="w-4 h-4 mr-2" />
                                {isLoading ? 'Açılıyor...' : 'Bildirimleri Aç'}
                            </Button>
                            <Button
                                variant="ghost"
                                size="sm"
                                onClick={handleDismiss}
                            >
                                Şimdi Değil
                            </Button>
                        </div>
                    </div>
                </div>
            </div>
        )
    }

    // Account page variant - subtle banner
    if (variant === 'account') {
        return (
            <div className="bg-amber-50 dark:bg-amber-950/30 border border-amber-200 dark:border-amber-800 rounded-lg p-3 mb-4 flex items-center justify-between">
                <div className="flex items-center gap-3">
                    <Bell className="w-5 h-5 text-amber-600 dark:text-amber-400" />
                    <span className="text-sm text-amber-800 dark:text-amber-200">
                        Sipariş ve mesaj bildirimlerini kaçırmayın
                    </span>
                </div>
                <div className="flex items-center gap-2">
                    <Button
                        onClick={handleEnable}
                        disabled={isLoading}
                        size="sm"
                        variant="outline"
                        className="border-amber-300 text-amber-700 hover:bg-amber-100 dark:border-amber-700 dark:text-amber-300"
                    >
                        {isLoading ? 'Açılıyor...' : 'Aç'}
                    </Button>
                    <button
                        onClick={handleDismiss}
                        className="p-1 hover:bg-amber-100 dark:hover:bg-amber-900 rounded"
                    >
                        <X className="w-4 h-4 text-amber-600 dark:text-amber-400" />
                    </button>
                </div>
            </div>
        )
    }

    // Compact variant - minimal
    return (
        <button
            onClick={handleEnable}
            disabled={isLoading}
            className="flex items-center gap-2 text-sm text-primary hover:underline"
        >
            <Bell className="w-4 h-4" />
            {isLoading ? 'Açılıyor...' : 'Bildirimleri Aç'}
        </button>
    )
}
