'use client'

import { useState, useEffect } from 'react'
import { createClient } from '@/lib/supabase/client'
import { signOut } from '@/lib/auth'
import { Button } from '@/components/ui/button'
import { useRouter } from 'next/navigation'
import type { User } from '@supabase/supabase-js'

export default function HesabimPage() {
    const router = useRouter()
    const [user, setUser] = useState<User | null>(null)
    const [loading, setLoading] = useState(true)

    useEffect(() => {
        const supabase = createClient()

        const getUser = async () => {
            const { data: { user } } = await supabase.auth.getUser()
            setUser(user)
            setLoading(false)

            if (!user) {
                router.push('/giris')
            }
        }

        getUser()

        const { data: { subscription } } = supabase.auth.onAuthStateChange((event, session) => {
            setUser(session?.user ?? null)
            if (!session?.user) {
                router.push('/giris')
            }
        })

        return () => subscription.unsubscribe()
    }, [router])

    const handleSignOut = async () => {
        await signOut()
        router.push('/')
    }

    if (loading) {
        return (
            <div className="min-h-screen flex items-center justify-center">
                <p>Yükleniyor...</p>
            </div>
        )
    }

    if (!user) {
        return null
    }

    return (
        <div className="min-h-screen py-12 px-4">
            <div className="max-w-2xl mx-auto space-y-8">
                <div className="text-center">
                    <h1 className="text-3xl font-bold">🎃 Hesabım</h1>
                    <p className="text-muted-foreground mt-2">Hoş geldin!</p>
                </div>

                <div className="bg-card rounded-lg shadow p-6 space-y-4">
                    <h2 className="text-xl font-semibold">Profil Bilgileri</h2>

                    <div className="space-y-2">
                        <p><strong>Email:</strong> {user.email}</p>
                        <p><strong>Ad:</strong> {user.user_metadata?.full_name || 'Belirtilmemiş'}</p>
                        <p>
                            <strong>Giriş Yöntemi:</strong>{' '}
                            {user.app_metadata?.provider === 'google' ? '🔵 Google' : '📧 Email'}
                        </p>
                        <p>
                            <strong>Kayıt Tarihi:</strong>{' '}
                            {new Date(user.created_at).toLocaleDateString('tr-TR')}
                        </p>
                    </div>
                </div>

                <div className="bg-card rounded-lg shadow p-6 space-y-4">
                    <h2 className="text-xl font-semibold">Siparişlerim</h2>
                    <p className="text-muted-foreground">Henüz sipariş yok.</p>
                    <Button variant="outline" asChild>
                        <a href="/urunler">Alışverişe Başla</a>
                    </Button>
                </div>

                <div className="bg-card rounded-lg shadow p-6 space-y-4">
                    <h2 className="text-xl font-semibold">Bildirimler</h2>
                    <p className="text-muted-foreground">Yeni bildirim yok.</p>
                </div>

                <Button
                    variant="destructive"
                    onClick={handleSignOut}
                    className="w-full"
                >
                    Çıkış Yap
                </Button>
            </div>
        </div>
    )
}
