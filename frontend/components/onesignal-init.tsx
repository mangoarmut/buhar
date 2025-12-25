"use client"

import { useEffect } from 'react'
import OneSignal from 'react-onesignal'
import { createClient } from '@/lib/supabase/client'

export default function OneSignalInit({ appId }: { appId?: string }) {
    useEffect(() => {
        const initOneSignal = async () => {
            // Only init on production domain to avoid "Can only be used on:" error
            const hostname = typeof window !== 'undefined' ? window.location.hostname : ''
            const isProduction = hostname === 'hlwlikit.com' || hostname === 'www.hlwlikit.com'

            if (!isProduction) {
                console.log('OneSignal: Skipping init on non-production domain:', hostname)
                return
            }

            const finalAppId = appId || process.env.NEXT_PUBLIC_ONESIGNAL_APP_ID

            if (!finalAppId) {
                console.warn("OneSignal App ID missing")
                return
            }

            console.log("Initializing OneSignal with App ID:", finalAppId)

            try {
                // Wait for Service Worker to be ready to avoid "Could not get ServiceWorkerRegistration" error
                if ('serviceWorker' in navigator) {
                    await navigator.serviceWorker.ready
                }

                await OneSignal.init({
                    appId: finalAppId,
                    allowLocalhostAsSecureOrigin: true,
                    // @ts-ignore - notifyButton types may be incomplete
                    notifyButton: {
                        enable: true,
                    },
                })

                // Login Logic
                const supabase = createClient()
                const { data: { user } } = await supabase.auth.getUser()

                if (user) {
                    await OneSignal.login(user.id)
                    // Add email if available
                    if (user.email) {
                        await OneSignal.User.addEmail(user.email)
                    }
                }
            } catch (error) {
                console.error('OneSignal Init Error:', error)
            }
        }

        initOneSignal()
    }, [])

    return null
}
