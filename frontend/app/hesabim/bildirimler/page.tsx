'use client'

import { useState, useEffect } from 'react'
import { createClient } from '@/lib/supabase/client'
import { signOut } from '@/lib/auth'
import { Button } from '@/components/ui/button'
import Link from 'next/link'
import { useRouter, usePathname } from 'next/navigation'
import { Header } from '@/components/header'
import { Footer } from '@/components/footer'
import {
    Bell,
    Check,
    Package,
    Truck,
    CheckCircle,
    User as UserIcon,
    LogOut,
    Menu,
    X
} from 'lucide-react'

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
    const pathname = usePathname()
    const [notifications, setNotifications] = useState<Notification[]>([])
    const [loading, setLoading] = useState(true)
    const [user, setUser] = useState<any>(null)
    const [orderCount, setOrderCount] = useState(0)
    const [unreadNotifications, setUnreadNotifications] = useState(0)
    const [sidebarOpen, setSidebarOpen] = useState(false)

    useEffect(() => {
        const supabase = createClient()

        const fetchData = async () => {
            const { data: { user } } = await supabase.auth.getUser()

            if (!user) {
                router.push('/giris')
                return
            }

            setUser(user)

            // Fetch notifications for this user
            const { data, error } = await supabase
                .from('notifications')
                .select('*')
                .eq('user_id', user.id)
                .order('created_at', { ascending: false })

            if (!error && data) {
                setNotifications(data)
                setUnreadNotifications(data.filter(n => !n.is_read).length)
            }

            // Fetch order count
            const { count: orderCount } = await supabase
                .from('orders')
                .select('*', { count: 'exact', head: true })
                .eq('customer_email', user.email)

            setOrderCount(orderCount || 0)

            setLoading(false)
        }

        fetchData()
    }, [router])

    const handleSignOut = async () => {
        await signOut()
        router.push('/')
    }

    const markAsRead = async (id: string) => {
        const supabase = createClient()

        await supabase
            .from('notifications')
            .update({ is_read: true })
            .eq('id', id)

        setNotifications(prev =>
            prev.map(n => (n.id === id ? { ...n, is_read: true } : n))
        )
        setUnreadNotifications(prev => Math.max(0, prev - 1))
    }

    const markAllAsRead = async () => {
        const supabase = createClient()

        if (user) {
            await supabase
                .from('notifications')
                .update({ is_read: true })
                .eq('user_id', user.id)
                .eq('is_read', false)

            setNotifications(prev =>
                prev.map(n => ({ ...n, is_read: true }))
            )
            setUnreadNotifications(0)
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

    const menuItems = [
        { href: '/hesabim', icon: UserIcon, label: 'Dashboard', active: pathname === '/hesabim' },
        { href: '/hesabim/siparislerim', icon: Package, label: 'Siparişlerim', badge: orderCount, active: pathname === '/hesabim/siparislerim' },
        { href: '/hesabim/bildirimler', icon: Bell, label: 'Bildirimler', badge: unreadNotifications, badgeColor: 'bg-red-500', active: pathname === '/hesabim/bildirimler' },
    ]

    if (loading) {
        return (
            <div className="flex min-h-screen flex-col">
                <Header />
                <main className="flex-1 flex items-center justify-center">
                    <div className="animate-pulse text-muted-foreground">Yükleniyor...</div>
                </main>
                <Footer />
            </div>
        )
    }

    return (
        <div className="flex min-h-screen flex-col">
            <Header />
            <main className="flex-1">
                <div className="container mx-auto px-4 py-8">
                    {/* Breadcrumb */}
                    <div className="text-sm text-muted-foreground mb-6">
                        <Link href="/" className="hover:text-foreground">Ana Sayfa</Link>
                        <span className="mx-2">/</span>
                        <Link href="/hesabim" className="hover:text-foreground">Hesabım</Link>
                        <span className="mx-2">/</span>
                        <span className="text-foreground">Bildirimler</span>
                    </div>

                    <div className="flex flex-col lg:flex-row gap-8">
                        {/* Mobile Menu Toggle */}
                        <Button
                            variant="outline"
                            className="lg:hidden flex items-center gap-2 mb-4"
                            onClick={() => setSidebarOpen(!sidebarOpen)}
                        >
                            {sidebarOpen ? <X className="h-4 w-4" /> : <Menu className="h-4 w-4" />}
                            Hesap Menüsü
                        </Button>

                        {/* Sidebar */}
                        <aside className={`lg:w-64 shrink-0 ${sidebarOpen ? 'block' : 'hidden lg:block'}`}>
                            <div className="bg-card rounded-lg border border-border p-4 sticky top-24">
                                {/* User Info */}
                                <div className="flex items-center gap-3 pb-4 border-b border-border mb-4">
                                    <div className="h-12 w-12 rounded-full bg-primary/10 flex items-center justify-center">
                                        <span className="text-lg font-semibold text-primary">
                                            {user?.user_metadata?.full_name?.[0]?.toUpperCase() || user?.email?.[0]?.toUpperCase()}
                                        </span>
                                    </div>
                                    <div className="min-w-0">
                                        <p className="font-semibold truncate">
                                            {user?.user_metadata?.full_name || 'Kullanıcı'}
                                        </p>
                                        <p className="text-xs text-muted-foreground truncate">{user?.email}</p>
                                    </div>
                                </div>

                                {/* Menu */}
                                <nav className="space-y-1">
                                    {menuItems.map((item) => (
                                        <Link
                                            key={item.href}
                                            href={item.href}
                                            onClick={() => setSidebarOpen(false)}
                                            className={`flex items-center justify-between px-3 py-2.5 rounded-lg transition-colors ${item.active
                                                    ? 'bg-primary/10 text-primary font-medium'
                                                    : 'text-muted-foreground hover:bg-muted hover:text-foreground'
                                                }`}
                                        >
                                            <div className="flex items-center gap-3">
                                                <item.icon className="h-4 w-4" />
                                                <span>{item.label}</span>
                                            </div>
                                            {item.badge && item.badge > 0 && (
                                                <span className={`px-2 py-0.5 text-xs font-medium rounded-full text-white ${item.badgeColor || 'bg-primary'}`}>
                                                    {item.badge}
                                                </span>
                                            )}
                                        </Link>
                                    ))}

                                    <div className="pt-4 mt-4 border-t border-border">
                                        <button
                                            onClick={handleSignOut}
                                            className="flex items-center gap-3 px-3 py-2.5 rounded-lg text-red-500 hover:bg-red-500/10 transition-colors w-full"
                                        >
                                            <LogOut className="h-4 w-4" />
                                            <span>Çıkış Yap</span>
                                        </button>
                                    </div>
                                </nav>
                            </div>
                        </aside>

                        {/* Main Content */}
                        <div className="flex-1 min-w-0">
                            <div className="bg-card rounded-lg border border-border p-6">
                                <div className="flex items-center justify-between mb-6">
                                    <h1 className="text-2xl font-bold">Bildirimler</h1>
                                    {unreadNotifications > 0 && (
                                        <Button variant="outline" size="sm" onClick={markAllAsRead}>
                                            <Check className="h-4 w-4 mr-2" />
                                            Tümünü Okundu İşaretle
                                        </Button>
                                    )}
                                </div>

                                {notifications.length === 0 ? (
                                    <div className="text-center py-12">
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
                                                    className={`rounded-lg p-4 border transition-colors cursor-pointer ${notification.is_read
                                                            ? 'border-border bg-muted/30 opacity-70'
                                                            : 'border-primary/50 bg-primary/5'
                                                        }`}
                                                    onClick={() => !notification.is_read && markAsRead(notification.id)}
                                                >
                                                    <div className="flex gap-4">
                                                        <div className={`p-2 rounded-full shrink-0 ${notification.is_read ? 'bg-muted' : 'bg-primary/10'}`}>
                                                            <Icon className={`h-5 w-5 ${notification.is_read ? 'text-muted-foreground' : 'text-primary'}`} />
                                                        </div>
                                                        <div className="flex-1 min-w-0">
                                                            <div className="flex flex-col sm:flex-row sm:items-start sm:justify-between gap-1">
                                                                <h3 className="font-semibold">{notification.title}</h3>
                                                                <span className="text-xs text-muted-foreground shrink-0">
                                                                    {formatDate(notification.created_at)}
                                                                </span>
                                                            </div>
                                                            <p className="text-sm text-muted-foreground mt-1">
                                                                {notification.message}
                                                            </p>
                                                            {!notification.is_read && (
                                                                <span className="inline-block mt-2 text-xs text-primary font-medium">
                                                                    Okundu olarak işaretle →
                                                                </span>
                                                            )}
                                                        </div>
                                                    </div>
                                                </div>
                                            )
                                        })}
                                    </div>
                                )}
                            </div>
                        </div>
                    </div>
                </div>
            </main>
            <Footer />
        </div>
    )
}
