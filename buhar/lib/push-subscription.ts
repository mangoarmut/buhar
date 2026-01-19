/**
 * Native Web Push Subscription Manager
 * Replaces OneSignal with direct Web Push API integration
 */

const VAPID_PUBLIC_KEY = process.env.NEXT_PUBLIC_VAPID_PUBLIC_KEY || ''

/**
 * Convert VAPID public key from base64 to Uint8Array
 */
function urlBase64ToUint8Array(base64String: string): Uint8Array | null {
    if (!base64String || base64String.length === 0) {
        console.error('VAPID public key is empty')
        return null
    }
    
    try {
        const padding = '='.repeat((4 - base64String.length % 4) % 4)
        const base64 = (base64String + padding)
            .replace(/-/g, '+')
            .replace(/_/g, '/')

        const rawData = atob(base64)
        const outputArray = new Uint8Array(rawData.length)

        for (let i = 0; i < rawData.length; ++i) {
            outputArray[i] = rawData.charCodeAt(i)
        }
        return outputArray
    } catch (error) {
        console.error('Failed to decode VAPID key:', error)
        return null
    }
}


/**
 * Check if push notifications are supported
 */
export function isPushSupported(): boolean {
    return typeof window !== 'undefined' 
        && 'serviceWorker' in navigator 
        && 'PushManager' in window
        && 'Notification' in window
}

/**
 * Check if user is subscribed to push notifications
 */
export async function isPushSubscribed(): Promise<boolean> {
    if (!isPushSupported()) return false

    try {
        const registration = await navigator.serviceWorker.ready
        const subscription = await registration.pushManager.getSubscription()
        return subscription !== null
    } catch {
        return false
    }
}

/**
 * Get current notification permission status
 */
export function getPermissionStatus(): NotificationPermission | 'unsupported' {
    if (!isPushSupported()) return 'unsupported'
    return Notification.permission
}

/**
 * Request notification permission
 */
export async function requestPermission(): Promise<NotificationPermission> {
    if (!isPushSupported()) {
        throw new Error('Push notifications not supported')
    }
    return await Notification.requestPermission()
}

/**
 * Subscribe to push notifications
 * @param storeId - Optional store ID for multi-tenant support
 */
export async function subscribeToPush(storeId?: string): Promise<PushSubscription | null> {
    if (!isPushSupported()) {
        console.warn('Push notifications not supported')
        return null
    }

    if (!VAPID_PUBLIC_KEY) {
        console.error('VAPID public key not configured')
        return null
    }

    try {
        // Request permission first
        const permission = await requestPermission()
        if (permission !== 'granted') {
            console.log('Notification permission denied')
            return null
        }

        // Get service worker registration
        const registration = await navigator.serviceWorker.ready

        // Check for existing subscription
        let subscription = await registration.pushManager.getSubscription()

        // Subscribe if not already subscribed
        if (!subscription) {
            const applicationServerKey = urlBase64ToUint8Array(VAPID_PUBLIC_KEY)
            if (!applicationServerKey) {
                console.error('Cannot subscribe: VAPID key not configured')
                return null
            }
            subscription = await registration.pushManager.subscribe({
                userVisibleOnly: true,
                applicationServerKey: applicationServerKey.buffer as ArrayBuffer
            })
        }

        // Save subscription to server
        const response = await fetch('/api/push/subscribe', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ 
                subscription: subscription.toJSON(),
                storeId 
            })
        })

        if (!response.ok) {
            throw new Error('Failed to save subscription to server')
        }

        console.log('Push subscription successful')
        return subscription

    } catch (error) {
        console.error('Push subscription error:', error)
        return null
    }
}

/**
 * Unsubscribe from push notifications
 */
export async function unsubscribeFromPush(): Promise<boolean> {
    if (!isPushSupported()) return false

    try {
        const registration = await navigator.serviceWorker.ready
        const subscription = await registration.pushManager.getSubscription()

        if (subscription) {
            // Unsubscribe from browser
            await subscription.unsubscribe()

            // Remove from server
            await fetch('/api/push/subscribe', {
                method: 'DELETE',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ endpoint: subscription.endpoint })
            })
        }

        return true
    } catch (error) {
        console.error('Push unsubscribe error:', error)
        return false
    }
}

/**
 * Check if device is iOS and requires "Add to Home Screen" for push
 */
export function isIOSAndNeedsInstall(): boolean {
    if (typeof window === 'undefined') return false
    
    const isIOS = /iPad|iPhone|iPod/.test(navigator.userAgent)
    const isStandalone = (window.navigator as any).standalone === true
    const isInPWA = window.matchMedia('(display-mode: standalone)').matches
    
    return isIOS && !isStandalone && !isInPWA
}

/**
 * Initialize push notifications (call on app load)
 */
export async function initializePush(storeId?: string): Promise<void> {
    if (!isPushSupported()) {
        console.log('Push notifications not supported on this device')
        return
    }

    // Register service worker if not already registered
    if ('serviceWorker' in navigator) {
        try {
            await navigator.serviceWorker.register('/sw.js')
        } catch (error) {
            console.error('Service worker registration failed:', error)
        }
    }

    // Auto-subscribe if permission already granted
    if (Notification.permission === 'granted') {
        await subscribeToPush(storeId)
    }
}
