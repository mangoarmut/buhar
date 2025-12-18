"use client"

import { useState, useEffect } from "react"
import { useSearchParams } from "next/navigation"
import { createClient } from "@/lib/supabase/client"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Textarea } from "@/components/ui/textarea"
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog"
import { Loader2, Mail, Phone, Calendar, MessageSquare, Reply, Check, Archive } from "lucide-react"
import { toast } from "sonner"

interface ContactMessage {
    id: string
    name: string
    email: string
    phone: string | null
    subject: string
    message: string
    status: "new" | "read" | "replied" | "closed"
    admin_reply: string | null
    replied_at: string | null
    created_at: string
}

const statusLabels = {
    new: { label: "Yeni", className: "bg-blue-100 text-blue-800" },
    read: { label: "Okundu", className: "bg-yellow-100 text-yellow-800" },
    replied: { label: "Yanıtlandı", className: "bg-green-100 text-green-800" },
    closed: { label: "Kapatıldı", className: "bg-gray-100 text-gray-800" },
}

import { Suspense } from "react"

function ContactMessagesContent() {
    const [messages, setMessages] = useState<ContactMessage[]>([])
    const [loading, setLoading] = useState(true)
    const [selectedMessage, setSelectedMessage] = useState<ContactMessage | null>(null)
    const [replyText, setReplyText] = useState("")
    const [replying, setReplying] = useState(false)
    const supabase = createClient()
    const searchParams = useSearchParams()

    useEffect(() => {
        fetchMessages()
    }, [])

    useEffect(() => {
        const id = searchParams.get('id')
        if (id && messages.length > 0) {
            const message = messages.find(m => m.id === id)
            if (message) {
                setSelectedMessage(message)
                if (message.status === 'new') {
                    updateStatus(message.id, 'read')
                }
            }
        }
    }, [searchParams, messages])

    const fetchMessages = async () => {
        setLoading(true)
        const { data, error } = await supabase
            .from("contact_messages")
            .select("*")
            .order("created_at", { ascending: false })

        if (error) {
            toast.error("Mesajlar yüklenemedi")
            console.error(error)
        } else {
            setMessages(data || [])
        }
        setLoading(false)
    }

    const updateStatus = async (id: string, status: string) => {
        const { error } = await supabase
            .from("contact_messages")
            .update({ status })
            .eq("id", id)

        if (error) {
            toast.error("Durum güncellenemedi")
        } else {
            toast.success("Durum güncellendi")
            fetchMessages()
        }
    }

    const sendReply = async () => {
        if (!selectedMessage || !replyText.trim()) return

        setReplying(true)
        const { error } = await supabase
            .from("contact_messages")
            .update({
                admin_reply: replyText,
                status: "replied",
                replied_at: new Date().toISOString(),
            })
            .eq("id", selectedMessage.id)

        if (error) {
            toast.error("Yanıt gönderilemedi")
        } else {
            toast.success("Yanıt kaydedildi")
            setReplyText("")
            setSelectedMessage(null)
            fetchMessages()
        }
        setReplying(false)
    }

    const formatDate = (dateString: string) => {
        return new Date(dateString).toLocaleDateString("tr-TR", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit",
        })
    }

    if (loading) {
        return (
            <div className="flex items-center justify-center h-64">
                <Loader2 className="h-8 w-8 animate-spin text-muted-foreground" />
            </div>
        )
    }

    return (
        <div className="space-y-6">
            <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
                <div>
                    <h2 className="text-xl sm:text-2xl font-bold tracking-tight">İletişim Mesajları</h2>
                    <p className="text-sm text-muted-foreground">Müşterilerden gelen mesajları yönetin</p>
                </div>
                <div className="flex gap-2">
                    {messages.filter((m) => m.status === "new").length > 0 && (
                        <Badge variant="outline" className="bg-blue-50 text-blue-700 border-blue-200">
                            {messages.filter((m) => m.status === "new").length} Yeni
                        </Badge>
                    )}
                </div>
            </div>

            {messages.length === 0 ? (
                <Card>
                    <CardContent className="flex flex-col items-center justify-center py-12">
                        <MessageSquare className="h-12 w-12 text-muted-foreground mb-4" />
                        <p className="text-muted-foreground">Henüz mesaj yok</p>
                    </CardContent>
                </Card>
            ) : (
                <div className="grid gap-4">
                    {messages.map((message) => (
                        <Card key={message.id} className={message.status === "new" && "border-blue-300 bg-blue-50/50" || ""}>
                            <CardHeader className="pb-2">
                                <div className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
                                    <div className="flex items-center gap-2">
                                        <CardTitle className="text-lg">{message.subject}</CardTitle>
                                        <Badge className={statusLabels[message.status].className}>
                                            {statusLabels[message.status].label}
                                        </Badge>
                                    </div>
                                    <span className="text-sm text-muted-foreground">
                                        <Calendar className="h-4 w-4 inline mr-1" />
                                        {formatDate(message.created_at)}
                                    </span>
                                </div>
                            </CardHeader>
                            <CardContent className="space-y-4">
                                <div className="flex flex-wrap gap-4 text-sm">
                                    <div className="flex items-center gap-1">
                                        <span className="font-medium">{message.name}</span>
                                    </div>
                                    <div className="flex items-center gap-1 text-muted-foreground">
                                        <Mail className="h-4 w-4" />
                                        <a href={`mailto:${message.email}`} className="hover:underline">
                                            {message.email}
                                        </a>
                                    </div>
                                    {message.phone && (
                                        <div className="flex items-center gap-1 text-muted-foreground">
                                            <Phone className="h-4 w-4" />
                                            <a href={`tel:${message.phone}`} className="hover:underline">
                                                {message.phone}
                                            </a>
                                        </div>
                                    )}
                                </div>

                                <div className="bg-muted/50 rounded-lg p-4">
                                    <p className="text-sm whitespace-pre-wrap">{message.message}</p>
                                </div>

                                {message.admin_reply && (
                                    <div className="bg-green-50 rounded-lg p-4 border border-green-200">
                                        <p className="text-xs text-green-600 mb-1 font-medium">Admin Yanıtı:</p>
                                        <p className="text-sm whitespace-pre-wrap">{message.admin_reply}</p>
                                        {message.replied_at && (
                                            <p className="text-xs text-muted-foreground mt-2">
                                                {formatDate(message.replied_at)}
                                            </p>
                                        )}
                                    </div>
                                )}

                                <div className="flex flex-wrap gap-2">
                                    {message.status === "new" && (
                                        <Button size="sm" variant="outline" onClick={() => updateStatus(message.id, "read")}>
                                            <Check className="h-4 w-4 mr-1" />
                                            Okundu İşaretle
                                        </Button>
                                    )}

                                    <Dialog>
                                        <DialogTrigger asChild>
                                            <Button
                                                size="sm"
                                                variant="default"
                                                onClick={() => {
                                                    setSelectedMessage(message)
                                                    setReplyText(message.admin_reply || "")
                                                }}
                                            >
                                                <Reply className="h-4 w-4 mr-1" />
                                                Yanıtla
                                            </Button>
                                        </DialogTrigger>
                                        <DialogContent>
                                            <DialogHeader>
                                                <DialogTitle>Mesajı Yanıtla</DialogTitle>
                                            </DialogHeader>
                                            <div className="space-y-4">
                                                <div className="bg-muted rounded-lg p-3">
                                                    <p className="text-sm font-medium">{message.subject}</p>
                                                    <p className="text-xs text-muted-foreground mt-1">{message.name}</p>
                                                </div>
                                                <Textarea
                                                    placeholder="Yanıtınızı yazın..."
                                                    value={replyText}
                                                    onChange={(e) => setReplyText(e.target.value)}
                                                    rows={5}
                                                />
                                                <div className="flex gap-2 justify-end">
                                                    <Button variant="outline" onClick={() => setSelectedMessage(null)}>
                                                        İptal
                                                    </Button>
                                                    <Button onClick={sendReply} disabled={replying || !replyText.trim()}>
                                                        {replying ? <Loader2 className="h-4 w-4 animate-spin mr-1" /> : null}
                                                        Kaydet
                                                    </Button>
                                                </div>
                                            </div>
                                        </DialogContent>
                                    </Dialog>

                                    {message.status !== "closed" && (
                                        <Button size="sm" variant="ghost" onClick={() => updateStatus(message.id, "closed")}>
                                            <Archive className="h-4 w-4 mr-1" />
                                            Kapat
                                        </Button>
                                    )}
                                </div>
                            </CardContent>
                        </Card>
                    ))}
                </div>
            )}
        </div>
    )
}

export default function ContactMessagesPage() {
    return (
        <Suspense fallback={
            <div className="flex items-center justify-center h-64">
                <Loader2 className="h-8 w-8 animate-spin text-muted-foreground" />
            </div>
        }>
            <ContactMessagesContent />
        </Suspense>
    )
}
