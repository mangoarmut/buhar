"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { createClient } from "@/lib/supabase/client"
import { signOut } from "@/lib/auth"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Textarea } from "@/components/ui/textarea"
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { AccountSidebar } from "@/components/account-sidebar"
import { MessageSquare, Plus, Clock, Menu, X, Loader2 } from "lucide-react"
import { toast } from "sonner"
import type { User } from "@supabase/supabase-js"
import Link from "next/link"

interface ContactMessage {
    id: string
    subject: string
    message: string
    status: string
    admin_reply: string | null
    created_at: string
    is_read_by_user: boolean
}

export default function MesajlarimPage() {
    const router = useRouter()
    const [user, setUser] = useState<User | null>(null)
    const [loading, setLoading] = useState(true)
    const [messages, setMessages] = useState<ContactMessage[]>([])
    const [orderCount, setOrderCount] = useState(0)
    const [unreadNotifications, setUnreadNotifications] = useState(0)
    const [unreadMessages, setUnreadMessages] = useState(0)
    const [sidebarOpen, setSidebarOpen] = useState(false)

    // New Message State
    const [isDialogOpen, setIsDialogOpen] = useState(false)
    const [subject, setSubject] = useState("")
    const [messageContent, setMessageContent] = useState("")
    const [sending, setSending] = useState(false)

    const supabase = createClient()

    useEffect(() => {
        const fetchData = async () => {
            const { data: { user } } = await supabase.auth.getUser()

            if (!user) {
                router.push("/giris")
                return
            }

            setUser(user)

            // Fetch Stats
            const stats = await Promise.all([
                supabase.from("orders").select("*", { count: "exact", head: true }).eq("customer_email", user.email),
                supabase.from("notifications").select("*", { count: "exact", head: true }).eq("user_id", user.id).eq("is_read", false),
                supabase.from("contact_messages").select("*", { count: "exact", head: true }).eq("user_id", user.id).eq("is_read_by_user", false)
            ])

            setOrderCount(stats[0].count || 0)
            setUnreadNotifications(stats[1].count || 0)
            setUnreadMessages(stats[2].count || 0)

            // Fetch Messages
            const { data: msgs } = await supabase
                .from("contact_messages")
                .select("*")
                .eq("user_id", user.id)
                .order("created_at", { ascending: false })

            setMessages(msgs || [])

            // Mark all unread messages as read when visiting the page
            const unreadMsgIds = (msgs || []).filter((m: ContactMessage) => !m.is_read_by_user).map((m: ContactMessage) => m.id)
            if (unreadMsgIds.length > 0) {
                await supabase
                    .from("contact_messages")
                    .update({ is_read_by_user: true })
                    .in("id", unreadMsgIds)

                // Update local state to reflect read status
                setMessages(prev => prev.map(m => ({ ...m, is_read_by_user: true })))
                setUnreadMessages(0)
            }

            setLoading(false)
        }

        fetchData()
    }, [router, supabase])

    const handleSignOut = async () => {
        await signOut()
        router.push("/")
    }

    const handleSendMessage = async () => {
        if (!subject.trim() || !messageContent.trim() || !user) return

        setSending(true)

        try {
            // 1. Check Flood Control via RPC
            const { data: isSafe, error: rpcError } = await supabase.rpc('check_message_flood_control', {
                p_user_id: user.id,
                p_interval_seconds: 60 // 1 minute
            })

            if (rpcError) throw rpcError

            if (isSafe === false) {
                toast.error("Çok hızlı mesaj gönderiyorsunuz. Lütfen 1 dakika bekleyin.")
                setSending(false)
                return
            }

            // 2. Insert Message
            const { error } = await supabase.from("contact_messages").insert({
                user_id: user.id,
                name: user.user_metadata?.full_name || user.email,
                email: user.email,
                subject: subject,
                message: messageContent,
                status: "new"
            })

            if (error) throw error

            toast.success("Mesajınız gönderildi!")
            setIsDialogOpen(false)
            setSubject("")
            setMessageContent("")

            // Refresh messages
            const { data: newMsgs } = await supabase
                .from("contact_messages")
                .select("*")
                .eq("user_id", user.id)
                .order("created_at", { ascending: false })
            setMessages(newMsgs || [])

        } catch (error) {
            console.error(error)
            toast.error("Mesaj gönderilirken hata oluştu")
        } finally {
            setSending(false)
        }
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
                        <span className="text-foreground">Mesajlarım</span>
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

                        <AccountSidebar
                            user={user}
                            orderCount={orderCount}
                            unreadNotifications={unreadNotifications}
                            unreadMessages={unreadMessages}
                            sidebarOpen={sidebarOpen}
                            setSidebarOpen={setSidebarOpen}
                            onSignOut={handleSignOut}
                        />

                        <div className="flex-1 min-w-0">
                            <div className="bg-card rounded-lg border border-border p-6">
                                <div className="flex items-center justify-between mb-6">
                                    <h1 className="text-2xl font-bold">Mesajlarım</h1>
                                    <Dialog open={isDialogOpen} onOpenChange={setIsDialogOpen}>
                                        <DialogTrigger asChild>
                                            <Button>
                                                <Plus className="h-4 w-4 mr-2" />
                                                Yeni Mesaj
                                            </Button>
                                        </DialogTrigger>
                                        <DialogContent>
                                            <DialogHeader>
                                                <DialogTitle>Yeni Mesaj Gönder</DialogTitle>
                                            </DialogHeader>
                                            <div className="space-y-4 py-4">
                                                <div className="space-y-2">
                                                    <label className="text-sm font-medium">Konu</label>
                                                    <Input
                                                        placeholder="Mesaj konusu..."
                                                        value={subject}
                                                        onChange={(e) => setSubject(e.target.value)}
                                                    />
                                                </div>
                                                <div className="space-y-2">
                                                    <label className="text-sm font-medium">Mesajınız</label>
                                                    <Textarea
                                                        placeholder="Mesajınızı buraya yazın..."
                                                        className="min-h-[100px]"
                                                        value={messageContent}
                                                        onChange={(e) => setMessageContent(e.target.value)}
                                                    />
                                                </div>
                                                <Button
                                                    className="w-full"
                                                    onClick={handleSendMessage}
                                                    disabled={sending}
                                                >
                                                    {sending ? <Loader2 className="h-4 w-4 animate-spin mr-2" /> : null}
                                                    Gönder
                                                </Button>
                                            </div>
                                        </DialogContent>
                                    </Dialog>
                                </div>

                                {messages.length === 0 ? (
                                    <div className="text-center py-12">
                                        <MessageSquare className="h-16 w-16 mx-auto text-muted-foreground mb-4" />
                                        <h2 className="text-xl font-semibold mb-2">Henüz mesajınız yok</h2>
                                        <p className="text-muted-foreground">Admin ile iletişime geçmek için yeni mesaj oluşturun.</p>
                                    </div>
                                ) : (
                                    <div className="space-y-4">
                                        {messages.map((msg) => (
                                            <div key={msg.id} className="border border-border rounded-lg p-4 space-y-3">
                                                <div className="flex items-start justify-between">
                                                    <div>
                                                        <h3 className="font-semibold text-lg">{msg.subject}</h3>
                                                        <div className="flex items-center gap-2 text-xs text-muted-foreground mt-1">
                                                            <Clock className="h-3 w-3" />
                                                            {new Date(msg.created_at).toLocaleDateString('tr-TR')} {new Date(msg.created_at).toLocaleTimeString('tr-TR', { hour: '2-digit', minute: '2-digit' })}
                                                        </div>
                                                    </div>
                                                    <span className={`text-xs px-2 py-1 rounded-full font-medium border ${msg.admin_reply ? 'bg-green-100 text-green-800 border-green-200' :
                                                        'bg-yellow-100 text-yellow-800 border-yellow-200'
                                                        }`}>
                                                        {msg.admin_reply ? 'Yanıtlandı' : 'Beklemede'}
                                                    </span>
                                                </div>
                                                <div className="bg-muted/30 p-3 rounded-md text-sm">
                                                    {msg.message}
                                                </div>
                                                {msg.admin_reply && (
                                                    <div className="bg-primary/5 border border-primary/10 p-3 rounded-md text-sm ml-4 mt-2">
                                                        <p className="font-semibold text-primary text-xs mb-1">Yönetici Yanıtı:</p>
                                                        {msg.admin_reply}
                                                    </div>
                                                )}
                                            </div>
                                        ))}
                                    </div>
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
