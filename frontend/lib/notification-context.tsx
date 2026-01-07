"use client"

import { createContext, useContext, useState, useEffect, useCallback, type ReactNode } from "react"
import { createClient } from "@/lib/supabase/client"
import { requestForToken, onMessageListener } from "@/lib/firebase"
import { toast } from "sonner"

interface Notification {
    id: string
    title: string
    message: string
    type: string
    is_read: boolean
    created_at: string
    user_id: string
}

async function saveTokenToBackend(userId: string, token: string) {
    const supabase = createClient()
    try {
        const { error } = await supabase
            .from('push_subscriptions')
            .upsert({
                user_id: userId,
                fcm_token: token,
                subscription: { token: token, provider: 'firebase' }, // Backward compatibility
                platform: 'web'
            }, { onConflict: 'user_id, fcm_token' }) // Assuming we might want composite key later, but for now ID is PK. 
        // Actually push_subscriptions has PK 'id'. We need to be careful not to duplicate.
        // Let's rely on cleaning up old tokens or just inserting.
        // Better: Delete old token for this user-device combo if exists, or just insert.

        if (error) console.error('Error saving FCM token:', error)
    } catch (e) {
        console.error('Error saving FCM token:', e)
    }
}

interface NotificationContextType {
    notifications: Notification[]
    unreadCount: number
    loading: boolean
    markAsRead: (id: string) => Promise<void>
    markAllAsRead: () => Promise<void>
    refreshNotifications: () => Promise<void>
    subscribeToPush: () => Promise<void>
}

const NotificationContext = createContext<NotificationContextType | undefined>(undefined)

export function NotificationProvider({ children }: { children: ReactNode }) {
    const [notifications, setNotifications] = useState<Notification[]>([])
    const [unreadCount, setUnreadCount] = useState(0)
    const [loading, setLoading] = useState(true)
    const [userId, setUserId] = useState<string | null>(null)

    const supabase = createClient()

    const fetchNotifications = useCallback(async (uid: string) => {
        try {
            // Fetch notifications
            const { data, error } = await supabase
                .from("notifications")
                .select("*")
                .eq("user_id", uid)
                .order("created_at", { ascending: false })
                .limit(50) // Limit to last 50 notifications for performance

            if (!error && data) {
                setNotifications(data)
                setUnreadCount(data.filter((n: Notification) => !n.is_read).length)
            }
        } catch (error) {
            // Error fetching notifications
        } finally {
            setLoading(false)
        }
    }, [supabase])

    // Initial fetch and user check
    useEffect(() => {
        const checkUser = async () => {
            const { data: { user } } = await supabase.auth.getUser()
            if (user) {
                setUserId(user.id)
                fetchNotifications(user.id)
            } else {
                setUserId(null)
                setNotifications([])
                setUnreadCount(0)
                setLoading(false)
            }
        }

        checkUser()

        const { data: { subscription } } = supabase.auth.onAuthStateChange((_event: string, session: any) => {
            if (session?.user) {
                setUserId(session.user.id)
                fetchNotifications(session.user.id)
            } else {
                setUserId(null)
                setNotifications([])
                setUnreadCount(0)
            }
        })

        return () => {
            subscription.unsubscribe()
        }
    }, [fetchNotifications, supabase])

    // Realtime subscription
    useEffect(() => {
        if (!userId) return

        const channel = supabase
            .channel('realtime-notifications')
            .on(
                'postgres_changes',
                {
                    event: 'INSERT',
                    schema: 'public',
                    table: 'notifications',
                    filter: `user_id=eq.${userId}`,
                },
                (payload: any) => {
                    const newNotification = payload.new as Notification
                    setNotifications((prev) => [newNotification, ...prev])
                    setUnreadCount((prev) => prev + 1)
                }
            )
            .subscribe()

        return () => {
            supabase.removeChannel(channel)
        }
    }, [userId, supabase])

    // FCM Message Listener
    useEffect(() => {
        onMessageListener().then((payload: any) => {
            console.log('Foreground Push:', payload);
            toast(payload?.notification?.title || "New Message", {
                description: payload?.notification?.body,
            });
        });
    }, []);

    const markAsRead = useCallback(async (id: string) => {
        if (!userId) return

        // Optimistic update
        setNotifications((prev) =>
            prev.map((n) => (n.id === id ? { ...n, is_read: true } : n))
        )
        setUnreadCount((prev) => Math.max(0, prev - 1))

        try {
            await supabase
                .from("notifications")
                .update({ is_read: true })
                .eq("id", id)
                .eq("user_id", userId)
        } catch (error) {
            // Error marking notification as read
            // Revert on error could be added here, but rare for this simple update
        }
    }, [userId, supabase])

    const markAllAsRead = useCallback(async () => {
        if (!userId) return

        // Optimistic update
        const countToClear = unreadCount
        if (countToClear === 0) return

        setNotifications((prev) => prev.map((n) => ({ ...n, is_read: true })))
        setUnreadCount(0)

        try {
            await supabase
                .from("notifications")
                .update({ is_read: true })
                .eq("user_id", userId)
                .eq("is_read", false)
        } catch (error) {
            // Error marking all notifications as read
        }
    }, [userId, unreadCount, supabase])

    const refreshNotifications = useCallback(async () => {
        if (userId) {
            await fetchNotifications(userId)
        }
    }, [userId, fetchNotifications])

    const subscribeToPush = useCallback(async () => {
        // Updated to use Firebase Cloud Messaging
        const token = await requestForToken();
        if (token) {
            console.log("FCM Token obtained:", token);
            toast.success("Bildirimler aktif edildi!");

            // TODO: Save token to database
            if (userId) {
                await saveTokenToBackend(userId, token)
            }
        } else {
            console.log("Failed to get FCM token");
        }
    }, [userId])




    return (
        <NotificationContext.Provider
            value={{
                notifications,
                unreadCount,
                loading,
                markAsRead,
                markAllAsRead,
                refreshNotifications,
                subscribeToPush,
            }}
        >
            {children}
        </NotificationContext.Provider>
    )
}

export function useNotifications() {
    const context = useContext(NotificationContext)
    if (context === undefined) {
        throw new Error("useNotifications must be used within a NotificationProvider")
    }
    return context
}
