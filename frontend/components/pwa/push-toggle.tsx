'use client'

import { useState, useEffect } from 'react'
import { Switch } from '@/components/ui/switch'
import { toast } from 'sonner'
import { Bell, BellOff } from 'lucide-react'

export function PushToggle() {
    const [isSubscribed, setIsSubscribed] = useState(false)
    const [loading, setLoading] = useState(true)
    const [supported, setSupported] = useState(false)

    useEffect(() => {
        const checkStatus = async () => {
            try {
                // Dynamically import OneSignal
                const OneSignal = (await import('react-onesignal')).default

                // Check if OneSignal is initialized
                if (typeof window !== 'undefined' && window.OneSignalDeferred) {
                    setSupported(true)

                    // Check current permission state
                    const permission = await OneSignal.Notifications.permission
                    setIsSubscribed(permission)
                }
            } catch (e) {
                console.log('OneSignal not available')
            } finally {
                setLoading(false)
            }
        }

        // Wait a bit for OneSignal to initialize
        const timeout = setTimeout(checkStatus, 1000)
        return () => clearTimeout(timeout)
    }, [])

    const handleToggle = async (checked: boolean) => {
        setLoading(true)
        try {
            const OneSignal = (await import('react-onesignal')).default

            if (checked) {
                // Request permission via OneSignal
                await OneSignal.Notifications.requestPermission()
                const granted = await OneSignal.Notifications.permission

                if (granted) {
                    setIsSubscribed(true)
                    toast.success("Bildirimler başarıyla açıldı 🔔")
                } else {
                    setIsSubscribed(false)
                    toast.error("Bildirim izni reddedildi")
                }
            } else {
                // Unsubscribe from push
                await OneSignal.User.PushSubscription.optOut()
                setIsSubscribed(false)
                toast.success("Bildirimler kapatıldı")
            }
        } catch (error) {
            console.error('Toggle error:', error)
            toast.error("Bir işlem hatası oluştu")
        } finally {
            setLoading(false)
        }
    }

    // Don't render if not supported
    if (!supported && !loading) return null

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
                disabled={loading}
            />
        </div>
    )
}

