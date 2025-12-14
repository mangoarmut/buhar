"use client"

import { useEffect, useState, useMemo, useCallback, useRef } from "react"
import { Bell, CheckCheck, ExternalLink } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover"
import { createClient } from "@/lib/supabase/client"
import { cn } from "@/lib/utils"
import Link from "next/link"

interface Notification {
  id: string
  title: string
  message: string | null
  is_read: boolean
  type: string | null
  created_at: string
  user_id: string | null
}

export function NotificationsMenu() {
  const supabase = useMemo(() => createClient(), [])
  const [notifications, setNotifications] = useState<Notification[]>([])
  const [unreadCount, setUnreadCount] = useState(0)
  const [isOpen, setIsOpen] = useState(false)
  const [isLoading, setIsLoading] = useState(true)
  const [hasMounted, setHasMounted] = useState(false)
  const audioRef = useRef<HTMLAudioElement | null>(null)

  // Fetch notifications
  const fetchNotifications = useCallback(async () => {
    const { data, error } = await supabase
      .from("notifications")
      .select("*")
      .order("created_at", { ascending: false })
      .limit(10)

    if (!error && data) {
      setNotifications(data)
      setUnreadCount(data.filter((n) => !n.is_read).length)
    }
    setIsLoading(false)
  }, [supabase])

  // Play notification sound
  const playSound = useCallback(() => {
    if (audioRef.current) {
      audioRef.current.currentTime = 0
      audioRef.current.play().catch(() => {
        // Autoplay may be blocked by browser
      })
    }
  }, [])

  useEffect(() => {
    // Create audio element for notification sound
    audioRef.current = new Audio(
      "data:audio/wav;base64,UklGRnoGAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQoGAACBhYqFbF1fdJivrJBhNjVgodDbq2EcBj+a2teleRw0hNrNkl8dPZHOvIdKGUeYwq58OB1dqbGJXj5FfrKiZkQ5a7KlaEw6Z7GlZ008Z66hYU08Y62dXUw9YauZWUs+YamVVko/YKeSTkVBYqWQSkNDZKONR0JFZqGLRUJGZ6CKRD9JaqCJQj5La6CJQT1NbJ+JQD1ObaGKPztQb6OLPjtQb6SMPjpScKaMPTpTcqaNPDpTc6iPPDlVdaqQOjlWd6yRODhXeK2TODdZea+UNzdae7GVNjZbfLKXNTZcfbOYNDVefbSaNDRffrWbMzRgf7acMjRhgLedMTNigrifMDJjg7mgLzJkhLqhLjFlhbujLTBmhryiLDBnh72jKy9oiL6kKi5pisCmKS5qisGnKC1ri8KoJy1sjMOpJixsjMOqJixujcSqJStvjsWrJCpwj8arJCpwkMesIylxkMisIihykciuIShyk8muICd0k8qvICd0lMqwHyZ1lcuxHiV2lsyyHSV3l823HSR4mM63HCN5mc+4GyN6mtC5GiJ7m9G6GiJ8nNK7GSF9ndO8GB9+ntS9GB9/n9W9Fx6AoNa+Fh2BodijFByCotigEhqDotigEBqEo9ibDhiFpNiYDBaHpdiUCxWIptaNChOJp9aKCRKKqNaGCA+MqtaCBw6NqtZ+BgyOq9Z6BQuPrNZ2BAqQrNZyAwmRrdZuAgaTrtZqAQWTr9ZmAASTsNZjAQGVstZfAgCVs9VbAwCWtNVXBACXtdVTBQGXttVPBgKYt9VLBwKYuNRHCAOZudRDCQSaudRADAWavNQ8DgaavNQ4EAebvdQ0EgicvtQwFQmdv9QtFwqev9QpGgugwNQlHQyiw9MhIQ6ixdMdJBCjx9MZKBKkyNIVLBWly9IRMRioxdIOMximx9ILPRulxdIHQh2mxNIDRx6nw9H/Sx+owtH7UCGpwdH3VCOqv9HzWCWrvdHvXCerd9HrYCmscNHnZCutaNHjaCyvYNHfbC6wWNHbcTGxUNHXdTOyR9HTeTW0P8/PfTe2Nc/LgTq4LM7HhTy5I83DikC8GcvAlkO/Esm8mk29CsW2pk66ALGO7kqzAL2I+UiuALaI/0msALOFBkqtAK2CDE6wAKN/E1C0AJl8GVK5AJB4H1W+AIV0JVnEAHpwK13KAHBsL2TJAGVoNWnJAF1kOW7HAFNfPXTGAEtaPHvBAEFTQoLCADVOSYvEACRJUJXGABZFVaDHAAdCW6vJAPM9Xb3RA9c4Y87qAr83ZPQB",
    )
    audioRef.current.volume = 0.3

    // Mark as mounted
    setHasMounted(true)

    // Initial fetch
    fetchNotifications()

    // Set up realtime subscription
    const channel = supabase
      .channel("notifications-realtime")
      .on(
        "postgres_changes",
        {
          event: "INSERT",
          schema: "public",
          table: "notifications",
        },
        (payload) => {
          const newNotification = payload.new as Notification
          setNotifications((prev) => [newNotification, ...prev.slice(0, 9)])
          setUnreadCount((prev) => prev + 1)
          playSound()
        },
      )
      .on(
        "postgres_changes",
        {
          event: "UPDATE",
          schema: "public",
          table: "notifications",
        },
        (payload) => {
          const updatedNotification = payload.new as Notification
          setNotifications((prev) => prev.map((n) => (n.id === updatedNotification.id ? updatedNotification : n)))
          // Recalculate unread count
          setNotifications((prev) => {
            setUnreadCount(prev.filter((n) => !n.is_read).length)
            return prev
          })
        },
      )
      .subscribe()

    return () => {
      supabase.removeChannel(channel)
    }
  }, [supabase, fetchNotifications, playSound])

  // Mark single notification as read
  const markAsRead = async (notification: Notification) => {
    if (notification.is_read) return

    const { error } = await supabase.from("notifications").update({ is_read: true }).eq("id", notification.id)

    if (!error) {
      setNotifications((prev) => prev.map((n) => (n.id === notification.id ? { ...n, is_read: true } : n)))
      setUnreadCount((prev) => Math.max(0, prev - 1))
    }
  }

  // Mark all notifications as read
  const markAllAsRead = async () => {
    const unreadIds = notifications.filter((n) => !n.is_read).map((n) => n.id)
    if (unreadIds.length === 0) return

    const { error } = await supabase.from("notifications").update({ is_read: true }).in("id", unreadIds)

    if (!error) {
      setNotifications((prev) => prev.map((n) => ({ ...n, is_read: true })))
      setUnreadCount(0)
    }
  }

  // Format relative time
  const formatRelativeTime = (dateString: string) => {
    const date = new Date(dateString)
    const now = new Date()
    const diffInSeconds = Math.floor((now.getTime() - date.getTime()) / 1000)

    if (diffInSeconds < 60) return "Az önce"
    if (diffInSeconds < 3600) return `${Math.floor(diffInSeconds / 60)} dk önce`
    if (diffInSeconds < 86400) return `${Math.floor(diffInSeconds / 3600)} saat önce`
    if (diffInSeconds < 604800) return `${Math.floor(diffInSeconds / 86400)} gün önce`
    return date.toLocaleDateString("tr-TR")
  }

  // Get icon based on notification type
  const getTypeIcon = (type: string | null) => {
    switch (type) {
      case "order":
        return "🛒"
      case "stock":
        return "📦"
      case "customer":
        return "👤"
      case "payment":
        return "💳"
      default:
        return "📢"
    }
  }

  // Don't render on server to avoid hydration mismatch
  if (!hasMounted) {
    return (
      <Button variant="ghost" size="icon" className="relative">
        <Bell className="h-5 w-5" />
      </Button>
    )
  }

  return (
    <Popover open={isOpen} onOpenChange={setIsOpen}>
      <PopoverTrigger asChild>
        <Button variant="ghost" size="icon" className="relative">
          <Bell className="h-5 w-5" />
          {unreadCount > 0 && (
            <span className="absolute -right-0.5 -top-0.5 flex h-5 w-5 items-center justify-center rounded-full bg-destructive text-[10px] font-bold text-destructive-foreground animate-pulse">
              {unreadCount > 9 ? "9+" : unreadCount}
            </span>
          )}
        </Button>
      </PopoverTrigger>
      <PopoverContent align="end" className="w-80 p-0 sm:w-96">
        {/* Header */}
        <div className="flex items-center justify-between border-b border-border px-4 py-3">
          <h3 className="font-semibold">Bildirimler</h3>
          {unreadCount > 0 && (
            <Button
              variant="ghost"
              size="sm"
              className="h-auto gap-1 px-2 py-1 text-xs text-muted-foreground hover:text-foreground"
              onClick={markAllAsRead}
            >
              <CheckCheck className="h-3 w-3" />
              Tümünü Okundu İşaretle
            </Button>
          )}
        </div>

        {/* Notifications List */}
        <div className="max-h-[400px] overflow-y-auto">
          {isLoading ? (
            <div className="space-y-3 p-4">
              {[1, 2, 3].map((i) => (
                <div key={i} className="animate-pulse space-y-2">
                  <div className="h-4 w-3/4 rounded bg-muted" />
                  <div className="h-3 w-1/2 rounded bg-muted" />
                </div>
              ))}
            </div>
          ) : notifications.length === 0 ? (
            <div className="flex flex-col items-center justify-center py-12 text-center">
              <Bell className="mb-3 h-10 w-10 text-muted-foreground/50" />
              <p className="text-sm text-muted-foreground">Henüz bildirim yok</p>
            </div>
          ) : (
            <div className="divide-y divide-border">
              {notifications.map((notification) => (
                <button
                  key={notification.id}
                  onClick={() => markAsRead(notification)}
                  className={cn(
                    "flex w-full items-start gap-3 px-4 py-3 text-left transition-colors hover:bg-muted/50",
                    !notification.is_read && "bg-primary/5",
                  )}
                >
                  {/* Type Icon */}
                  <span className="mt-0.5 text-lg">{getTypeIcon(notification.type)}</span>

                  {/* Content */}
                  <div className="min-w-0 flex-1">
                    <p
                      className={cn(
                        "text-sm leading-tight",
                        !notification.is_read ? "font-semibold text-foreground" : "text-muted-foreground",
                      )}
                    >
                      {notification.title}
                    </p>
                    {notification.message && (
                      <p className="mt-0.5 line-clamp-2 text-xs text-muted-foreground">{notification.message}</p>
                    )}
                    <p className="mt-1 text-xs text-muted-foreground/70">
                      {formatRelativeTime(notification.created_at)}
                    </p>
                  </div>

                  {/* Unread Indicator */}
                  {!notification.is_read && <span className="mt-1.5 h-2 w-2 shrink-0 rounded-full bg-primary" />}
                </button>
              ))}
            </div>
          )}
        </div>

        {/* Footer */}
        {notifications.length > 0 && (
          <div className="border-t border-border p-2">
            <Link
              href="/dashboard/notifications"
              className="flex w-full items-center justify-center gap-2 rounded-md px-3 py-2 text-sm text-muted-foreground transition-colors hover:bg-muted hover:text-foreground"
              onClick={() => setIsOpen(false)}
            >
              Tüm Bildirimleri Gör
              <ExternalLink className="h-3 w-3" />
            </Link>
          </div>
        )}
      </PopoverContent>
    </Popover>
  )
}
