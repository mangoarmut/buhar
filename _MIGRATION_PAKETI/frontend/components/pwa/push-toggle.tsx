"use client"

import { useState, useEffect } from "react"
import { Bell, BellOff, Loader2 } from "lucide-react"
import { Switch } from "@/components/ui/switch"
import { Label } from "@/components/ui/label"
import {
    isPushSupported,
    isPushSubscribed,
    subscribeToPush,
    unsubscribeFromPush,
    isIOSAndNeedsInstall,
    getPermissionStatus
} from "@/lib/push-subscription"

interface PushToggleProps {
    storeId?: string
    className?: string
}

export function PushToggle({ storeId, className }: PushToggleProps) {
    const [isSupported, setIsSupported] = useState(false)
    const [isSubscribed, setIsSubscribed] = useState(false)
    const [isLoading, setIsLoading] = useState(true)
    const [needsInstall, setNeedsInstall] = useState(false)
    const [permission, setPermission] = useState<NotificationPermission | 'unsupported'>('default')

    useEffect(() => {
        const checkStatus = async () => {
            const supported = isPushSupported()
            setIsSupported(supported)
            setNeedsInstall(isIOSAndNeedsInstall())
            setPermission(getPermissionStatus())

            if (supported) {
                const subscribed = await isPushSubscribed()
                setIsSubscribed(subscribed)
            }
            setIsLoading(false)
        }
        checkStatus()
    }, [])

    const handleToggle = async (checked: boolean) => {
        setIsLoading(true)
        try {
            if (checked) {
                const subscription = await subscribeToPush(storeId)
                setIsSubscribed(subscription !== null)
                setPermission(getPermissionStatus())
            } else {
                await unsubscribeFromPush()
                setIsSubscribed(false)
            }
        } catch (error) {
            console.error('Push toggle error:', error)
        } finally {
            setIsLoading(false)
        }
    }

    if (!isSupported) {
        return (
            <div className={`flex items-center gap-3 ${className}`}>
                <BellOff className="h-4 w-4 text-muted-foreground" />
                <span className="text-sm text-muted-foreground">
                    Bildirimler bu cihazda desteklenmiyor
                </span>
            </div>
        )
    }

    if (needsInstall) {
        return (
            <div className={`flex items-center gap-3 ${className}`}>
                <Bell className="h-4 w-4 text-muted-foreground" />
                <span className="text-sm text-muted-foreground">
                    Bildirim almak için uygulamayı ana ekrana ekleyin
                </span>
            </div>
        )
    }

    if (permission === 'denied') {
        return (
            <div className={`flex items-center gap-3 ${className}`}>
                <BellOff className="h-4 w-4 text-destructive" />
                <span className="text-sm text-destructive">
                    Bildirimler engellendi. Tarayıcı ayarlarından izin verin.
                </span>
            </div>
        )
    }

    return (
        <div className={`flex items-center gap-3 ${className}`}>
            {isLoading ? (
                <Loader2 className="h-4 w-4 animate-spin text-muted-foreground" />
            ) : isSubscribed ? (
                <Bell className="h-4 w-4 text-primary" />
            ) : (
                <BellOff className="h-4 w-4 text-muted-foreground" />
            )}
            <Label htmlFor="push-toggle" className="flex-1 cursor-pointer">
                Bildirimlere izin ver
            </Label>
            <Switch
                id="push-toggle"
                checked={isSubscribed}
                onCheckedChange={handleToggle}
                disabled={isLoading}
            />
        </div>
    )
}
