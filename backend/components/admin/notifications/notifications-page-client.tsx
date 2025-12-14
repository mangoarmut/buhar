"use client"

import { useState, useMemo, useEffect } from "react"
import { Bell, CheckCheck, Trash2 } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { createClient } from "@/lib/supabase/client"
import { cn } from "@/lib/utils"

interface Notification {
  id: string
  title: string
  message: string | null
  is_read: boolean
  type: string | null
  created_at: string
  user_id: string | null
}

interface Props {
  initialNotifications: Notification[]
}

export function NotificationsPageClient({ initialNotifications }: Props) {
  const supabase = useMemo(() => createClient(), [])
  const [notifications, setNotifications] = useState<Notification[]>(initialNotifications)
  const [filter, setFilter] = useState<"all" | "unread" | "read">("all")

  // Realtime subscription
  useEffect(() => {
    const channel = supabase
      .channel("notifications-page-realtime")
      .on("postgres_changes", { event: "*", schema: "public", table: "notifications" }, (payload) => {
        if (payload.eventType === "INSERT") {
          setNotifications((prev) => [payload.new as Notification, ...prev])
        } else if (payload.eventType === "UPDATE") {
          setNotifications((prev) => prev.map((n) => (n.id === payload.new.id ? (payload.new as Notification) : n)))
        } else if (payload.eventType === "DELETE") {
          setNotifications((prev) => prev.filter((n) => n.id !== payload.old.id))
        }
      })
      .subscribe()

    return () => {
      supabase.removeChannel(channel)
    }
  }, [supabase])

  const filteredNotifications = notifications.filter((n) => {
    if (filter === "unread") return !n.is_read
    if (filter === "read") return n.is_read
    return true
  })

  const unreadCount = notifications.filter((n) => !n.is_read).length

  const markAsRead = async (id: string) => {
    const { error } = await supabase.from("notifications").update({ is_read: true }).eq("id", id)
    if (!error) {
      setNotifications((prev) => prev.map((n) => (n.id === id ? { ...n, is_read: true } : n)))
    }
  }

  const markAllAsRead = async () => {
    const unreadIds = notifications.filter((n) => !n.is_read).map((n) => n.id)
    if (unreadIds.length === 0) return

    const { error } = await supabase.from("notifications").update({ is_read: true }).in("id", unreadIds)
    if (!error) {
      setNotifications((prev) => prev.map((n) => ({ ...n, is_read: true })))
    }
  }

  const deleteNotification = async (id: string) => {
    const { error } = await supabase.from("notifications").delete().eq("id", id)
    if (!error) {
      setNotifications((prev) => prev.filter((n) => n.id !== id))
    }
  }

  const deleteAllRead = async () => {
    const readIds = notifications.filter((n) => n.is_read).map((n) => n.id)
    if (readIds.length === 0) return

    const { error } = await supabase.from("notifications").delete().in("id", readIds)
    if (!error) {
      setNotifications((prev) => prev.filter((n) => !n.is_read))
    }
  }

  const formatDate = (dateString: string) => {
    return new Date(dateString).toLocaleString("tr-TR", {
      day: "2-digit",
      month: "long",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    })
  }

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

  const getTypeLabel = (type: string | null) => {
    switch (type) {
      case "order":
        return "Sipariş"
      case "stock":
        return "Stok"
      case "customer":
        return "Müşteri"
      case "payment":
        return "Ödeme"
      default:
        return "Genel"
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold">Bildirimler</h1>
          <p className="text-muted-foreground">
            {unreadCount > 0 ? `${unreadCount} okunmamış bildirim` : "Tüm bildirimler okundu"}
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Button variant="outline" size="sm" onClick={markAllAsRead} disabled={unreadCount === 0}>
            <CheckCheck className="mr-2 h-4 w-4" />
            Tümünü Okundu İşaretle
          </Button>
          <Button
            variant="outline"
            size="sm"
            onClick={deleteAllRead}
            disabled={notifications.filter((n) => n.is_read).length === 0}
          >
            <Trash2 className="mr-2 h-4 w-4" />
            Okunanları Sil
          </Button>
        </div>
      </div>

      {/* Filter Tabs */}
      <div className="flex gap-2">
        <Button variant={filter === "all" ? "default" : "outline"} size="sm" onClick={() => setFilter("all")}>
          Tümü ({notifications.length})
        </Button>
        <Button variant={filter === "unread" ? "default" : "outline"} size="sm" onClick={() => setFilter("unread")}>
          Okunmamış ({unreadCount})
        </Button>
        <Button variant={filter === "read" ? "default" : "outline"} size="sm" onClick={() => setFilter("read")}>
          Okunmuş ({notifications.length - unreadCount})
        </Button>
      </div>

      {/* Notifications List */}
      {filteredNotifications.length === 0 ? (
        <Card>
          <CardContent className="flex flex-col items-center justify-center py-12">
            <Bell className="mb-4 h-12 w-12 text-muted-foreground/50" />
            <p className="text-muted-foreground">
              {filter === "unread"
                ? "Okunmamış bildirim yok"
                : filter === "read"
                  ? "Okunmuş bildirim yok"
                  : "Henüz bildirim yok"}
            </p>
          </CardContent>
        </Card>
      ) : (
        <div className="space-y-3">
          {filteredNotifications.map((notification) => (
            <Card
              key={notification.id}
              className={cn("transition-colors", !notification.is_read && "border-primary/30 bg-primary/5")}
            >
              <CardHeader className="pb-2">
                <div className="flex items-start justify-between gap-4">
                  <div className="flex items-start gap-3">
                    <span className="text-2xl">{getTypeIcon(notification.type)}</span>
                    <div>
                      <CardTitle
                        className={cn(
                          "text-base",
                          !notification.is_read ? "font-semibold" : "font-medium text-muted-foreground",
                        )}
                      >
                        {notification.title}
                      </CardTitle>
                      <CardDescription className="mt-1">
                        {getTypeLabel(notification.type)} • {formatDate(notification.created_at)}
                      </CardDescription>
                    </div>
                  </div>
                  <div className="flex items-center gap-2">
                    {!notification.is_read && (
                      <Button variant="ghost" size="sm" onClick={() => markAsRead(notification.id)}>
                        <CheckCheck className="h-4 w-4" />
                      </Button>
                    )}
                    <Button
                      variant="ghost"
                      size="sm"
                      onClick={() => deleteNotification(notification.id)}
                      className="text-muted-foreground hover:text-destructive"
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </div>
                </div>
              </CardHeader>
              {notification.message && (
                <CardContent className="pt-0">
                  <p className="text-sm text-muted-foreground">{notification.message}</p>
                </CardContent>
              )}
            </Card>
          ))}
        </div>
      )}
    </div>
  )
}
