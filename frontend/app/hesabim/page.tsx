'use client'

import { useState, useEffect } from 'react'
import { createClient } from '@/lib/supabase/client'
import { signOut } from '@/lib/auth'
import { Button } from '@/components/ui/button'
import { useRouter, usePathname } from 'next/navigation'
import Link from 'next/link'
import type { User } from '@supabase/supabase-js'
import { Header } from '@/components/header'
import { Footer } from '@/components/footer'
import {
    User as UserIcon,
    Package,
    Bell,
    MapPin,
    Settings,
    LogOut,
    ChevronRight,
    Menu,
    X
} from 'lucide-react'

export default function HesabimPage() {
    const router = useRouter()
    const pathname = usePathname()
    const [user, setUser] = useState<User | null>(null)
    const [loading, setLoading] = useState(true)
    const [orderCount, setOrderCount] = useState(0)
    const [unreadNotifications, setUnreadNotifications] = useState(0)
    const [sidebarOpen, setSidebarOpen] = useState(false)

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

    if (!user) {
        return null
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
                        <span className="text-foreground">Hesabım</span>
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
                                            {user.user_metadata?.full_name?.[0]?.toUpperCase() || user.email?.[0]?.toUpperCase()}
                                        </span>
                                    </div>
                                    <div className="min-w-0">
                                        <p className="font-semibold truncate">
                                            {user.user_metadata?.full_name || 'Kullanıcı'}
                                        </p>
                                        <p className="text-xs text-muted-foreground truncate">{user.email}</p>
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
                                <h1 className="text-2xl font-bold mb-6">Dashboard</h1>

                                {/* Stats Grid */}
                                <div className="grid sm:grid-cols-2 lg:grid-cols-3 gap-4 mb-8">
                                    <div className="bg-muted/50 rounded-lg p-4">
                                        <div className="flex items-center gap-3">
                                            <div className="p-2 bg-primary/10 rounded-lg">
                                                <Package className="h-5 w-5 text-primary" />
                                            </div>
                                            <div>
                                                <p className="text-2xl font-bold">{orderCount}</p>
                                                <p className="text-sm text-muted-foreground">Toplam Sipariş</p>
                                            </div>
                                        </div>
                                    </div>

                                    <div className="bg-muted/50 rounded-lg p-4">
                                        <div className="flex items-center gap-3">
                                            <div className="p-2 bg-red-500/10 rounded-lg">
                                                <Bell className="h-5 w-5 text-red-500" />
                                            </div>
                                            <div>
                                                <p className="text-2xl font-bold">{unreadNotifications}</p>
                                                <p className="text-sm text-muted-foreground">Okunmamış Bildirim</p>
                                            </div>
                                        </div>
                                    </div>

                                    <div className="bg-muted/50 rounded-lg p-4">
                                        <div className="flex items-center gap-3">
                                            <div className="p-2 bg-green-500/10 rounded-lg">
                                                <UserIcon className="h-5 w-5 text-green-500" />
                                            </div>
                                            <div>
                                                <p className="text-sm font-medium truncate">
                                                    {user.app_metadata?.provider === 'google' ? 'Google' : 'Email'}
                                                </p>
                                                <p className="text-sm text-muted-foreground">Giriş Yöntemi</p>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                {/* Quick Links */}
                                <h2 className="text-lg font-semibold mb-4">Hızlı İşlemler</h2>
                                <div className="grid sm:grid-cols-2 gap-4">
                                    <Link
                                        href="/hesabim/siparislerim"
                                        className="flex items-center justify-between p-4 rounded-lg border border-border hover:border-primary/50 hover:bg-primary/5 transition-colors"
                                    >
                                        <div className="flex items-center gap-3">
                                            <Package className="h-5 w-5 text-primary" />
                                            <span className="font-medium">Siparişlerimi Görüntüle</span>
                                        </div>
                                        <ChevronRight className="h-4 w-4 text-muted-foreground" />
                                    </Link>

                                    <Link
                                        href="/hesabim/bildirimler"
                                        className="flex items-center justify-between p-4 rounded-lg border border-border hover:border-primary/50 hover:bg-primary/5 transition-colors"
                                    >
                                        <div className="flex items-center gap-3">
                                            <Bell className="h-5 w-5 text-primary" />
                                            <span className="font-medium">Bildirimlerimi Gör</span>
                                        </div>
                                        <ChevronRight className="h-4 w-4 text-muted-foreground" />
                                    </Link>

                                    <Link
                                        href="/urunler"
                                        className="flex items-center justify-between p-4 rounded-lg border border-border hover:border-primary/50 hover:bg-primary/5 transition-colors"
                                    >
                                        <div className="flex items-center gap-3">
                                            <span className="text-xl">🛒</span>
                                            <span className="font-medium">Alışverişe Devam Et</span>
                                        </div>
                                        <ChevronRight className="h-4 w-4 text-muted-foreground" />
                                    </Link>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
            <Footer />
        </div>
    )
}
