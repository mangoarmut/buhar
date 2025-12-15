'use client'

import { useState } from 'react'
import { signUpWithEmail, signInWithGoogle } from '@/lib/auth'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { useRouter } from 'next/navigation'

export default function KayitPage() {
    const router = useRouter()
    const [fullName, setFullName] = useState('')
    const [email, setEmail] = useState('')
    const [password, setPassword] = useState('')
    const [confirmPassword, setConfirmPassword] = useState('')
    const [error, setError] = useState('')
    const [loading, setLoading] = useState(false)
    const [success, setSuccess] = useState(false)

    const handleGoogleSignup = async () => {
        setLoading(true)
        setError('')

        const result = await signInWithGoogle()

        if (!result.success) {
            setError(result.error || 'Google ile kayıt yapılamadı')
            setLoading(false)
        }
    }

    const handleEmailSignup = async (e: React.FormEvent) => {
        e.preventDefault()
        setLoading(true)
        setError('')

        if (password !== confirmPassword) {
            setError('Şifreler eşleşmiyor')
            setLoading(false)
            return
        }

        if (password.length < 6) {
            setError('Şifre en az 6 karakter olmalı')
            setLoading(false)
            return
        }

        const result = await signUpWithEmail(email, password, fullName)

        if (result.success) {
            setSuccess(true)
        } else {
            setError(result.error || 'Kayıt yapılamadı')
        }

        setLoading(false)
    }

    if (success) {
        return (
            <div className="min-h-screen flex items-center justify-center px-4">
                <div className="w-full max-w-md space-y-6 text-center">
                    <div className="bg-green-50 dark:bg-green-900/20 p-6 rounded-lg">
                        <h1 className="text-2xl font-bold text-green-700 dark:text-green-300">
                            ✅ Kayıt Başarılı!
                        </h1>
                        <p className="text-muted-foreground mt-2">
                            Email adresinize doğrulama bağlantısı gönderdik.
                            Lütfen email kutunuzu kontrol edin.
                        </p>
                    </div>
                    <a href="/giris" className="text-primary hover:underline">
                        Giriş sayfasına git →
                    </a>
                </div>
            </div>
        )
    }

    return (
        <div className="min-h-screen flex items-center justify-center px-4 py-8">
            <div className="w-full max-w-md space-y-6">
                <div className="text-center">
                    <h1 className="text-2xl font-bold">🎃 HLWLikit</h1>
                    <p className="text-muted-foreground mt-2">Yeni hesap oluşturun</p>
                </div>

                {/* Google Signup */}
                <Button
                    variant="outline"
                    className="w-full flex items-center justify-center gap-2"
                    onClick={handleGoogleSignup}
                    disabled={loading}
                >
                    <svg className="w-5 h-5" viewBox="0 0 24 24">
                        <path
                            fill="currentColor"
                            d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z"
                        />
                        <path
                            fill="currentColor"
                            d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z"
                        />
                        <path
                            fill="currentColor"
                            d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z"
                        />
                        <path
                            fill="currentColor"
                            d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z"
                        />
                    </svg>
                    Google ile Kayıt Ol
                </Button>

                <div className="relative">
                    <div className="absolute inset-0 flex items-center">
                        <span className="w-full border-t" />
                    </div>
                    <div className="relative flex justify-center text-xs uppercase">
                        <span className="bg-background px-2 text-muted-foreground">veya</span>
                    </div>
                </div>

                {/* Email Signup */}
                <form onSubmit={handleEmailSignup} className="space-y-4">
                    <div>
                        <Label htmlFor="fullName">Ad Soyad</Label>
                        <Input
                            id="fullName"
                            type="text"
                            value={fullName}
                            onChange={(e) => setFullName(e.target.value)}
                            placeholder="Ahmet Yılmaz"
                        />
                    </div>

                    <div>
                        <Label htmlFor="email">Email</Label>
                        <Input
                            id="email"
                            type="email"
                            value={email}
                            onChange={(e) => setEmail(e.target.value)}
                            placeholder="ornek@email.com"
                            required
                        />
                    </div>

                    <div>
                        <Label htmlFor="password">Şifre</Label>
                        <Input
                            id="password"
                            type="password"
                            value={password}
                            onChange={(e) => setPassword(e.target.value)}
                            placeholder="••••••••"
                            required
                        />
                    </div>

                    <div>
                        <Label htmlFor="confirmPassword">Şifre Tekrar</Label>
                        <Input
                            id="confirmPassword"
                            type="password"
                            value={confirmPassword}
                            onChange={(e) => setConfirmPassword(e.target.value)}
                            placeholder="••••••••"
                            required
                        />
                    </div>

                    {error && (
                        <p className="text-red-500 text-sm">{error}</p>
                    )}

                    <Button type="submit" className="w-full" disabled={loading}>
                        {loading ? 'Kayıt yapılıyor...' : 'Kayıt Ol'}
                    </Button>
                </form>

                <p className="text-sm text-muted-foreground text-center">
                    Zaten hesabınız var mı?{' '}
                    <a href="/giris" className="text-primary hover:underline">
                        Giriş yap
                    </a>
                </p>
            </div>
        </div>
    )
}
