'use client'

import { useState, useEffect } from 'react'
import { createClient } from '@/lib/supabase/client'
import { signOut } from '@/lib/auth'
import { Button } from '@/components/ui/button'
import { useRouter } from 'next/navigation'
import Link from 'next/link'
import type { User } from '@supabase/supabase-js'
import { Package, Bell, MapPin, Settings, ChevronRight, LogOut } from 'lucide-react'

export default function HesabimPage() {
    const router = useRouter()
    const [user, setUser] = useState<User | null>(null)
    const [loading, setLoading] = useState(true)
    const [orderCount, setOrderCount] = useState(0)
    const [unreadNotifications, setUnreadNotifications] = useState(0)

    useEffect(() => {
        const supabase = createClient()

        const getUser = async () => {
            const { data: { user } } = await supabase.auth.getUser()
            setUser(user)
            setLoading(false)

            if (!user) {
                router.push('/giris')
                return
            }

            // Fetch order count
            const { count: orderCount } = await supabase
                .from('orders')
                .select('*', { count: 'exact', head: true })
                .eq('customer_email', user.email)

            setOrderCount(orderCount || 0)

            // Fetch unread notifications count
            const { count: notifCount } = await supabase
                .from('notifications')
                .select('*', { count: 'exact', head: true })
                .eq('user_id', user.id)
                .eq('is_read', false)

            setUnreadNotifications(notifCount || 0)
        }

        getUser()

        const { data: { subscription } } = supabase.auth.onAuthStateChange((event, session) => {
            setUser(session?.user ?? null)
            if (!session?.user) {
                router.push('/giris')
            }
        })

        return () => subscription.unsubscribe()
    }, [router])

    const handleSignOut = async () => {
        await signOut()
        router.push('/')
    }

    if (loading) {
        return (
            <div className="min-h-screen flex items-center justify-center">
                <p>Yükleniyor...</p>
            </div>
        )
    }

    if (!user) {
        return null
    }

    const menuItems = [
        {
            href: '/hesabim/siparislerim',
            icon: Package,
            title: 'Siparişlerim',
            description: `${orderCount} sipariş`,
            badge: null,
        },
        {
            href: '/hesabim/bildirimler',
            icon: Bell,
            title: 'Bildirimler',
            description: 'Sipariş durumu ve güncellemeler',
            badge: unreadNotifications > 0 ? unreadNotifications : null,
        },
    ]

    return (
        <div className="min-h-screen py-12 px-4">
            <div className="max-w-2xl mx-auto space-y-8">
                <div className="text-center">
                    <h1 className="text-3xl font-bold">🎃 Hesabım</h1>
                    <p className="text-muted-foreground mt-2">
                        Hoş geldin, {user.user_metadata?.full_name || user.email?.split('@')[0]}!
                    </p>
                </div>

                {/* Profile Card */}
                <div className="bg-card rounded-lg shadow p-6">
                    <div className="flex items-center gap-4">
                        <div className="h-16 w-16 rounded-full bg-primary/10 flex items-center justify-center">
                            <span className="text-2xl">
                                {user.user_metadata?.full_name?.[0]?.toUpperCase() || user.email?.[0]?.toUpperCase()}
                            </span>
                        </div>
                        <div>
                            <h2 className="text-xl font-semibold">
                                {user.user_metadata?.full_name || 'Kullanıcı'}
                            </h2>
                            <p className="text-muted-foreground">{user.email}</p>
                            <p className="text-xs text-muted-foreground mt-1">
                                {user.app_metadata?.provider === 'google' ? '🔵 Google ile giriş' : '📧 Email ile giriş'} •
                                Kayıt: {new Date(user.created_at).toLocaleDateString('tr-TR')}
                            </p>
                        </div>
                    </div>
                </div>

                {/* Menu Items */}
                <div className="bg-card rounded-lg shadow divide-y divide-border">
                    {menuItems.map((item) => (
                        <Link
                            key={item.href}
                            href={item.href}
                            className="flex items-center justify-between p-4 hover:bg-muted/50 transition-colors"
                        >
                            <div className="flex items-center gap-4">
                                <div className="p-2 rounded-full bg-primary/10">
                                    <item.icon className="h-5 w-5 text-primary" />
                                </div>
                                <div>
                                    <h3 className="font-medium">{item.title}</h3>
                                    <p className="text-sm text-muted-foreground">{item.description}</p>
                                </div>
                            </div>
                            <div className="flex items-center gap-2">
                                {item.badge && (
                                    <span className="px-2 py-1 text-xs font-bold bg-primary text-primary-foreground rounded-full">
                                        {item.badge}
                                    </span>
                                )}
                                <ChevronRight className="h-5 w-5 text-muted-foreground" />
                            </div>
                        </Link>
                    ))}
                </div>

                {/* Logout Button */}
                <Button
                    variant="destructive"
                    onClick={handleSignOut}
                    className="w-full"
                >
                    <LogOut className="h-4 w-4 mr-2" />
                    Çıkış Yap
                </Button>
            </div>
        </div>
    )
}
