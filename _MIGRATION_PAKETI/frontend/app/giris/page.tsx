'use client'

import { useState, useEffect } from 'react'
import { signInWithGoogle, signInWithFacebook } from '@/lib/auth'
import { Button } from '@/components/ui/button'
import { useTheme } from 'next-themes'
import { Loader2 } from 'lucide-react'
import Link from 'next/link'
import { useRouter } from 'next/navigation'
import { createClient } from '@/lib/supabase/client'

export default function GirisPage() {
    const { resolvedTheme } = useTheme()
    const [mounted, setMounted] = useState(false)
    const [error, setError] = useState('')
    const [loading, setLoading] = useState(false)
    const router = useRouter()

    // Store Info
    const [storeName, setStoreName] = useState('Giriş Yap')
    const [storeLogo, setStoreLogo] = useState('/android-chrome-192x192.png')

    useEffect(() => {
        setMounted(true)

        // Fetch Store Branding
        const fetchStoreBranding = async () => {
            const supabase = createClient()
            try {
                const { data: store } = await supabase
                    .from('stores')
                    .select('name, logo_url')
                    .eq('domain', window.location.hostname.replace('www.', ''))
                    .single()

                if (store) {
                    setStoreName(store.name)
                    if (store.logo_url) setStoreLogo(store.logo_url)
                }
            } catch (e) {
                console.error('Store branding fetch error:', e)
            }
        }

        fetchStoreBranding()
    }, [])

    const handleGoogleLogin = async () => {
        setLoading(true)
        setError('')
        const result = await signInWithGoogle()
        if (!result.success) {
            setError(result.error || 'Google ile giriş yapılamadı')
            setLoading(false)
        }
    }

    const handleFacebookLogin = async () => {
        setLoading(true)
        setError('')
        const result = await signInWithFacebook()
        if (!result.success) {
            setError(result.error || 'Facebook ile giriş yapılamadı')
            setLoading(false)
        }
    }

    if (!mounted) return null

    const isDark = resolvedTheme === 'dark'

    return (
        <div className={`min-h-screen relative overflow-hidden transition-colors duration-500 ${isDark
            ? 'bg-gradient-to-br from-gray-900 via-gray-800 to-gray-900'
            : 'bg-gradient-to-br from-orange-50 via-white to-orange-100'
            }`}>

            {/* Animated Background Elements */}
            <div className="absolute inset-0 overflow-hidden pointer-events-none">
                <div className={`absolute top-20 left-10 w-72 h-72 rounded-full blur-3xl opacity-20 animate-pulse ${isDark ? 'bg-orange-500' : 'bg-orange-300'}`}></div>
                <div className={`absolute bottom-20 right-10 w-96 h-96 rounded-full blur-3xl opacity-20 animate-pulse delay-1000 ${isDark ? 'bg-orange-600' : 'bg-orange-400'}`}></div>
            </div>

            <div className="relative z-10 min-h-screen flex items-center justify-center px-4">
                <div className="w-full max-w-md">
                    <div className={`backdrop-blur-xl rounded-2xl border p-8 shadow-2xl transition-colors duration-500 ${isDark
                        ? 'bg-white/10 border-white/20'
                        : 'bg-white/80 border-gray-200 shadow-gray-200/50'
                        }`}>

                        {/* Logo */}
                        <div className="text-center mb-8">
                            <div className="inline-flex items-center justify-center w-20 h-20 rounded-full bg-gradient-to-br from-orange-500 to-orange-600 mb-6 shadow-lg shadow-orange-500/30 overflow-hidden">
                                <img src={storeLogo} alt={storeName} className="w-16 h-16 object-contain" />
                            </div>
                            <h1 className={`text-2xl font-bold transition-colors duration-500 ${isDark ? 'text-white' : 'text-gray-900'}`}>
                                {storeName}
                            </h1>
                        </div>

                        {error && (
                            <div className="bg-red-500/20 border border-red-500/30 rounded-lg p-3 mb-6">
                                <p className="text-red-400 text-sm text-center">{error}</p>
                            </div>
                        )}

                        <div className="space-y-4">
                            <p className={`text-sm text-center mb-4 ${isDark ? 'text-white/60' : 'text-gray-500'}`}>
                                En hızlı ve güvenli yöntem
                            </p>

                            <Button
                                className={`w-full flex items-center justify-center gap-3 py-6 font-semibold text-base shadow-lg transition-all hover:scale-[1.02] ${isDark
                                    ? 'bg-white/90 hover:bg-white text-gray-800'
                                    : 'bg-gray-900 hover:bg-gray-800 text-white'}`}
                                onClick={handleGoogleLogin}
                                disabled={loading}
                            >
                                {loading ? <Loader2 className="h-5 w-5 animate-spin" /> : (
                                    <svg className="w-5 h-5" viewBox="0 0 24 24">
                                        <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" />
                                        <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" />
                                        <path fill="#FBBC05" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" />
                                        <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" />
                                    </svg>
                                )}
                                Google ile Giriş Yap
                            </Button>

                            <Button
                                className={`w-full flex items-center justify-center gap-3 py-6 font-semibold text-base shadow-lg transition-all hover:scale-[1.02] ${isDark
                                    ? 'bg-blue-600 hover:bg-blue-700 text-white'
                                    : 'bg-blue-600 hover:bg-blue-700 text-white'}`}
                                onClick={handleFacebookLogin}
                                disabled={loading}
                            >
                                {loading ? <Loader2 className="h-5 w-5 animate-spin" /> : (
                                    <svg className="w-5 h-5" fill="white" viewBox="0 0 24 24">
                                        <path d="M24 12.073c0-6.627-5.373-12-12-12s-12 5.373-12 12c0 5.99 4.388 10.954 10.125 11.854v-8.385H7.078v-3.47h3.047V9.43c0-3.007 1.792-4.669 4.533-4.669 1.312 0 2.686.235 2.686.235v2.953H15.83c-1.491 0-1.956.925-1.956 1.874v2.25h3.328l-.532 3.47h-2.796v8.385C19.612 23.027 24 18.062 24 12.073z" />
                                    </svg>
                                )}
                                Facebook ile Giriş Yap
                            </Button>

                            <p className={`text-xs text-center ${isDark ? 'text-white/40' : 'text-gray-400'}`}>
                                E-posta adresiniz ile otomatik hesap oluşturulur.
                            </p>
                        </div>

                        {/* Footer Info */}
                        <div className={`mt-8 pt-6 border-t ${isDark ? 'border-white/10' : 'border-gray-200'}`}>
                            <div className={`flex flex-wrap items-center justify-center gap-x-4 gap-y-2 text-xs mb-4 ${isDark ? 'text-white/60' : 'text-gray-500'}`}>
                                <Link href="/gizlilik-politikasi" className="hover:underline">Gizlilik Politikası</Link>
                                <span className="text-white/20">&bull;</span>
                                <Link href="/kullanim-kosullari" className="hover:underline">Kullanım Koşulları</Link>
                                <span className="text-white/20">&bull;</span>
                                <Link href="/iptal-iade" className="hover:underline">İptal & İade</Link>
                            </div>
                            <div className={`flex items-center justify-center gap-2 font-light ${isDark ? 'text-white/40' : 'text-gray-400'}`}>
                                <span className="text-xs">Güvenli Giriş &bull; SSL Korumalı</span>
                            </div>
                        </div>
                    </div>

                    <div className="text-center mt-6">
                        <Link
                            href="/"
                            className={`text-sm transition-colors ${isDark ? 'text-white/40 hover:text-white/60' : 'text-gray-500 hover:text-gray-700'}`}
                        >
                            ← Ana sayfaya dön
                        </Link>
                    </div>
                </div>
            </div>
        </div>
    )
}
