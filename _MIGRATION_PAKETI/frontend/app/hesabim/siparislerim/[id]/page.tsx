'use client'

import { useState, useEffect, use } from 'react'
import { createClient } from '@/lib/supabase/client'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import Link from 'next/link'
import { useRouter } from 'next/navigation'
import { Header } from '@/components/header'
import { Footer } from '@/components/footer'
import {
    Package,
    Clock,
    Truck,
    CheckCircle,
    XCircle,
    ArrowLeft,
    MapPin,
    Phone,
    Mail,
    CreditCard,
    Calendar,
    Star
} from 'lucide-react'

interface Order {
    id: string
    order_number: string
    status: string
    total: number
    subtotal: number
    shipping_cost: number
    door_fee: number
    payment_method: string
    customer_name: string
    customer_email: string
    customer_phone: string
    shipping_address: {
        address: string
        city: string
        district: string
        postal_code: string
    }
    notes: string | null
    created_at: string
}

interface OrderItem {
    id: string
    product_id: string
    product_name: string
    variant_name: string | null
    quantity: number
    price: number
    total: number
}

const statusConfig: Record<string, { label: string; color: string; icon: any }> = {
    pending: { label: 'Beklemede', color: 'bg-yellow-500', icon: Clock },
    processing: { label: 'Hazırlanıyor', color: 'bg-blue-500', icon: Package },
    shipped: { label: 'Kargoda', color: 'bg-purple-500', icon: Truck },
    delivered: { label: 'Teslim Edildi', color: 'bg-green-500', icon: CheckCircle },
    cancelled: { label: 'İptal Edildi', color: 'bg-red-500', icon: XCircle },
}

const paymentLabels: Record<string, string> = {
    transfer: 'Havale/EFT',
    cod: 'Kapıda Ödeme',
    credit_card: 'Kredi Kartı',
}

export default function SiparisDetayPage({ params }: { params: Promise<{ id: string }> }) {
    const { id } = use(params)
    const router = useRouter()
    const [order, setOrder] = useState<Order | null>(null)
    const [items, setItems] = useState<OrderItem[]>([])
    const [loading, setLoading] = useState(true)

    useEffect(() => {
        const supabase = createClient()

        const fetchOrder = async () => {
            const { data: { user } } = await supabase.auth.getUser()

            if (!user) {
                router.push('/giris')
                return
            }

            // Fetch order
            const { data: orderData, error: orderError } = await supabase
                .from('orders')
                .select('*')
                .eq('id', id)
                .eq('customer_email', user.email)
                .single()

            if (orderError || !orderData) {
                router.push('/hesabim/siparislerim')
                return
            }

            setOrder(orderData)

            // Fetch order items
            const { data: itemsData } = await supabase
                .from('order_items')
                .select('*')
                .eq('order_id', id)

            setItems(itemsData || [])
            setLoading(false)
        }

        fetchOrder()
    }, [id, router])

    const formatDate = (dateString: string) => {
        return new Date(dateString).toLocaleDateString('tr-TR', {
            day: 'numeric',
            month: 'long',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
        })
    }

    const formatPrice = (price: number | null | undefined) => {
        const safePrice = typeof price === 'number' && !isNaN(price) ? price : 0
        return new Intl.NumberFormat('tr-TR', {
            style: 'currency',
            currency: 'TRY',
        }).format(safePrice)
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

    if (!order) {
        return null
    }

    const status = statusConfig[order.status] || statusConfig.pending
    const StatusIcon = status.icon

    return (
        <div className="flex min-h-screen flex-col">
            <Header />
            <main className="flex-1">
                <div className="container mx-auto px-4 py-8">
                    {/* Breadcrumb & Back */}
                    <div className="flex items-center gap-4 mb-6">
                        <Button variant="ghost" size="sm" asChild>
                            <Link href="/hesabim/siparislerim">
                                <ArrowLeft className="h-4 w-4 mr-1" />
                                Siparişlerime Dön
                            </Link>
                        </Button>
                    </div>

                    {/* Order Header */}
                    <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4 mb-8">
                        <div>
                            <h1 className="text-2xl font-bold">Sipariş #{order.order_number}</h1>
                            <p className="text-muted-foreground flex items-center gap-2 mt-1">
                                <Calendar className="h-4 w-4" />
                                {formatDate(order.created_at)}
                            </p>
                        </div>
                        <Badge className={`${status.color} text-white text-base px-4 py-2`}>
                            <StatusIcon className="h-4 w-4 mr-2" />
                            {status.label}
                        </Badge>
                    </div>

                    {/* Order Timeline */}
                    {!['cancelled', 'refunded'].includes(order.status) ? (
                        <div className="mb-8">
                            <Card>
                                <CardContent className="p-6">
                                    <div className="relative flex flex-col md:flex-row justify-between items-start md:items-center w-full">
                                        {/* Progress Bar Background */}
                                        <div className="absolute left-4 top-4 bottom-4 w-0.5 bg-gray-200 md:left-0 md:top-1/2 md:right-0 md:w-full md:h-0.5 md:bottom-auto -z-10" />

                                        {[
                                            { label: 'Sipariş Alındı', statuses: ['pending', 'confirmed', 'processing', 'shipped', 'delivered', 'completed'] },
                                            { label: 'Hazırlanıyor', statuses: ['processing', 'shipped', 'delivered', 'completed'] },
                                            { label: 'Kargoya Verildi', statuses: ['shipped', 'delivered', 'completed'] },
                                            { label: 'Teslim Edildi', statuses: ['delivered', 'completed'] },
                                        ].map((step, index) => {
                                            const isCompleted = step.statuses.includes(order.status)
                                            const isCurrent = order.status === step.statuses[0] && (index === 0 ? ['pending', 'confirmed'].includes(order.status) : true)

                                            return (
                                                <div key={index} className="relative flex md:flex-col items-center gap-4 md:gap-2 w-full md:w-auto p-2 bg-background md:bg-transparent">
                                                    <div className={`w-8 h-8 rounded-full flex items-center justify-center border-2 transition-colors ${isCompleted ? 'bg-primary border-primary text-primary-foreground' : 'bg-background border-muted-foreground/30 text-muted-foreground'
                                                        }`}>
                                                        {isCompleted ? <CheckCircle className="w-5 h-5" /> : <span className="text-xs font-semibold">{index + 1}</span>}
                                                    </div>
                                                    <span className={`text-sm font-medium ${isCompleted ? 'text-primary' : 'text-muted-foreground'}`}>
                                                        {step.label}
                                                    </span>
                                                </div>
                                            )
                                        })}
                                    </div>
                                </CardContent>
                            </Card>
                        </div>
                    ) : (
                        <div className="mb-8 p-4 rounded-lg bg-red-50 border border-red-200 text-red-700 flex items-center gap-3">
                            <XCircle className="h-5 w-5" />
                            <p className="font-medium">
                                Bu sipariş {order.status === 'cancelled' ? 'iptal edildi' : 'iade edildi'}.
                            </p>
                        </div>
                    )}

                    {/* Review CTA Banner for Delivered Orders */}
                    {order.status === 'delivered' && (
                        <div className="mb-6 rounded-lg bg-gradient-to-r from-yellow-500/20 to-orange-500/20 border border-yellow-500/30 p-4">
                            <div className="flex flex-col sm:flex-row items-start sm:items-center gap-4">
                                <div className="flex items-center gap-3">
                                    <div className="h-12 w-12 rounded-full bg-yellow-500/20 flex items-center justify-center">
                                        <Star className="h-6 w-6 fill-yellow-500 text-yellow-500" />
                                    </div>
                                    <div>
                                        <h3 className="font-semibold text-foreground">Deneyiminizi Paylaşın!</h3>
                                        <p className="text-sm text-muted-foreground">
                                            Aldığınız ürünleri değerlendirerek diğer müşterilere yardımcı olun.
                                        </p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    )}

                    <div className="grid gap-6 lg:grid-cols-3">
                        {/* Order Items */}
                        <div className="lg:col-span-2 space-y-6">
                            <Card>
                                <CardHeader>
                                    <CardTitle>Sipariş Detayları</CardTitle>
                                </CardHeader>
                                <CardContent>
                                    <div className="divide-y divide-border">
                                        {items.map((item) => (
                                            <div key={item.id} className="py-4">
                                                <div className="flex justify-between items-center">
                                                    <div>
                                                        <Link
                                                            href={`/urun/${item.product_id}`}
                                                            className="font-medium hover:text-primary transition-colors"
                                                        >
                                                            {item.product_name}
                                                        </Link>
                                                        {item.variant_name && (
                                                            <p className="text-sm text-muted-foreground">{item.variant_name}</p>
                                                        )}
                                                        <p className="text-sm text-muted-foreground">
                                                            {item.quantity} adet × {formatPrice(item.price)}
                                                        </p>
                                                    </div>
                                                    <p className="font-semibold">{formatPrice(item.total)}</p>
                                                </div>
                                                {/* Review Button - show for delivered orders */}
                                                {order.status === 'delivered' && item.product_id && (
                                                    <div className="mt-3">
                                                        <Button
                                                            variant="outline"
                                                            size="sm"
                                                            asChild
                                                            className="border-yellow-500 text-yellow-600 hover:bg-yellow-50 dark:hover:bg-yellow-950"
                                                        >
                                                            <Link href={`/urun/${item.product_id}#reviews`}>
                                                                <Star className="h-4 w-4 mr-1 fill-yellow-500 text-yellow-500" />
                                                                Değerlendirme Yap
                                                            </Link>
                                                        </Button>
                                                    </div>
                                                )}
                                            </div>
                                        ))}
                                    </div>

                                    <Separator className="my-4" />

                                    {/* Totals */}
                                    <div className="space-y-2">
                                        <div className="flex justify-between text-sm">
                                            <span className="text-muted-foreground">Ara Toplam</span>
                                            <span>{formatPrice(order.subtotal)}</span>
                                        </div>
                                        <div className="flex justify-between text-sm">
                                            <span className="text-muted-foreground">Kargo</span>
                                            <span>{order.shipping_cost > 0 ? formatPrice(order.shipping_cost) : 'Ücretsiz'}</span>
                                        </div>
                                        {order.door_fee > 0 && (
                                            <div className="flex justify-between text-sm">
                                                <span className="text-muted-foreground">Kapıda Ödeme Ücreti</span>
                                                <span>{formatPrice(order.door_fee)}</span>
                                            </div>
                                        )}
                                        <Separator className="my-2" />
                                        <div className="flex justify-between text-lg font-bold">
                                            <span>Toplam</span>
                                            <span className="text-primary">{formatPrice(order.total)}</span>
                                        </div>
                                    </div>
                                </CardContent>
                            </Card>

                            {/* Notes */}
                            {order.notes && (
                                <Card>
                                    <CardHeader>
                                        <CardTitle>Sipariş Notu</CardTitle>
                                    </CardHeader>
                                    <CardContent>
                                        <p className="text-muted-foreground">{order.notes}</p>
                                    </CardContent>
                                </Card>
                            )}
                        </div>

                        {/* Sidebar */}
                        <div className="space-y-6">
                            {/* Shipping Address */}
                            <Card>
                                <CardHeader>
                                    <CardTitle className="flex items-center gap-2">
                                        <MapPin className="h-4 w-4" />
                                        Teslimat Adresi
                                    </CardTitle>
                                </CardHeader>
                                <CardContent className="space-y-2">
                                    <p className="font-medium">{order.customer_name}</p>
                                    <p className="text-sm text-muted-foreground">
                                        {order.shipping_address?.address}
                                    </p>
                                    <p className="text-sm text-muted-foreground">
                                        {order.shipping_address?.district}, {order.shipping_address?.city}
                                    </p>
                                    {order.shipping_address?.postal_code && (
                                        <p className="text-sm text-muted-foreground">
                                            {order.shipping_address.postal_code}
                                        </p>
                                    )}
                                </CardContent>
                            </Card>

                            {/* Contact Info */}
                            <Card>
                                <CardHeader>
                                    <CardTitle>İletişim Bilgileri</CardTitle>
                                </CardHeader>
                                <CardContent className="space-y-3">
                                    <div className="flex items-center gap-2 text-sm">
                                        <Phone className="h-4 w-4 text-muted-foreground" />
                                        <span>{order.customer_phone}</span>
                                    </div>
                                    <div className="flex items-center gap-2 text-sm">
                                        <Mail className="h-4 w-4 text-muted-foreground" />
                                        <span>{order.customer_email}</span>
                                    </div>
                                </CardContent>
                            </Card>

                            {/* Payment Method */}
                            <Card>
                                <CardHeader>
                                    <CardTitle className="flex items-center gap-2">
                                        <CreditCard className="h-4 w-4" />
                                        Ödeme Yöntemi
                                    </CardTitle>
                                </CardHeader>
                                <CardContent>
                                    <p className="font-medium">
                                        {paymentLabels[order.payment_method] || order.payment_method}
                                    </p>
                                </CardContent>
                            </Card>
                        </div>
                    </div>
                </div>
            </main>
            <Footer />
        </div>
    )
}
