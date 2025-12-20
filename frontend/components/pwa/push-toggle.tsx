'use client'

import { useState, useEffect } from 'react'
import { Switch } from '@/components/ui/switch'
import { subscribeUserToPush, unsubscribeUserFromPush } from '@/lib/push-manager'
import { toast } from 'sonner'
import { Bell, BellOff } from 'lucide-react'

export function PushToggle() {
    const [isSubscribed, setIsSubscribed] = useState(false)
    const [loading, setLoading] = useState(true)
    const [supported, setSupported] = useState(false)

    useEffect(() => {
        if ('serviceWorker' in navigator && 'PushManager' in window) {
            setSupported(true)
            navigator.serviceWorker.ready.then(reg => {
                reg.pushManager.getSubscription().then(sub => {
                    setIsSubscribed(!!sub)
                    setLoading(false)
                })
            })
        } else {
            setSupported(false)
            setLoading(false)
        }
    }, [])

    const handleToggle = async (checked: boolean) => {
        setLoading(true)
        try {
            if (checked) {
                const sub = await subscribeUserToPush()
                if (sub) {
                    setIsSubscribed(true)
                    toast.success("Bildirimler başarıyla açıldı")
                } else {
                    // Permission denied or error
                    setIsSubscribed(false)
                    // toast handled in push-manager usually, or we show generic error
                    if (Notification.permission === 'denied') {
                        toast.error("Bildirim izni reddedildi. Tarayıcı ayarlarından izin verin.")
                    } else {
                        toast.error("Bildirimler açılırken hata oluştu")
                    }
                }
            } else {
                await unsubscribeUserFromPush()
                setIsSubscribed(false)
                toast.success("Bildirimler kapatıldı")
            }
        } catch (error) {
            console.error(error)
            toast.error("Bir işlem hatası oluştu")
        } finally {
            setLoading(false)
        }
    }

    if (!supported) return null

    if (loading) {
        return <div className="h-6 w-10 animate-pulse rounded-full bg-slate-200 dark:bg-slate-800" />
    }

    return (
        <div className="flex items-center gap-3">
            <div className="flex items-center gap-2">
                {isSubscribed ? (
                    <Bell className="h-4 w-4 text-primary" />
                ) : (
                    <BellOff className="h-4 w-4 text-muted-foreground" />
                )}
                <label htmlFor="push-toggle" className="text-sm font-medium leading-none peer-disabled:cursor-not-allowed peer-disabled:opacity-70">
                    Bildirimler
                </label>
            </div>
            <Switch
                id="push-toggle"
                checked={isSubscribed}
                onCheckedChange={handleToggle}
            />
        </div>
    )
}
