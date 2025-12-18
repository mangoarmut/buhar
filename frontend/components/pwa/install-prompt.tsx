"use client"

import { useState, useEffect } from "react"
import { X, Download, Smartphone } from "lucide-react"
import { Button } from "@/components/ui/button"
import { motion, AnimatePresence } from "framer-motion"
import { registerServiceWorker } from "@/lib/push-manager"

export function InstallPrompt() {
    const [deferredPrompt, setDeferredPrompt] = useState<any>(null)
    const [showPrompt, setShowPrompt] = useState(false)

    useEffect(() => {
        // Register Service Worker
        registerServiceWorker()

        // Only show on mobile/tablet widths to likely target Android users who can install
        // Or just show to everyone who can install.

        const handler = (e: any) => {
            // Prevent the mini-infobar from appearing on mobile
            e.preventDefault()
            // Stash the event so it can be triggered later.
            setDeferredPrompt(e)
            // Update UI notify the user they can install the PWA
            // Check if user has already dismissed it recently? (Optional)
            setShowPrompt(true)
        }

        window.addEventListener("beforeinstallprompt", handler)

        return () => window.removeEventListener("beforeinstallprompt", handler)
    }, [])

    const handleInstallClick = async () => {
        if (!deferredPrompt) return

        // Show the install prompt
        deferredPrompt.prompt()

        // Wait for the user to respond to the prompt
        const { outcome } = await deferredPrompt.userChoice

        if (outcome === 'accepted') {
            console.log('User accepted the install prompt')
        } else {
            console.log('User dismissed the install prompt')
        }

        // We've used the prompt, and can't use it again, throw it away
        setDeferredPrompt(null)
        setShowPrompt(false)
    }

    const handleClose = () => {
        setShowPrompt(false)
    }

    // Helper to detect if app is already installed
    useEffect(() => {
        if (window.matchMedia('(display-mode: standalone)').matches) {
            setShowPrompt(false)
        }
    }, [])

    if (!showPrompt) return null

    return (
        <AnimatePresence>
            <motion.div
                initial={{ y: 100, opacity: 0 }}
                animate={{ y: 0, opacity: 1 }}
                exit={{ y: 100, opacity: 0 }}
                className="fixed bottom-0 left-0 right-0 z-50 p-4 pb-8 md:pb-4"
            >
                <div className="mx-auto max-w-md overflow-hidden rounded-xl bg-primary text-primary-foreground shadow-2xl ring-1 ring-white/20">
                    <div className="relative p-4 md:p-6">
                        <button
                            onClick={handleClose}
                            className="absolute right-2 top-2 rounded-full p-1 hover:bg-white/20 transition-colors"
                        >
                            <X className="h-4 w-4" />
                        </button>

                        <div className="flex items-start gap-4">
                            <div className="flex bg-white/20 h-12 w-12 shrink-0 items-center justify-center rounded-xl">
                                <Smartphone className="h-6 w-6" />
                            </div>
                            <div className="flex-1">
                                <h3 className="text-lg font-bold leading-tight">Uygulamamızı Yükleyin</h3>
                                <p className="mt-1 text-sm text-primary-foreground/90">
                                    Daha hızlı bir deneyim ve özel fırsatlar için uygulamayı telefonunuza indirin.
                                </p>
                                <div className="mt-4 flex gap-3">
                                    {/* Incentive Badge */}
                                    <div className="inline-flex items-center rounded-full bg-white/20 px-2.5 py-0.5 text-xs font-semibold text-white">
                                        %5 Ekstra İndirim
                                    </div>
                                </div>
                                <Button
                                    onClick={handleInstallClick}
                                    variant="secondary"
                                    className="mt-4 w-full gap-2 font-bold shadow-lg"
                                >
                                    <Download className="h-4 w-4" />
                                    Hemen Yükle
                                </Button>
                            </div>
                        </div>
                    </div>
                </div>
            </motion.div>
        </AnimatePresence>
    )
}
