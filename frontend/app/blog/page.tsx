import { Metadata } from "next"
import Link from "next/link"
import Image from "next/image"
import { Header } from "@/components/header"
import { Footer } from "@/components/footer"
import { Card, CardContent } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Calendar, User, Eye, ArrowRight } from "lucide-react"

const SITE_URL = process.env.NEXT_PUBLIC_SITE_URL || "https://hlwlikit.com"

export const metadata: Metadata = {
    title: "Blog",
    description: "Vape dünyasından haberler, rehberler ve ipuçları. HLW Likit blog sayfası.",
    alternates: {
        canonical: `${SITE_URL}/blog`,
    },
}

interface BlogPost {
    id: string
    title: string
    slug: string
    excerpt: string | null
    cover_image: string | null
    author_name: string
    tags: string[] | null
    view_count: number
    published_at: string
}

async function getBlogPosts(): Promise<BlogPost[]> {
    try {
        const res = await fetch(`${SITE_URL}/api/blog`, {
            next: { revalidate: 60 }
        })
        if (!res.ok) return []
        return res.json()
    } catch (error) {
        console.error('Error fetching blog posts:', error)
        return []
    }
}

export default async function BlogPage() {
    const posts = await getBlogPosts()

    return (
        <div className="flex min-h-screen flex-col bg-background">
            <Header />
            <main className="flex-1">
                {/* Hero Section */}
                <section className="relative py-16 bg-gradient-to-b from-primary/10 to-background">
                    <div className="container mx-auto px-4 text-center">
                        <h1 className="text-4xl md:text-5xl font-bold text-foreground mb-4">Blog</h1>
                        <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
                            Vape dünyasından haberler, rehberler ve ipuçları
                        </p>
                    </div>
                </section>

                {/* Blog Posts Grid */}
                <section className="py-16">
                    <div className="container mx-auto px-4">
                        {posts.length === 0 ? (
                            <div className="text-center py-16">
                                <p className="text-muted-foreground">Henüz blog yazısı yok.</p>
                            </div>
                        ) : (
                            <div className="grid gap-8 md:grid-cols-2 lg:grid-cols-3">
                                {posts.map((post) => (
                                    <Link key={post.id} href={`/blog/${post.slug}`}>
                                        <Card className="group overflow-hidden bg-card border-border hover:border-primary/50 transition-all duration-300 h-full">
                                            {post.cover_image && (
                                                <div className="relative aspect-video overflow-hidden bg-secondary">
                                                    <Image
                                                        src={post.cover_image}
                                                        alt={post.title}
                                                        fill
                                                        sizes="(max-width: 768px) 100vw, (max-width: 1200px) 50vw, 33vw"
                                                        className="object-cover transition-transform duration-300 group-hover:scale-105"
                                                    />
                                                </div>
                                            )}
                                            <CardContent className="p-6">
                                                {/* Tags */}
                                                {post.tags && post.tags.length > 0 && (
                                                    <div className="flex flex-wrap gap-2 mb-3">
                                                        {post.tags.slice(0, 2).map(tag => (
                                                            <Badge key={tag} variant="secondary" className="text-xs">
                                                                {tag}
                                                            </Badge>
                                                        ))}
                                                    </div>
                                                )}

                                                <h2 className="text-xl font-semibold text-foreground mb-2 line-clamp-2 group-hover:text-primary transition-colors">
                                                    {post.title}
                                                </h2>

                                                {post.excerpt && (
                                                    <p className="text-muted-foreground text-sm mb-4 line-clamp-3">
                                                        {post.excerpt}
                                                    </p>
                                                )}

                                                <div className="flex items-center justify-between text-xs text-muted-foreground">
                                                    <div className="flex items-center gap-4">
                                                        <span className="flex items-center gap-1">
                                                            <User className="h-3 w-3" />
                                                            {post.author_name}
                                                        </span>
                                                        <span className="flex items-center gap-1">
                                                            <Calendar className="h-3 w-3" />
                                                            {new Date(post.published_at).toLocaleDateString('tr-TR')}
                                                        </span>
                                                    </div>
                                                    <span className="flex items-center gap-1">
                                                        <Eye className="h-3 w-3" />
                                                        {post.view_count || 0}
                                                    </span>
                                                </div>

                                                <div className="flex items-center gap-1 mt-4 text-primary text-sm font-medium">
                                                    Devamını Oku <ArrowRight className="h-4 w-4" />
                                                </div>
                                            </CardContent>
                                        </Card>
                                    </Link>
                                ))}
                            </div>
                        )}
                    </div>
                </section>
            </main>
            <Footer />
        </div>
    )
}
