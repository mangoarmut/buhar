"use client"

import { useState, useEffect } from "react"
import Link from "next/link"
import Image from "next/image"
import { useParams } from "next/navigation"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { Button } from "@/components/ui/button"
import { Card, CardContent } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Textarea } from "@/components/ui/textarea"
import { Calendar, User, Eye, ArrowLeft, MessageSquare, Send, Loader2, CheckCircle2 } from "lucide-react"
import { createClient } from "@supabase/supabase-js"

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL!
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!

interface BlogPost {
    id: string
    title: string
    slug: string
    excerpt: string | null
    content: string
    cover_image: string | null
    author_name: string
    tags: string[] | null
    seo_title: string | null
    seo_description: string | null
    view_count: number
    published_at: string
}

interface Comment {
    id: string
    customer_name: string
    comment: string
    admin_reply: string | null
    created_at: string
}

export default function BlogDetailPage() {
    const params = useParams()
    const slug = params.slug as string

    const [post, setPost] = useState<BlogPost | null>(null)
    const [comments, setComments] = useState<Comment[]>([])
    const [loading, setLoading] = useState(true)
    const [user, setUser] = useState<any>(null)
    const [commentForm, setCommentForm] = useState({ name: "", email: "", comment: "" })
    const [submitting, setSubmitting] = useState(false)
    const [submitted, setSubmitted] = useState(false)

    useEffect(() => {
        fetchPost()
        checkAuth()
    }, [slug])

    async function checkAuth() {
        const supabase = createClient(supabaseUrl, supabaseAnonKey)
        const { data: { user } } = await supabase.auth.getUser()
        if (user) {
            setUser(user)
            setCommentForm(prev => ({
                ...prev,
                name: user.user_metadata?.full_name || user.user_metadata?.name || "",
                email: user.email || ""
            }))
        }
    }

    async function fetchPost() {
        try {
            const res = await fetch(`/api/blog?slug=${slug}`)
            const data = await res.json()
            if (data.post) {
                setPost(data.post)
                setComments(data.comments || [])
            }
        } catch (error) {
            console.error('Error fetching post:', error)
        } finally {
            setLoading(false)
        }
    }

    async function handleSubmitComment(e: React.FormEvent) {
        e.preventDefault()
        if (!user) return
        if (!commentForm.comment.trim()) return

        setSubmitting(true)
        try {
            const res = await fetch('/api/blog', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({
                    post_id: post?.id,
                    customer_name: commentForm.name,
                    customer_email: commentForm.email,
                    comment: commentForm.comment,
                    user_id: user.id
                })
            })

            if (res.ok) {
                setSubmitted(true)
                setCommentForm(prev => ({ ...prev, comment: "" }))
            }
        } catch (error) {
            console.error('Error submitting comment:', error)
        } finally {
            setSubmitting(false)
        }
    }

    if (loading) {
        return (
            <div className="flex min-h-screen flex-col bg-background">
                <Header />
                <main className="flex-1 flex items-center justify-center">
                    <Loader2 className="h-8 w-8 animate-spin text-primary" />
                </main>
                <Footer />
            </div>
        )
    }

    if (!post) {
        return (
            <div className="flex min-h-screen flex-col bg-background">
                <Header />
                <main className="flex-1 flex items-center justify-center">
                    <div className="text-center">
                        <h1 className="text-2xl font-bold text-foreground mb-2">Yazı Bulunamadı</h1>
                        <p className="text-muted-foreground mb-4">Aradığınız blog yazısı mevcut değil.</p>
                        <Button asChild>
                            <Link href="/blog">Blog'a Dön</Link>
                        </Button>
                    </div>
                </main>
                <Footer />
            </div>
        )
    }

    return (
        <div className="flex min-h-screen flex-col bg-background">
            <Header />
            <main className="flex-1">
                {/* Breadcrumb */}
                <div className="container mx-auto px-4 py-4">
                    <Link href="/blog" className="inline-flex items-center gap-2 text-sm text-muted-foreground hover:text-foreground transition-colors">
                        <ArrowLeft className="h-4 w-4" />
                        Blog'a Dön
                    </Link>
                </div>

                {/* Article */}
                <article className="container mx-auto px-4 pb-16">
                    <div className="max-w-3xl mx-auto">
                        {/* Header */}
                        <header className="mb-8">
                            {post.tags && post.tags.length > 0 && (
                                <div className="flex flex-wrap gap-2 mb-4">
                                    {post.tags.map(tag => (
                                        <Badge key={tag} variant="secondary">{tag}</Badge>
                                    ))}
                                </div>
                            )}
                            <h1 className="text-3xl md:text-4xl font-bold text-foreground mb-4">
                                {post.title}
                            </h1>
                            <div className="flex items-center gap-6 text-sm text-muted-foreground">
                                <span className="flex items-center gap-2">
                                    <User className="h-4 w-4" />
                                    {post.author_name}
                                </span>
                                <span className="flex items-center gap-2">
                                    <Calendar className="h-4 w-4" />
                                    {new Date(post.published_at).toLocaleDateString('tr-TR', {
                                        year: 'numeric',
                                        month: 'long',
                                        day: 'numeric'
                                    })}
                                </span>
                                <span className="flex items-center gap-2">
                                    <Eye className="h-4 w-4" />
                                    {post.view_count || 0} görüntüleme
                                </span>
                            </div>
                        </header>

                        {/* Cover Image */}
                        {post.cover_image && (
                            <div className="relative aspect-video overflow-hidden rounded-2xl mb-8 bg-secondary">
                                <Image
                                    src={post.cover_image}
                                    alt={post.title}
                                    fill
                                    sizes="(max-width: 768px) 100vw, 800px"
                                    className="object-cover"
                                    priority
                                />
                            </div>
                        )}

                        {/* Content */}
                        <div className="prose prose-lg prose-invert max-w-none">
                            {post.content.split('\n').map((paragraph, i) => (
                                <p key={i} className="text-foreground/90 mb-4">{paragraph}</p>
                            ))}
                        </div>

                        {/* Comments Section */}
                        <section className="mt-16 pt-8 border-t border-border">
                            <h2 className="text-2xl font-bold text-foreground mb-6 flex items-center gap-2">
                                <MessageSquare className="h-6 w-6" />
                                Yorumlar ({comments.length})
                            </h2>

                            {/* Comment Form */}
                            <Card className="mb-8">
                                <CardContent className="p-6">
                                    {!user ? (
                                        <div className="text-center py-4">
                                            <p className="text-muted-foreground mb-4">Yorum yapmak için giriş yapmalısınız.</p>
                                            <Button asChild>
                                                <Link href="/giris">Giriş Yap</Link>
                                            </Button>
                                        </div>
                                    ) : submitted ? (
                                        <div className="text-center py-4">
                                            <CheckCircle2 className="h-12 w-12 text-green-500 mx-auto mb-3" />
                                            <p className="text-foreground font-medium">Yorumunuz gönderildi!</p>
                                            <p className="text-sm text-muted-foreground">Admin onayından sonra yayınlanacaktır.</p>
                                            <Button variant="outline" className="mt-4" onClick={() => setSubmitted(false)}>
                                                Yeni Yorum Yaz
                                            </Button>
                                        </div>
                                    ) : (
                                        <form onSubmit={handleSubmitComment} className="space-y-4">
                                            <div className="grid gap-4 sm:grid-cols-2">
                                                <div className="space-y-2">
                                                    <Label>İsim</Label>
                                                    <Input
                                                        value={commentForm.name}
                                                        onChange={(e) => setCommentForm(prev => ({ ...prev, name: e.target.value }))}
                                                        required
                                                    />
                                                </div>
                                                <div className="space-y-2">
                                                    <Label>E-posta</Label>
                                                    <Input value={commentForm.email} disabled className="bg-muted" />
                                                </div>
                                            </div>
                                            <div className="space-y-2">
                                                <Label>Yorumunuz</Label>
                                                <Textarea
                                                    value={commentForm.comment}
                                                    onChange={(e) => setCommentForm(prev => ({ ...prev, comment: e.target.value }))}
                                                    placeholder="Düşüncelerinizi paylaşın..."
                                                    rows={4}
                                                    required
                                                />
                                            </div>
                                            <Button type="submit" disabled={submitting}>
                                                {submitting ? (
                                                    <Loader2 className="h-4 w-4 mr-2 animate-spin" />
                                                ) : (
                                                    <Send className="h-4 w-4 mr-2" />
                                                )}
                                                Yorum Gönder
                                            </Button>
                                        </form>
                                    )}
                                </CardContent>
                            </Card>

                            {/* Comments List */}
                            {comments.length === 0 ? (
                                <p className="text-center text-muted-foreground py-8">Henüz yorum yok. İlk yorumu siz yapın!</p>
                            ) : (
                                <div className="space-y-4">
                                    {comments.map((comment) => (
                                        <Card key={comment.id}>
                                            <CardContent className="p-4">
                                                <div className="flex items-center gap-3 mb-2">
                                                    <div className="h-10 w-10 rounded-full bg-primary/10 flex items-center justify-center text-primary font-semibold">
                                                        {comment.customer_name.charAt(0).toUpperCase()}
                                                    </div>
                                                    <div>
                                                        <p className="font-medium text-foreground">{comment.customer_name}</p>
                                                        <p className="text-xs text-muted-foreground">
                                                            {new Date(comment.created_at).toLocaleDateString('tr-TR')}
                                                        </p>
                                                    </div>
                                                </div>
                                                <p className="text-foreground/90 ml-13">{comment.comment}</p>
                                                {comment.admin_reply && (
                                                    <div className="mt-3 ml-13 p-3 bg-primary/10 rounded-lg">
                                                        <p className="text-sm font-medium text-primary mb-1">Admin Yanıtı:</p>
                                                        <p className="text-sm text-foreground/90">{comment.admin_reply}</p>
                                                    </div>
                                                )}
                                            </CardContent>
                                        </Card>
                                    ))}
                                </div>
                            )}
                        </section>
                    </div>
                </article>
            </main>
            <Footer />
        </div>
    )
}
