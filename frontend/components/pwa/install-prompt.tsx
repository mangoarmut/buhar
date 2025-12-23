"use client"

import { useState, useEffect } from "react"
import { X, Download, Smartphone, Share } from "lucide-react"
import { Button } from "@/components/ui/button"
import { motion, AnimatePresence } from "framer-motion"
import { registerServiceWorker } from "@/lib/push-manager"

export function InstallPrompt() {
    const [deferredPrompt, setDeferredPrompt] = useState<any>(null)
    const [showPrompt, setShowPrompt] = useState(false)
    const [isIOS, setIsIOS] = useState(false)

    useEffect(() => {
        // Register Service Worker
        // registerServiceWorker() // Removed to avoid conflict with OneSignal

        // Detect iOS
        const isIosDevice = /iPad|iPhone|iPod/.test(navigator.userAgent) && !(window as any).MSStream;
        setIsIOS(isIosDevice)

        // Check standalone mode (installed)
        const isStandalone = window.matchMedia('(display-mode: standalone)').matches || (navigator as any).standalone

        if (isStandalone) {
            setShowPrompt(false)
            return
        }

        // Check if user dismissed it recently
        const dismissedAt = localStorage.getItem('pwa_dismissed_at')
        const dismissCount = parseInt(localStorage.getItem('pwa_dismiss_count') || '0', 10)

        if (dismissedAt) {
            const diff = Date.now() - parseInt(dismissedAt, 10)

            // Progressive backoff: 1st=3 days, 2nd=7 days, 3rd+=30 days
            let cooldown = 24 * 60 * 60 * 1000 // default 1 day for initial safety
            if (dismissCount === 1) cooldown = 3 * 24 * 60 * 60 * 1000
            if (dismissCount === 2) cooldown = 7 * 24 * 60 * 60 * 1000
            if (dismissCount >= 3) cooldown = 30 * 24 * 60 * 60 * 1000

            if (diff < cooldown) {
                return
            }
        }

        // Handle iOS
        if (isIosDevice) {
            const timer = setTimeout(() => setShowPrompt(true), 2000) // Show after 2s
            return () => clearTimeout(timer)
        }

        // Handle Android/Chrome
        const handler = (e: any) => {
            e.preventDefault()
            setDeferredPrompt(e)
            setShowPrompt(true)
        }

        window.addEventListener("beforeinstallprompt", handler)
        return () => window.removeEventListener("beforeinstallprompt", handler)
    }, [])

    const handleInstallClick = async () => {
        if (!deferredPrompt) return
        deferredPrompt.prompt()
        const { outcome } = await deferredPrompt.userChoice

        if (outcome === 'accepted') {
            setShowPrompt(false)
        }
        setDeferredPrompt(null)
    }

    const handleClose = () => {
        setShowPrompt(false)
        localStorage.setItem('pwa_dismissed_at', Date.now().toString())
        const currentCount = parseInt(localStorage.getItem('pwa_dismiss_count') || '0', 10)
        localStorage.setItem('pwa_dismiss_count', (currentCount + 1).toString())
    }

    if (!showPrompt) return null

    return (
        <AnimatePresence>
            <motion.div
                initial={{ y: "100%", opacity: 0 }}
                animate={{ y: 0, opacity: 1 }}
                exit={{ y: "100%", opacity: 0 }}
                transition={{ type: "spring", damping: 25, stiffness: 500 }}
                className="fixed bottom-4 left-1/2 -translate-x-1/2 md:translate-x-0 md:left-auto md:right-4 z-[100] w-[90%] max-w-sm md:w-96"
            >
                <div className="relative overflow-hidden rounded-2xl bg-background/95 backdrop-blur-md border border-border shadow-2xl p-4">
                    <button
                        onClick={handleClose}
                        className="absolute right-3 top-3 rounded-full p-1 text-muted-foreground hover:bg-secondary/50 transition-colors"
                    >
                        <X className="h-4 w-4" />
                    </button>

                    <div className="flex gap-4">
                        <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-xl bg-gradient-to-br from-primary to-primary/80 shadow-inner">
                            <Smartphone className="h-6 w-6 text-primary-foreground" />
                        </div>
                        <div className="flex-1 space-y-1">
                            <h3 className="font-semibold tracking-tight text-foreground">
                                {isIOS ? 'iPhone\'a Yükle' : 'Uygulamayı Yükle'}
                            </h3>
                            <p className="text-sm text-muted-foreground leading-relaxed">
                                {isIOS
                                    ? <span>Daha iyi bir deneyim için aşağıdaki <Share className="inline h-3 w-3 mx-1" /> butonuna basıp <span className="font-bold">"Ana Ekrana Ekle"</span> seçeneğini seçin.</span>
                                    : "Daha hızlı alışveriş ve size özel bildirimler için ana ekrana ekleyin."
                                }
                            </p>

                            {!isIOS && (
                                <div className="flex items-center gap-2 mt-2">
                                    <span className="inline-flex items-center text-[10px] font-bold uppercase tracking-wider text-primary bg-primary/10 px-2 py-0.5 rounded-full border border-primary/20">
                                        %5 İndirim Kazan
                                    </span>
                                </div>
                            )}

                            {!isIOS && (
                                <div className="mt-4 flex gap-2">
                                    <Button
                                        onClick={handleClose}
                                        variant="ghost"
                                        size="sm"
                                        className="flex-1 text-muted-foreground"
                                    >
                                        Belki Sonra
                                    </Button>
                                    <Button
                                        onClick={handleInstallClick}
                                        size="sm"
                                        className="flex-1 shadow-md"
                                    >
                                        <Download className="mr-2 h-3.5 w-3.5" />
                                        Yükle
                                    </Button>
                                </div>
                            )}
                        </div>
                    </div>
                </div>
            </motion.div>
        </AnimatePresence>
    )
}
