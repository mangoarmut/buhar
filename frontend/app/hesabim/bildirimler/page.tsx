'use client'

import { useState, useEffect } from 'react'
import { createClient } from '@/lib/supabase/client'
import { Button } from '@/components/ui/button'
import Link from 'next/link'
import { useRouter } from 'next/navigation'
import { ArrowLeft, Bell, Check, Package, Truck, CheckCircle } from 'lucide-react'

interface Notification {
    id: string
    title: string
    message: string
    type: string
    is_read: boolean
    created_at: string
}

const typeIcons: Record<string, any> = {
    order: Package,
    shipped: Truck,
    delivered: CheckCircle,
    info: Bell,
    success: CheckCircle,
}

export default function BildirimlerPage() {
    const router = useRouter()
    const [notifications, setNotifications] = useState<Notification[]>([])
    const [loading, setLoading] = useState(true)

    useEffect(() => {
        const supabase = createClient()

        const fetchData = async () => {
            const { data: { user } } = await supabase.auth.getUser()

            if (!user) {
                router.push('/giris')
                return
            }

            // Fetch notifications for this user
            const { data, error } = await supabase
                .from('notifications')
                .select('*')
                .eq('user_id', user.id)
                .order('created_at', { ascending: false })

            if (!error && data) {
                setNotifications(data)
            }

            setLoading(false)
        }

        fetchData()
    }, [router])

    const markAsRead = async (id: string) => {
        const supabase = createClient()

        await supabase
            .from('notifications')
            .update({ is_read: true })
            .eq('id', id)

        setNotifications(prev =>
            prev.map(n => (n.id === id ? { ...n, is_read: true } : n))
        )
    }

    const markAllAsRead = async () => {
        const supabase = createClient()
        const { data: { user } } = await supabase.auth.getUser()

        if (user) {
            await supabase
                .from('notifications')
                .update({ is_read: true })
                .eq('user_id', user.id)
                .eq('is_read', false)

            setNotifications(prev =>
                prev.map(n => ({ ...n, is_read: true }))
            )
        }
    }

    const formatDate = (dateString: string) => {
        const date = new Date(dateString)
        const now = new Date()
        const diff = now.getTime() - date.getTime()
        const hours = Math.floor(diff / (1000 * 60 * 60))
        const days = Math.floor(hours / 24)

        if (hours < 1) return 'Az önce'
        if (hours < 24) return `${hours} saat önce`
        if (days < 7) return `${days} gün önce`
        return date.toLocaleDateString('tr-TR')
    }

    if (loading) {
        return (
            <div className="min-h-screen flex items-center justify-center">
                <p>Yükleniyor...</p>
            </div>
        )
    }

    const unreadCount = notifications.filter(n => !n.is_read).length

    return (
        <div className="min-h-screen py-12 px-4">
            <div className="max-w-2xl mx-auto">
                <div className="mb-8">
                    <Link
                        href="/hesabim"
                        className="inline-flex items-center text-sm text-muted-foreground hover:text-foreground"
                    >
                        <ArrowLeft className="mr-2 h-4 w-4" />
                        Hesabıma Dön
                    </Link>
                </div>

                <div className="flex items-center justify-between mb-8">
                    <h1 className="text-3xl font-bold">🔔 Bildirimler</h1>
                    {unreadCount > 0 && (
                        <Button variant="outline" size="sm" onClick={markAllAsRead}>
                            <Check className="h-4 w-4 mr-2" />
                            Tümünü Okundu İşaretle
                        </Button>
                    )}
                </div>

                {notifications.length === 0 ? (
                    <div className="bg-card rounded-lg shadow p-8 text-center">
                        <Bell className="h-16 w-16 mx-auto text-muted-foreground mb-4" />
                        <h2 className="text-xl font-semibold mb-2">Bildirim yok</h2>
                        <p className="text-muted-foreground">
                            Yeni bildirimler burada görünecek.
                        </p>
                    </div>
                ) : (
                    <div className="space-y-3">
                        {notifications.map((notification) => {
                            const Icon = typeIcons[notification.type] || Bell

                            return (
                                <div
                                    key={notification.id}
                                    className={`bg-card rounded-lg shadow p-4 border transition-colors cursor-pointer ${notification.is_read
                                            ? 'border-border opacity-60'
                                            : 'border-primary/50 bg-primary/5'
                                        }`}
                                    onClick={() => !notification.is_read && markAsRead(notification.id)}
                                >
                                    <div className="flex gap-4">
                                        <div className={`p-2 rounded-full ${notification.is_read ? 'bg-muted' : 'bg-primary/10'}`}>
                                            <Icon className={`h-5 w-5 ${notification.is_read ? 'text-muted-foreground' : 'text-primary'}`} />
                                        </div>
                                        <div className="flex-1">
                                            <div className="flex items-start justify-between">
                                                <h3 className="font-semibold">{notification.title}</h3>
                                                <span className="text-xs text-muted-foreground">
                                                    {formatDate(notification.created_at)}
                                                </span>
                                            </div>
                                            <p className="text-sm text-muted-foreground mt-1">
                                                {notification.message}
                                            </p>
                                        </div>
                                    </div>
                                </div>
                            )
                        })}
                    </div>
                )}
            </div>
        </div>
    )
}
