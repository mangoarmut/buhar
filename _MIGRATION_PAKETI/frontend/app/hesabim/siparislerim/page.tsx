'use client'

import { useState, useEffect } from 'react'
import { createClient } from '@/lib/supabase/client'
import { signOut } from '@/lib/auth'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import Link from 'next/link'
import { useRouter, usePathname } from 'next/navigation'
import { Header } from '@/components/header'
import { Footer } from '@/components/footer'
import {
    Package,
    Clock,
    Truck,
    CheckCircle,
    XCircle,
    User as UserIcon,
    Bell,
    LogOut,
    Menu,
    X,
    Eye
} from 'lucide-react'
import { AccountSidebar } from '@/components/account-sidebar'

interface Order {
    id: string
    order_number: string
    status: string
    total: number
    created_at: string
    customer_name: string
    items: any[]
}

const statusConfig: Record<string, { label: string; color: string; icon: any }> = {
    pending: { label: 'Beklemede', color: 'bg-yellow-500', icon: Clock },
    processing: { label: 'Hazırlanıyor', color: 'bg-blue-500', icon: Package },
    shipped: { label: 'Kargoda', color: 'bg-purple-500', icon: Truck },
    delivered: { label: 'Teslim Edildi', color: 'bg-green-500', icon: CheckCircle },
    cancelled: { label: 'İptal Edildi', color: 'bg-red-500', icon: XCircle },
}

export default function SiparislerimPage() {
    const router = useRouter()
    const pathname = usePathname()
    const [orders, setOrders] = useState<Order[]>([])
    const [loading, setLoading] = useState(true)
    const [user, setUser] = useState<any>(null)
    const [orderCount, setOrderCount] = useState(0)
    const [unreadNotifications, setUnreadNotifications] = useState(0)
    const [unreadMessages, setUnreadMessages] = useState(0)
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

            // Fetch orders for this user
            const { data: orders, error } = await supabase
                .from('orders')
                .select('*')
                .eq('customer_email', user.email)
                .order('created_at', { ascending: false })

            if (!error && orders) {
                setOrders(orders)
                setOrderCount(orders.length)
            }

            // Fetch unread notifications count
            const { count: notifCount } = await supabase
                .from('notifications')
                .select('*', { count: 'exact', head: true })
                .eq('user_id', user.id)
                .eq('is_read', false)

            setUnreadNotifications(notifCount || 0)

            // Fetch unread messages count
            const { count: msgCount } = await supabase
                .from('contact_messages')
                .select('*', { count: 'exact', head: true })
                .eq('user_id', user.id)
                .eq('is_read_by_user', false)

            setUnreadMessages(msgCount || 0)

            setLoading(false)
        }

        fetchData()

        // Realtime subscription for orders
        const channel = supabase
            .channel('realtime-orders')
            .on(
                'postgres_changes',
                {
                    event: 'UPDATE',
                    schema: 'public',
                    table: 'orders',
                    filter: user ? `customer_email=eq.${user.email}` : undefined,
                },
                (payload: any) => {
                    setOrders((prevOrders) =>
                        prevOrders.map((order) =>
                            order.id === payload.new.id ? { ...order, ...payload.new } : order
                        )
                    )
                }
            )
            .subscribe()

        return () => {
            supabase.removeChannel(channel)
        }
    }, [router])

    const handleSignOut = async () => {
        await signOut()
        router.push('/')
    }

    const formatDate = (dateString: string) => {
        return new Date(dateString).toLocaleDateString('tr-TR', {
            day: 'numeric',
            month: 'long',
            year: 'numeric',
        })
    }

    const formatPrice = (price: number) => {
        return new Intl.NumberFormat('tr-TR', {
            style: 'currency',
            currency: 'TRY',
        }).format(price)
    }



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
                        <span className="text-foreground">Siparişlerim</span>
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
                        <AccountSidebar
                            user={user}
                            orderCount={orderCount}
                            unreadNotifications={unreadNotifications}
                            unreadMessages={unreadMessages}
                            sidebarOpen={sidebarOpen}
                            setSidebarOpen={setSidebarOpen}
                            onSignOut={handleSignOut}
                        />

                        {/* Main Content */}
                        <div className="flex-1 min-w-0">
                            <div className="bg-card rounded-lg border border-border p-6">
                                <h1 className="text-2xl font-bold mb-6">Siparişlerim</h1>

                                {orders.length === 0 ? (
                                    <div className="text-center py-12">
                                        <Package className="h-16 w-16 mx-auto text-muted-foreground mb-4" />
                                        <h2 className="text-xl font-semibold mb-2">Henüz sipariş yok</h2>
                                        <p className="text-muted-foreground mb-4">
                                            İlk siparişinizi vermek için ürünlerimize göz atın.
                                        </p>
                                        <Button asChild>
                                            <Link href="/urunler">Ürünlere Git</Link>
                                        </Button>
                                    </div>
                                ) : (
                                    <>
                                        {/* Desktop Table */}
                                        <div className="hidden md:block overflow-x-auto">
                                            <table className="w-full">
                                                <thead>
                                                    <tr className="border-b border-border">
                                                        <th className="text-left py-3 px-4 font-medium text-muted-foreground">Sipariş</th>
                                                        <th className="text-left py-3 px-4 font-medium text-muted-foreground">Tarih</th>
                                                        <th className="text-left py-3 px-4 font-medium text-muted-foreground">Durum</th>
                                                        <th className="text-left py-3 px-4 font-medium text-muted-foreground">Toplam</th>
                                                        <th className="text-right py-3 px-4 font-medium text-muted-foreground">İşlem</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    {orders.map((order) => {
                                                        const status = statusConfig[order.status] || statusConfig.pending
                                                        const StatusIcon = status.icon

                                                        return (
                                                            <tr key={order.id} className="border-b border-border hover:bg-muted/50">
                                                                <td className="py-4 px-4">
                                                                    <span className="font-semibold text-primary">#{order.order_number}</span>
                                                                </td>
                                                                <td className="py-4 px-4 text-muted-foreground">
                                                                    {formatDate(order.created_at)}
                                                                </td>
                                                                <td className="py-4 px-4">
                                                                    <Badge className={`${status.color} text-white`}>
                                                                        <StatusIcon className="h-3 w-3 mr-1" />
                                                                        {status.label}
                                                                    </Badge>
                                                                </td>
                                                                <td className="py-4 px-4 font-semibold">
                                                                    {formatPrice(order.total)}
                                                                </td>
                                                                <td className="py-4 px-4 text-right">
                                                                    <Button variant="outline" size="sm" asChild>
                                                                        <Link href={`/hesabim/siparislerim/${order.id}`}>
                                                                            <Eye className="h-4 w-4 mr-1" />
                                                                            Görüntüle
                                                                        </Link>
                                                                    </Button>
                                                                </td>
                                                            </tr>
                                                        )
                                                    })}
                                                </tbody>
                                            </table>
                                        </div>

                                        {/* Mobile Cards */}
                                        <div className="md:hidden space-y-4">
                                            {orders.map((order) => {
                                                const status = statusConfig[order.status] || statusConfig.pending
                                                const StatusIcon = status.icon

                                                return (
                                                    <div
                                                        key={order.id}
                                                        className="bg-muted/30 rounded-lg p-4"
                                                    >
                                                        <div className="flex items-center justify-between mb-3">
                                                            <span className="font-bold text-primary">#{order.order_number}</span>
                                                            <Badge className={`${status.color} text-white`}>
                                                                <StatusIcon className="h-3 w-3 mr-1" />
                                                                {status.label}
                                                            </Badge>
                                                        </div>
                                                        <div className="flex items-center justify-between text-sm">
                                                            <span className="text-muted-foreground">{formatDate(order.created_at)}</span>
                                                            <span className="font-semibold">{formatPrice(order.total)}</span>
                                                        </div>
                                                        <Button variant="outline" size="sm" className="w-full mt-3" asChild>
                                                            <Link href={`/hesabim/siparislerim/${order.id}`}>
                                                                <Eye className="h-4 w-4 mr-1" />
                                                                Görüntüle
                                                            </Link>
                                                        </Button>
                                                    </div>
                                                )
                                            })}
                                        </div>
                                    </>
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
