'use client'

import { useState, useEffect } from 'react'
import { createClient } from '@/lib/supabase/client'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import Link from 'next/link'
import { useRouter } from 'next/navigation'
import { ArrowLeft, Package, Clock, Truck, CheckCircle, XCircle } from 'lucide-react'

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
    const [orders, setOrders] = useState<Order[]>([])
    const [loading, setLoading] = useState(true)
    const [user, setUser] = useState<any>(null)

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
            }

            setLoading(false)
        }

        fetchData()
    }, [router])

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
            <div className="min-h-screen flex items-center justify-center">
                <p>Yükleniyor...</p>
            </div>
        )
    }

    return (
        <div className="min-h-screen py-12 px-4">
            <div className="max-w-4xl mx-auto">
                <div className="mb-8">
                    <Link
                        href="/hesabim"
                        className="inline-flex items-center text-sm text-muted-foreground hover:text-foreground"
                    >
                        <ArrowLeft className="mr-2 h-4 w-4" />
                        Hesabıma Dön
                    </Link>
                </div>

                <h1 className="text-3xl font-bold mb-8">📦 Siparişlerim</h1>

                {orders.length === 0 ? (
                    <div className="bg-card rounded-lg shadow p-8 text-center">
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
                    <div className="space-y-4">
                        {orders.map((order) => {
                            const status = statusConfig[order.status] || statusConfig.pending
                            const StatusIcon = status.icon

                            return (
                                <div
                                    key={order.id}
                                    className="bg-card rounded-lg shadow p-6 border border-border"
                                >
                                    <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
                                        <div>
                                            <div className="flex items-center gap-2 mb-2">
                                                <span className="font-bold text-lg">#{order.order_number}</span>
                                                <Badge className={`${status.color} text-white`}>
                                                    <StatusIcon className="h-3 w-3 mr-1" />
                                                    {status.label}
                                                </Badge>
                                            </div>
                                            <p className="text-sm text-muted-foreground">
                                                {formatDate(order.created_at)}
                                            </p>
                                        </div>
                                        <div className="text-right">
                                            <p className="text-2xl font-bold text-primary">
                                                {formatPrice(order.total)}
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
