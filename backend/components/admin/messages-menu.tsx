"use client"

import { useEffect, useState, useMemo, useCallback } from "react"
import { Mail, MessageSquare, ExternalLink, CheckCheck } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover"
import { createClient } from "@/lib/supabase/client"
import { cn } from "@/lib/utils"
import Link from "next/link"

interface Message {
    id: string
    subject: string
    message: string
    status: "new" | "read" | "replied" | "closed"
    created_at: string
    name: string
    email: string
}

export function MessagesMenu() {
    const supabase = useMemo(() => createClient(), [])
    const [messages, setMessages] = useState<Message[]>([])
    const [unreadCount, setUnreadCount] = useState(0)
    const [isOpen, setIsOpen] = useState(false)
    const [isLoading, setIsLoading] = useState(true)
    const [hasMounted, setHasMounted] = useState(false)

    // Fetch unread/new messages
    const fetchMessages = useCallback(async () => {
        const { data, error } = await supabase
            .from("contact_messages")
            .select("*")
            .eq("status", "new") // Only fetch new messages for the dropdown
            .order("created_at", { ascending: false })
            .limit(5)

        if (!error && data) {
            setMessages(data)
            // Get total count of new messages
            const { count } = await supabase
                .from("contact_messages")
                .select("*", { count: "exact", head: true })
                .eq("status", "new")

            setUnreadCount(count || 0)
        }
        setIsLoading(false)
    }, [supabase])

    useEffect(() => {
        setHasMounted(true)
        fetchMessages()

        // Subscribe to realtime changes
        const channel = supabase
            .channel('admin-messages')
            .on(
                'postgres_changes',
                {
                    event: 'INSERT',
                    schema: 'public',
                    table: 'contact_messages'
                },
                (payload: any) => {
                    const newMessage = payload.new as Message
                    if (newMessage.status === 'new') {
                        setMessages(prev => [newMessage, ...prev])
                        setUnreadCount(prev => prev + 1)
                    }
                }
            )
            .subscribe()

        return () => {
            supabase.removeChannel(channel)
        }
    }, [fetchMessages, supabase])

    // Format relative time
    const formatRelativeTime = (dateString: string) => {
        const date = new Date(dateString)
        const now = new Date()
        const diffInSeconds = Math.floor((now.getTime() - date.getTime()) / 1000)

        if (diffInSeconds < 60) return "Az önce"
        if (diffInSeconds < 3600) return `${Math.floor(diffInSeconds / 60)} dk önce`
        if (diffInSeconds < 86400) return `${Math.floor(diffInSeconds / 3600)} saat önce`
        return date.toLocaleDateString("tr-TR")
    }

    if (!hasMounted) {
        return (
            <Button variant="ghost" size="icon" className="relative">
                <Mail className="h-5 w-5" />
            </Button>
        )
    }

    return (
        <Popover open={isOpen} onOpenChange={setIsOpen}>
            <PopoverTrigger asChild>
                <Button variant="ghost" size="icon" className="relative">
                    <Mail className="h-5 w-5" />
                    {unreadCount > 0 && (
                        <span className="absolute -right-0.5 -top-0.5 flex h-5 w-5 items-center justify-center rounded-full bg-destructive text-[10px] font-bold text-destructive-foreground animate-pulse">
                            {unreadCount > 9 ? "9+" : unreadCount}
                        </span>
                    )}
                </Button>
            </PopoverTrigger>
            <PopoverContent align="end" className="w-80 p-0 sm:w-96">
                <div className="flex items-center justify-between border-b border-border px-4 py-3">
                    <h3 className="font-semibold">Mesajlar</h3>
                    {unreadCount > 0 && (
                        <span className="text-xs text-muted-foreground">{unreadCount} yeni mesaj</span>
                    )}
                </div>

                <div className="max-h-[400px] overflow-y-auto">
                    {isLoading ? (
                        <div className="space-y-3 p-4">
                            {[1, 2].map((i) => (
                                <div key={i} className="animate-pulse space-y-2">
                                    <div className="h-4 w-3/4 rounded bg-muted" />
                                    <div className="h-3 w-1/2 rounded bg-muted" />
                                </div>
                            ))}
                        </div>
                    ) : messages.length === 0 ? (
                        <div className="flex flex-col items-center justify-center py-12 text-center">
                            <MessageSquare className="mb-3 h-10 w-10 text-muted-foreground/50" />
                            <p className="text-sm text-muted-foreground">Yeni mesaj yok</p>
                        </div>
                    ) : (
                        <div className="divide-y divide-border">
                            {messages.map((msg) => (
                                <Link
                                    key={msg.id}
                                    href={`/dashboard/messages?id=${msg.id}`}
                                    onClick={() => setIsOpen(false)}
                                    className="flex w-full items-start gap-3 px-4 py-3 text-left transition-colors hover:bg-muted/50 bg-primary/5"
                                >
                                    <span className="mt-0.5 text-lg">📩</span>
                                    <div className="min-w-0 flex-1">
                                        <p className="text-sm font-semibold text-foreground leading-tight">
                                            {msg.subject}
                                        </p>
                                        <p className="text-xs text-primary font-medium mt-1">{msg.name}</p>
                                        <p className="mt-0.5 line-clamp-2 text-xs text-muted-foreground">{msg.message}</p>
                                        <p className="mt-1 text-xs text-muted-foreground/70">
                                            {formatRelativeTime(msg.created_at)}
                                        </p>
                                    </div>
                                </Link>
                            ))}
                        </div>
                    )}
                </div>

                <div className="border-t border-border p-2">
                    <Link
                        href="/dashboard/messages"
                        className="flex w-full items-center justify-center gap-2 rounded-md px-3 py-2 text-sm text-muted-foreground transition-colors hover:bg-muted hover:text-foreground"
                        onClick={() => setIsOpen(false)}
                    >
                        Tüm Mesajları Gör
                        <ExternalLink className="h-3 w-3" />
                    </Link>
                </div>
            </PopoverContent>
        </Popover>
    )
}
