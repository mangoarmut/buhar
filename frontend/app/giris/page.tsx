'use client'

import { useState, useEffect } from 'react'
import { signInWithGoogle, signInWithEmail, resetPassword } from '@/lib/auth'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { useRouter } from 'next/navigation'
import { useTheme } from 'next-themes'
import { Moon, Sun, Loader2, ArrowLeft, CheckCircle2, Shield } from 'lucide-react'
import Link from 'next/link'

export default function GirisPage() {
    const router = useRouter()
    const { theme, setTheme } = useTheme()
    const [mounted, setMounted] = useState(false)
    const [email, setEmail] = useState('')
    const [password, setPassword] = useState('')
    const [error, setError] = useState('')
    const [loading, setLoading] = useState(false)
    const [googleLoading, setGoogleLoading] = useState(false)
    const [showResetForm, setShowResetForm] = useState(false)
    const [resetSent, setResetSent] = useState(false)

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

    const handleEmailLogin = async (e: React.FormEvent) => {
        e.preventDefault()
        setLoading(true)
        setError('')

        const result = await signInWithEmail(email, password)

        if (result.success) {
            router.push('/hesabim')
        } else {
            setError(result.error || 'Giriş yapılamadı')
        }

        setLoading(false)
    }

    const handleResetPassword = async (e: React.FormEvent) => {
        e.preventDefault()
        setLoading(true)
        setError('')

        const result = await resetPassword(email)

        if (result.success) {
            setResetSent(true)
        } else {
            setError(result.error || 'Şifre sıfırlama emaili gönderilemedi')
        }

        setLoading(false)
    }

    const ThemeToggle = () => (
        <button
            onClick={() => setTheme(theme === 'dark' ? 'light' : 'dark')}
            className="fixed top-4 right-4 p-3 rounded-full bg-white/10 backdrop-blur-sm border border-white/20 hover:bg-white/20 transition-all z-50"
            aria-label="Tema değiştir"
        >
            {mounted && (theme === 'dark' ? (
                <Sun className="h-5 w-5 text-yellow-400" />
            ) : (
                <Moon className="h-5 w-5 text-slate-700" />
            ))}
        </button>
    )

    // Reset password form
    if (showResetForm) {
        return (
            <div className="min-h-screen relative overflow-hidden">
                {/* Animated Background */}
                <div className="absolute inset-0 bg-gradient-to-br from-orange-950 via-black to-purple-950 dark:from-orange-950 dark:via-black dark:to-purple-950">
                    <div className="absolute inset-0 bg-[url('data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNjAiIGhlaWdodD0iNjAiIHZpZXdCb3g9IjAgMCA2MCA2MCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48ZyBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPjxnIGZpbGw9IiNmZmYiIGZpbGwtb3BhY2l0eT0iMC4wMyI+PGNpcmNsZSBjeD0iMzAiIGN5PSIzMCIgcj0iMiIvPjwvZz48L2c+PC9zdmc+')] opacity-50" />
                </div>

                <ThemeToggle />

                <div className="relative z-10 min-h-screen flex items-center justify-center px-4">
                    <div className="w-full max-w-md">
                        {/* Card */}
                        <div className="bg-white/10 dark:bg-white/5 backdrop-blur-xl rounded-2xl border border-white/20 p-8 shadow-2xl">
                            <div className="text-center mb-8">
                                <div className="inline-flex items-center justify-center w-16 h-16 rounded-full bg-gradient-to-br from-orange-500 to-orange-600 mb-4">
                                    <span className="text-3xl">🔑</span>
                                </div>
                                <h1 className="text-2xl font-bold text-white">Şifremi Unuttum</h1>
                                <p className="text-white/60 mt-2 text-sm">
                                    Email adresinize şifre sıfırlama bağlantısı göndereceğiz
                                </p>
                            </div>

                            {resetSent ? (
                                <div className="bg-green-500/20 border border-green-500/30 rounded-xl p-6 text-center">
                                    <CheckCircle2 className="h-12 w-12 text-green-400 mx-auto mb-3" />
                                    <p className="text-green-300 font-medium">
                                        Şifre sıfırlama emaili gönderildi!
                                    </p>
                                    <p className="text-sm text-white/50 mt-2">
                                        Email kutunuzu kontrol edin.
                                    </p>
                                </div>
                            ) : (
                                <form onSubmit={handleResetPassword} className="space-y-4">
                                    <div>
                                        <Label htmlFor="email" className="text-white/80">Email</Label>
                                        <Input
                                            id="email"
                                            type="email"
                                            value={email}
                                            onChange={(e) => setEmail(e.target.value)}
                                            placeholder="ornek@email.com"
                                            required
                                            className="mt-1 bg-white/10 border-white/20 text-white placeholder:text-white/40 focus:border-orange-500"
                                        />
                                    </div>

                                    {error && (
                                        <div className="bg-red-500/20 border border-red-500/30 rounded-lg p-3">
                                            <p className="text-red-300 text-sm">{error}</p>
                                        </div>
                                    )}

                                    <Button
                                        type="submit"
                                        className="w-full bg-gradient-to-r from-orange-500 to-orange-600 hover:from-orange-600 hover:to-orange-700 text-white font-medium py-6"
                                        disabled={loading}
                                    >
                                        {loading ? (
                                            <>
                                                <Loader2 className="h-4 w-4 animate-spin mr-2" />
                                                Gönderiliyor...
                                            </>
                                        ) : 'Şifre Sıfırlama Emaili Gönder'}
                                    </Button>
                                </form>
                            )}

                            <button
                                onClick={() => {
                                    setShowResetForm(false)
                                    setResetSent(false)
                                    setError('')
                                }}
                                className="flex items-center justify-center gap-2 text-sm text-white/60 hover:text-white w-full mt-6 transition-colors"
                            >
                                <ArrowLeft className="h-4 w-4" />
                                Giriş sayfasına dön
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        )
    }

    // Main login form
    return (
        <div className="min-h-screen relative overflow-hidden">
            {/* Animated Background */}
            <div className="absolute inset-0 bg-gradient-to-br from-orange-950 via-black to-purple-950 dark:from-orange-950 dark:via-black dark:to-purple-950">
                <div className="absolute inset-0 bg-[url('data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNjAiIGhlaWdodD0iNjAiIHZpZXdCb3g9IjAgMCA2MCA2MCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48ZyBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPjxnIGZpbGw9IiNmZmYiIGZpbGwtb3BhY2l0eT0iMC4wMyI+PGNpcmNsZSBjeD0iMzAiIGN5PSIzMCIgcj0iMiIvPjwvZz48L2c+PC9zdmc+')] opacity-50" />
                {/* Floating orbs */}
                <div className="absolute top-20 left-20 w-72 h-72 bg-orange-500/20 rounded-full blur-3xl animate-pulse" />
                <div className="absolute bottom-20 right-20 w-96 h-96 bg-purple-500/20 rounded-full blur-3xl animate-pulse delay-1000" />
            </div>

            <ThemeToggle />

            <div className="relative z-10 min-h-screen flex items-center justify-center px-4">
                <div className="w-full max-w-md">
                    {/* Card */}
                    <div className="bg-white/10 dark:bg-white/5 backdrop-blur-xl rounded-2xl border border-white/20 p-8 shadow-2xl">
                        {/* Logo & Title */}
                        <div className="text-center mb-8">
                            <div className="inline-flex items-center justify-center w-20 h-20 rounded-full bg-gradient-to-br from-orange-500 to-orange-600 mb-4 shadow-lg shadow-orange-500/30">
                                <span className="text-4xl">🎃</span>
                            </div>
                            <h1 className="text-3xl font-bold text-white">HLWLikit</h1>
                            <p className="text-white/60 mt-2">Hesabınıza güvenle giriş yapın</p>
                        </div>

                        {/* Google Login - Primary */}
                        <Button
                            variant="outline"
                            className="w-full flex items-center justify-center gap-3 py-6 bg-white hover:bg-gray-50 text-gray-800 border-0 font-medium text-base shadow-lg transition-all hover:scale-[1.02]"
                            onClick={handleGoogleLogin}
                            disabled={googleLoading}
                        >
                            {googleLoading ? (
                                <Loader2 className="h-5 w-5 animate-spin" />
                            ) : (
                                <svg className="w-5 h-5" viewBox="0 0 24 24">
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

                        {/* Divider */}
                        <div className="relative my-6">
                            <div className="absolute inset-0 flex items-center">
                                <span className="w-full border-t border-white/20" />
                            </div>
                            <div className="relative flex justify-center text-xs uppercase">
                                <span className="bg-transparent px-3 text-white/40">veya email ile</span>
                            </div>
                        </div>

                        {/* Email Login Form */}
                        <form onSubmit={handleEmailLogin} className="space-y-4">
                            <div>
                                <Label htmlFor="email" className="text-white/80">Email</Label>
                                <Input
                                    id="email"
                                    type="email"
                                    value={email}
                                    onChange={(e) => setEmail(e.target.value)}
                                    placeholder="ornek@email.com"
                                    required
                                    className="mt-1 bg-white/10 border-white/20 text-white placeholder:text-white/40 focus:border-orange-500 focus:ring-orange-500/20"
                                />
                            </div>

                            <div>
                                <div className="flex justify-between items-center">
                                    <Label htmlFor="password" className="text-white/80">Şifre</Label>
                                    <button
                                        type="button"
                                        onClick={() => setShowResetForm(true)}
                                        className="text-xs text-orange-400 hover:text-orange-300 transition-colors"
                                    >
                                        Şifremi unuttum
                                    </button>
                                </div>
                                <Input
                                    id="password"
                                    type="password"
                                    value={password}
                                    onChange={(e) => setPassword(e.target.value)}
                                    placeholder="••••••••"
                                    required
                                    className="mt-1 bg-white/10 border-white/20 text-white placeholder:text-white/40 focus:border-orange-500 focus:ring-orange-500/20"
                                />
                            </div>

                            {error && (
                                <div className="bg-red-500/20 border border-red-500/30 rounded-lg p-3">
                                    <p className="text-red-300 text-sm">{error}</p>
                                </div>
                            )}

                            <Button
                                type="submit"
                                className="w-full bg-gradient-to-r from-orange-500 to-orange-600 hover:from-orange-600 hover:to-orange-700 text-white font-medium py-6 transition-all hover:scale-[1.02] shadow-lg shadow-orange-500/30"
                                disabled={loading}
                            >
                                {loading ? (
                                    <>
                                        <Loader2 className="h-4 w-4 animate-spin mr-2" />
                                        Giriş yapılıyor...
                                    </>
                                ) : 'Giriş Yap'}
                            </Button>
                        </form>

                        {/* Sign Up Link */}
                        <p className="text-center text-sm text-white/50 mt-6">
                            Hesabınız yok mu?{' '}
                            <Link href="/kayit" className="text-orange-400 hover:text-orange-300 font-medium transition-colors">
                                Kayıt ol
                            </Link>
                        </p>

                        {/* Trust Badge */}
                        <div className="flex items-center justify-center gap-2 mt-6 pt-6 border-t border-white/10">
                            <Shield className="h-4 w-4 text-green-400" />
                            <span className="text-xs text-white/40">256-bit SSL ile korunan güvenli giriş</span>
                        </div>
                    </div>

                    {/* Back to Home */}
                    <div className="text-center mt-6">
                        <Link href="/" className="text-sm text-white/40 hover:text-white/60 transition-colors">
                            ← Ana sayfaya dön
                        </Link>
                    </div>
                </div>
            </div>
        </div>
    )
}
