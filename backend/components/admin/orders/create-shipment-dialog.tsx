"use client"

import { useState } from "react"
import { useRouter } from "next/navigation"
import { Button } from "@/components/ui/button"
import {
    Dialog,
    DialogContent,
    DialogDescription,
    DialogFooter,
    DialogHeader,
    DialogTitle,
    DialogTrigger,
} from "@/components/ui/dialog"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { createClient } from "@/lib/supabase/client"
import { toast } from "sonner"
import { Truck } from "lucide-react"

interface CreateShipmentDialogProps {
    orderId: string
    orderNumber: string
    onSuccess?: () => void
    children?: React.ReactNode
}

const CARRIERS = [
    "Yurtiçi Kargo",
    "Aras Kargo",
    "MNG Kargo",
    "PTT Kargo",
    "Sürat Kargo",
    "UPS Kargo",
    "Hepsijet",
    "Trendyol Express",
    "Diğer"
]

export function CreateShipmentDialog({ orderId, orderNumber, onSuccess, children }: CreateShipmentDialogProps) {
    const router = useRouter()
    const [open, setOpen] = useState(false)
    const [loading, setLoading] = useState(false)
    const [carrier, setCarrier] = useState("")
    const [trackingNumber, setTrackingNumber] = useState("")
    const [customCarrier, setCustomCarrier] = useState("")

    const handleSubmit = async (e: React.FormEvent) => {
        e.preventDefault()
        setLoading(true)

        const selectedCarrier = carrier === "Diğer" ? customCarrier : carrier

        if (!selectedCarrier || !trackingNumber) {
            toast.error("Lütfen tüm alanları doldurun")
            setLoading(false)
            return
        }

        try {
            const supabase = createClient()

            // 1. Create Shipment
            const { error: shipmentError } = await supabase.from("shipments").insert({
                order_id: orderId,
                carrier: selectedCarrier,
                tracking_number: trackingNumber,
                status: "shipped", // Initially shipped
                shipped_at: new Date().toISOString(),
            })

            if (shipmentError) throw shipmentError

            // 2. Update Order Status to Shipped
            // Note: This trigger logic in orders-table-client (handleStatusChange) sends notification
            // BUT we are updating directly here. 
            // To ensure notification sends WITH tracking info, we might need to rely on the client logic
            // OR send notification manually here. 
            // Since orders-table-client listens to UI changes, updating DB here won't trigger that client function.
            // So we must update order status here AND send notification manually (or reuse the logic if possible).

            const { data: order, error: orderError } = await supabase
                .from("orders")
                .update({ status: "shipped" })
                .eq("id", orderId)
                .select("user_id, order_number")
                .single()

            if (orderError) throw orderError

            // 3. Send Notification
            if (order?.user_id) {
                const message = `#${orderNumber} numaralı siparişiniz kargoya verildi. ${selectedCarrier} ile gönderildi. Takip No: ${trackingNumber}`

                await supabase.from("notifications").insert({
                    user_id: order.user_id,
                    title: "🚚 Kargoya Verildi",
                    message: message,
                    type: "order",
                    is_read: false
                })
            }

            toast.success("Kargo bilgisi eklendi ve sipariş güncellendi")
            setOpen(false)
            router.refresh()
            if (onSuccess) onSuccess()

        } catch (error: any) {
            console.error(error)
            toast.error("Kargo eklenirken hata: " + error.message)
        } finally {
            setLoading(false)
        }
    }

    return (
        <Dialog open={open} onOpenChange={setOpen}>
            <DialogTrigger asChild>
                {children || (
                    <Button variant="outline" size="sm">
                        <Truck className="mr-2 h-4 w-4" />
                        Kargo Gir
                    </Button>
                )}
            </DialogTrigger>
            <DialogContent className="sm:max-w-[425px]">
                <DialogHeader>
                    <DialogTitle>Kargo Bilgisi Gir</DialogTitle>
                    <DialogDescription>
                        #{orderNumber} numaralı sipariş için kargo takibi ekleyin.
                        Sipariş durumu otomatik olarak "Kargoya Verildi" yapılacak.
                    </DialogDescription>
                </DialogHeader>
                <form onSubmit={handleSubmit} className="grid gap-4 py-4">
                    <div className="grid gap-2">
                        <Label htmlFor="carrier">Kargo Firması</Label>
                        <Select value={carrier} onValueChange={setCarrier}>
                            <SelectTrigger>
                                <SelectValue placeholder="Firma seçin" />
                            </SelectTrigger>
                            <SelectContent>
                                {CARRIERS.map((c) => (
                                    <SelectItem key={c} value={c}>
                                        {c}
                                    </SelectItem>
                                ))}
                            </SelectContent>
                        </Select>
                    </div>

                    {carrier === "Diğer" && (
                        <div className="grid gap-2">
                            <Label htmlFor="customCarrier">Firma Adı</Label>
                            <Input
                                id="customCarrier"
                                value={customCarrier}
                                onChange={(e) => setCustomCarrier(e.target.value)}
                                placeholder="Örn: Aras Kargo"
                            />
                        </div>
                    )}

                    <div className="grid gap-2">
                        <Label htmlFor="tracking">Takip Numarası</Label>
                        <Input
                            id="tracking"
                            value={trackingNumber}
                            onChange={(e) => setTrackingNumber(e.target.value)}
                            placeholder="Takip kodunu girin"
                        />
                    </div>

                    <DialogFooter>
                        <Button type="button" variant="outline" onClick={() => setOpen(false)}>
                            İptal
                        </Button>
                        <Button type="submit" disabled={loading}>
                            {loading ? "Kaydediliyor..." : "Kaydet ve Bildir"}
                        </Button>
                    </DialogFooter>
                </form>
            </DialogContent>
        </Dialog>
    )
}
