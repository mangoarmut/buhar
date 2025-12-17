import { createClient } from '@/lib/supabase/server'

export type NotificationType = 'info' | 'success' | 'warning' | 'error' | 'order'

interface CreateNotificationOptions {
    userId: string
    title: string
    message: string
    type?: NotificationType
}

export async function createNotification({
    userId,
    title,
    message,
    type = 'info',
}: CreateNotificationOptions): Promise<{ success: boolean; error?: string }> {
    try {
        const supabase = await createClient()

        const { error } = await supabase.from('notifications').insert({
            user_id: userId,
            title,
            message,
            type,
            is_read: false,
        })

        if (error) {
            console.error('Create notification error:', error)
            return { success: false, error: error.message }
        }

        return { success: true }
    } catch (error) {
        console.error('Create notification exception:', error)
        return { success: false, error: 'Failed to create notification' }
    }
}

export async function createOrderNotification(
    userId: string,
    orderNumber: string,
    status: string,
    shipmentInfo?: { carrier?: string; trackingNumber?: string }
): Promise<void> {
    let shippingDetails = ""
    if (status === "shipped" && shipmentInfo) {
        if (shipmentInfo.carrier && shipmentInfo.trackingNumber) {
            shippingDetails = ` ${shipmentInfo.carrier} ile gönderildi. Takip No: ${shipmentInfo.trackingNumber}`
        } else if (shipmentInfo.carrier) {
            shippingDetails = ` ${shipmentInfo.carrier} ile gönderildi.`
        }
    }

    const statusMessages: Record<string, { title: string; message: string }> = {
        pending: {
            title: 'Sipariş Alındı',
            message: `#${orderNumber} numaralı siparişiniz başarıyla alındı.`,
        },
        processing: {
            title: 'Sipariş Hazırlanıyor',
            message: `#${orderNumber} numaralı siparişiniz hazırlanıyor.`,
        },
        shipped: {
            title: 'Sipariş Kargoya Verildi',
            message: `#${orderNumber} numaralı siparişiniz kargoya verildi.${shippingDetails}`,
        },
        delivered: {
            title: 'Sipariş Teslim Edildi',
            message: `#${orderNumber} numaralı siparişiniz teslim edildi.`,
        },
        cancelled: {
            title: 'Sipariş İptal Edildi',
            message: `#${orderNumber} numaralı siparişiniz iptal edildi.`,
        },
    }

    const notification = statusMessages[status] || {
        title: 'Sipariş Güncellendi',
        message: `#${orderNumber} numaralı siparişiniz güncellendi.`,
    }

    await createNotification({
        userId,
        title: notification.title,
        message: notification.message,
        type: 'order',
    })
}

export async function markNotificationAsRead(notificationId: string): Promise<boolean> {
    try {
        const supabase = await createClient()

        const { error } = await supabase
            .from('notifications')
            .update({ is_read: true })
            .eq('id', notificationId)

        return !error
    } catch (error) {
        console.error('Mark notification as read error:', error)
        return false
    }
}

export async function markAllNotificationsAsRead(userId: string): Promise<boolean> {
    try {
        const supabase = await createClient()

        const { error } = await supabase
            .from('notifications')
            .update({ is_read: true })
            .eq('user_id', userId)
            .eq('is_read', false)

        return !error
    } catch (error) {
        console.error('Mark all notifications as read error:', error)
        return false
    }
}
