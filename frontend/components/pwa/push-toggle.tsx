'use client'

import { useState, useEffect } from 'react'
import { Switch } from '@/components/ui/switch'
import { toast } from 'sonner'
import { Bell, BellOff } from 'lucide-react'

export function PushToggle() {
    const [isSubscribed, setIsSubscribed] = useState(false)
    const [loading, setLoading] = useState(false)

    useEffect(() => {
        // Check current notification permission
        if (typeof window !== 'undefined' && 'Notification' in window) {
            setIsSubscribed(Notification.permission === 'granted')
        }
    }, [])

    const handleToggle = async (checked: boolean) => {
        if (loading) return

        setLoading(true)
        try {
            if (checked) {
                // Try to get OneSignal if available
                try {
                    const OneSignal = (await import('react-onesignal')).default
                    await OneSignal.Notifications.requestPermission()
                    const granted = await OneSignal.Notifications.permission
                    setIsSubscribed(granted)

                    if (granted) {
                        toast.success("Bildirimler açıldı! 🔔")
                    } else {
                        toast.error("Bildirim izni reddedildi")
                    }
                } catch (e) {
                    // Fallback to native API
                    const permission = await Notification.requestPermission()
                    setIsSubscribed(permission === 'granted')

                    if (permission === 'granted') {
                        toast.success("Bildirimler açıldı! 🔔")
                    } else {
                        toast.error("Bildirim izni reddedildi")
                    }
                }
            } else {
                // Can't really unsubscribe from browser, just update UI
                try {
                    const OneSignal = (await import('react-onesignal')).default
                    await OneSignal.User.PushSubscription.optOut()
                } catch (e) {
                    // Ignore
                }
                setIsSubscribed(false)
                toast.success("Bildirimler kapatıldı")
            }
        } catch (error) {
            console.error('Toggle error:', error)
            toast.error("Bir hata oluştu")
        } finally {
            setLoading(false)
        }
    }

    return (
        <div className="flex items-center gap-3">
            <div className="flex items-center gap-2">
                {isSubscribed ? (
                    <Bell className="h-4 w-4 text-primary" />
                ) : (
                    <BellOff className="h-4 w-4 text-muted-foreground" />
                )}
                <label htmlFor="push-toggle" className="text-sm font-medium">
                    Bildirimler
                </label>
            </div>
            <Switch
                id="push-toggle"
                checked={isSubscribed}
                onCheckedChange={handleToggle}
                disabled={loading}
            />
        </div>
    )
}
