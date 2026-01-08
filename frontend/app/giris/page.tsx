'use client'

import { useState, useEffect, useRef } from 'react'
import { signInWithGoogle, signInWithFacebook, signInWithPhone, verifyPhoneCode } from '@/lib/auth'
import { auth } from '@/lib/firebase'
import { RecaptchaVerifier, ConfirmationResult } from 'firebase/auth'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs'
import { InputOTP, InputOTPGroup, InputOTPSlot } from "@/components/ui/input-otp"
import { useTheme } from 'next-themes'
import { Loader2, Shield, Phone, Mail } from 'lucide-react'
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

    // Key to reset tabs or components if needed
    // Phone Auth State
    const [phoneNumber, setPhoneNumber] = useState('+90')
    const [otpCode, setOtpCode] = useState('')
    const [step, setStep] = useState<'phone' | 'otp'>('phone')
    const [confirmationResult, setConfirmationResult] = useState<ConfirmationResult | null>(null)
    const recaptchaVerifierRef = useRef<RecaptchaVerifier | null>(null)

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
                // Keep default values on error
            }
        }

        fetchStoreBranding()

        // Initialize Recaptcha
        // We delay slightly or check for window to ensure client side
        /*
        if (typeof window !== 'undefined' && !recaptchaVerifierRef.current) {
             // We will init it lazily on button click or Effect
             // to avoid multiple instances or early init issues with ID
        }
        */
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

    const initRecaptcha = () => {
        if (!recaptchaVerifierRef.current) {
            recaptchaVerifierRef.current = new RecaptchaVerifier(auth, 'recaptcha-container', {
                'size': 'invisible',
                'callback': () => {
                    // reCAPTCHA solved
                }
            });
        }
    }

    const handleSendCode = async () => {
        if (phoneNumber.length < 10) {
            setError('Lütfen geçerli bir telefon numarası girin.')
            return
        }

        setLoading(true)
        setError('')

        try {
            initRecaptcha()
            const appVerifier = recaptchaVerifierRef.current!

            const result = await signInWithPhone(phoneNumber, appVerifier)
            if (result.success && result.data) {
                setConfirmationResult(result.data)
                setStep('otp')
            } else {
                setError(result.error || 'Kod gönderilemedi.')
                // Reset captcha if failed so user can try again?
                // appVerifier.clear()
            }
        } catch (e: any) {
            setError(e.message || 'Bir hata oluştu.')
        } finally {
            setLoading(false)
        }
    }

    const handleVerifyCode = async () => {
        if (otpCode.length !== 6) {
            setError('Lütfen 6 haneli kodu girin.')
            return
        }

        if (!confirmationResult) {
            setError('Oturum zaman aşımına uğradı, lütfen tekrar kod isteyin.')
            setStep('phone')
            return
        }

        setLoading(true)
        setError('')

        try {
            const result = await verifyPhoneCode(confirmationResult, otpCode)
            if (result.success) {
                // Redirect manually just in case logic inside doesn't (though session set usually triggers middleware/reload)
                router.push('/')
                // Wait, verifyPhoneCode sets session. 
                // Usually Next.js router.refresh() is good
                router.refresh()
            } else {
                setError(result.error || 'Kod hatalı veya süresi dolmuş.')
            }
        } catch (e: any) {
            setError(e.message || 'Doğrulama hatası.')
        } finally {
            setLoading(false)
        }
    }

    // Wait for mount to get correct theme
    const isDark = mounted && resolvedTheme ? resolvedTheme === 'dark' : true

    if (!mounted) {
        return (
            <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-orange-950 via-black to-purple-950">
                <Loader2 className="h-8 w-8 animate-spin text-orange-500" />
            </div>
        )
    }

    return (
        <div className="min-h-screen relative overflow-hidden">
            {/* Recaptcha Container (Invisible) */}
            <div id="recaptcha-container"></div>

            {/* Animated Background */}
            <div className={`absolute inset-0 transition-colors duration-500 ${isDark
                ? 'bg-gradient-to-br from-orange-950 via-black to-purple-950'
                : 'bg-gradient-to-br from-orange-100 via-white to-purple-100'
                }`}>
                <div className={`absolute inset-0 bg-[url('data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNjAiIGhlaWdodD0iNjAiIHZpZXdCb3g9IjAgMCA2MCA2MCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48ZyBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPjxnIGZpbGw9IiNmZmYiIGZpbGwtb3BhY2l0eT0iMC4wMyI+PGNpcmNsZSBjeD0iMzAiIGN5PSIzMCIgcj0iMiIvPjwvZz48L2c+PC9zdmc+')] ${isDark ? 'opacity-50' : 'opacity-30'}`} />
                <div className={`absolute top-20 left-20 w-72 h-72 rounded-full blur-3xl animate-pulse transition-colors duration-500 ${isDark ? 'bg-orange-500/20' : 'bg-orange-400/30'}`} />
                <div className={`absolute bottom-20 right-20 w-96 h-96 rounded-full blur-3xl animate-pulse delay-1000 transition-colors duration-500 ${isDark ? 'bg-purple-500/20' : 'bg-purple-400/30'}`} />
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

                        <Tabs defaultValue="google" className="w-full">
                            <TabsList className="grid w-full grid-cols-2 mb-6">
                                <TabsTrigger value="google">Google</TabsTrigger>
                                <TabsTrigger value="phone">Telefon</TabsTrigger>
                            </TabsList>

                            <TabsContent value="google" className="mt-0">
                                <div className="space-y-4 pt-4">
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
                            </TabsContent>

                            <TabsContent value="phone" className="mt-0">
                                <div className="space-y-4 pt-4">
                                    {step === 'phone' ? (
                                        <>
                                            <p className={`text-sm text-center mb-2 ${isDark ? 'text-white/60' : 'text-gray-500'}`}>
                                                SMS ile doğrulama kodu gönderilecektir
                                            </p>
                                            <div className="space-y-2">
                                                <Input
                                                    type="tel"
                                                    placeholder="+90 555 123 45 67"
                                                    value={phoneNumber}
                                                    onChange={(e) => setPhoneNumber(e.target.value)}
                                                    className={`h-12 text-lg text-center tracking-wider ${isDark ? 'bg-white/5 border-white/10 text-white placeholder:text-white/30' : 'bg-white border-gray-200'}`}
                                                />
                                            </div>
                                            <Button
                                                className={`w-full h-12 text-base font-semibold ${isDark ? 'bg-orange-600 hover:bg-orange-700' : 'bg-orange-500 hover:bg-orange-600'}`}
                                                onClick={handleSendCode}
                                                disabled={loading}
                                            >
                                                {loading ? <Loader2 className="h-5 w-5 animate-spin mr-2" /> : <Phone className="h-5 w-5 mr-2" />}
                                                Kod Gönder
                                            </Button>
                                        </>
                                    ) : (
                                        <>
                                            <div className="text-center mb-4">
                                                <p className={`text-sm ${isDark ? 'text-white/60' : 'text-gray-500'}`}>
                                                    {phoneNumber} numarasına gönderilen kodu girin
                                                </p>
                                                <button
                                                    onClick={() => { setStep('phone'); setError(''); }}
                                                    className="text-xs text-orange-500 hover:underline mt-1"
                                                >
                                                    Numarayı Değiştir
                                                </button>
                                            </div>

                                            <div className="flex justify-center py-2">
                                                <InputOTP
                                                    maxLength={6}
                                                    value={otpCode}
                                                    onChange={(value) => setOtpCode(value)}
                                                >
                                                    <InputOTPGroup>
                                                        <InputOTPSlot index={0} />
                                                        <InputOTPSlot index={1} />
                                                        <InputOTPSlot index={2} />
                                                        <InputOTPSlot index={3} />
                                                        <InputOTPSlot index={4} />
                                                        <InputOTPSlot index={5} />
                                                    </InputOTPGroup>
                                                </InputOTP>
                                            </div>

                                            <Button
                                                className={`w-full h-12 text-base font-semibold mt-4 ${isDark ? 'bg-green-600 hover:bg-green-700' : 'bg-green-500 hover:bg-green-600'}`}
                                                onClick={handleVerifyCode}
                                                disabled={loading || otpCode.length < 6}
                                            >
                                                {loading ? <Loader2 className="h-5 w-5 animate-spin mr-2" /> : <Shield className="h-5 w-5 mr-2" />}
                                                Giriş Yap
                                            </Button>
                                        </>
                                    )}
                                </div>
                            </TabsContent>
                        </Tabs>

                        {/* Footer Info */}
                        <div className={`flex items-center justify-center gap-2 mt-8 pt-6 border-t font-light ${isDark ? 'border-white/10 text-white/40' : 'border-gray-200 text-gray-400'}`}>
                            <span className="text-xs">Güvenli Giriş &bull; SSL Korumalı</span>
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
