'use client'

import { useState, useEffect } from 'react'
import { signInWithGoogle } from '@/lib/auth'
import { Button } from '@/components/ui/button'
import { useTheme } from 'next-themes'
import { Loader2, Shield } from 'lucide-react'
import Link from 'next/link'

export default function GirisPage() {
    const { setTheme, resolvedTheme } = useTheme()
    const [mounted, setMounted] = useState(false)
    const [error, setError] = useState('')
    const [googleLoading, setGoogleLoading] = useState(false)

    useEffect(() => {
        setMounted(true)
    }, [])

    const handleGoogleLogin = async () => {
        setGoogleLoading(true)
        setError('')

        const result = await signInWithGoogle()

        if (!result.success) {
            setError(result.error || 'Google ile giriş yapılamadı')
            setGoogleLoading(false)
        }
    }

    // Wait for mount to get correct theme
    const isDark = mounted ? resolvedTheme === 'dark' : true // Default dark during SSR

    const toggleTheme = () => {
        setTheme(isDark ? 'light' : 'dark')
    }

    // Show loading until mounted to prevent hydration mismatch
    if (!mounted) {
        return (
            <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-orange-950 via-black to-purple-950">
                <Loader2 className="h-8 w-8 animate-spin text-orange-500" />
            </div>
        )
    }

    return (
        <div className="min-h-screen relative overflow-hidden">
            {/* Animated Background - adapts to theme */}
            <div className={`absolute inset-0 transition-colors duration-500 ${
                isDark
                    ? 'bg-gradient-to-br from-orange-950 via-black to-purple-950'
                    : 'bg-gradient-to-br from-orange-100 via-white to-purple-100'
            }`}>
                <div className={`absolute inset-0 bg-[url('data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNjAiIGhlaWdodD0iNjAiIHZpZXdCb3g9IjAgMCA2MCA2MCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48ZyBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPjxnIGZpbGw9IiNmZmYiIGZpbGwtb3BhY2l0eT0iMC4wMyI+PGNpcmNsZSBjeD0iMzAiIGN5PSIzMCIgcj0iMiIvPjwvZz48L2c+PC9zdmc+')] ${isDark ? 'opacity-50' : 'opacity-30'}`} />
                {/* Floating orbs */}
                <div className={`absolute top-20 left-20 w-72 h-72 rounded-full blur-3xl animate-pulse transition-colors duration-500 ${
                    isDark ? 'bg-orange-500/20' : 'bg-orange-400/30'
                }`} />
                <div className={`absolute bottom-20 right-20 w-96 h-96 rounded-full blur-3xl animate-pulse delay-1000 transition-colors duration-500 ${
                    isDark ? 'bg-purple-500/20' : 'bg-purple-400/30'
                }`} />
            </div>

            {/* Theme Toggle Button */}
            <button
                onClick={toggleTheme}
                className={`fixed top-4 right-4 p-3 rounded-full backdrop-blur-sm border transition-all z-50 ${
                    isDark
                        ? 'bg-white/10 border-white/20 hover:bg-white/20'
                        : 'bg-black/10 border-black/20 hover:bg-black/20'
                }`}
                aria-label="Tema değiştir"
            >
                <span className="text-xl">{isDark ? '☀️' : '🌙'}</span>
            </button>

            <div className="relative z-10 min-h-screen flex items-center justify-center px-4">
                <div className="w-full max-w-md">
                    {/* Card */}
                    <div className={`backdrop-blur-xl rounded-2xl border p-8 shadow-2xl transition-colors duration-500 ${
                        isDark
                            ? 'bg-white/10 border-white/20'
                            : 'bg-white/80 border-gray-200 shadow-gray-200/50'
                    }`}>
                        {/* Logo & Title */}
                        <div className="text-center mb-8">
                            <div className="inline-flex items-center justify-center w-24 h-24 rounded-full bg-gradient-to-br from-orange-500 to-orange-600 mb-6 shadow-lg shadow-orange-500/30 overflow-hidden">
                                <img src="/android-chrome-192x192.png" alt="HLW Likit" className="w-20 h-20 object-contain" />
                            </div>
                            <h1 className={`text-3xl font-bold transition-colors duration-500 ${isDark ? 'text-white' : 'text-gray-900'}`}>
                                HLW Likit
                            </h1>
                            <p className={`mt-2 transition-colors duration-500 ${isDark ? 'text-white/60' : 'text-gray-600'}`}>
                                Hesabınıza güvenle giriş yapın
                            </p>
                        </div>

                        {/* Error Message */}
                        {error && (
                            <div className="bg-red-500/20 border border-red-500/30 rounded-lg p-4 mb-6">
                                <p className="text-red-400 text-sm text-center">{error}</p>
                            </div>
                        )}

                        {/* Google Login - Primary & Only Option */}
                        <Button
                            className={`w-full flex items-center justify-center gap-3 py-7 border-0 font-semibold text-lg shadow-xl transition-all hover:scale-[1.02] hover:shadow-2xl rounded-xl ${
                                isDark
                                    ? 'bg-white/90 hover:bg-white text-gray-800'
                                    : 'bg-gray-900 hover:bg-gray-800 text-white'
                            }`}
                            onClick={handleGoogleLogin}
                            disabled={googleLoading}
                        >
                            {googleLoading ? (
                                <Loader2 className="h-6 w-6 animate-spin" />
                            ) : (
                                <svg className="w-6 h-6" viewBox="0 0 24 24">
                                    <path
                                        fill="#4285F4"
                                        d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z"
                                    />
                                    <path
                                        fill="#34A853"
                                        d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z"
                                    />
                                    <path
                                        fill="#FBBC05"
                                        d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z"
                                    />
                                    <path
                                        fill="#EA4335"
                                        d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z"
                                    />
                                </svg>
                            )}
                            Google ile Giriş Yap
                        </Button>

                        {/* Trust Badge */}
                        <div className={`flex items-center justify-center gap-2 mt-8 pt-6 border-t transition-colors duration-500 ${
                            isDark ? 'border-white/10' : 'border-gray-200'
                        }`}>
                            <Shield className="h-4 w-4 text-green-500" />
                            <span className={`text-xs transition-colors duration-500 ${isDark ? 'text-white/40' : 'text-gray-500'}`}>
                                256-bit SSL ile korunan güvenli giriş
                            </span>
                        </div>
                    </div>

                    {/* Back to Home */}
                    <div className="text-center mt-6">
                        <Link
                            href="/"
                            className={`text-sm transition-colors ${
                                isDark
                                    ? 'text-white/40 hover:text-white/60'
                                    : 'text-gray-500 hover:text-gray-700'
                            }`}
                        >
                            ← Ana sayfaya dön
                        </Link>
                    </div>
                </div>
            </div>
        </div>
    )
}
